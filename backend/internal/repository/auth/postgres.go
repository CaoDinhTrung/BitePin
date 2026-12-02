package auth

import (
	"context"
	"fmt"

	domain "github.com/bitepin/backend/internal/domain/auth"
	"github.com/jackc/pgx/v5/pgxpool"
)

type PostgresRepository struct{ pool *pgxpool.Pool }

func NewPostgresRepository(pool *pgxpool.Pool) *PostgresRepository {
	return &PostgresRepository{pool: pool}
}

func (r *PostgresRepository) FindOrCreate(ctx context.Context, user *domain.User) (*domain.User, error) {
	const q = `INSERT INTO users (id, role, email, phone_encrypted, auth_provider, provider_subject)
		VALUES (gen_random_uuid(), $1, NULLIF($2,''), NULLIF($3,''), $4, NULLIF($5,''))
		ON CONFLICT (auth_provider, provider_subject) DO UPDATE SET role = users.role
		RETURNING id::text, role, COALESCE(email,''), COALESCE(phone_encrypted,''), auth_provider,
			  COALESCE(provider_subject,''), is_kyc_completed, created_at`
	var out domain.User
	err := r.pool.QueryRow(ctx, q, user.Role, user.Email, user.PhoneEncrypted, user.AuthProvider, user.ProviderSubject).Scan(
		&out.ID, &out.Role, &out.Email, &out.PhoneEncrypted, &out.AuthProvider, &out.ProviderSubject, &out.KYCCompleted, &out.CreatedAt)
	if err != nil {
		return nil, fmt.Errorf("find or create auth user: %w", err)
	}
	return &out, nil
}

func (r *PostgresRepository) FindByID(ctx context.Context, id string) (*domain.User, error) {
	const q = `SELECT id::text, role, COALESCE(email,''), COALESCE(phone_encrypted,''), auth_provider,
		COALESCE(provider_subject,''), is_kyc_completed, created_at FROM users WHERE id=$1`
	var out domain.User
	err := r.pool.QueryRow(ctx, q, id).Scan(&out.ID, &out.Role, &out.Email, &out.PhoneEncrypted, &out.AuthProvider, &out.ProviderSubject, &out.KYCCompleted, &out.CreatedAt)
	if err != nil {
		return nil, fmt.Errorf("find auth user: %w", err)
	}
	return &out, nil
}
