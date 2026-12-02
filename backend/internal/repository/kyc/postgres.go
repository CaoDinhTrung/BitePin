package kyc

import (
	"context"
	"fmt"

	domain "github.com/bitepin/backend/internal/domain/kyc"
	"github.com/jackc/pgx/v5/pgxpool"
)

type PostgresRepository struct{ pool *pgxpool.Pool }

func NewPostgresRepository(pool *pgxpool.Pool) *PostgresRepository {
	return &PostgresRepository{pool: pool}
}

func (r *PostgresRepository) Submit(ctx context.Context, profile *domain.MerchantProfile) error {
	tx, err := r.pool.Begin(ctx)
	if err != nil {
		return fmt.Errorf("begin kyc transaction: %w", err)
	}
	defer func() { _ = tx.Rollback(ctx) }()

	const profileSQL = `INSERT INTO merchant_profiles
		(user_id, full_name, gender, birth_year, permanent_address_encrypted)
		VALUES ($1::uuid, $2, $3, $4, $5)
		ON CONFLICT (user_id) DO UPDATE SET full_name=EXCLUDED.full_name,
			gender=EXCLUDED.gender, birth_year=EXCLUDED.birth_year,
			permanent_address_encrypted=EXCLUDED.permanent_address_encrypted`
	if _, err := tx.Exec(ctx, profileSQL, profile.UserID, profile.FullName, profile.Gender, profile.BirthYear, profile.PermanentAddressEncrypted); err != nil {
		return fmt.Errorf("upsert merchant profile: %w", err)
	}
	const userSQL = `UPDATE users SET phone_encrypted=$2, is_kyc_completed=true WHERE id=$1::uuid AND role='merchant'`
	if _, err := tx.Exec(ctx, userSQL, profile.UserID, profile.PhoneEncrypted); err != nil {
		return fmt.Errorf("complete merchant kyc: %w", err)
	}
	return tx.Commit(ctx)
}
