package discovery

import (
	"context"
	"errors"
	"net/url"
	"regexp"
	"strings"
	"unicode/utf8"

	"github.com/bitepin/backend/internal/domain"
)

var ErrInvalidPost = errors.New("invalid discovery post")
var uuidPattern = regexp.MustCompile(`^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$`)

type Service struct{ repo domain.DiscoveryRepository }

func New(repo domain.DiscoveryRepository) *Service { return &Service{repo: repo} }
func (s *Service) Create(ctx context.Context, userID string, p domain.DiscoveryPost) (*domain.DiscoveryPost, error) {
	p.Content = strings.TrimSpace(p.Content)
	p.MediaType = strings.ToUpper(strings.TrimSpace(p.MediaType))
	if userID == "" || !uuidPattern.MatchString(p.StoreID) || p.Content == "" || utf8.RuneCountInString(p.Content) > 2000 || p.Rating < 1 || p.Rating > 5 || !((p.MediaType == "IMAGE") || (p.MediaType == "VIDEO")) || len(p.MediaURLs) == 0 || len(p.MediaURLs) > 10 {
		return nil, ErrInvalidPost
	}
	for _, raw := range p.MediaURLs {
		u, e := url.ParseRequestURI(raw)
		if e != nil || (u.Scheme != "https" && u.Scheme != "http") || u.Host == "" {
			return nil, ErrInvalidPost
		}
	}
	return s.repo.CreatePost(ctx, userID, p)
}
func (s *Service) List(ctx context.Context, q domain.DiscoveryQuery) (domain.DiscoveryPage, error) {
	if q.Limit < 1 || q.Limit > 50 || (q.Category != "" && !q.Category.IsValid()) || (q.StoreID != "" && !uuidPattern.MatchString(q.StoreID)) {
		return domain.DiscoveryPage{}, ErrInvalidPost
	}
	return s.repo.ListPosts(ctx, q)
}
