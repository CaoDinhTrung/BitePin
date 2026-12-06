package domain

import (
	"context"
	"errors"
)

type Role string

const (
	RoleCustomer Role = "CUSTOMER"
	RoleMerchant Role = "MERCHANT"
)

func (r Role) IsValid() bool {
	return r == RoleCustomer || r == RoleMerchant
}

var (
	ErrUserNotFound        = errors.New("user not found")
	ErrEmailAlreadyExists  = errors.New("email already exists")
	ErrEmailNotVerified    = errors.New("email is not verified")
	ErrInvalidCredentials  = errors.New("invalid credentials")
	ErrInvalidRegistration = errors.New("invalid registration details")
	ErrInvalidAccessToken  = errors.New("invalid access token")
	ErrInvalidRefreshToken = errors.New("invalid refresh token")
	ErrInvalidEmailLink    = errors.New("invalid email verification link")
	ErrAuthRateLimited     = errors.New("authentication rate limited")
	ErrAuthProviderDown    = errors.New("authentication provider unavailable")
	ErrAuthConfiguration   = errors.New("authentication provider configuration error")
)

type User struct {
	ID              string
	SupabaseUserID  string
	Email           string
	PasswordHash    string
	FullName        string
	Role            Role
	IsEmailVerified bool
}

type AuthUserRepository interface {
	CreatePendingSupabaseUser(context.Context, string, string, string, Role) error
	SyncSupabaseUser(context.Context, string, string, string, Role) (*User, error)
	FindBySupabaseUserID(context.Context, string) (*User, error)
}

type SupabaseIdentity struct {
	UserID string
	Email  string
}

type AccessTokenVerifier interface {
	VerifyAccessToken(string) (*SupabaseIdentity, error)
}

type SupabaseUserInfo struct {
	UserID         string
	Email          string
	FullName       string
	RequestedRole  string
	EmailConfirmed bool
}

type SupabaseUserInfoProvider interface {
	GetUser(context.Context, string) (*SupabaseUserInfo, error)
}

type SupabaseAuthSession struct {
	AccessToken  string
	RefreshToken string
	ExpiresIn    int64
	TokenType    string
}

type SupabaseSignupResult struct {
	UserID  string
	Session *SupabaseAuthSession
}

type SupabaseAuthProvider interface {
	SupabaseUserInfoProvider
	SignUp(context.Context, string, string, string) (*SupabaseSignupResult, error)
	SignIn(context.Context, string, string) (*SupabaseAuthSession, error)
	VerifyEmail(context.Context, string) (*SupabaseAuthSession, error)
	ResendConfirmation(context.Context, string) error
	RefreshSession(context.Context, string) (*SupabaseAuthSession, error)
	SignOut(context.Context, string) error
}

type AccessTokenClaims struct {
	UserID string
	Role   Role
}
