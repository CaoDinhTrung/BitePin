package media

import (
	"context"
	"fmt"
	"path/filepath"
	"strings"
	"time"

	domain "github.com/bitepin/backend/internal/domain/media"
	"github.com/bitepin/backend/pkg/apperror"
	"github.com/bitepin/backend/pkg/storage"
)

type R2Signer interface {
	PresignPut(ctx context.Context, key, contentType string, ttl time.Duration) (string, error)
	PublicURL(key string) string
}
type CloudSigner interface {
	SignVideo(folder, publicID string) (*storage.CloudinaryParams, error)
}

type Service struct {
	r2    R2Signer
	cloud CloudSigner
}

func NewService(r2 R2Signer, cloud CloudSigner) *Service { return &Service{r2: r2, cloud: cloud} }

func safeName(name string) string {
	name = filepath.Base(name)
	name = strings.Map(func(r rune) rune {
		if r == '/' || r == '\\' {
			return '-'
		}
		return r
	}, name)
	return name
}

func (s *Service) PresignR2(ctx context.Context, merchantID, kind, filename, contentType string) (*domain.R2UploadParams, error) {
	if merchantID == "" {
		return nil, apperror.NewUnauthorized("Authentication required", nil)
	}
	allowedKind := map[string]bool{"store": true, "menu": true, "certificate": true}
	if !allowedKind[kind] {
		return nil, apperror.NewBadRequest("Invalid media kind", nil)
	}
	if contentType == "" {
		return nil, apperror.NewBadRequest("Content type is required", nil)
	}
	key := fmt.Sprintf("merchants/%s/%s/%d-%s", merchantID, kind, time.Now().UnixNano(), safeName(filename))
	ttl := 15 * time.Minute
	url, err := s.r2.PresignPut(ctx, key, contentType, ttl)
	if err != nil {
		return nil, apperror.NewInternal("Could not create R2 upload URL", err)
	}
	return &domain.R2UploadParams{UploadURL: url, ObjectKey: key, ExpiresIn: int(ttl.Seconds())}, nil
}

func (s *Service) SignCloudinaryVideo(ctx context.Context, merchantID, storeID string) (*domain.CloudinaryUploadParams, error) {
	if merchantID == "" {
		return nil, apperror.NewUnauthorized("Authentication required", nil)
	}
	if storeID == "" {
		return nil, apperror.NewBadRequest("Store ID is required", nil)
	}
	p, err := s.cloud.SignVideo("bitepin/stores", fmt.Sprintf("%s-%d", storeID, time.Now().Unix()))
	if err != nil {
		return nil, apperror.NewInternal("Could not sign Cloudinary upload", err)
	}
	return &domain.CloudinaryUploadParams{CloudName: p.CloudName, APIKey: p.APIKey, Timestamp: p.Timestamp, Signature: p.Signature, Folder: p.Folder, PublicID: p.PublicID, ResourceType: p.ResourceType, Transformation: p.Transformation}, nil
}

var _ domain.UseCase = (*Service)(nil)
