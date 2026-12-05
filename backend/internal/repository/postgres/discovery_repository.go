package postgres

import (
	"context"
	"encoding/base64"
	"encoding/json"
	"fmt"
	"strconv"
	"strings"

	"github.com/bitepin/backend/internal/domain"
	"github.com/jackc/pgx/v5/pgtype"
	"github.com/jackc/pgx/v5/pgxpool"
)

type DiscoveryRepository struct{ pool *pgxpool.Pool }

func NewDiscoveryRepository(pool *pgxpool.Pool) *DiscoveryRepository {
	return &DiscoveryRepository{pool: pool}
}
func (r *DiscoveryRepository) CreatePost(ctx context.Context, userID string, p domain.DiscoveryPost) (*domain.DiscoveryPost, error) {
	tx, err := r.pool.Begin(ctx)
	if err != nil {
		return nil, err
	}
	defer tx.Rollback(ctx)
	var role string
	err = tx.QueryRow(ctx, `SELECT role::text FROM users WHERE id=$1`, userID).Scan(&role)
	if err != nil {
		return nil, err
	}
	if role != "CUSTOMER" {
		return nil, domain.ErrInvalidRegistration
	}
	urls, err := json.Marshal(p.MediaURLs)
	if err != nil {
		return nil, err
	}
	err = tx.QueryRow(ctx, `INSERT INTO discovery_posts(author_id,store_id,content,media_type,media_urls,rating) VALUES($1,$2,$3,$4,$5,$6) RETURNING id::text,created_at::text`, userID, p.StoreID, p.Content, p.MediaType, urls, p.Rating).Scan(&p.ID, &p.CreatedAt)
	if err != nil {
		return nil, err
	}
	p.AuthorID = userID
	var count int
	if err = tx.QueryRow(ctx, `SELECT count(*) FROM discovery_posts WHERE author_id=$1`, userID).Scan(&count); err != nil {
		return nil, err
	}
	code := ""
	if count == 1 {
		code = "FIRST_STEP"
	}
	if count >= 5 {
		code = "EXPLORER_5"
	}
	if code != "" {
		_, err = tx.Exec(ctx, `INSERT INTO user_badges(user_id,badge_id) SELECT $1,id FROM badges WHERE code=$2 ON CONFLICT DO NOTHING`, userID, code)
		if err != nil {
			return nil, err
		}
	}
	if err = tx.Commit(ctx); err != nil {
		return nil, err
	}
	return &p, nil
}
func (r *DiscoveryRepository) ListPosts(ctx context.Context, q domain.DiscoveryQuery) (domain.DiscoveryPage, error) {
	page := domain.DiscoveryPage{Posts: []domain.DiscoveryPost{}}
	var cursorTime, cursorID any
	if q.Cursor != "" {
		raw, err := base64.RawURLEncoding.DecodeString(q.Cursor)
		if err != nil {
			return page, domain.ErrInvalidStoreSearch
		}
		parts := strings.SplitN(string(raw), "|", 2)
		if len(parts) != 2 {
			return page, domain.ErrInvalidStoreSearch
		}
		if _, err := strconv.ParseFloat(parts[0], 64); err != nil {
			return page, domain.ErrInvalidStoreSearch
		}
		var id pgtype.UUID
		if err := id.Scan(parts[1]); err != nil {
			return page, domain.ErrInvalidStoreSearch
		}
		cursorTime, cursorID = parts[0], parts[1]
	}
	rows, err := r.pool.Query(ctx, `SELECT p.id::text,p.author_id::text,p.store_id::text,s.name,s.category::text,p.content,p.media_type::text,p.media_urls,p.rating,p.created_at::text,extract(epoch from p.created_at)::text FROM discovery_posts p JOIN stores s ON s.id=p.store_id WHERE ($1::text IS NULL OR s.category::text=$1) AND ($2::uuid IS NULL OR p.store_id=$2) AND ($3::double precision IS NULL OR (p.created_at,p.id)<(to_timestamp($3::double precision),$4::uuid)) ORDER BY p.created_at DESC,p.id DESC LIMIT $5`, nilIfEmpty(string(q.Category)), nilIfEmpty(q.StoreID), cursorTime, cursorID, q.Limit+1)
	if err != nil {
		return page, err
	}
	defer rows.Close()
	cursorTimes := make([]string, 0, q.Limit+1)
	for rows.Next() {
		var p domain.DiscoveryPost
		var mediaJSON []byte
		var cursorEpoch string
		if err := rows.Scan(&p.ID, &p.AuthorID, &p.StoreID, &p.StoreName, &p.Category, &p.Content, &p.MediaType, &mediaJSON, &p.Rating, &p.CreatedAt, &cursorEpoch); err != nil {
			return page, err
		}
		if err := json.Unmarshal(mediaJSON, &p.MediaURLs); err != nil {
			return page, err
		}
		page.Posts = append(page.Posts, p)
		if len(page.Posts) > 0 {
			cursorTimes = append(cursorTimes, cursorEpoch)
		}
	}
	if err := rows.Err(); err != nil {
		return page, err
	}
	if len(page.Posts) > q.Limit {
		last := page.Posts[q.Limit-1]
		page.Posts = page.Posts[:q.Limit]
		page.NextCursor = base64.RawURLEncoding.EncodeToString(fmt.Appendf(nil, "%s|%s", cursorTimes[q.Limit-1], last.ID))
	}
	return page, nil
}
func nilIfEmpty(v string) any {
	if v == "" {
		return nil
	}
	return v
}
