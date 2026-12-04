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

type AccessTokenClaims struct {
	UserID string
	Role   Role
}
