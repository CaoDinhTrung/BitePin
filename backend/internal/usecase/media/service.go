package media

import (
	"context"
	"errors"
	"fmt"
	"io"
	"path"
	"strings"
	"time"

	"github.com/bitepin/backend/internal/infrastructure/storage/cloudinary"
	"github.com/bitepin/backend/internal/infrastructure/storage/r2"
)

const MaxImageBytes int64 = 10 << 20

var ErrInvalidImage = errors.New("invalid image upload")

type Service struct {
	images *r2.Client
	videos *cloudinary.Client
	folder string
}

func New(images *r2.Client, videos *cloudinary.Client, folder string) *Service {
	return &Service{images: images, videos: videos, folder: folder}
}
func (s *Service) UploadImage(ctx context.Context, ownerID, purpose, contentType string, body io.Reader, size int64) (string, error) {
	contentType = strings.ToLower(strings.TrimSpace(contentType))
	ext := map[string]string{"image/jpeg": "jpg", "image/png": "png", "image/webp": "webp"}[contentType]
	if ext == "" || size < 1 || size > MaxImageBytes || ownerID == "" || (purpose != "avatar" && purpose != "cover" && purpose != "discovery") {
		return "", ErrInvalidImage
	}
	key := path.Join("users", ownerID, purpose, fmt.Sprintf("%d.%s", time.Now().UnixNano(), ext))
	if err := s.images.Upload(ctx, key, contentType, body, size); err != nil {
		return "", err
	}
	return s.images.PublicURL(key), nil
}
func (s *Service) SignVideo(ownerID string) (any, error) {
	if ownerID == "" {
		return nil, ErrInvalidImage
	}
	return s.videos.SignVideo(s.folder, fmt.Sprintf("%s-%d", ownerID, time.Now().UnixNano()))
}
