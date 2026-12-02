package auth

import (
	"context"
	"time"
)

type User struct {
	ID              string
	Role            string
	Email           string
	PhoneEncrypted  string
	AuthProvider    string
	ProviderSubject string
	KYCCompleted    bool
	CreatedAt       time.Time
}

type Identity struct {
	Provider string
	Subject  string
	Email    string
	Phone    string
}

type Tokens struct {
	AccessToken  string `json:"access_token"`
	RefreshToken string `json:"refresh_token"`
	ExpiresIn    int    `json:"expires_in"`
	TokenType    string `json:"token_type"`
	Role         string `json:"role,omitempty"`
	KYCCompleted bool   `json:"is_kyc_completed"`
}

type Repository interface {
	FindOrCreate(ctx context.Context, user *User) (*User, error)
	FindByID(ctx context.Context, id string) (*User, error)
}

type SessionRepository interface {
	StoreRefreshToken(ctx context.Context, familyID, tokenID, userID string, ttl time.Duration) error
	RotateRefreshToken(ctx context.Context, familyID, oldTokenID, newTokenID, userID string, ttl time.Duration) error
	LookupRefreshToken(ctx context.Context, familyID, tokenID string) (string, error)
	RevokeRefreshToken(ctx context.Context, familyID string) error
	CheckRateLimit(ctx context.Context, key string, limit int, window time.Duration) (bool, error)
	StoreOTP(ctx context.Context, phone, code string, ttl time.Duration) error
	VerifyOTP(ctx context.Context, phone, code string) (bool, error)
}

type UseCase interface {
	SocialLogin(ctx context.Context, provider, accessToken, role string) (*Tokens, error)
	RequestPhoneOTP(ctx context.Context, phone string) error
	VerifyPhoneOTP(ctx context.Context, phone, code, role string) (*Tokens, error)
	Refresh(ctx context.Context, refreshToken string) (*Tokens, error)
	Logout(ctx context.Context, refreshToken string) error
}
