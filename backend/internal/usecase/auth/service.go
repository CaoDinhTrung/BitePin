package auth

import (
	"context"
	"errors"
	"fmt"
	"strings"
	"unicode/utf8"

	"github.com/bitepin/backend/internal/domain"
)

type Service struct {
	users    domain.AuthUserRepository
	supabase domain.SupabaseAuthProvider
}

type SessionResult struct {
	User    *domain.User
	Session *domain.SupabaseAuthSession
}

func NewService(users domain.AuthUserRepository, supabase domain.SupabaseAuthProvider) *Service {
	return &Service{users: users, supabase: supabase}
}

func (s *Service) Register(ctx context.Context, email, password, fullName string, requestedRole domain.Role) error {
	email = normalizeEmail(email)
	fullName = strings.TrimSpace(fullName)
	if email == "" || password == "" || fullName == "" || utf8.RuneCountInString(fullName) > 120 || !requestedRole.IsValid() {
		return domain.ErrInvalidRegistration
	}
	result, err := s.supabase.SignUp(ctx, email, password, fullName)
	if err != nil {
		return err
	}
	if result == nil || strings.TrimSpace(result.UserID) == "" {
		return domain.ErrAuthProviderDown
	}
	if result.Session != nil {
		if result.Session.AccessToken != "" {
			_ = s.supabase.SignOut(ctx, result.Session.AccessToken)
		}
		return domain.ErrAuthConfiguration
	}
	if err := s.users.CreatePendingSupabaseUser(ctx, result.UserID, email, fullName, requestedRole); err != nil {
		return fmt.Errorf("create pending auth profile: %w", err)
	}
	return nil
}

func (s *Service) Login(ctx context.Context, email, password string) (*SessionResult, error) {
	session, err := s.supabase.SignIn(ctx, normalizeEmail(email), password)
	if err != nil {
		return nil, err
	}
	return s.completeSession(ctx, session)
}

func (s *Service) VerifyEmail(ctx context.Context, tokenHash string) (*SessionResult, error) {
	session, err := s.supabase.VerifyEmail(ctx, strings.TrimSpace(tokenHash))
	if err != nil {
		return nil, err
	}
	return s.completeSession(ctx, session)
}

func (s *Service) ResendConfirmation(ctx context.Context, email string) error {
	email = normalizeEmail(email)
	if email == "" {
		return domain.ErrInvalidRegistration
	}
	return s.supabase.ResendConfirmation(ctx, email)
}

func (s *Service) Refresh(ctx context.Context, refreshToken string) (*SessionResult, error) {
	refreshToken = strings.TrimSpace(refreshToken)
	if refreshToken == "" {
		return nil, domain.ErrInvalidRefreshToken
	}
	session, err := s.supabase.RefreshSession(ctx, refreshToken)
	if err != nil {
		return nil, err
	}
	if session == nil || strings.TrimSpace(session.AccessToken) == "" || strings.TrimSpace(session.RefreshToken) == "" {
		return nil, domain.ErrAuthProviderDown
	}
	info, err := s.supabase.GetUser(ctx, session.AccessToken)
	if err != nil {
		return nil, err
	}
	if info == nil || info.UserID == "" || info.Email == "" {
		return nil, domain.ErrAuthProviderDown
	}
	if !info.EmailConfirmed {
		return nil, domain.ErrEmailNotVerified
	}
	user, err := s.users.FindBySupabaseUserID(ctx, info.UserID)
	if err != nil && !errors.Is(err, domain.ErrUserNotFound) {
		return nil, err
	}
	if errors.Is(err, domain.ErrUserNotFound) || user == nil || !user.IsEmailVerified || !strings.EqualFold(user.Email, info.Email) {
		user, err = s.SyncSupabaseUser(ctx, info.UserID, info.Email, info.FullName)
		if err != nil {
			return nil, err
		}
	}
	return &SessionResult{User: user, Session: session}, nil
}

func (s *Service) Logout(ctx context.Context, accessToken string) error {
	if strings.TrimSpace(accessToken) == "" {
		return domain.ErrInvalidAccessToken
	}
	return s.supabase.SignOut(ctx, accessToken)
}

func (s *Service) completeSession(ctx context.Context, session *domain.SupabaseAuthSession) (*SessionResult, error) {
	if session == nil || strings.TrimSpace(session.AccessToken) == "" || strings.TrimSpace(session.RefreshToken) == "" {
		return nil, domain.ErrAuthProviderDown
	}
	info, err := s.supabase.GetUser(ctx, session.AccessToken)
	if err != nil {
		_ = s.supabase.SignOut(ctx, session.AccessToken)
		return nil, err
	}
	if info == nil || info.UserID == "" || info.Email == "" {
		_ = s.supabase.SignOut(ctx, session.AccessToken)
		return nil, domain.ErrAuthProviderDown
	}
	if !info.EmailConfirmed {
		_ = s.supabase.SignOut(ctx, session.AccessToken)
		return nil, domain.ErrEmailNotVerified
	}
	user, err := s.SyncSupabaseUser(ctx, info.UserID, info.Email, info.FullName)
	if err != nil {
		_ = s.supabase.SignOut(ctx, session.AccessToken)
		return nil, err
	}
	return &SessionResult{User: user, Session: session}, nil
}

func (s *Service) SyncSupabaseUser(
	ctx context.Context,
	userID, email, fullName string,
) (*domain.User, error) {
	userID = strings.TrimSpace(userID)
	email = normalizeEmail(email)
	fullName = strings.TrimSpace(fullName)
	if userID == "" || email == "" {
		return nil, domain.ErrInvalidRegistration
	}
	if utf8.RuneCountInString(fullName) > 120 {
		fullName = string([]rune(fullName)[:120])
	}
	if fullName == "" {
		fullName = email
		if at := strings.IndexByte(fullName, '@'); at > 0 {
			fullName = fullName[:at]
		}
	}
	// Signup metadata is user controlled. New profiles receive the least
	// privileged role until a trusted server-side promotion flow exists.
	user, err := s.users.SyncSupabaseUser(ctx, userID, email, fullName, domain.RoleCustomer)
	if err != nil {
		return nil, fmt.Errorf("sync Supabase user profile: %w", err)
	}
	if !user.IsEmailVerified {
		return nil, domain.ErrEmailNotVerified
	}
	return user, nil
}

func normalizeEmail(email string) string {
	return strings.ToLower(strings.TrimSpace(email))
}
