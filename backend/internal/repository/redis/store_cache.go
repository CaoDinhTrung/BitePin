package redisrepo

import (
	"context"
	"crypto/rand"
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"time"

	"github.com/bitepin/backend/internal/domain"
	"github.com/redis/go-redis/v9"
)

const (
	storeCacheVersionKey = "bitepin:stores:geo:version"
	storeCacheTTL        = time.Minute
)

type StoreCache struct {
	client *redis.Client
}

func NewStoreCache(client *redis.Client) *StoreCache {
	return &StoreCache{client: client}
}

func newStoreCacheVersion() (string, error) {
	var token [16]byte
	if _, err := rand.Read(token[:]); err != nil {
		return "", err
	}
	return hex.EncodeToString(token[:]), nil
}

func storeCacheKey(query domain.StoreSearch, version string) (string, error) {
	data, err := json.Marshal(query)
	if err != nil {
		return "", err
	}
	hash := sha256.Sum256(data)
	return "bitepin:stores:geo:" + version + ":" + hex.EncodeToString(hash[:]), nil
}

func (c *StoreCache) Get(ctx context.Context, query domain.StoreSearch) (domain.StoreSearchResult, string, bool, error) {
	ctx, cancel := context.WithTimeout(ctx, 2*time.Second)
	defer cancel()
	version, err := c.client.Get(ctx, storeCacheVersionKey).Result()
	if err == redis.Nil {
		token, tokenErr := newStoreCacheVersion()
		if tokenErr != nil {
			return domain.StoreSearchResult{}, "", false, tokenErr
		}
		if err = c.client.SetNX(ctx, storeCacheVersionKey, token, 0).Err(); err != nil {
			return domain.StoreSearchResult{}, "", false, err
		}
		version, err = c.client.Get(ctx, storeCacheVersionKey).Result()
	}
	if err != nil {
		return domain.StoreSearchResult{}, "", false, err
	}
	key, err := storeCacheKey(query, version)
	if err != nil {
		return domain.StoreSearchResult{}, "", false, err
	}
	data, err := c.client.Get(ctx, key).Bytes()
	if err == redis.Nil {
		return domain.StoreSearchResult{}, version, false, nil
	}
	if err != nil {
		return domain.StoreSearchResult{}, "", false, err
	}
	var result domain.StoreSearchResult
	if err := json.Unmarshal(data, &result); err != nil {
		return domain.StoreSearchResult{}, version, false, err
	}
	return result, version, true, nil
}

func (c *StoreCache) Put(ctx context.Context, query domain.StoreSearch, version string, result domain.StoreSearchResult) error {
	ctx, cancel := context.WithTimeout(ctx, 2*time.Second)
	defer cancel()
	key, err := storeCacheKey(query, version)
	if err != nil {
		return err
	}
	data, err := json.Marshal(result)
	if err != nil {
		return err
	}
	return c.client.Set(ctx, key, data, storeCacheTTL).Err()
}

func (c *StoreCache) Invalidate(ctx context.Context) error {
	version, err := newStoreCacheVersion()
	if err != nil {
		return err
	}
	return c.client.Set(ctx, storeCacheVersionKey, version, 0).Err()
}