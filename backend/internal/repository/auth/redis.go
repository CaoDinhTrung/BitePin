package auth

import (
	"context"
	"crypto/rand"
	"encoding/hex"
	"fmt"
	"time"

	"github.com/redis/go-redis/v9"
)

type RedisRepository struct{ client *redis.Client }

func NewRedisRepository(client *redis.Client) *RedisRepository {
	return &RedisRepository{client: client}
}

func (r *RedisRepository) CheckRateLimit(ctx context.Context, key string, limit int, window time.Duration) (bool, error) {
	pipe := r.client.TxPipeline()
	count := pipe.Incr(ctx, key)
	pipe.Expire(ctx, key, window)
	if _, err := pipe.Exec(ctx); err != nil {
		return false, err
	}
	n, err := count.Result()
	if err != nil {
		return false, err
	}
	return n <= int64(limit), nil
}

func (r *RedisRepository) StoreOTP(ctx context.Context, phone, code string, ttl time.Duration) error {
	return r.client.Set(ctx, "otp:"+phone, code, ttl).Err()
}

func (r *RedisRepository) VerifyOTP(ctx context.Context, phone, code string) (bool, error) {
	stored, err := r.client.Get(ctx, "otp:"+phone).Result()
	if err == redis.Nil {
		return false, nil
	}
	if err != nil {
		return false, err
	}
	if stored != code {
		return false, nil
	}
	return true, r.client.Del(ctx, "otp:"+phone).Err()
}

func (r *RedisRepository) StoreRefreshToken(ctx context.Context, familyID, tokenID, userID string, ttl time.Duration) error {
	return r.client.Set(ctx, "refresh:"+familyID+":"+tokenID, userID, ttl).Err()
}

func (r *RedisRepository) RotateRefreshToken(ctx context.Context, familyID, oldTokenID, newTokenID, userID string, ttl time.Duration) error {
	oldKey := "refresh:" + familyID + ":" + oldTokenID
	stored, err := r.client.Get(ctx, oldKey).Result()
	if err == redis.Nil {
		return fmt.Errorf("refresh token not found")
	}
	if err != nil {
		return err
	}
	if stored != userID {
		return fmt.Errorf("refresh token user mismatch")
	}
	pipe := r.client.TxPipeline()
	pipe.Del(ctx, oldKey)
	pipe.Set(ctx, "refresh:"+familyID+":"+newTokenID, userID, ttl)
	_, err = pipe.Exec(ctx)
	return err
}

func (r *RedisRepository) RevokeRefreshToken(ctx context.Context, familyID string) error {
	var cursor uint64
	for {
		keys, next, err := r.client.Scan(ctx, cursor, "refresh:"+familyID+":*", 100).Result()
		if err != nil {
			return err
		}
		if len(keys) > 0 {
			if err := r.client.Del(ctx, keys...).Err(); err != nil {
				return err
			}
		}
		cursor = next
		if cursor == 0 {
			break
		}
	}
	return nil
}

func (r *RedisRepository) LookupRefreshToken(ctx context.Context, familyID, tokenID string) (string, error) {
	return r.client.Get(ctx, "refresh:"+familyID+":"+tokenID).Result()
}

func RandomToken(n int) (string, error) {
	b := make([]byte, n)
	if _, err := rand.Read(b); err != nil {
		return "", err
	}
	return hex.EncodeToString(b), nil
}
