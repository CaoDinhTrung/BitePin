package cloudinary

import "github.com/bitepin/backend/pkg/storage"

type Client struct{ signer *storage.CloudinarySigner }

func New(cloudName, apiKey, apiSecret string) (*Client, error) {
	s, err := storage.NewCloudinary(cloudName, apiKey, apiSecret)
	if err != nil {
		return nil, err
	}
	return &Client{signer: s}, nil
}
func (c *Client) SignVideo(folder, publicID string) (*storage.CloudinaryParams, error) {
	return c.signer.SignVideo(folder, publicID)
}
