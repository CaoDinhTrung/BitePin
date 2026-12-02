package discovery

import (
	"context"

	domain "github.com/bitepin/backend/internal/domain/discovery"
	"github.com/jackc/pgx/v5/pgxpool"
)

type PostgresRepository struct{ pool *pgxpool.Pool }

func NewPostgresRepository(pool *pgxpool.Pool) *PostgresRepository {
	return &PostgresRepository{pool: pool}
}

func (r *PostgresRepository) Nearby(ctx context.Context, filter domain.NearbyFilter) ([]domain.NearbyStore, error) {
	query := `SELECT s.id::text, s.name, s.category,
		COALESCE(s.address_before_merger,''), COALESCE(s.address_after_merger,''),
		ST_Y(s.location::geometry), ST_X(s.location::geometry), COALESCE(s.phone,''),
		COALESCE(s.video_url,''), s.is_open, s.created_at,
		EXISTS (SELECT 1 FROM certificates c WHERE c.store_id=s.id AND c.type='vsattp' AND c.status='approved') AS has_vsattp,
		EXISTS (SELECT 1 FROM certificates c2 WHERE c2.store_id=s.id AND c2.type='michelin' AND c2.status='approved') AS has_michelin,
		ST_Distance(s.location, ST_SetSRID(ST_MakePoint($1,$2),4326)::geography) AS distance_meters
	FROM stores s
	WHERE s.location IS NOT NULL
	  AND ST_DWithin(s.location, ST_SetSRID(ST_MakePoint($1,$2),4326)::geography, $3)`
	args := []interface{}{filter.Longitude, filter.Latitude, float64(filter.RadiusKM) * 1000}

	if filter.Category != "" {
		query += " AND LOWER(s.category) = LOWER($4)"
		args = append(args, filter.Category)
	}
	if filter.HasVSATTP {
		query += " AND EXISTS (SELECT 1 FROM certificates c WHERE c.store_id=s.id AND c.type='vsattp' AND c.status='approved')"
	}
	if filter.HasMichelin {
		query += " AND EXISTS (SELECT 1 FROM certificates c2 WHERE c2.store_id=s.id AND c2.type='michelin' AND c2.status='approved')"
	}
	query += " ORDER BY distance_meters ASC, s.created_at DESC"

	rows, err := r.pool.Query(ctx, query, args...)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	out := make([]domain.NearbyStore, 0)
	for rows.Next() {
		var store domain.NearbyStore
		if err := rows.Scan(&store.ID, &store.Name, &store.Category,
			&store.AddressBeforeMerger, &store.AddressAfterMerger,
			&store.Latitude, &store.Longitude, &store.Phone, &store.VideoURL,
			&store.IsOpen, &store.CreatedAt, &store.HasVSATTP, &store.HasMichelin, &store.DistanceMeters); err != nil {
			return nil, err
		}
		out = append(out, store)
	}
	if err := rows.Err(); err != nil {
		return nil, err
	}
	return out, nil
}

func (r *PostgresRepository) GetDetail(ctx context.Context, storeID string) (*domain.StoreDetail, error) {
	var out domain.StoreDetail
	err := r.pool.QueryRow(ctx, `SELECT s.id::text,s.merchant_id::text,s.name,s.category,
		COALESCE(s.address_before_merger,''),COALESCE(s.address_after_merger,''),
		ST_Y(s.location::geometry),ST_X(s.location::geometry),COALESCE(s.phone,''),
		COALESCE(s.video_url,''),s.is_open,s.created_at,
		COALESCE(mp.full_name,''),COALESCE(mp.birth_year,0),COALESCE(mp.gender,'')
		FROM stores s
		LEFT JOIN merchant_profiles mp ON mp.user_id=s.merchant_id
		WHERE s.id=$1::uuid`, storeID).Scan(
		&out.ID, &out.MerchantID, &out.Name, &out.Category, &out.AddressBeforeMerger, &out.AddressAfterMerger,
		&out.Latitude, &out.Longitude, &out.Phone, &out.VideoURL, &out.IsOpen, &out.CreatedAt,
		&out.Merchant.FullName, &out.Merchant.BirthYear, &out.Merchant.Gender)
	if err != nil {
		return nil, err
	}

	menuRows, err := r.pool.Query(ctx, `SELECT id::text,name,price,COALESCE(description,''),COALESCE(image_url,''),duration_minutes
		FROM menu_items WHERE store_id=$1::uuid ORDER BY name`, storeID)
	if err != nil {
		return nil, err
	}
	out.MenuItems = make([]domain.MenuItem, 0)
	for menuRows.Next() {
		var item domain.MenuItem
		if err := menuRows.Scan(&item.ID, &item.Name, &item.Price, &item.Description, &item.ImageURL, &item.DurationMinutes); err != nil {
			menuRows.Close()
			return nil, err
		}
		out.MenuItems = append(out.MenuItems, item)
	}
	menuRows.Close()

	photoRows, err := r.pool.Query(ctx, `SELECT id::text,image_url FROM store_photos WHERE store_id=$1::uuid ORDER BY sort_order,id`, storeID)
	if err != nil {
		return nil, err
	}
	out.Photos = make([]domain.StorePhoto, 0)
	for photoRows.Next() {
		var photo domain.StorePhoto
		if err := photoRows.Scan(&photo.ID, &photo.ImageURL); err != nil {
			photoRows.Close()
			return nil, err
		}
		out.Photos = append(out.Photos, photo)
	}
	photoRows.Close()

	certRows, err := r.pool.Query(ctx, `SELECT id::text,type,file_url FROM certificates
		WHERE store_id=$1::uuid AND status='approved' ORDER BY type`, storeID)
	if err != nil {
		return nil, err
	}
	out.Certificates = make([]domain.Certificate, 0)
	for certRows.Next() {
		var cert domain.Certificate
		if err := certRows.Scan(&cert.ID, &cert.Type, &cert.FileURL); err != nil {
			certRows.Close()
			return nil, err
		}
		out.Certificates = append(out.Certificates, cert)
	}
	certRows.Close()
	return &out, nil
}
