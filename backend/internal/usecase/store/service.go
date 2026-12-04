package store

import (
	"context"
	"log"
	"math"
	"net/url"
	"strings"
	"time"
	"unicode/utf8"

	"github.com/bitepin/backend/internal/domain"
)

type Service struct {
	repository domain.StoreRepository
	cache      domain.StoreCache
}

func NewService(repository domain.StoreRepository, cache domain.StoreCache) *Service {
	return &Service{repository: repository, cache: cache}
}

func validCoordinate(value, min, max float64) bool {
	return !math.IsNaN(value) && !math.IsInf(value, 0) && value >= min && value <= max
}

func validCountry(value string) bool {
	return len(value) == 2 && value[0] >= 'A' && value[0] <= 'Z' && value[1] >= 'A' && value[1] <= 'Z'
}

func validURL(value string) bool {
	if value == "" {
		return true
	}
	u, err := url.ParseRequestURI(value)
	return err == nil && (u.Scheme == "http" || u.Scheme == "https") && u.Host != "" && u.User == nil
}

func (s *Service) Create(ctx context.Context, merchantID string, input domain.StoreInput) (*domain.Store, error) {
	input.Name = strings.TrimSpace(input.Name)
	input.Address = strings.TrimSpace(input.Address)
	input.CountryCode = strings.ToUpper(strings.TrimSpace(input.CountryCode))
	input.ThumbnailURL = strings.TrimSpace(input.ThumbnailURL)
	if input.CountryCode == "" {
		input.CountryCode = "VN"
	}
	if merchantID == "" || input.Name == "" || utf8.RuneCountInString(input.Name) > 150 || input.Address == "" ||
		!input.Category.IsValid() || !validCountry(input.CountryCode) || !validURL(input.ThumbnailURL) ||
		!validCoordinate(input.Lat, -90, 90) || !validCoordinate(input.Lng, -180, 180) {
		return nil, domain.ErrInvalidStore
	}
	store, err := s.repository.Create(ctx, merchantID, input)
	if err == nil {
		s.invalidate(ctx)
	}
	return store, err
}

func (s *Service) ListByMerchant(ctx context.Context, merchantID string) ([]domain.Store, error) {
	if merchantID == "" {
		return nil, domain.ErrInvalidStore
	}
	return s.repository.ListByMerchant(ctx, merchantID)
}

func (s *Service) Get(ctx context.Context, id string) (*domain.Store, error) {
	if id == "" {
		return nil, domain.ErrInvalidStore
	}
	return s.repository.Get(ctx, id)
}

func (s *Service) Update(ctx context.Context, merchantID, id string, input domain.StoreUpdate) (*domain.Store, error) {
	if merchantID == "" || id == "" || (input.Name == nil && input.Category == nil && input.Address == nil && input.CountryCode == nil && input.Lat == nil && input.Lng == nil && input.ThumbnailURL == nil) {
		return nil, domain.ErrInvalidStore
	}
	if input.Name != nil {
		value := strings.TrimSpace(*input.Name)
		input.Name = &value
		if value == "" || utf8.RuneCountInString(value) > 150 {
			return nil, domain.ErrInvalidStore
		}
	}
	if input.Address != nil {
		value := strings.TrimSpace(*input.Address)
		input.Address = &value
		if value == "" {
			return nil, domain.ErrInvalidStore
		}
	}
	if input.CountryCode != nil {
		value := strings.ToUpper(strings.TrimSpace(*input.CountryCode))
		input.CountryCode = &value
		if !validCountry(value) {
			return nil, domain.ErrInvalidStore
		}
	}
	if input.ThumbnailURL != nil {
		value := strings.TrimSpace(*input.ThumbnailURL)
		input.ThumbnailURL = &value
		if !validURL(value) {
			return nil, domain.ErrInvalidStore
		}
	}
	if (input.Category != nil && !input.Category.IsValid()) || (input.Lat != nil && !validCoordinate(*input.Lat, -90, 90)) || (input.Lng != nil && !validCoordinate(*input.Lng, -180, 180)) {
		return nil, domain.ErrInvalidStore
	}
	store, err := s.repository.Update(ctx, merchantID, id, input)
	if err == nil {
		s.invalidate(ctx)
	}
	return store, err
}

func (s *Service) UpdateStatus(ctx context.Context, merchantID, id string, status domain.StoreStatus) (*domain.Store, error) {
	if merchantID == "" || id == "" || !status.IsValid() {
		return nil, domain.ErrInvalidStore
	}
	store, err := s.repository.UpdateStatus(ctx, merchantID, id, status)
	if err == nil {
		s.invalidate(ctx)
	}
	return store, err
}

func (s *Service) Search(ctx context.Context, query domain.StoreSearch) (domain.StoreSearchResult, error) {
	if query.Limit < 1 || query.Limit > 100 || query.Offset < 0 || (query.Category != "" && !query.Category.IsValid()) {
		return domain.StoreSearchResult{}, domain.ErrInvalidStoreSearch
	}
	if query.BoundingBox {
		if !validCoordinate(query.MinLng, -180, 180) || !validCoordinate(query.MaxLng, -180, 180) || !validCoordinate(query.MinLat, -90, 90) || !validCoordinate(query.MaxLat, -90, 90) || query.MinLng >= query.MaxLng || query.MinLat >= query.MaxLat {
			return domain.StoreSearchResult{}, domain.ErrInvalidStoreSearch
		}
	} else if !validCoordinate(query.Lat, -90, 90) || !validCoordinate(query.Lng, -180, 180) || !validCoordinate(query.RadiusKM, math.SmallestNonzeroFloat64, math.MaxFloat64/1000) {
		return domain.StoreSearchResult{}, domain.ErrInvalidStoreSearch
	}
	result, version, found, err := s.cache.Get(ctx, query)
	if err != nil {
		log.Printf("store cache read failed: %v", err)
	}
	if found && err == nil {
		return result, nil
	}
	markers, hasMore, err := s.repository.Search(ctx, query)
	if err != nil {
		return domain.StoreSearchResult{}, err
	}
	result = domain.StoreSearchResult{Markers: markers, HasMore: hasMore}
	if version != "" {
		if err := s.cache.Put(ctx, query, version, result); err != nil {
			log.Printf("store cache write failed: %v", err)
		}
	}
	return result, nil
}

func (s *Service) invalidate(ctx context.Context) {
	cacheCtx, cancel := context.WithTimeout(context.WithoutCancel(ctx), 2*time.Second)
	defer cancel()
	if err := s.cache.Invalidate(cacheCtx); err != nil {
		log.Printf("store cache invalidation failed: %v", err)
	}
}