package store

import (
	"context"
	"fmt"

	domain "github.com/bitepin/backend/internal/domain/store"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
)

type PostgresRepository struct{ pool *pgxpool.Pool }

func NewPostgresRepository(pool *pgxpool.Pool) *PostgresRepository {
	return &PostgresRepository{pool: pool}
}

func (r *PostgresRepository) GetMerchantAccess(ctx context.Context, merchantID string) (string, bool, error) {
	var role string
	var kyc bool
	if err := r.pool.QueryRow(ctx, `SELECT role, is_kyc_completed FROM users WHERE id=$1::uuid`, merchantID).Scan(&role, &kyc); err != nil {
		return "", false, err
	}
	return role, kyc, nil
}
func (r *PostgresRepository) CountByMerchant(ctx context.Context, merchantID string) (int, error) {
	var count int
	err := r.pool.QueryRow(ctx, `SELECT COUNT(*) FROM stores WHERE merchant_id=$1::uuid`, merchantID).Scan(&count)
	return count, err
}

func (r *PostgresRepository) Create(ctx context.Context, merchantID string, input *domain.CreateInput) (*domain.Store, error) {
	tx, err := r.pool.Begin(ctx)
	if err != nil {
		return nil, err
	}
	defer func() { _ = tx.Rollback(ctx) }()
	var out domain.Store
	q := `INSERT INTO stores (id,merchant_id,name,category,address_before_merger,address_after_merger,location,phone,video_url,is_open)
		VALUES (gen_random_uuid(),$1::uuid,$2,$3,$4,$5,ST_SetSRID(ST_MakePoint($7,$6),4326)::geography,$8,$9,true)
		RETURNING id::text,merchant_id::text,name,category,COALESCE(address_before_merger,''),COALESCE(address_after_merger,''),
		ST_Y(location::geometry),ST_X(location::geometry),COALESCE(phone,''),COALESCE(video_url,''),is_open,created_at`
	var lat, lng float64
	err = tx.QueryRow(ctx, q, merchantID, input.Name, input.Category, input.AddressBeforeMerger, input.AddressAfterMerger, input.Latitude, input.Longitude, input.Phone, input.VideoURL).Scan(
		&out.ID, &out.MerchantID, &out.Name, &out.Category, &out.AddressBeforeMerger, &out.AddressAfterMerger, &lat, &lng, &out.Phone, &out.VideoURL, &out.IsOpen, &out.CreatedAt)
	if err != nil {
		return nil, err
	}
	out.Latitude = lat
	out.Longitude = lng
	if err := r.replaceChildren(ctx, tx, out.ID, input.MenuItems, input.Certificates); err != nil {
		return nil, err
	}
	if err := tx.Commit(ctx); err != nil {
		return nil, err
	}
	out.MenuItems = input.MenuItems
	out.Certificates = input.Certificates
	return &out, nil
}

func (r *PostgresRepository) Get(ctx context.Context, merchantID, storeID string) (*domain.Store, error) {
	return r.getStore(ctx, r.pool, merchantID, storeID)
}

type querier interface {
	QueryRow(context.Context, string, ...interface{}) pgx.Row
}

func (r *PostgresRepository) getStore(ctx context.Context, q interface {
	QueryRow(context.Context, string, ...interface{}) pgx.Row
}, merchantID, storeID string) (*domain.Store, error) {
	var out domain.Store
	var lat, lng float64
	err := q.QueryRow(ctx, `SELECT id::text,merchant_id::text,name,category,COALESCE(address_before_merger,''),COALESCE(address_after_merger,''),
		ST_Y(location::geometry),ST_X(location::geometry),COALESCE(phone,''),COALESCE(video_url,''),is_open,created_at
		FROM stores WHERE id=$1::uuid AND merchant_id=$2::uuid`, storeID, merchantID).Scan(&out.ID, &out.MerchantID, &out.Name, &out.Category, &out.AddressBeforeMerger, &out.AddressAfterMerger, &lat, &lng, &out.Phone, &out.VideoURL, &out.IsOpen, &out.CreatedAt)
	if err != nil {
		return nil, err
	}
	out.Latitude = lat
	out.Longitude = lng
	rows, err := r.pool.Query(ctx, `SELECT id::text,COALESCE(store_id::text,''),name,price,COALESCE(description,''),COALESCE(image_url,''),duration_minutes FROM menu_items WHERE store_id=$1::uuid`, storeID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	for rows.Next() {
		var m domain.MenuItem
		if err := rows.Scan(&m.ID, &m.StoreID, &m.Name, &m.Price, &m.Description, &m.ImageURL, &m.DurationMinutes); err != nil {
			return nil, err
		}
		out.MenuItems = append(out.MenuItems, m)
	}
	crows, err := r.pool.Query(ctx, `SELECT id::text,COALESCE(store_id::text,''),type,file_url,status FROM certificates WHERE store_id=$1::uuid`, storeID)
	if err != nil {
		return nil, err
	}
	defer crows.Close()
	for crows.Next() {
		var c domain.Certificate
		if err := crows.Scan(&c.ID, &c.StoreID, &c.Type, &c.FileURL, &c.Status); err != nil {
			return nil, err
		}
		out.Certificates = append(out.Certificates, c)
	}
	return &out, nil
}

func (r *PostgresRepository) List(ctx context.Context, merchantID string) ([]domain.Store, error) {
	rows, err := r.pool.Query(ctx, `SELECT id::text,merchant_id::text,name,category,COALESCE(address_before_merger,''),COALESCE(address_after_merger,''),ST_Y(location::geometry),ST_X(location::geometry),COALESCE(phone,''),COALESCE(video_url,''),is_open,created_at FROM stores WHERE merchant_id=$1::uuid ORDER BY created_at DESC`, merchantID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	var out []domain.Store
	for rows.Next() {
		var s domain.Store
		if err := rows.Scan(&s.ID, &s.MerchantID, &s.Name, &s.Category, &s.AddressBeforeMerger, &s.AddressAfterMerger, &s.Latitude, &s.Longitude, &s.Phone, &s.VideoURL, &s.IsOpen, &s.CreatedAt); err != nil {
			return nil, err
		}
		out = append(out, s)
	}
	return out, nil
}

func (r *PostgresRepository) Update(ctx context.Context, merchantID, storeID string, input *domain.UpdateInput) (*domain.Store, error) {
	tx, err := r.pool.Begin(ctx)
	if err != nil {
		return nil, err
	}
	defer func() { _ = tx.Rollback(ctx) }()
	ct, err := tx.Exec(ctx, `UPDATE stores SET name=$3,category=$4,address_before_merger=$5,address_after_merger=$6,location=ST_SetSRID(ST_MakePoint($8,$7),4326)::geography,phone=$9,video_url=$10 WHERE id=$1::uuid AND merchant_id=$2::uuid`, storeID, merchantID, input.Name, input.Category, input.AddressBeforeMerger, input.AddressAfterMerger, input.Latitude, input.Longitude, input.Phone, input.VideoURL)
	if err != nil {
		return nil, err
	}
	if ct.RowsAffected() == 0 {
		return nil, fmt.Errorf("store not found")
	}
	if err := r.replaceChildren(ctx, tx, storeID, input.MenuItems, input.Certificates); err != nil {
		return nil, err
	}
	if err := tx.Commit(ctx); err != nil {
		return nil, err
	}
	return r.Get(ctx, merchantID, storeID)
}

func (r *PostgresRepository) Delete(ctx context.Context, merchantID, storeID string) error {
	ct, err := r.pool.Exec(ctx, `DELETE FROM stores WHERE id=$1::uuid AND merchant_id=$2::uuid`, storeID, merchantID)
	if err != nil {
		return err
	}
	if ct.RowsAffected() == 0 {
		return fmt.Errorf("store not found")
	}
	return nil
}
func (r *PostgresRepository) SetOpen(ctx context.Context, merchantID, storeID string, isOpen bool) (*domain.Store, error) {
	ct, err := r.pool.Exec(ctx, `UPDATE stores SET is_open=$3 WHERE id=$1::uuid AND merchant_id=$2::uuid`, storeID, merchantID, isOpen)
	if err != nil {
		return nil, err
	}
	if ct.RowsAffected() == 0 {
		return nil, fmt.Errorf("store not found")
	}
	return r.Get(ctx, merchantID, storeID)
}
func (r *PostgresRepository) replaceChildren(ctx context.Context, tx pgx.Tx, storeID string, menu []domain.MenuItem, certs []domain.Certificate) error {
	if _, err := tx.Exec(ctx, `DELETE FROM menu_items WHERE store_id=$1::uuid`, storeID); err != nil {
		return err
	}
	for _, item := range menu {
		if _, err := tx.Exec(ctx, `INSERT INTO menu_items (id,store_id,name,price,description,image_url,duration_minutes) VALUES (gen_random_uuid(),$1::uuid,$2,$3,NULLIF($4,''),NULLIF($5,''),$6)`, storeID, item.Name, item.Price, item.Description, item.ImageURL, item.DurationMinutes); err != nil {
			return err
		}
	}
	if _, err := tx.Exec(ctx, `DELETE FROM certificates WHERE store_id=$1::uuid`, storeID); err != nil {
		return err
	}
	for _, cert := range certs {
		status := cert.Status
		if status == "" {
			status = "pending"
		}
		if _, err := tx.Exec(ctx, `INSERT INTO certificates (id,store_id,type,file_url,status) VALUES (gen_random_uuid(),$1::uuid,$2,$3,$4)`, storeID, cert.Type, cert.FileURL, status); err != nil {
			return err
		}
	}
	return nil
}
