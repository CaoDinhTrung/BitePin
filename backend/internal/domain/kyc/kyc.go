package kyc

import (
	"context"
	"time"
)

type MerchantProfile struct {
	UserID                    string
	FullName                  string
	Gender                    string
	BirthYear                 int
	PhoneEncrypted            string
	PermanentAddressEncrypted string
	CreatedAt                 time.Time
}

type Repository interface {
	Submit(ctx context.Context, profile *MerchantProfile) error
}

type UseCase interface {
	Submit(ctx context.Context, userID, fullName, gender, phone, permanentAddress string, birthYear int) (*MerchantProfile, error)
}
