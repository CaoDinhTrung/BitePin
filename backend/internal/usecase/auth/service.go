package auth

import (
	"context"
	"crypto/rand"
	"crypto/sha256"
	"encoding/base64"
	"encoding/hex"
	"errors"
	"fmt"
	"math/big"
	"strings"
	"time"

	"github.com/bitepin/backend/internal/domain"
)

const (
	verificationCodeTTL  = 5 * time.Minute
	verificationCooldown = time.Minute
	verificationCodeSize = 6
)

type Service struct {
	users           domain.AuthUserRepository
	otpStore        domain.OTPStore
	refreshStore    domain.RefreshSessionStore
	passwords       domain.PasswordHasher
	accessTokens    domain.AccessTokenIssuer
	emailSender     domain.VerificationEmailSender
	refreshTokenTTL time.Duration
}

type TokenPair struct {
	AccessToken  string
	RefreshToken string
}

func NewService(
	users domain.AuthUserRepository,
	otpStore domain.OTPStore,
	refreshStore domain.RefreshSessionStore,
	passwords domain.PasswordHasher,
	accessTokens domain.AccessTokenIssuer,
	emailSender domain.VerificationEmailSender,
	refreshTokenTTL time.Duration,
) (*Service, error) {
	if refreshTokenTTL <= 0 {
		return nil, fmt.Errorf("refresh token TTL must be positive")
	}
	return &Service{
		users:           users,
		otpStore:        otpStore,
		refreshStore:    refreshStore,
		passwords:       passwords,
		accessTokens:    accessTokens,
		emailSender:     emailSender,
		refreshTokenTTL: refreshTokenTTL,
	}, nil
}

func (s *Service) Register(ctx context.Context, email, password, fullName string, role domain.Role) (*domain.User, error) {
	email = normalizeEmail(email)
	fullName = strings.TrimSpace(fullName)
	if !role.IsValid() {
		return nil, domain.ErrInvalidRegistration
	}
	if email == "" || fullName == "" || len(password) < 8 || len(password) > 128 {
		return nil, domain.ErrInvalidRegistration
	}

	passwordHash, err := s.passwords.Hash(password)
	if err != nil {
		return nil, fmt.Errorf("hash password: %w", err)
	}
	user, err := s.users.Register(ctx, email, passwordHash, fullName, role)
	if err != nil {
		return nil, err
	}
	if err := s.SendVerificationOTP(ctx, email); err != nil {
		return nil, fmt.Errorf("send verification code: %w", err)
	}
	return user, nil
}

func (s *Service) SendVerificationOTP(ctx context.Context, email string) error {
	email = normalizeEmail(email)
	user, err := s.users.FindByEmail(ctx, email)
	if err != nil {
		return err
	}
	if user.IsEmailVerified {
		return domain.ErrEmailAlreadyVerified
	}

	code, err := generateVerificationCode()
	if err != nil {
		return fmt.Errorf("generate verification code: %w", err)
	}
	if err := s.otpStore.IssueOTP(ctx, email, otpDigest(email, code), verificationCodeTTL, verificationCooldown); err != nil {
		return err
	}
	if err := s.emailSender.SendVerificationCode(ctx, email, code); err != nil {
		if clearErr := s.otpStore.ClearOTP(ctx, email); clearErr != nil {
			return fmt.Errorf("send verification code: %w; clear OTP: %v", err, clearErr)
		}
		return fmt.Errorf("send verification code: %w", err)
	}
	return nil
}

func (s *Service) VerifyEmailRealtime(ctx context.Context, email, code string) error {
	email = normalizeEmail(email)
	user, err := s.users.FindByEmail(ctx, email)
	if err != nil {
		return err
	}
	if user.IsEmailVerified {
		return nil
	}
	if len(code) != verificationCodeSize {
		return domain.ErrInvalidOTP
	}

	matched, err := s.otpStore.ConsumeOTP(ctx, email, otpDigest(email, code))
	if err != nil {
		return fmt.Errorf("consume verification code: %w", err)
	}
	if !matched {
		return domain.ErrInvalidOTP
	}
	if err := s.users.MarkEmailVerified(ctx, user.ID); err != nil {
		return fmt.Errorf("mark email verified: %w", err)
	}
	return nil
}

func (s *Service) Login(ctx context.Context, email, password string) (*domain.User, *TokenPair, error) {
	if len(password) > 128 {
		return nil, nil, domain.ErrInvalidCredentials
	}
	user, err := s.users.FindByEmail(ctx, normalizeEmail(email))
	if err != nil {
		if errors.Is(err, domain.ErrUserNotFound) {
			return nil, nil, domain.ErrInvalidCredentials
		}
		return nil, nil, err
	}
	if s.passwords.Compare(password, user.PasswordHash) != nil {
		return nil, nil, domain.ErrInvalidCredentials
	}
	if !user.IsEmailVerified {
		return nil, nil, domain.ErrEmailNotVerified
	}

	pair, err := s.issueTokenPair(ctx, user.ID, user.Role)
	if err != nil {
		return nil, nil, err
	}
	return user, pair, nil
}

func (s *Service) Refresh(ctx context.Context, rawRefreshToken string) (*TokenPair, error) {
	oldHash := tokenDigest(rawRefreshToken)
	session, err := s.refreshStore.GetRefreshSession(ctx, oldHash)
	if err != nil {
		if errors.Is(err, domain.ErrInvalidRefresh) {
			return nil, domain.ErrInvalidRefresh
		}
		return nil, err
	}
	if session.UserID == "" || !session.Role.IsValid() {
		return nil, domain.ErrInvalidRefresh
	}

	newRefreshToken, newHash, err := generateRefreshToken()
	if err != nil {
		return nil, fmt.Errorf("generate refresh token: %w", err)
	}
	user := &domain.User{ID: session.UserID, Role: session.Role}
	accessToken, err := s.accessTokens.IssueAccessToken(user)
	if err != nil {
		return nil, fmt.Errorf("issue access token: %w", err)
	}
	rotated, err := s.refreshStore.RotateRefreshSession(ctx, oldHash, newHash)
	if err != nil {
		return nil, err
	}
	if !rotated {
		return nil, domain.ErrInvalidRefresh
	}
	return &TokenPair{AccessToken: accessToken, RefreshToken: newRefreshToken}, nil
}

func (s *Service) Logout(ctx context.Context, rawRefreshToken string) error {
	if rawRefreshToken == "" {
		return domain.ErrInvalidRefresh
	}
	return s.refreshStore.DeleteRefreshSession(ctx, tokenDigest(rawRefreshToken))
}

func (s *Service) issueTokenPair(ctx context.Context, userID string, role domain.Role) (*TokenPair, error) {
	refreshToken, refreshHash, err := generateRefreshToken()
	if err != nil {
		return nil, fmt.Errorf("generate refresh token: %w", err)
	}
	user := &domain.User{ID: userID, Role: role}
	accessToken, err := s.accessTokens.IssueAccessToken(user)
	if err != nil {
		return nil, fmt.Errorf("issue access token: %w", err)
	}
	if err := s.refreshStore.CreateRefreshSession(ctx, refreshHash, domain.RefreshSession{
		UserID: userID,
		Role:   role,
	}, s.refreshTokenTTL); err != nil {
		return nil, fmt.Errorf("store refresh session: %w", err)
	}
	return &TokenPair{AccessToken: accessToken, RefreshToken: refreshToken}, nil
}

func generateVerificationCode() (string, error) {
	value, err := rand.Int(rand.Reader, big.NewInt(1_000_000))
	if err != nil {
		return "", err
	}
	return fmt.Sprintf("%06d", value.Int64()), nil
}

func generateRefreshToken() (string, string, error) {
	random := make([]byte, 32)
	if _, err := rand.Read(random); err != nil {
		return "", "", err
	}
	token := base64.RawURLEncoding.EncodeToString(random)
	return token, tokenDigest(token), nil
}

func normalizeEmail(email string) string {
	return strings.ToLower(strings.TrimSpace(email))
}

func otpDigest(email, code string) string {
	sum := sha256.Sum256([]byte(email + "\x00" + code))
	return hex.EncodeToString(sum[:])
}

func tokenDigest(token string) string {
	sum := sha256.Sum256([]byte(token))
	return hex.EncodeToString(sum[:])
}
