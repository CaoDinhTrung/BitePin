package discovery

import (
	"context"
	"fmt"
	"math"
	"strings"
	"time"

	domain "github.com/bitepin/backend/internal/domain/discovery"
	"github.com/bitepin/backend/pkg/apperror"
)

const (
	defaultNearbyCacheTTL  = 60 * time.Second
	defaultDetailCacheTTL  = 60 * time.Second
	defaultNearbyRateLimit = 60
	defaultDetailRateLimit = 120
	defaultRateLimitWindow = time.Minute
)

var allowedRadius = map[int]struct{}{1: {}, 2: {}, 4: {}, 6: {}, 8: {}, 10: {}}

type Service struct {
	repo            domain.Repository
	cache           domain.Cache
	nearbyCacheTTL  time.Duration
	detailCacheTTL  time.Duration
	nearbyRateLimit int
	detailRateLimit int
	rateLimitWindow time.Duration
}

type Config struct {
	NearbyCacheTTL  time.Duration
	DetailCacheTTL  time.Duration
	NearbyRateLimit int
	DetailRateLimit int
	RateLimitWindow time.Duration
}

func NewService(repo domain.Repository, cache domain.Cache, cfg Config) *Service {
	if cfg.NearbyCacheTTL <= 0 {
		cfg.NearbyCacheTTL = defaultNearbyCacheTTL
	}
	if cfg.DetailCacheTTL <= 0 {
		cfg.DetailCacheTTL = defaultDetailCacheTTL
	}
	if cfg.NearbyRateLimit <= 0 {
		cfg.NearbyRateLimit = defaultNearbyRateLimit
	}
	if cfg.DetailRateLimit <= 0 {
		cfg.DetailRateLimit = defaultDetailRateLimit
	}
	if cfg.RateLimitWindow <= 0 {
		cfg.RateLimitWindow = defaultRateLimitWindow
	}

	return &Service{
		repo:            repo,
		cache:           cache,
		nearbyCacheTTL:  cfg.NearbyCacheTTL,
		detailCacheTTL:  cfg.DetailCacheTTL,
		nearbyRateLimit: cfg.NearbyRateLimit,
		detailRateLimit: cfg.DetailRateLimit,
		rateLimitWindow: cfg.RateLimitWindow,
	}
}

func (s *Service) Nearby(ctx context.Context, filter domain.NearbyFilter, clientKey string) ([]domain.NearbyStore, error) {
	if filter.Latitude < -90 || filter.Latitude > 90 || filter.Longitude < -180 || filter.Longitude > 180 {
		return nil, apperror.NewBadRequest("Invalid latitude or longitude", nil)
	}
	if _, ok := allowedRadius[filter.RadiusKM]; !ok {
		return nil, apperror.NewBadRequest("radius_km must be one of 1, 2, 4, 6, 8, or 10", nil)
	}
	if s.cache != nil {
		allowed, err := s.cache.Allow(ctx, "ratelimit:discovery:"+normalizeClientKey(clientKey), s.nearbyRateLimit, s.rateLimitWindow)
		if err != nil {
			return nil, apperror.NewInternal("Could not apply rate limit", err)
		}
		if !allowed {
			return nil, apperror.NewTooManyRequests("Too many discovery requests", nil)
		}
	}
	filter.Category = strings.TrimSpace(strings.ToLower(filter.Category))

	if s.cache != nil {
		key := fmt.Sprintf("discovery:nearby:%.3f:%.3f:%d:%s:%t:%t",
			math.Round(filter.Latitude*1000)/1000,
			math.Round(filter.Longitude*1000)/1000,
			filter.RadiusKM,
			filter.Category,
			filter.HasVSATTP,
			filter.HasMichelin,
		)
		var cached []domain.NearbyStore
		found, err := s.cache.Get(ctx, key, &cached)
		if err != nil {
			return nil, apperror.NewInternal("Could not read discovery cache", err)
		}
		if found {
			return cached, nil
		}
		stores, err := s.repo.Nearby(ctx, filter)
		if err != nil {
			return nil, apperror.NewInternal("Could not search nearby stores", err)
		}
		if err := s.cache.Set(ctx, key, stores, s.nearbyCacheTTL); err != nil {
			return nil, apperror.NewInternal("Could not cache discovery results", err)
		}
		return stores, nil
	}

	stores, err := s.repo.Nearby(ctx, filter)
	if err != nil {
		return nil, apperror.NewInternal("Could not search nearby stores", err)
	}
	return stores, nil
}

func (s *Service) GetDetail(ctx context.Context, storeID string, clientKey string) (*domain.StoreDetail, error) {
	if strings.TrimSpace(storeID) == "" {
		return nil, apperror.NewBadRequest("Store ID is required", nil)
	}
	if s.cache != nil {
		allowed, err := s.cache.Allow(ctx, "ratelimit:discovery:detail:"+normalizeClientKey(clientKey), s.detailRateLimit, s.rateLimitWindow)
		if err != nil {
			return nil, apperror.NewInternal("Could not apply rate limit", err)
		}
		if !allowed {
			return nil, apperror.NewTooManyRequests("Too many discovery requests", nil)
		}

		cacheKey := "discovery:detail:" + strings.TrimSpace(storeID)
		var cached domain.StoreDetail
		found, err := s.cache.Get(ctx, cacheKey, &cached)
		if err != nil {
			return nil, apperror.NewInternal("Could not read discovery cache", err)
		}
		if found {
			return &cached, nil
		}

		store, err := s.repo.GetDetail(ctx, storeID)
		if err != nil {
			return nil, apperror.NewNotFound("Store not found", err)
		}
		if err := s.cache.Set(ctx, cacheKey, store, s.detailCacheTTL); err != nil {
			return nil, apperror.NewInternal("Could not cache discovery detail", err)
		}
		return store, nil
	}

	store, err := s.repo.GetDetail(ctx, storeID)
	if err != nil {
		return nil, apperror.NewNotFound("Store not found", err)
	}
	return store, nil
}

func normalizeClientKey(clientKey string) string {
	key := strings.TrimSpace(clientKey)
	if key == "" {
		return "unknown"
	}
	return key
}

var _ domain.UseCase = (*Service)(nil)
