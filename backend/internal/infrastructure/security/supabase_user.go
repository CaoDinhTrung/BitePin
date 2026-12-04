package security

import (
	"context"
	"encoding/json"
	"fmt"
	"io"
	"net/http"
	"net/url"
	"strings"
	"time"

	"github.com/bitepin/backend/internal/domain"
)

type SupabaseUserClient struct {
	projectURL string
	apiKey     string
	client     *http.Client
}

type supabaseUserResponse struct {
	ID             string `json:"id"`
	Email          string `json:"email"`
	EmailConfirmed string `json:"email_confirmed_at"`
	UserMetadata   struct {
		FullName      string `json:"full_name"`
		Name          string `json:"name"`
		RequestedRole string `json:"requested_role"`
	} `json:"user_metadata"`
}

func NewSupabaseUserClient(projectURL, publishableKey string) (*SupabaseUserClient, error) {
	projectURL = strings.TrimRight(strings.TrimSpace(projectURL), "/")
	parsed, err := url.Parse(projectURL)
	if err != nil || parsed.Scheme != "https" || parsed.Host == "" {
		return nil, fmt.Errorf("Supabase URL must be an HTTPS URL")
	}
	if strings.TrimSpace(publishableKey) == "" {
		return nil, fmt.Errorf("Supabase publishable key is required")
	}
	return &SupabaseUserClient{
		projectURL: projectURL,
		apiKey:     publishableKey,
		client:     &http.Client{Timeout: 5 * time.Second},
	}, nil
}

func (c *SupabaseUserClient) GetUser(ctx context.Context, accessToken string) (*domain.SupabaseUserInfo, error) {
	request, err := http.NewRequestWithContext(ctx, http.MethodGet, c.projectURL+"/auth/v1/user", nil)
	if err != nil {
		return nil, fmt.Errorf("create Supabase user request")
	}
	request.Header.Set("Authorization", "Bearer "+accessToken)
	request.Header.Set("apikey", c.apiKey)
	response, err := c.client.Do(request)
	if err != nil {
		return nil, fmt.Errorf("Supabase Auth is unavailable")
	}
	defer response.Body.Close()
	if response.StatusCode != http.StatusOK {
		return nil, fmt.Errorf("Supabase Auth rejected user session")
	}
	var result supabaseUserResponse
	if err := json.NewDecoder(io.LimitReader(response.Body, 1<<20)).Decode(&result); err != nil {
		return nil, fmt.Errorf("Supabase Auth returned an invalid user response")
	}
	name := strings.TrimSpace(result.UserMetadata.FullName)
	if name == "" {
		name = strings.TrimSpace(result.UserMetadata.Name)
	}
	return &domain.SupabaseUserInfo{
		UserID:         result.ID,
		Email:          strings.TrimSpace(result.Email),
		FullName:       name,
		RequestedRole:  strings.TrimSpace(result.UserMetadata.RequestedRole),
		EmailConfirmed: strings.TrimSpace(result.EmailConfirmed) != "",
	}, nil
}
