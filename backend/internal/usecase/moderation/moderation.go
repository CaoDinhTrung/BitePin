package moderation

import (
	"context"
	"strings"

	domain "github.com/bitepin/backend/internal/domain/moderation"
	"github.com/bitepin/backend/pkg/apperror"
)

type Service struct {
	repo domain.Repository
}

func NewService(repo domain.Repository) *Service {
	return &Service{repo: repo}
}

func (s *Service) ListPending(ctx context.Context, limit, offset int) ([]domain.CertificateRecord, error) {
	if limit <= 0 {
		limit = 20
	}
	if limit > 100 {
		limit = 100
	}
	if offset < 0 {
		offset = 0
	}
	out, err := s.repo.ListPending(ctx, limit, offset)
	if err != nil {
		return nil, apperror.NewInternal("Could not list pending certificates", err)
	}
	return out, nil
}

func (s *Service) Approve(ctx context.Context, certificateID, reviewerID string) (*domain.CertificateRecord, error) {
	if strings.TrimSpace(certificateID) == "" {
		return nil, apperror.NewBadRequest("Certificate ID is required", nil)
	}
	if strings.TrimSpace(reviewerID) == "" {
		return nil, apperror.NewUnauthorized("Authentication required", nil)
	}
	out, err := s.repo.Approve(ctx, certificateID, reviewerID)
	if err != nil {
		return nil, apperror.NewNotFound("Certificate not found", err)
	}
	return out, nil
}

func (s *Service) Reject(ctx context.Context, certificateID, reviewerID, reviewNote string) (*domain.CertificateRecord, error) {
	if strings.TrimSpace(certificateID) == "" {
		return nil, apperror.NewBadRequest("Certificate ID is required", nil)
	}
	if strings.TrimSpace(reviewerID) == "" {
		return nil, apperror.NewUnauthorized("Authentication required", nil)
	}
	reviewNote = strings.TrimSpace(reviewNote)
	if reviewNote == "" {
		return nil, apperror.NewBadRequest("Review note is required for rejection", nil)
	}
	out, err := s.repo.Reject(ctx, certificateID, reviewerID, reviewNote)
	if err != nil {
		return nil, apperror.NewNotFound("Certificate not found", err)
	}
	return out, nil
}

func (s *Service) ListByMerchantStore(ctx context.Context, merchantID, storeID string) ([]domain.CertificateRecord, error) {
	if strings.TrimSpace(merchantID) == "" {
		return nil, apperror.NewUnauthorized("Authentication required", nil)
	}
	if strings.TrimSpace(storeID) == "" {
		return nil, apperror.NewBadRequest("Store ID is required", nil)
	}
	out, err := s.repo.ListByMerchantStore(ctx, merchantID, storeID)
	if err != nil {
		return nil, apperror.NewInternal("Could not list store certificates", err)
	}
	return out, nil
}

var _ domain.UseCase = (*Service)(nil)
