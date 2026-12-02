package discovery

import (
	"context"
	"time"
)

type MenuItem struct {
	ID              string  `json:"id"`
	Name            string  `json:"name"`
	Price           float64 `json:"price"`
	Description     string  `json:"description,omitempty"`
	ImageURL        string  `json:"image_url,omitempty"`
	DurationMinutes *int    `json:"duration_minutes,omitempty"`
}

type Certificate struct {
	ID      string `json:"id"`
	Type    string `json:"type"`
	FileURL string `json:"file_url"`
}

type StorePhoto struct {
	ID       string `json:"id"`
	ImageURL string `json:"image_url"`
}

type MerchantPublic struct {
	FullName  string `json:"full_name"`
	BirthYear int16  `json:"birth_year"`
	Gender    string `json:"gender"`
}

type NearbyStore struct {
	ID                  string    `json:"id"`
	Name                string    `json:"name"`
	Category            string    `json:"category"`
	AddressBeforeMerger string    `json:"address_before_merger,omitempty"`
	AddressAfterMerger  string    `json:"address_after_merger,omitempty"`
	Latitude            float64   `json:"latitude"`
	Longitude           float64   `json:"longitude"`
	Phone               string    `json:"phone,omitempty"`
	VideoURL            string    `json:"video_url,omitempty"`
	IsOpen              bool      `json:"is_open"`
	DistanceMeters      float64   `json:"distance_meters"`
	CreatedAt           time.Time `json:"created_at"`
	HasVSATTP           bool      `json:"has_vsattp"`
	HasMichelin         bool      `json:"has_michelin"`
}

type NearbyFilter struct {
	Latitude    float64
	Longitude   float64
	RadiusKM    int
	Category    string
	HasVSATTP   bool
	HasMichelin bool
}

type StoreDetail struct {
	ID                  string         `json:"id"`
	MerchantID          string         `json:"merchant_id"`
	Name                string         `json:"name"`
	Category            string         `json:"category"`
	AddressBeforeMerger string         `json:"address_before_merger,omitempty"`
	AddressAfterMerger  string         `json:"address_after_merger,omitempty"`
	Latitude            float64        `json:"latitude"`
	Longitude           float64        `json:"longitude"`
	Phone               string         `json:"phone,omitempty"`
	VideoURL            string         `json:"video_url,omitempty"`
	IsOpen              bool           `json:"is_open"`
	CreatedAt           time.Time      `json:"created_at"`
	MenuItems           []MenuItem     `json:"menu_items"`
	Photos              []StorePhoto   `json:"photos"`
	Certificates        []Certificate  `json:"certificates"`
	Merchant            MerchantPublic `json:"merchant"`
}

type Repository interface {
	Nearby(ctx context.Context, filter NearbyFilter) ([]NearbyStore, error)
	GetDetail(ctx context.Context, storeID string) (*StoreDetail, error)
}

type Cache interface {
	Get(ctx context.Context, key string, out interface{}) (bool, error)
	Set(ctx context.Context, key string, value interface{}, ttl time.Duration) error
	Allow(ctx context.Context, key string, limit int, window time.Duration) (bool, error)
}

type UseCase interface {
	Nearby(ctx context.Context, filter NearbyFilter, clientKey string) ([]NearbyStore, error)
	GetDetail(ctx context.Context, storeID string, clientKey string) (*StoreDetail, error)
}
