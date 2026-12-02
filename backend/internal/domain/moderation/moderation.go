package moderation

import (
	"context"
	"time"
)

type CertificateRecord struct {
	ID         string     `json:"id"`
	StoreID    string     `json:"store_id"`
	MerchantID string     `json:"merchant_id,omitempty"`
	Type       string     `json:"type"`
	FileURL    string     `json:"file_url"`
	Status     string     `json:"status"`
	ReviewedBy string     `json:"reviewed_by,omitempty"`
	ReviewedAt *time.Time `json:"reviewed_at,omitempty"`
	ReviewNote string     `json:"review_note,omitempty"`
}

type Repository interface {
	ListPending(ctx context.Context, limit, offset int) ([]CertificateRecord, error)
	Approve(ctx context.Context, certificateID, reviewerID string) (*CertificateRecord, error)
	Reject(ctx context.Context, certificateID, reviewerID, reviewNote string) (*CertificateRecord, error)
	ListByMerchantStore(ctx context.Context, merchantID, storeID string) ([]CertificateRecord, error)
}

type UseCase interface {
	ListPending(ctx context.Context, limit, offset int) ([]CertificateRecord, error)
	Approve(ctx context.Context, certificateID, reviewerID string) (*CertificateRecord, error)
	Reject(ctx context.Context, certificateID, reviewerID, reviewNote string) (*CertificateRecord, error)
	ListByMerchantStore(ctx context.Context, merchantID, storeID string) ([]CertificateRecord, error)
}
