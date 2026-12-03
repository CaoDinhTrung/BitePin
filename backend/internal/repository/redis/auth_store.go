package redisrepo

import (
	"context"
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"errors"
	"fmt"
	"time"

	"github.com/bitepin/backend/internal/domain"
	"github.com/redis/go-redis/v9"
)

type AuthStore struct {
	client *redis.Client
}

func NewAuthStore(client *redis.Client) *AuthStore {
	return &AuthStore{client: client}
}

func (s *AuthStore) IssueOTP(ctx context.Context, email, digest string, ttl, cooldown time.Duration) error {
	const script = `
		if redis.call("EXISTS", KEYS[2]) == 1 then
			return 0
		end
		redis.call("SET", KEYS[1], ARGV[1], "PX", ARGV[2])
		redis.call("SET", KEYS[2], "1", "PX", ARGV[3])
		return 1`

	result, err := redis.NewScript(script).Run(ctx, s.client, []string{
		otpKey(email),
		otpCooldownKey(email),
	}, digest, ttl.Milliseconds(), cooldown.Milliseconds()).Int()
	if err != nil {
		return err
	}
	if result == 0 {
		return domain.ErrOTPCooldown
	}
	return nil
}

func (s *AuthStore) ConsumeOTP(ctx context.Context, email, digest string) (bool, error) {
	const script = `
		local value = redis.call("GET", KEYS[1])
		if not value or value ~= ARGV[1] then
			return 0
		end
		redis.call("DEL", KEYS[1], KEYS[2])
		return 1`

	result, err := redis.NewScript(script).Run(ctx, s.client, []string{
		otpKey(email),
		otpCooldownKey(email),
	}, digest).Int()
	return result == 1, err
}

func (s *AuthStore) ClearOTP(ctx context.Context, email string) error {
	return s.client.Del(ctx, otpKey(email), otpCooldownKey(email)).Err()
}

func (s *AuthStore) CreateRefreshSession(ctx context.Context, tokenHash string, session domain.RefreshSession, ttl time.Duration) error {
	encoded, err := json.Marshal(session)
	if err != nil {
		return fmt.Errorf("encode refresh session: %w", err)
	}
	return s.client.Set(ctx, refreshKey(tokenHash), encoded, ttl).Err()
}

func (s *AuthStore) GetRefreshSession(ctx context.Context, tokenHash string) (*domain.RefreshSession, error) {
	encoded, err := s.client.Get(ctx, refreshKey(tokenHash)).Bytes()
	if errors.Is(err, redis.Nil) {
		return nil, domain.ErrInvalidRefresh
	}
	if err != nil {
		return nil, err
	}

	session := &domain.RefreshSession{}
	if err := json.Unmarshal(encoded, session); err != nil {
		return nil, fmt.Errorf("decode refresh session: %w", err)
	}
	return session, nil
}

func (s *AuthStore) RotateRefreshSession(ctx context.Context, oldHash, newHash string) (bool, error) {
	const script = `
		local value = redis.call("GET", KEYS[1])
		if not value then
			return 0
		end
		local ttl = redis.call("PTTL", KEYS[1])
		if ttl <= 0 then
			redis.call("DEL", KEYS[1])
			return 0
		end
		redis.call("DEL", KEYS[1])
		redis.call("SET", KEYS[2], value, "PX", ttl)
		return 1`

	result, err := redis.NewScript(script).Run(ctx, s.client, []string{
		refreshKey(oldHash),
		refreshKey(newHash),
	}).Int()
	return result == 1, err
}

func (s *AuthStore) DeleteRefreshSession(ctx context.Context, tokenHash string) error {
	return s.client.Del(ctx, refreshKey(tokenHash)).Err()
}

func otpKey(email string) string {
	return "bitepin:auth:otp:" + hashKeyPart(email)
}

func otpCooldownKey(email string) string {
	return "bitepin:auth:otp-cooldown:" + hashKeyPart(email)
}

func refreshKey(tokenHash string) string {
	return "bitepin:auth:refresh:" + tokenHash
}

func hashKeyPart(value string) string {
	sum := sha256.Sum256([]byte(value))
	return hex.EncodeToString(sum[:])
}
