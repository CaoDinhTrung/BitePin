package domain

import "context"

type DiscoveryPost struct {
	ID        string        `json:"id"`
	AuthorID  string        `json:"author_id"`
	StoreID   string        `json:"store_id"`
	StoreName string        `json:"store_name"`
	Category  StoreCategory `json:"category"`
	Content   string        `json:"content"`
	MediaType string        `json:"media_type"`
	MediaURLs []string      `json:"media_urls"`
	Rating    int           `json:"rating"`
	CreatedAt string        `json:"created_at"`
}
type DiscoveryQuery struct {
	Cursor   string
	Limit    int
	Category StoreCategory
	StoreID  string
}
type DiscoveryPage struct {
	Posts      []DiscoveryPost `json:"posts"`
	NextCursor string          `json:"next_cursor,omitempty"`
}
type DiscoveryRepository interface {
	CreatePost(context.Context, string, DiscoveryPost) (*DiscoveryPost, error)
	ListPosts(context.Context, DiscoveryQuery) (DiscoveryPage, error)
}
