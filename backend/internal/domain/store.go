package domain

import (
	"context"
	"errors"
	"time"
)

type StoreCategory string
type StoreStatus string

const (
	CategoryFood    StoreCategory = "FOOD"
	CategoryDrink   StoreCategory = "DRINK"
	CategorySpa     StoreCategory = "SPA"
	CategoryBarber  StoreCategory = "BARBER"
	CategoryNail    StoreCategory = "NAIL"
	StoreOpen       StoreStatus   = "OPEN"
	StoreTempClosed StoreStatus   = "TEMP_CLOSED"
	StoreHoliday    StoreStatus   = "HOLIDAY"
)

func (c StoreCategory) IsValid() bool {
	return c == CategoryFood || c == CategoryDrink || c == CategorySpa || c == CategoryBarber || c == CategoryNail
}

func (s StoreStatus) IsValid() bool {
	return s == StoreOpen || s == StoreTempClosed || s == StoreHoliday
}

var (
	ErrStoreNotFound      = errors.New("store not found")
	ErrStoreLimit         = errors.New("merchant cannot create more than three stores")
	ErrInvalidStore       = errors.New("invalid store details")
	ErrInvalidStoreSearch = errors.New("invalid store search")
)

type Store struct {
	ID          string        `json:"id"`
	MerchantID  string        `json:"merchant_id"`
	Name        string        `json:"name"`
	Category    StoreCategory `json:"category"`
	Status      StoreStatus   `json:"status"`
	Address     string        `json:"address"`
	CountryCode string        `json:"country_code"`
	Lat         float64       `json:"lat"`
	Lng         float64       `json:"lng"`
	ThumbnailURL string       `json:"thumbnail_url"`
	CreatedAt   time.Time     `json:"created_at"`
	UpdatedAt   time.Time     `json:"updated_at"`
}

type StoreMarker struct {
	ID          string        `json:"id"`
	Name        string        `json:"name"`
	Category    StoreCategory `json:"category"`
	Status      StoreStatus   `json:"status"`
	Lat         float64       `json:"lat"`
	Lng         float64       `json:"lng"`
	ThumbnailURL string       `json:"thumbnail_url"`
}

type StoreInput struct {
	Name        string
	Category    StoreCategory
	Address     string
	CountryCode string
	Lat         float64
	Lng         float64
	ThumbnailURL string
}

type StoreUpdate struct {
	Name        *string
	Category    *StoreCategory
	Address     *string
	CountryCode *string
	Lat         *float64
	Lng         *float64
	ThumbnailURL *string
}

type StoreSearch struct {
	BoundingBox bool          `json:"bounding_box"`
	MinLng      float64       `json:"min_lng"`
	MinLat      float64       `json:"min_lat"`
	MaxLng      float64       `json:"max_lng"`
	MaxLat      float64       `json:"max_lat"`
	Lat         float64       `json:"lat"`
	Lng         float64       `json:"lng"`
	RadiusKM    float64       `json:"radius_km"`
	Category    StoreCategory `json:"category"`
	Limit       int           `json:"limit"`
	Offset      int           `json:"offset"`
}

type StoreRepository interface {
	Create(context.Context, string, StoreInput) (*Store, error)
	ListByMerchant(context.Context, string) ([]Store, error)
	Get(context.Context, string) (*Store, error)
	Update(context.Context, string, string, StoreUpdate) (*Store, error)
	UpdateStatus(context.Context, string, string, StoreStatus) (*Store, error)
	Search(context.Context, StoreSearch) ([]StoreMarker, bool, error)
}

type StoreSearchResult struct {
	Markers []StoreMarker `json:"markers"`
	HasMore bool          `json:"has_more"`
}

type StoreCache interface {
	Get(context.Context, StoreSearch) (StoreSearchResult, string, bool, error)
	Put(context.Context, StoreSearch, string, StoreSearchResult) error
	Invalidate(context.Context) error
}