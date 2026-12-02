package kyc

import (
	"context"
	"errors"
	"fmt"
	"time"

	domain "github.com/bitepin/backend/internal/domain/kyc"
	"github.com/bitepin/backend/pkg/apperror"
	crypto "github.com/bitepin/backend/pkg/crypto"
)

type Service struct {
	repo   domain.Repository
	cipher *crypto.AESGCM
}

func NewService(repo domain.Repository, cipher *crypto.AESGCM) *Service {
	return &Service{repo: repo, cipher: cipher}
}

func (s *Service) Submit(ctx context.Context, userID, fullName, gender, phone, permanentAddress string, birthYear int) (*domain.MerchantProfile, error) {
	if userID == "" {
		return nil, apperror.NewUnauthorized("Authentication required", nil)
	}
	if fullName == "" || gender == "" || phone == "" || permanentAddress == "" {
		return nil, apperror.NewBadRequest("Full name, gender, phone and permanent address are required", nil)
	}
	currentYear := time.Now().Year()
	if birthYear < 1900 || birthYear > currentYear-18 {
		return nil, apperror.NewBadRequest("Invalid birth year", nil)
	}

	phoneEncrypted, err := s.cipher.Encrypt([]byte(phone))
	if err != nil {
		return nil, apperror.NewInternal("Could not encrypt phone", err)
	}
	addressEncrypted, err := s.cipher.Encrypt([]byte(permanentAddress))
	if err != nil {
		return nil, apperror.NewInternal("Could not encrypt permanent address", err)
	}

	profile := &domain.MerchantProfile{
		UserID: userID, FullName: fullName, Gender: gender, BirthYear: birthYear,
		PhoneEncrypted: phoneEncrypted, PermanentAddressEncrypted: addressEncrypted,
	}
	if err := s.repo.Submit(ctx, profile); err != nil {
		return nil, apperror.NewInternal("Could not submit merchant KYC", fmt.Errorf("submit kyc: %w", err))
	}
	profile.PhoneEncrypted = ""
	profile.PermanentAddressEncrypted = ""
	return profile, nil
}

var _ domain.UseCase = (*Service)(nil)
var _ = errors.Is
