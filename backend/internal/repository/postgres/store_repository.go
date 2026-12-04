package postgres

import (
	"context"
	"errors"

	"github.com/bitepin/backend/internal/domain"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
)

type StoreRepository struct {
	pool *pgxpool.Pool
}

func NewStoreRepository(pool *pgxpool.Pool) *StoreRepository {
	return &StoreRepository{pool: pool}
}

const storeColumns = `id::text, merchant_id::text, name, category::text, status::text, address, country_code, ST_Y(location::geometry), ST_X(location::geometry), thumbnail_url, created_at, updated_at`

type storeScanner interface {
	Scan(...any) error
}

func scanStore(row storeScanner) (*domain.Store, error) {
	var store domain.Store
	err := row.Scan(&store.ID, &store.MerchantID, &store.Name, &store.Category, &store.Status, &store.Address, &store.CountryCode, &store.Lat, &store.Lng, &store.ThumbnailURL, &store.CreatedAt, &store.UpdatedAt)
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, domain.ErrStoreNotFound
	}
	if err != nil {
		return nil, err
	}
	return &store, nil
}

func (r *StoreRepository) Create(ctx context.Context, merchantID string, input domain.StoreInput) (*domain.Store, error) {
	merchant, err := parseUUID(merchantID)
	if err != nil {
		return nil, domain.ErrInvalidStore
	}
	tx, err := r.pool.Begin(ctx)
	if err != nil {
		return nil, err
	}
	defer tx.Rollback(ctx)
	var lockedID string
	if err = tx.QueryRow(ctx, `SELECT id::text FROM users WHERE id = $1 AND upper(role::text) = 'MERCHANT' FOR UPDATE`, merchant).Scan(&lockedID); err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return nil, domain.ErrStoreNotFound
		}
		return nil, err
	}
	var count int
	if err = tx.QueryRow(ctx, `SELECT count(*) FROM stores WHERE merchant_id = $1`, merchant).Scan(&count); err != nil {
		return nil, err
	}
	if count >= 3 {
		return nil, domain.ErrStoreLimit
	}
	store, err := scanStore(tx.QueryRow(ctx, `INSERT INTO stores (merchant_id, name, category, address, country_code, location, thumbnail_url)
		VALUES ($1, $2, $3, $4, $5, ST_SetSRID(ST_MakePoint($6, $7), 4326)::geography, $8) RETURNING `+storeColumns,
		merchant, input.Name, input.Category, input.Address, input.CountryCode, input.Lng, input.Lat, input.ThumbnailURL))
	if err != nil {
		return nil, err
	}
	if err = tx.Commit(ctx); err != nil {
		return nil, err
	}
	return store, nil
}

func (r *StoreRepository) ListByMerchant(ctx context.Context, merchantID string) ([]domain.Store, error) {
	merchant, err := parseUUID(merchantID)
	if err != nil {
		return nil, domain.ErrInvalidStore
	}
	rows, err := r.pool.Query(ctx, `SELECT `+storeColumns+` FROM stores WHERE merchant_id = $1 ORDER BY created_at, id`, merchant)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	stores := make([]domain.Store, 0)
	for rows.Next() {
		store, err := scanStore(rows)
		if err != nil {
			return nil, err
		}
		stores = append(stores, *store)
	}
	return stores, rows.Err()
}

func (r *StoreRepository) Get(ctx context.Context, id string) (*domain.Store, error) {
	storeID, err := parseUUID(id)
	if err != nil {
		return nil, domain.ErrInvalidStore
	}
	return scanStore(r.pool.QueryRow(ctx, `SELECT `+storeColumns+` FROM stores WHERE id = $1`, storeID))
}

func (r *StoreRepository) Update(ctx context.Context, merchantID, id string, input domain.StoreUpdate) (*domain.Store, error) {
	merchant, err := parseUUID(merchantID)
	if err != nil {
		return nil, domain.ErrInvalidStore
	}
	storeID, err := parseUUID(id)
	if err != nil {
		return nil, domain.ErrInvalidStore
	}
	return scanStore(r.pool.QueryRow(ctx, `UPDATE stores SET
		name = COALESCE($3, name), category = COALESCE($4::store_category, category), address = COALESCE($5, address),
		country_code = COALESCE($6, country_code), location = ST_SetSRID(ST_MakePoint(COALESCE($7::double precision, ST_X(location::geometry)), COALESCE($8::double precision, ST_Y(location::geometry))), 4326)::geography,
		thumbnail_url = COALESCE($9, thumbnail_url)
		WHERE id = $1 AND merchant_id = $2 RETURNING `+storeColumns,
		storeID, merchant, input.Name, input.Category, input.Address, input.CountryCode, input.Lng, input.Lat, input.ThumbnailURL))
}

func (r *StoreRepository) UpdateStatus(ctx context.Context, merchantID, id string, status domain.StoreStatus) (*domain.Store, error) {
	merchant, err := parseUUID(merchantID)
	if err != nil {
		return nil, domain.ErrInvalidStore
	}
	storeID, err := parseUUID(id)
	if err != nil {
		return nil, domain.ErrInvalidStore
	}
	return scanStore(r.pool.QueryRow(ctx, `UPDATE stores SET status = $3 WHERE id = $1 AND merchant_id = $2 RETURNING `+storeColumns, storeID, merchant, status))
}

func (r *StoreRepository) Search(ctx context.Context, query domain.StoreSearch) ([]domain.StoreMarker, bool, error) {
	const columns = `id::text, name, category::text, status::text, ST_Y(location::geometry), ST_X(location::geometry), thumbnail_url`
	var rows pgx.Rows
	var err error
	if query.BoundingBox {
		// A conservative geography radius uses the spatial index without excluding
		// points on the straight latitude/longitude edges of the geometry box.
		rows, err = r.pool.Query(ctx, `SELECT `+columns+` FROM stores
			WHERE ($5::text = '' OR category = NULLIF($5, '')::store_category)
			AND ST_DWithin(location, ST_SetSRID(ST_MakePoint(($1::double precision + $3::double precision) / 2, ($2::double precision + $4::double precision) / 2), 4326)::geography,
				(($3::double precision - $1::double precision) + ($4::double precision - $2::double precision)) * 56000)
			AND ST_Covers(ST_MakeEnvelope($1, $2, $3, $4, 4326), location::geometry)
			ORDER BY id LIMIT $6 OFFSET $7`, query.MinLng, query.MinLat, query.MaxLng, query.MaxLat, string(query.Category), query.Limit+1, query.Offset)
	} else {
		rows, err = r.pool.Query(ctx, `SELECT `+columns+` FROM stores
			WHERE ($4::text = '' OR category = NULLIF($4, '')::store_category)
			AND ST_DWithin(location, ST_SetSRID(ST_MakePoint($1, $2), 4326)::geography, $3)
			ORDER BY id LIMIT $5 OFFSET $6`, query.Lng, query.Lat, query.RadiusKM*1000, string(query.Category), query.Limit+1, query.Offset)
	}
	if err != nil {
		return nil, false, err
	}
	defer rows.Close()
	markers := make([]domain.StoreMarker, 0, query.Limit+1)
	for rows.Next() {
		var marker domain.StoreMarker
		if err := rows.Scan(&marker.ID, &marker.Name, &marker.Category, &marker.Status, &marker.Lat, &marker.Lng, &marker.ThumbnailURL); err != nil {
			return nil, false, err
		}
		markers = append(markers, marker)
	}
	if err := rows.Err(); err != nil {
		return nil, false, err
	}
	hasMore := len(markers) > query.Limit
	if hasMore {
		markers = markers[:query.Limit]
	}
	return markers, hasMore, nil
}