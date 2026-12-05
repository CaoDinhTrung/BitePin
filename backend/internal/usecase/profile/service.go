package profile

import (
	"context"
	"errors"
	"github.com/bitepin/backend/internal/domain"
	"net/url"
	"strings"
	"unicode/utf8"
)

var ErrInvalidProfile = errors.New("invalid profile")

type Service struct{ repo domain.ProfileRepository }

func New(r domain.ProfileRepository) *Service { return &Service{repo: r} }
func (s *Service) Get(ctx context.Context, id string) (*domain.Profile, error) {
	return s.repo.GetProfile(ctx, id)
}
func (s *Service) Update(ctx context.Context, id string, u domain.ProfileUpdate) (*domain.Profile, error) {
	if id == "" || (u.FullName == nil && u.AvatarURL == nil && u.CoverURL == nil) {
		return nil, ErrInvalidProfile
	}
	if u.FullName != nil {
		v := strings.TrimSpace(*u.FullName)
		u.FullName = &v
		if v == "" || utf8.RuneCountInString(v) > 120 {
			return nil, ErrInvalidProfile
		}
	}
	for _, v := range []*string{u.AvatarURL, u.CoverURL} {
		if v != nil && *v != "" {
			p, e := url.ParseRequestURI(*v)
			if e != nil || (p.Scheme != "https" && p.Scheme != "http") || p.Host == "" {
				return nil, ErrInvalidProfile
			}
		}
	}
	return s.repo.UpdateProfile(ctx, id, u)
}
func (s *Service) Badges(ctx context.Context, id string) ([]domain.Badge, error) {
	return s.repo.ListBadges(ctx, id)
}
