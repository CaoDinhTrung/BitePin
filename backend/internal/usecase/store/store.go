package store

import (
	"context"
	"fmt"

	domain "github.com/bitepin/backend/internal/domain/store"
	"github.com/bitepin/backend/pkg/apperror"
)

const maxStores = 3

type Service struct{ repo domain.Repository }

func NewService(repo domain.Repository) *Service { return &Service{repo: repo} }

func (s *Service) ensureMerchant(ctx context.Context, merchantID string) error {
	role, kyc, err := s.repo.GetMerchantAccess(ctx, merchantID)
	if err != nil {
		return apperror.NewInternal("Could not verify merchant", err)
	}
	if role != "merchant" {
		return apperror.NewForbidden("Merchant role required", nil)
	}
	if !kyc {
		return apperror.NewForbidden("Merchant KYC must be completed", nil)
	}
	return nil
}

func validateInput(inputName, category string, lat, lng float64, video string, menu []domain.MenuItem, certs []domain.Certificate) error {
	if inputName == "" || category == "" {
		return apperror.NewBadRequest("Store name and category are required", nil)
	}
	if lat < -90 || lat > 90 || lng < -180 || lng > 180 {
		return apperror.NewBadRequest("Invalid latitude or longitude", nil)
	}
	if len(video) > 0 { /* one video represented by a single video_url */
	}
	for _, item := range menu {
		if item.Name == "" || item.Price < 0 {
			return apperror.NewBadRequest("Invalid menu item", nil)
		}
	}
	for _, cert := range certs {
		if cert.FileURL == "" {
			return apperror.NewBadRequest("Certificate file URL is required", nil)
		}
		switch cert.Type {
		case "vsattp", "michelin", "halal", "other":
		default:
			return apperror.NewBadRequest("Invalid certificate type", nil)
		}
	}
	return nil
}

func (s *Service) Create(ctx context.Context, merchantID string, input *domain.CreateInput) (*domain.Store, error) {
	if merchantID == "" {
		return nil, apperror.NewUnauthorized("Authentication required", nil)
	}
	if input == nil {
		return nil, apperror.NewBadRequest("Request body is required", nil)
	}
	if err := s.ensureMerchant(ctx, merchantID); err != nil {
		return nil, err
	}
	count, err := s.repo.CountByMerchant(ctx, merchantID)
	if err != nil {
		return nil, apperror.NewInternal("Could not count merchant stores", err)
	}
	if count >= maxStores {
		return nil, apperror.NewForbidden("A merchant can own at most 3 stores", nil)
	}
	if err := validateInput(input.Name, input.Category, input.Latitude, input.Longitude, input.VideoURL, input.MenuItems, input.Certificates); err != nil {
		return nil, err
	}
	out, err := s.repo.Create(ctx, merchantID, input)
	if err != nil {
		return nil, apperror.NewInternal("Could not create store", fmt.Errorf("create store: %w", err))
	}
	return out, nil
}

func (s *Service) Get(ctx context.Context, merchantID, storeID string) (*domain.Store, error) {
	if err := s.ensureMerchant(ctx, merchantID); err != nil {
		return nil, err
	}
	out, err := s.repo.Get(ctx, merchantID, storeID)
	if err != nil {
		return nil, apperror.NewNotFound("Store not found", err)
	}
	return out, nil
}
func (s *Service) List(ctx context.Context, merchantID string) ([]domain.Store, error) {
	if err := s.ensureMerchant(ctx, merchantID); err != nil {
		return nil, err
	}
	out, err := s.repo.List(ctx, merchantID)
	if err != nil {
		return nil, apperror.NewInternal("Could not list stores", err)
	}
	return out, nil
}
func (s *Service) Update(ctx context.Context, merchantID, storeID string, input *domain.UpdateInput) (*domain.Store, error) {
	if err := s.ensureMerchant(ctx, merchantID); err != nil {
		return nil, err
	}
	if input == nil {
		return nil, apperror.NewBadRequest("Request body is required", nil)
	}
	if err := validateInput(input.Name, input.Category, input.Latitude, input.Longitude, input.VideoURL, input.MenuItems, input.Certificates); err != nil {
		return nil, err
	}
	out, err := s.repo.Update(ctx, merchantID, storeID, input)
	if err != nil {
		return nil, apperror.NewNotFound("Store not found", err)
	}
	return out, nil
}
func (s *Service) Delete(ctx context.Context, merchantID, storeID string) error {
	if err := s.ensureMerchant(ctx, merchantID); err != nil {
		return err
	}
	if err := s.repo.Delete(ctx, merchantID, storeID); err != nil {
		return apperror.NewNotFound("Store not found", err)
	}
	return nil
}
func (s *Service) SetOpen(ctx context.Context, merchantID, storeID string, isOpen bool) (*domain.Store, error) {
	if err := s.ensureMerchant(ctx, merchantID); err != nil {
		return nil, err
	}
	out, err := s.repo.SetOpen(ctx, merchantID, storeID, isOpen)
	if err != nil {
		return nil, apperror.NewNotFound("Store not found", err)
	}
	return out, nil
}

var _ domain.UseCase = (*Service)(nil)
