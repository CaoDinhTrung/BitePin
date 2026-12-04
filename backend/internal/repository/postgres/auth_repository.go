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
		return nil, fmt.Errorf("parse Supabase user ID: %w", err)
	}
	err = r.pool.QueryRow(ctx, query, id, email, fullName, requestedRole).Scan(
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
			return nil, domain.ErrEmailAlreadyExists
		}
		return nil, err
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
