package security

import (
	"bytes"
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"log"
	"net"
	"net/http"
	"net/url"
	"strings"
	"time"

	"github.com/bitepin/backend/internal/domain"
)

type SupabaseUserClient struct {
	projectURL  string
	apiKey      string
	redirectURL string
	client      *http.Client
}

type supabaseUserResponse struct {
	ID             string `json:"id"`
	Email          string `json:"email"`
	EmailConfirmed string `json:"email_confirmed_at"`
	ConfirmedAt    string `json:"confirmed_at"`
	UserMetadata   struct {
		FullName      string `json:"full_name"`
		Name          string `json:"name"`
		RequestedRole string `json:"requested_role"`
	} `json:"user_metadata"`
}

func NewSupabaseUserClient(projectURL, publishableKey, redirectURL string) (*SupabaseUserClient, error) {
	projectURL = strings.TrimRight(strings.TrimSpace(projectURL), "/")
	parsed, err := url.Parse(projectURL)
	if err != nil || parsed.Scheme != "https" || parsed.Host == "" {
		return nil, fmt.Errorf("Supabase URL must be an HTTPS URL")
	}
	if strings.TrimSpace(publishableKey) == "" {
		return nil, fmt.Errorf("Supabase publishable key is required")
	}
	redirectURL = strings.TrimSpace(redirectURL)
	if redirectURL != "" {
		redirect, err := url.Parse(redirectURL)
		localHTTP := err == nil && redirect.Scheme == "http" && (redirect.Hostname() == "localhost" || redirect.Hostname() == "127.0.0.1")
		appDeepLink := err == nil && redirect.Scheme == "com.bitepin.bitepinmobile" && redirect.Host != ""
		secureWebURL := err == nil && redirect.Scheme == "https" && redirect.Host != ""
		if !localHTTP && !appDeepLink && !secureWebURL {
			return nil, fmt.Errorf("Supabase Auth redirect URL is invalid")
		}
	}
	return &SupabaseUserClient{
		projectURL:  projectURL,
		apiKey:      publishableKey,
		redirectURL: redirectURL,
		client:      &http.Client{Timeout: 10 * time.Second},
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
		if response.StatusCode == http.StatusUnauthorized || response.StatusCode == http.StatusForbidden {
			return nil, domain.ErrInvalidAccessToken
		}
		return nil, mapSupabaseAuthError("user", response)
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
		EmailConfirmed: strings.TrimSpace(result.EmailConfirmed) != "" || strings.TrimSpace(result.ConfirmedAt) != "",
	}, nil
}

type supabaseAuthResponse struct {
	AccessToken  string               `json:"access_token"`
	RefreshToken string               `json:"refresh_token"`
	ExpiresIn    int64                `json:"expires_in"`
	TokenType    string               `json:"token_type"`
	ID           string               `json:"id"`
	User         supabaseUserResponse `json:"user"`
}

type supabaseAuthErrorResponse struct {
	Code             string `json:"code"`
	Msg              string `json:"msg"`
	Message          string `json:"message"`
	Error            string `json:"error"`
	ErrorDescription string `json:"error_description"`
}

func (c *SupabaseUserClient) SignUp(ctx context.Context, email, password, fullName string) (*domain.SupabaseSignupResult, error) {
	if c.redirectURL == "" {
		return nil, domain.ErrAuthConfiguration
	}
	body := map[string]interface{}{
		"email":    email,
		"password": password,
		"data": map[string]string{
			"full_name": fullName,
		},
	}
	result, err := c.authRequest(ctx, http.MethodPost, "/auth/v1/signup", c.redirectQuery(), "", body, "signup")
	if err != nil {
		return nil, err
	}
	userID := strings.TrimSpace(result.User.ID)
	if userID == "" {
		userID = strings.TrimSpace(result.ID)
	}
	return &domain.SupabaseSignupResult{
		UserID:  userID,
		Session: result.session(),
	}, nil
}

func (c *SupabaseUserClient) SignIn(ctx context.Context, email, password string) (*domain.SupabaseAuthSession, error) {
	result, err := c.authRequest(ctx, http.MethodPost, "/auth/v1/token", url.Values{"grant_type": []string{"password"}}, "", map[string]string{
		"email": email, "password": password,
	}, "password")
	if err != nil {
		return nil, err
	}
	return result.session(), nil
}

func (c *SupabaseUserClient) VerifyEmail(ctx context.Context, tokenHash string) (*domain.SupabaseAuthSession, error) {
	result, err := c.authRequest(ctx, http.MethodPost, "/auth/v1/verify", c.redirectQuery(), "", map[string]string{
		"token_hash": tokenHash,
		"type":       "email",
	}, "verify")
	if err != nil {
		return nil, err
	}
	return result.session(), nil
}

func (c *SupabaseUserClient) ResendConfirmation(ctx context.Context, email string) error {
	if c.redirectURL == "" {
		return domain.ErrAuthConfiguration
	}
	_, err := c.authRequest(ctx, http.MethodPost, "/auth/v1/resend", c.redirectQuery(), "", map[string]string{
		"email": email,
		"type":  "signup",
	}, "resend")
	return err
}

func (c *SupabaseUserClient) redirectQuery() url.Values {
	query := make(url.Values)
	if c.redirectURL != "" {
		query.Set("redirect_to", c.redirectURL)
	}
	return query
}

func (c *SupabaseUserClient) RefreshSession(ctx context.Context, refreshToken string) (*domain.SupabaseAuthSession, error) {
	result, err := c.authRequest(ctx, http.MethodPost, "/auth/v1/token", url.Values{"grant_type": []string{"refresh_token"}}, "", map[string]string{
		"refresh_token": refreshToken,
	}, "refresh")
	if err != nil {
		return nil, err
	}
	return result.session(), nil
}

func (c *SupabaseUserClient) SignOut(ctx context.Context, accessToken string) error {
	_, err := c.authRequest(ctx, http.MethodPost, "/auth/v1/logout", url.Values{"scope": []string{"local"}}, accessToken, nil, "logout")
	return err
}

func (c *SupabaseUserClient) authRequest(ctx context.Context, method, path string, query url.Values, accessToken string, body interface{}, operation string) (*supabaseAuthResponse, error) {
	var payload io.Reader
	if body != nil {
		encoded, err := json.Marshal(body)
		if err != nil {
			log.Printf("supabase auth request failed: operation=%s stage=encode error_type=%T", operation, err)
			return nil, domain.ErrAuthProviderDown
		}
		payload = bytes.NewReader(encoded)
	}
	endpoint := c.projectURL + path
	if len(query) > 0 {
		endpoint += "?" + query.Encode()
	}
	request, err := http.NewRequestWithContext(ctx, method, endpoint, payload)
	if err != nil {
		log.Printf("supabase auth request failed: operation=%s stage=build_request error_type=%T", operation, err)
		return nil, domain.ErrAuthProviderDown
	}
	request.Header.Set("apikey", c.apiKey)
	request.Header.Set("Accept", "application/json")
	if body != nil {
		request.Header.Set("Content-Type", "application/json")
	}
	if accessToken != "" {
		request.Header.Set("Authorization", "Bearer "+accessToken)
	} else {
		request.Header.Set("Authorization", "Bearer "+c.apiKey)
	}
	response, err := c.client.Do(request)
	if err != nil {
		var networkError net.Error
		timedOut := errors.As(err, &networkError) && networkError.Timeout()
		log.Printf("supabase auth request failed: operation=%s stage=transport error_type=%T timeout=%t", operation, err, timedOut)
		return nil, domain.ErrAuthProviderDown
	}
	defer response.Body.Close()
	if response.StatusCode < http.StatusOK || response.StatusCode >= http.StatusMultipleChoices {
		log.Printf("supabase auth request failed: operation=%s stage=provider_response status=%d", operation, response.StatusCode)
		return nil, mapSupabaseAuthError(operation, response)
	}
	if response.StatusCode == http.StatusNoContent {
		return &supabaseAuthResponse{}, nil
	}
	var result supabaseAuthResponse
	if err := json.NewDecoder(io.LimitReader(response.Body, 1<<20)).Decode(&result); err != nil {
		log.Printf("supabase auth request failed: operation=%s stage=decode_response error_type=%T", operation, err)
		return nil, domain.ErrAuthProviderDown
	}
	return &result, nil
}

func (r *supabaseAuthResponse) session() *domain.SupabaseAuthSession {
	if r == nil || (r.AccessToken == "" && r.RefreshToken == "") {
		return nil
	}
	return &domain.SupabaseAuthSession{
		AccessToken:  r.AccessToken,
		RefreshToken: r.RefreshToken,
		ExpiresIn:    r.ExpiresIn,
		TokenType:    r.TokenType,
	}
}

func mapSupabaseAuthError(operation string, response *http.Response) error {
	var providerError supabaseAuthErrorResponse
	_ = json.NewDecoder(io.LimitReader(response.Body, 1<<20)).Decode(&providerError)
	code := strings.ToLower(strings.TrimSpace(providerError.Code + " " + providerError.Error))
	message := strings.ToLower(strings.TrimSpace(providerError.Msg + " " + providerError.Message + " " + providerError.ErrorDescription))
	if response.StatusCode == http.StatusTooManyRequests || strings.Contains(code, "rate_limit") || strings.Contains(code, "over_email_send_rate_limit") {
		return domain.ErrAuthRateLimited
	}
	if strings.Contains(code, "email_exists") || strings.Contains(code, "user_already_exists") || strings.Contains(message, "already registered") {
		return domain.ErrEmailAlreadyExists
	}
	if operation == "user" && response.StatusCode == http.StatusUnauthorized {
		return domain.ErrInvalidAccessToken
	}
	if operation == "resend" && (strings.Contains(code, "user_not_found") || strings.Contains(message, "user not found") || response.StatusCode == http.StatusNotFound) {
		return domain.ErrEmailNotVerified
	}
	if operation == "password" {
		if strings.Contains(code, "email_not_confirmed") || strings.Contains(message, "email not confirmed") {
			return domain.ErrEmailNotVerified
		}
		if strings.Contains(code, "invalid_credentials") || strings.Contains(code, "invalid_grant") || strings.Contains(message, "invalid login credentials") {
			return domain.ErrInvalidCredentials
		}
	}
	if operation == "refresh" {
		if strings.Contains(code, "invalid_grant") || strings.Contains(code, "refresh_token_not_found") || strings.Contains(message, "invalid refresh token") {
			return domain.ErrInvalidRefreshToken
		}
	}
	if operation == "verify" {
		if strings.Contains(code, "otp_expired") || strings.Contains(code, "otp_disabled") || strings.Contains(code, "token_expired") || strings.Contains(code, "invalid_token") || strings.Contains(message, "expired") || strings.Contains(message, "invalid token") {
			return domain.ErrInvalidEmailLink
		}
	}
	if operation == "signup" && (strings.Contains(code, "redirect_to_not_allowed") || strings.Contains(message, "redirect url not allowed")) {
		return domain.ErrAuthConfiguration
	}
	if operation == "signup" && (response.StatusCode == http.StatusBadRequest || response.StatusCode == http.StatusUnprocessableEntity) {
		if strings.Contains(code, "weak_password") || strings.Contains(code, "invalid_email") || strings.Contains(message, "password") || strings.Contains(message, "email") {
			return domain.ErrInvalidRegistration
		}
	}
	if response.StatusCode >= http.StatusInternalServerError {
		return domain.ErrAuthProviderDown
	}
	return errors.Join(domain.ErrAuthProviderDown, fmt.Errorf("Supabase Auth returned status %d", response.StatusCode))
}
