package store

import (
	"context"
	"time"
)

type MenuItem struct {
	ID              string  `json:"id"`
	StoreID         string  `json:"store_id,omitempty"`
	Name            string  `json:"name"`
	Price           float64 `json:"price"`
	Description     string  `json:"description,omitempty"`
	ImageURL        string  `json:"image_url,omitempty"`
	DurationMinutes *int    `json:"duration_minutes,omitempty"`
}

type Certificate struct {
	ID      string `json:"id"`
	StoreID string `json:"store_id,omitempty"`
	Type    string `json:"type"`
	FileURL string `json:"file_url"`
	Status  string `json:"status"`
}

type Store struct {
	ID                  string        `json:"id"`
	MerchantID          string        `json:"merchant_id"`
	Name                string        `json:"name"`
	Category            string        `json:"category"`
	AddressBeforeMerger string        `json:"address_before_merger,omitempty"`
	AddressAfterMerger  string        `json:"address_after_merger,omitempty"`
	Latitude            float64       `json:"latitude"`
	Longitude           float64       `json:"longitude"`
	Phone               string        `json:"phone,omitempty"`
	VideoURL            string        `json:"video_url,omitempty"`
	IsOpen              bool          `json:"is_open"`
	CreatedAt           time.Time     `json:"created_at"`
	MenuItems           []MenuItem    `json:"menu_items"`
	Certificates        []Certificate `json:"certificates"`
}

type CreateInput struct {
	Name, Category, AddressBeforeMerger, AddressAfterMerger, Phone, VideoURL string
	Latitude, Longitude                                                      float64
	MenuItems                                                                []MenuItem
	Certificates                                                             []Certificate
}

type UpdateInput struct {
	Name, Category, AddressBeforeMerger, AddressAfterMerger, Phone, VideoURL string
	Latitude, Longitude                                                      float64
	MenuItems                                                                []MenuItem
	Certificates                                                             []Certificate
}

type Repository interface {
	GetMerchantAccess(ctx context.Context, merchantID string) (role string, kycCompleted bool, err error)
	CountByMerchant(ctx context.Context, merchantID string) (int, error)
	Create(ctx context.Context, merchantID string, input *CreateInput) (*Store, error)
	Get(ctx context.Context, merchantID, storeID string) (*Store, error)
	List(ctx context.Context, merchantID string) ([]Store, error)
	Update(ctx context.Context, merchantID, storeID string, input *UpdateInput) (*Store, error)
	Delete(ctx context.Context, merchantID, storeID string) error
	SetOpen(ctx context.Context, merchantID, storeID string, isOpen bool) (*Store, error)
}

type UseCase interface {
	Create(ctx context.Context, merchantID string, input *CreateInput) (*Store, error)
	Get(ctx context.Context, merchantID, storeID string) (*Store, error)
	List(ctx context.Context, merchantID string) ([]Store, error)
	Update(ctx context.Context, merchantID, storeID string, input *UpdateInput) (*Store, error)
	Delete(ctx context.Context, merchantID, storeID string) error
	SetOpen(ctx context.Context, merchantID, storeID string, isOpen bool) (*Store, error)
}
