package moderation

import (
	"context"
	"errors"

	domain "github.com/bitepin/backend/internal/domain/moderation"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
)

type PostgresRepository struct{ pool *pgxpool.Pool }

func NewPostgresRepository(pool *pgxpool.Pool) *PostgresRepository {
	return &PostgresRepository{pool: pool}
}

func (r *PostgresRepository) ListPending(ctx context.Context, limit, offset int) ([]domain.CertificateRecord, error) {
	rows, err := r.pool.Query(ctx, `SELECT c.id::text, c.store_id::text, s.merchant_id::text, c.type, c.file_url, c.status,
		COALESCE(c.reviewed_by::text,''), c.reviewed_at, COALESCE(c.review_note,'')
		FROM certificates c
		JOIN stores s ON s.id = c.store_id
		WHERE c.status='pending'
		ORDER BY c.id
		LIMIT $1 OFFSET $2`, limit, offset)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	return scanCertificateRows(rows)
}

func (r *PostgresRepository) Approve(ctx context.Context, certificateID, reviewerID string) (*domain.CertificateRecord, error) {
	row := r.pool.QueryRow(ctx, `UPDATE certificates
		SET status='approved', reviewed_by=$2::uuid, reviewed_at=NOW(), review_note=''
		WHERE id=$1::uuid
		RETURNING id::text, store_id::text, type, file_url, status,
		COALESCE(reviewed_by::text,''), reviewed_at, COALESCE(review_note,'')`, certificateID, reviewerID)
	return scanUpdatedCertificateRow(ctx, r.pool, row)
}

func (r *PostgresRepository) Reject(ctx context.Context, certificateID, reviewerID, reviewNote string) (*domain.CertificateRecord, error) {
	row := r.pool.QueryRow(ctx, `UPDATE certificates
		SET status='rejected', reviewed_by=$2::uuid, reviewed_at=NOW(), review_note=$3
		WHERE id=$1::uuid
		RETURNING id::text, store_id::text, type, file_url, status,
		COALESCE(reviewed_by::text,''), reviewed_at, COALESCE(review_note,'')`, certificateID, reviewerID, reviewNote)
	return scanUpdatedCertificateRow(ctx, r.pool, row)
}

func (r *PostgresRepository) ListByMerchantStore(ctx context.Context, merchantID, storeID string) ([]domain.CertificateRecord, error) {
	rows, err := r.pool.Query(ctx, `SELECT c.id::text, c.store_id::text, s.merchant_id::text, c.type, c.file_url, c.status,
		COALESCE(c.reviewed_by::text,''), c.reviewed_at, COALESCE(c.review_note,'')
		FROM certificates c
		JOIN stores s ON s.id = c.store_id
		WHERE c.store_id=$1::uuid AND s.merchant_id=$2::uuid
		ORDER BY c.type`, storeID, merchantID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	return scanCertificateRows(rows)
}

func scanUpdatedCertificateRow(ctx context.Context, pool *pgxpool.Pool, row pgx.Row) (*domain.CertificateRecord, error) {
	var out domain.CertificateRecord
	var reviewedBy string
	if err := row.Scan(&out.ID, &out.StoreID, &out.Type, &out.FileURL, &out.Status, &reviewedBy, &out.ReviewedAt, &out.ReviewNote); err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return nil, pgx.ErrNoRows
		}
		return nil, err
	}
	out.ReviewedBy = reviewedBy
	if out.StoreID != "" {
		_ = pool.QueryRow(ctx, `SELECT merchant_id::text FROM stores WHERE id=$1::uuid`, out.StoreID).Scan(&out.MerchantID)
	}
	return &out, nil
}

func scanCertificateRows(rows pgx.Rows) ([]domain.CertificateRecord, error) {
	out := make([]domain.CertificateRecord, 0)
	for rows.Next() {
		var item domain.CertificateRecord
		if err := rows.Scan(
			&item.ID,
			&item.StoreID,
			&item.MerchantID,
			&item.Type,
			&item.FileURL,
			&item.Status,
			&item.ReviewedBy,
			&item.ReviewedAt,
			&item.ReviewNote,
		); err != nil {
			return nil, err
		}
		out = append(out, item)
	}
	if err := rows.Err(); err != nil {
		return nil, err
	}
	return out, nil
}
