package auth

import (
	"context"
	"crypto/rsa"
	"crypto/x509"
	"encoding/json"
	"encoding/pem"
	"fmt"
	"net/http"
	"strings"
	"time"

	domain "github.com/bitepin/backend/internal/domain/auth"
	authrepo "github.com/bitepin/backend/internal/repository/auth"
	"github.com/bitepin/backend/pkg/apperror"
	"github.com/golang-jwt/jwt/v5"
)

type Service struct {
	users      domain.Repository
	sessions   domain.SessionRepository
	privateKey *rsa.PrivateKey
}

func NewService(users domain.Repository, sessions domain.SessionRepository, privateKeyPEM string) (*Service, error) {
	privateKeyPEM = normalizePEM(privateKeyPEM)
	block, _ := pem.Decode([]byte(privateKeyPEM))
	if block == nil {
		return nil, fmt.Errorf("invalid RSA private key PEM")
	}
	var key *rsa.PrivateKey
	if parsed, err := x509.ParsePKCS1PrivateKey(block.Bytes); err == nil {
		key = parsed
	} else {
		parsed, err := x509.ParsePKCS8PrivateKey(block.Bytes)
		if err != nil {
			return nil, err
		}
		var ok bool
		key, ok = parsed.(*rsa.PrivateKey)
		if !ok {
			return nil, fmt.Errorf("PEM does not contain RSA private key")
		}
	}
	return &Service{users: users, sessions: sessions, privateKey: key}, nil
}

func normalizePEM(raw string) string {
	trimmed := strings.TrimSpace(raw)
	trimmed = strings.Trim(trimmed, `"`)
	// Support .env values that keep escaped newlines as literal "\\n".
	return strings.ReplaceAll(trimmed, `\n`, "\n")
}

func (s *Service) SocialLogin(ctx context.Context, provider, accessToken, role string) (*domain.Tokens, error) {
	if provider != "google" && provider != "facebook" {
		return nil, apperror.NewBadRequest("Unsupported auth provider", nil)
	}
	if role != "merchant" && role != "customer" {
		return nil, apperror.NewBadRequest("Invalid role", nil)
	}
	var subject, email string
	if provider == "google" {
		req, _ := http.NewRequestWithContext(ctx, http.MethodGet, "https://www.googleapis.com/oauth2/v3/userinfo", nil)
		req.Header.Set("Authorization", "Bearer "+accessToken)
		resp, err := http.DefaultClient.Do(req)
		if err != nil {
			return nil, apperror.NewUnauthorized("Google authentication failed", err)
		}
		defer resp.Body.Close()
		if resp.StatusCode != 200 {
			return nil, apperror.NewUnauthorized("Invalid Google access token", nil)
		}
		var data struct {
			Subject string `json:"sub"`
			Email   string `json:"email"`
		}
		if err := json.NewDecoder(resp.Body).Decode(&data); err != nil {
			return nil, apperror.NewUnauthorized("Invalid Google identity", err)
		}
		subject, email = data.Subject, data.Email
	} else {
		url := "https://graph.facebook.com/me?fields=id,email&access_token=" + accessToken
		req, _ := http.NewRequestWithContext(ctx, http.MethodGet, url, nil)
		resp, err := http.DefaultClient.Do(req)
		if err != nil {
			return nil, apperror.NewUnauthorized("Facebook authentication failed", err)
		}
		defer resp.Body.Close()
		if resp.StatusCode != 200 {
			return nil, apperror.NewUnauthorized("Invalid Facebook access token", nil)
		}
		var data struct {
			ID    string `json:"id"`
			Email string `json:"email"`
		}
		if err := json.NewDecoder(resp.Body).Decode(&data); err != nil {
			return nil, apperror.NewUnauthorized("Invalid Facebook identity", err)
		}
		subject, email = data.ID, data.Email
	}
	if subject == "" {
		return nil, apperror.NewUnauthorized("Identity subject missing", nil)
	}
	user, err := s.users.FindOrCreate(ctx, &domain.User{Role: role, Email: email, AuthProvider: provider, ProviderSubject: subject})
	if err != nil {
		return nil, apperror.NewInternal("Could not create authenticated user", err)
	}
	return s.issue(ctx, user)
}

func (s *Service) RequestPhoneOTP(ctx context.Context, phone string) error {
	phone = strings.TrimSpace(phone)
	if phone == "" {
		return apperror.NewBadRequest("Phone number is required", nil)
	}
	allowed, err := s.sessions.CheckRateLimit(ctx, "otp-rate:"+phone, 3, 15*time.Minute)
	if err != nil {
		return apperror.NewInternal("Could not check OTP rate limit", err)
	}
	if !allowed {
		return apperror.NewTooManyRequests("OTP request limit exceeded", nil)
	}
	code, _ := authrepo.RandomToken(3)
	code = fmt.Sprintf("%06d", (mustParseHex(code) % 1000000))
	if err := s.sessions.StoreOTP(ctx, phone, code, 5*time.Minute); err != nil {
		return apperror.NewInternal("Could not store OTP", err)
	}
	return nil
}

func mustParseHex(s string) int64 { var n int64; fmt.Sscanf(s, "%x", &n); return n }

func (s *Service) VerifyPhoneOTP(ctx context.Context, phone, code, role string) (*domain.Tokens, error) {
	valid, err := s.sessions.VerifyOTP(ctx, phone, code)
	if err != nil {
		return nil, apperror.NewInternal("Could not verify OTP", err)
	}
	if !valid {
		return nil, apperror.NewUnauthorized("Invalid or expired OTP", nil)
	}
	if role != "merchant" && role != "customer" {
		return nil, apperror.NewBadRequest("Invalid role", nil)
	}
	user, err := s.users.FindOrCreate(ctx, &domain.User{Role: role, AuthProvider: "phone", ProviderSubject: phone, PhoneEncrypted: phone})
	if err != nil {
		return nil, apperror.NewInternal("Could not create authenticated user", err)
	}
	return s.issue(ctx, user)
}

func (s *Service) issue(ctx context.Context, user *domain.User) (*domain.Tokens, error) {
	family, _ := authrepo.RandomToken(16)
	refreshID, _ := authrepo.RandomToken(16)
	now := time.Now()
	claims := jwt.MapClaims{"sub": user.ID, "role": user.Role, "iat": now.Unix(), "exp": now.Add(15 * time.Minute).Unix()}
	access, err := jwt.NewWithClaims(jwt.SigningMethodRS256, claims).SignedString(s.privateKey)
	if err != nil {
		return nil, apperror.NewInternal("Could not issue access token", err)
	}
	if err := s.sessions.StoreRefreshToken(ctx, family, refreshID, user.ID, 30*24*time.Hour); err != nil {
		return nil, apperror.NewInternal("Could not store refresh token", err)
	}
	return &domain.Tokens{AccessToken: access, RefreshToken: family + "." + refreshID, ExpiresIn: 900, TokenType: "Bearer", Role: user.Role, KYCCompleted: user.KYCCompleted}, nil
}

func (s *Service) Refresh(ctx context.Context, refreshToken string) (*domain.Tokens, error) {
	parts := strings.Split(refreshToken, ".")
	if len(parts) != 2 {
		return nil, apperror.NewUnauthorized("Invalid refresh token", nil)
	}
	family, oldID := parts[0], parts[1]
	newID, _ := authrepo.RandomToken(16)
	// Resolve user ID by performing rotation against a family membership key.
	user, err := s.sessions.LookupRefreshToken(ctx, family, oldID)
	if err != nil {
		return nil, apperror.NewUnauthorized("Invalid or reused refresh token", err)
	}
	if err := s.sessions.RotateRefreshToken(ctx, family, oldID, newID, user, 30*24*time.Hour); err != nil {
		return nil, apperror.NewUnauthorized("Invalid or reused refresh token", err)
	}
	found, err := s.users.FindByID(ctx, user)
	if err != nil {
		return nil, apperror.NewUnauthorized("User not found", err)
	}
	accessClaims := jwt.MapClaims{"sub": found.ID, "role": found.Role, "iat": time.Now().Unix(), "exp": time.Now().Add(15 * time.Minute).Unix()}
	access, err := jwt.NewWithClaims(jwt.SigningMethodRS256, accessClaims).SignedString(s.privateKey)
	if err != nil {
		return nil, apperror.NewInternal("Could not issue access token", err)
	}
	return &domain.Tokens{AccessToken: access, RefreshToken: family + "." + newID, ExpiresIn: 900, TokenType: "Bearer", Role: found.Role, KYCCompleted: found.KYCCompleted}, nil
}

func (s *Service) Logout(ctx context.Context, refreshToken string) error {
	parts := strings.Split(refreshToken, ".")
	if len(parts) != 2 {
		return apperror.NewBadRequest("Invalid refresh token", nil)
	}
	if err := s.sessions.RevokeRefreshToken(ctx, parts[0]); err != nil {
		return apperror.NewInternal("Could not revoke refresh token", err)
	}
	return nil
}
