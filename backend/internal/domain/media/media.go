package media

import "context"

type R2UploadParams struct {
	UploadURL string `json:"upload_url"`
	ObjectKey string `json:"object_key"`
	ExpiresIn int    `json:"expires_in"`
}

type CloudinaryUploadParams struct {
	CloudName      string `json:"cloud_name"`
	APIKey         string `json:"api_key"`
	Timestamp      int64  `json:"timestamp"`
	Signature      string `json:"signature"`
	Folder         string `json:"folder"`
	PublicID       string `json:"public_id,omitempty"`
	ResourceType   string `json:"resource_type"`
	Transformation string `json:"eager"`
}

type Repository interface{}

type UseCase interface {
	PresignR2(ctx context.Context, merchantID, kind, filename, contentType string) (*R2UploadParams, error)
	SignCloudinaryVideo(ctx context.Context, merchantID, storeID string) (*CloudinaryUploadParams, error)
}
