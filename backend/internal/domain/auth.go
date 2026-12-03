package domain

import (
	"context"
	"errors"
	"time"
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
	ErrUserNotFound         = errors.New("user not found")
	ErrEmailAlreadyExists   = errors.New("email already exists")
	ErrEmailAlreadyVerified = errors.New("email already verified")
	ErrEmailNotVerified     = errors.New("email is not verified")
	ErrInvalidCredentials   = errors.New("invalid credentials")
	ErrInvalidRegistration  = errors.New("invalid registration details")
	ErrInvalidOTP           = errors.New("invalid verification code")
	ErrOTPCooldown          = errors.New("verification code recently sent")
	ErrInvalidRefresh       = errors.New("invalid refresh token")
)

type User struct {
	ID              string
	Email           string
	PasswordHash    string
	FullName        string
	Role            Role
	IsEmailVerified bool
}

type RefreshSession struct {
	UserID string `json:"user_id"`
	Role   Role   `json:"role"`
}

type AuthUserRepository interface {
	Register(context.Context, string, string, string, Role) (*User, error)
	FindByEmail(context.Context, string) (*User, error)
	MarkEmailVerified(context.Context, string) error
}

type OTPStore interface {
	IssueOTP(context.Context, string, string, time.Duration, time.Duration) error
	ConsumeOTP(context.Context, string, string) (bool, error)
	ClearOTP(context.Context, string) error
}

type RefreshSessionStore interface {
	CreateRefreshSession(context.Context, string, RefreshSession, time.Duration) error
	GetRefreshSession(context.Context, string) (*RefreshSession, error)
	RotateRefreshSession(context.Context, string, string) (bool, error)
	DeleteRefreshSession(context.Context, string) error
}

type PasswordHasher interface {
	Hash(string) (string, error)
	Compare(string, string) error
}

type AccessTokenIssuer interface {
	IssueAccessToken(*User) (string, error)
}

type AccessTokenVerifier interface {
	VerifyAccessToken(string) (*AccessTokenClaims, error)
}

type AccessTokenClaims struct {
	UserID string
	Role   Role
}

type VerificationEmailSender interface {
	SendVerificationCode(context.Context, string, string) error
}
