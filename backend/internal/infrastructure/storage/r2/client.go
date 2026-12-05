package r2

import (
	"context"
	"io"
	"time"

	"github.com/bitepin/backend/pkg/storage"
)

type Client struct{ store *storage.R2Store }

func New(cfg storage.R2Config) (*Client, error) {
	s, err := storage.NewR2(cfg)
	if err != nil {
		return nil, err
	}
	return &Client{store: s}, nil
}
func (c *Client) Upload(ctx context.Context, key, contentType string, body io.Reader, size int64) error {
	return c.store.Upload(ctx, key, contentType, body, size)
}
func (c *Client) PresignPut(ctx context.Context, key, contentType string, ttl time.Duration) (string, error) {
	return c.store.PresignPut(ctx, key, contentType, ttl)
}
func (c *Client) PublicURL(key string) string { return c.store.PublicURL(key) }
