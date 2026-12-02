package storage

import (
	"context"
	"crypto/sha1"
	"fmt"
	"net/url"
	"sort"
	"strconv"
	"strings"
	"time"

	"github.com/aws/aws-sdk-go-v2/aws"
	"github.com/aws/aws-sdk-go-v2/credentials"
	"github.com/aws/aws-sdk-go-v2/service/s3"
)

type R2Config struct {
	AccountID, AccessKeyID, SecretAccessKey, Bucket, PublicBaseURL string
}

type R2Store struct {
	client                *s3.Client
	bucket, publicBaseURL string
}

func NewR2(cfg R2Config) (*R2Store, error) {
	if cfg.AccountID == "" || cfg.AccessKeyID == "" || cfg.SecretAccessKey == "" || cfg.Bucket == "" {
		return nil, fmt.Errorf("R2 configuration is incomplete")
	}
	endpoint := fmt.Sprintf("https://%s.r2.cloudflarestorage.com", cfg.AccountID)
	client := s3.New(s3.Options{
		BaseEndpoint: aws.String(endpoint),
		Region:       "auto",
		Credentials:  aws.NewCredentialsCache(credentials.NewStaticCredentialsProvider(cfg.AccessKeyID, cfg.SecretAccessKey, "")),
		UsePathStyle: true,
	})
	return &R2Store{client: client, bucket: cfg.Bucket, publicBaseURL: strings.TrimRight(cfg.PublicBaseURL, "/")}, nil
}

func (r *R2Store) PresignPut(ctx context.Context, key, contentType string, ttl time.Duration) (string, error) {
	input := &s3.PutObjectInput{Bucket: aws.String(r.bucket), Key: aws.String(key), ContentType: aws.String(contentType)}
	presigner := s3.NewPresignClient(r.client)
	req, err := presigner.PresignPutObject(ctx, input, s3.WithPresignExpires(ttl))
	if err != nil {
		return "", err
	}
	return req.URL, nil
}

func (r *R2Store) PublicURL(key string) string {
	if r.publicBaseURL == "" {
		return ""
	}
	return r.publicBaseURL + "/" + strings.TrimPrefix(key, "/")
}

type CloudinaryParams struct {
	CloudName, APIKey, Signature, Folder, PublicID, ResourceType, Transformation string
	Timestamp                                                                    int64
}

type CloudinarySigner struct{ cloudName, apiKey, apiSecret string }

func NewCloudinary(cloudName, apiKey, apiSecret string) (*CloudinarySigner, error) {
	if cloudName == "" || apiKey == "" || apiSecret == "" {
		return nil, fmt.Errorf("Cloudinary configuration is incomplete")
	}
	return &CloudinarySigner{cloudName: cloudName, apiKey: apiKey, apiSecret: apiSecret}, nil
}

func (c *CloudinarySigner) SignVideo(folder, publicID string) (*CloudinaryParams, error) {
	timestamp := time.Now().Unix()
	params := url.Values{}
	params.Set("timestamp", strconv.FormatInt(timestamp, 10))
	params.Set("folder", folder)
	params.Set("public_id", publicID)
	params.Set("eager", "c_limit,h_720,q_auto")
	params.Set("eager_async", "true")
	params.Set("resource_type", "video")
	params.Set("max_duration", "60")

	keys := make([]string, 0, len(params))
	for key := range params {
		if key != "resource_type" {
			keys = append(keys, key)
		}
	}
	sort.Strings(keys)
	parts := make([]string, 0, len(keys))
	for _, key := range keys {
		parts = append(parts, key+"="+params.Get(key))
	}
	base := strings.Join(parts, "&") + c.apiSecret
	digest := fmt.Sprintf("%x", sha1.Sum([]byte(base)))
	return &CloudinaryParams{
		CloudName: c.cloudName, APIKey: c.apiKey, Timestamp: timestamp,
		Signature: digest, Folder: folder, PublicID: publicID, ResourceType: "video", Transformation: "c_limit,h_720,q_auto",
	}, nil
}
