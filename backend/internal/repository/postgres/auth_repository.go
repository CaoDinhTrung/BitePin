package postgres

import (
	"context"
	"errors"
	"fmt"

	"github.com/bitepin/backend/internal/domain"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgconn"
	"github.com/jackc/pgx/v5/pgtype"
	"github.com/jackc/pgx/v5/pgxpool"
)

type AuthRepository struct {
	pool *pgxpool.Pool
}

func NewAuthRepository(pool *pgxpool.Pool) *AuthRepository {
	return &AuthRepository{pool: pool}
}

func (r *AuthRepository) CreatePendingSupabaseUser(
	ctx context.Context,
	supabaseUserID, email, fullName string,
	requestedRole domain.Role,
) error {
	if !requestedRole.IsValid() {
		return domain.ErrInvalidRegistration
	}
	id, err := parseUUID(supabaseUserID)
	if err != nil {
		return fmt.Errorf("parse Supabase user ID: %w", domain.ErrInvalidRegistration)
	}
	_, err = r.pool.Exec(ctx, `
		INSERT INTO users (supabase_user_id, email, password_hash, full_name, role, is_email_verified)
		VALUES ($1, $2, '', $3, $4, FALSE)
		ON CONFLICT (supabase_user_id) DO NOTHING`,
		id, email, fullName, requestedRole,
	)
	if err != nil {
		var pgErr *pgconn.PgError
		if errors.As(err, &pgErr) && pgErr.Code == "23505" &&
			(pgErr.ConstraintName == "users_email_key" || pgErr.ConstraintName == "idx_users_email_unique") {
			return domain.ErrEmailAlreadyExists
		}
		return fmt.Errorf("insert pending auth profile: %w", err)
	}
	return nil
}

func (r *AuthRepository) SyncSupabaseUser(
	ctx context.Context,
	supabaseUserID, email, fullName string,
	requestedRole domain.Role,
) (*domain.User, error) {
	const query = `
		INSERT INTO users (supabase_user_id, email, password_hash, full_name, role, is_email_verified)
		VALUES ($1, $2, '', $3, $4, TRUE)
		-- The requested role is used only for first profile creation.
		ON CONFLICT (supabase_user_id) DO UPDATE
		SET email = EXCLUDED.email, is_email_verified = TRUE
		RETURNING id::text, supabase_user_id::text, email, password_hash, full_name, role, is_email_verified`

	user := &domain.User{}
	id, err := parseUUID(supabaseUserID)
	if err != nil {
		return nil, fmt.Errorf("parse Supabase user ID: %w", domain.ErrInvalidRegistration)
	}
	tx, err := r.pool.Begin(ctx)
	if err != nil {
		return nil, fmt.Errorf("begin auth profile synchronization: %w", err)
	}
	defer func() { _ = tx.Rollback(ctx) }()

	err = tx.QueryRow(ctx, query, id, email, fullName, requestedRole).Scan(
		&user.ID,
		&user.SupabaseUserID,
		&user.Email,
		&user.PasswordHash,
		&user.FullName,
		&user.Role,
		&user.IsEmailVerified,
	)
	if err != nil {
		var pgErr *pgconn.PgError
		if errors.As(err, &pgErr) && pgErr.Code == "23505" {
			if pgErr.ConstraintName == "users_email_key" || pgErr.ConstraintName == "idx_users_email_unique" {
				return nil, domain.ErrEmailAlreadyExists
			}
		}
		return nil, fmt.Errorf("upsert auth profile: %w", err)
	}
	if user.Role == domain.RoleCustomer {
		if _, err := tx.Exec(ctx, `INSERT INTO user_badges(user_id,badge_id) SELECT $1,id FROM badges WHERE code='FIRST_STEP' ON CONFLICT DO NOTHING`, user.ID); err != nil {
			return nil, fmt.Errorf("award initial customer badge: %w", err)
		}
	}
	if err := tx.Commit(ctx); err != nil {
		return nil, fmt.Errorf("commit auth profile synchronization: %w", err)
	}

	return user, nil
}

func (r *AuthRepository) FindBySupabaseUserID(ctx context.Context, supabaseUserID string) (*domain.User, error) {
	const query = `
		SELECT id::text, supabase_user_id::text, email, password_hash, full_name, role, is_email_verified
		FROM users
		WHERE supabase_user_id = $1`

	id, err := parseUUID(supabaseUserID)
	if err != nil {
		return nil, fmt.Errorf("parse Supabase user ID: %w", err)
	}
	user := &domain.User{}
	err = r.pool.QueryRow(ctx, query, id).Scan(
		&user.ID,
		&user.SupabaseUserID,
		&user.Email,
		&user.PasswordHash,
		&user.FullName,
		&user.Role,
		&user.IsEmailVerified,
	)
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, domain.ErrUserNotFound
	}
	if err != nil {
		return nil, err
	}

	return user, nil
}

func parseUUID(value string) (pgtype.UUID, error) {
	var id pgtype.UUID
	if err := id.Scan(value); err != nil {
		return pgtype.UUID{}, err
	}
	return id, nil
}
