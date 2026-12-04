package auth

import (
	"context"
	"fmt"
	"strings"

	"github.com/bitepin/backend/internal/domain"
)

type Service struct {
	users domain.AuthUserRepository
}

func NewService(users domain.AuthUserRepository) *Service {
	return &Service{users: users}
}

func (s *Service) SyncSupabaseUser(
	ctx context.Context,
	userID, email, fullName, requestedRole string,
) (*domain.User, error) {
	userID = strings.TrimSpace(userID)
	email = normalizeEmail(email)
	fullName = strings.TrimSpace(fullName)
	if userID == "" || email == "" {
		return nil, domain.ErrInvalidRegistration
	}
	if len(fullName) > 120 {
		fullName = fullName[:120]
	}
	if fullName == "" {
		fullName = email
		if at := strings.IndexByte(fullName, '@'); at > 0 {
			fullName = fullName[:at]
		}
	}
	role := domain.Role(strings.ToUpper(strings.TrimSpace(requestedRole)))
	if !role.IsValid() {
		role = domain.RoleCustomer
	}
	user, err := s.users.SyncSupabaseUser(ctx, userID, email, fullName, role)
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
