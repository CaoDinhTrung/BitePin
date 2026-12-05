package postgres

import (
	"context"
	"errors"
	"github.com/bitepin/backend/internal/domain"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
)

type ProfileRepository struct{ pool *pgxpool.Pool }

func NewProfileRepository(p *pgxpool.Pool) *ProfileRepository { return &ProfileRepository{pool: p} }
func (r *ProfileRepository) GetProfile(ctx context.Context, id string) (*domain.Profile, error) {
	p := &domain.Profile{}
	err := r.pool.QueryRow(ctx, `SELECT id::text,email,full_name,role::text,avatar_url,cover_url FROM users WHERE id=$1`, id).Scan(&p.ID, &p.Email, &p.FullName, &p.Role, &p.AvatarURL, &p.CoverURL)
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, domain.ErrUserNotFound
	}
	if err != nil {
		return nil, err
	}
	if p.Role == domain.RoleMerchant {
		rows, e := r.pool.Query(ctx, `SELECT id::text,merchant_id::text,name,category::text,status::text,address,country_code,ST_Y(location::geometry),ST_X(location::geometry),thumbnail_url,created_at,updated_at FROM stores WHERE merchant_id=$1 ORDER BY created_at`, id)
		if e != nil {
			return nil, e
		}
		defer rows.Close()
		p.Stores = []domain.Store{}
		for rows.Next() {
			var s domain.Store
			if e := rows.Scan(&s.ID, &s.MerchantID, &s.Name, &s.Category, &s.Status, &s.Address, &s.CountryCode, &s.Lat, &s.Lng, &s.ThumbnailURL, &s.CreatedAt, &s.UpdatedAt); e != nil {
				return nil, e
			}
			p.Stores = append(p.Stores, s)
		}
		if e = rows.Err(); e != nil {
			return nil, e
		}
	}
	if p.Role == domain.RoleCustomer {
		p.Badges, err = r.ListBadges(ctx, id)
		if err != nil {
			return nil, err
		}
	}
	return p, nil
}
func (r *ProfileRepository) UpdateProfile(ctx context.Context, id string, u domain.ProfileUpdate) (*domain.Profile, error) {
	_, err := r.pool.Exec(ctx, `UPDATE users SET full_name=COALESCE($2,full_name),avatar_url=COALESCE($3,avatar_url),cover_url=COALESCE($4,cover_url) WHERE id=$1`, id, u.FullName, u.AvatarURL, u.CoverURL)
	if err != nil {
		return nil, err
	}
	return r.GetProfile(ctx, id)
}
func (r *ProfileRepository) ListBadges(ctx context.Context, id string) ([]domain.Badge, error) {
	rows, err := r.pool.Query(ctx, `SELECT b.code,b.name,b.description,b.icon_url,ub.awarded_at::text FROM user_badges ub JOIN badges b ON b.id=ub.badge_id WHERE ub.user_id=$1 ORDER BY ub.awarded_at`, id)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	out := []domain.Badge{}
	for rows.Next() {
		var b domain.Badge
		if err := rows.Scan(&b.Code, &b.Name, &b.Description, &b.IconURL, &b.AwardedAt); err != nil {
			return nil, err
		}
		out = append(out, b)
	}
	return out, rows.Err()
}
