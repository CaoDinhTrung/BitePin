package httpdelivery

import (
	"encoding/json"
	"errors"
	"io"
	"log"
	"net/http"
	"net/mail"
	"strings"
	"unicode/utf8"

	"github.com/bitepin/backend/internal/domain"
	authusecase "github.com/bitepin/backend/internal/usecase/auth"
	"github.com/bitepin/backend/pkg/response"
	"github.com/jackc/pgx/v5/pgconn"
)

type AuthHandler struct {
	service      *authusecase.Service
	userProvider domain.SupabaseUserInfoProvider
}

func NewAuthHandler(service *authusecase.Service, userProvider domain.SupabaseUserInfoProvider) *AuthHandler {
	return &AuthHandler{service: service, userProvider: userProvider}
}

type authUserResponse struct {
	ID              string      `json:"id"`
	Email           string      `json:"email"`
	FullName        string      `json:"full_name"`
	Role            domain.Role `json:"role"`
	IsEmailVerified bool        `json:"is_email_verified"`
}

type registerRequest struct {
	Email         string      `json:"email"`
	Password      string      `json:"password"`
	FullName      string      `json:"full_name"`
	RequestedRole domain.Role `json:"requested_role"`
}

type loginRequest struct {
	Email    string `json:"email"`
	Password string `json:"password"`
}

type verifyEmailRequest struct {
	TokenHash string `json:"token_hash"`
	Type      string `json:"type"`
}

type emailRequest struct {
	Email string `json:"email"`
}

type refreshRequest struct {
	RefreshToken string `json:"refresh_token"`
}

type authSessionResponse struct {
	AccessToken  string `json:"access_token"`
	RefreshToken string `json:"refresh_token"`
	ExpiresIn    int64  `json:"expires_in"`
	TokenType    string `json:"token_type"`
}

func (h *AuthHandler) Register(w http.ResponseWriter, r *http.Request) {
	var request registerRequest
	if !decodeAuthRequest(w, r, &request) || !validEmail(request.Email) || !validPassword(request.Password) || !validFullName(request.FullName) {
		writeAuthFailure(w, http.StatusBadRequest, "VALIDATION_ERROR", "Registration details are invalid.")
		return
	}
	if !request.RequestedRole.IsValid() {
		writeAuthFailure(w, http.StatusBadRequest, "VALIDATION_ERROR", "Registration details are invalid.")
		return
	}
	if err := h.service.Register(r.Context(), request.Email, request.Password, request.FullName, request.RequestedRole); err != nil {
		writeAuthError(w, err)
		return
	}
	writeAuthSuccess(w, http.StatusAccepted, "REGISTRATION_PENDING", "Check your email to continue.", map[string]string{"status": "pending_email_verification"})
}

func (h *AuthHandler) Login(w http.ResponseWriter, r *http.Request) {
	var request loginRequest
	if !decodeAuthRequest(w, r, &request) || !validEmail(request.Email) || !validPassword(request.Password) {
		writeAuthFailure(w, http.StatusBadRequest, "VALIDATION_ERROR", "Login details are invalid.")
		return
	}
	result, err := h.service.Login(r.Context(), request.Email, request.Password)
	if err != nil {
		writeAuthError(w, err)
		return
	}
	writeSessionSuccess(w, result, "session ready")
}

func (h *AuthHandler) VerifyEmail(w http.ResponseWriter, r *http.Request) {
	var request verifyEmailRequest
	if !decodeAuthRequest(w, r, &request) || strings.TrimSpace(request.TokenHash) == "" || len(request.TokenHash) > 4096 || request.Type != "signup" {
		writeAuthFailure(w, http.StatusBadRequest, "VALIDATION_ERROR", "Email verification details are invalid.")
		return
	}
	result, err := h.service.VerifyEmail(r.Context(), request.TokenHash)
	if err != nil {
		writeAuthError(w, err)
		return
	}
	writeSessionSuccess(w, result, "email verified")
}

func (h *AuthHandler) ResendConfirmation(w http.ResponseWriter, r *http.Request) {
	var request emailRequest
	if !decodeAuthRequest(w, r, &request) || !validEmail(request.Email) {
		writeAuthFailure(w, http.StatusBadRequest, "VALIDATION_ERROR", "Email address is invalid.")
		return
	}
	if err := h.service.ResendConfirmation(r.Context(), request.Email); err != nil {
		if errors.Is(err, domain.ErrEmailNotVerified) || errors.Is(err, domain.ErrUserNotFound) {
			writeResendAccepted(w)
			return
		}
		writeAuthError(w, err)
		return
	}
	writeResendAccepted(w)
}

func (h *AuthHandler) Refresh(w http.ResponseWriter, r *http.Request) {
	var request refreshRequest
	if !decodeAuthRequest(w, r, &request) || strings.TrimSpace(request.RefreshToken) == "" || len(request.RefreshToken) > 4096 {
		writeAuthFailure(w, http.StatusBadRequest, "VALIDATION_ERROR", "Refresh request is invalid.")
		return
	}
	result, err := h.service.Refresh(r.Context(), request.RefreshToken)
	if err != nil {
		writeAuthError(w, err)
		return
	}
	writeSessionSuccess(w, result, "session refreshed")
}

func (h *AuthHandler) Logout(w http.ResponseWriter, r *http.Request) {
	_, accessToken, _ := strings.Cut(strings.TrimSpace(r.Header.Get("Authorization")), " ")
	if err := h.service.Logout(r.Context(), strings.TrimSpace(accessToken)); err != nil {
		writeAuthError(w, err)
		return
	}
	writeAuthSuccess(w, http.StatusOK, "SUCCESS", "session ended", map[string]bool{"logged_out": true})
}

func (h *AuthHandler) Session(w http.ResponseWriter, r *http.Request) {
	identity, ok := SupabaseIdentityFromContext(r.Context())
	if !ok {
		writeAuthFailure(w, http.StatusUnauthorized, "SESSION_INVALID", "Authentication is required.")
		return
	}
	_, token, _ := strings.Cut(strings.TrimSpace(r.Header.Get("Authorization")), " ")
	userInfo, err := h.userProvider.GetUser(r.Context(), strings.TrimSpace(token))
	if err != nil {
		writeAuthError(w, err)
		return
	}
	if userInfo.UserID != identity.UserID || !strings.EqualFold(userInfo.Email, identity.Email) {
		writeAuthFailure(w, http.StatusUnauthorized, "SESSION_INVALID", "The session identity is invalid.")
		return
	}
	if !userInfo.EmailConfirmed {
		writeAuthError(w, domain.ErrEmailNotVerified)
		return
	}
	user, err := h.service.SyncSupabaseUser(r.Context(), userInfo.UserID, userInfo.Email, userInfo.FullName)
	if err != nil {
		writeAuthError(w, err)
		return
	}
	writeAuthSuccess(w, http.StatusOK, "SUCCESS", "session ready", map[string]authUserResponse{"user": toAuthUserResponse(user)})
}

func decodeAuthRequest(w http.ResponseWriter, r *http.Request, destination interface{}) bool {
	r.Body = http.MaxBytesReader(w, r.Body, 16*1024)
	decoder := json.NewDecoder(r.Body)
	decoder.DisallowUnknownFields()
	if err := decoder.Decode(destination); err != nil {
		return false
	}
	var trailing interface{}
	return decoder.Decode(&trailing) == io.EOF
}

func validEmail(value string) bool {
	value = strings.TrimSpace(value)
	if value == "" || len(value) > 254 {
		return false
	}
	address, err := mail.ParseAddress(value)
	return err == nil && address.Address == value && strings.Contains(value, "@")
}

func validPassword(value string) bool {
	length := utf8.RuneCountInString(value)
	return length >= 8 && length <= 128
}

func validFullName(value string) bool {
	value = strings.TrimSpace(value)
	return value != "" && utf8.RuneCountInString(value) <= 120
}

func writeSessionSuccess(w http.ResponseWriter, result *authusecase.SessionResult, message string) {
	if result == nil || result.User == nil || result.Session == nil {
		writeAuthFailure(w, http.StatusBadGateway, "AUTH_PROVIDER_UNAVAILABLE", "Authentication service is unavailable.")
		return
	}
	tokenType := result.Session.TokenType
	if tokenType == "" {
		tokenType = "bearer"
	}
	writeAuthSuccess(w, http.StatusOK, "SUCCESS", message, map[string]interface{}{
		"user":    toAuthUserResponse(result.User),
		"session": authSessionResponse{AccessToken: result.Session.AccessToken, RefreshToken: result.Session.RefreshToken, ExpiresIn: result.Session.ExpiresIn, TokenType: tokenType},
	})
}

func writeResendAccepted(w http.ResponseWriter) {
	writeAuthSuccess(w, http.StatusAccepted, "REGISTRATION_PENDING", "If the account can receive a confirmation email, one will be sent.", map[string]string{"status": "pending_email_verification"})
}

func writeAuthSuccess(w http.ResponseWriter, status int, code, message string, data interface{}) {
	w.Header().Set("Content-Type", "application/json")
	w.Header().Set("Cache-Control", "no-store")
	w.WriteHeader(status)
	_ = json.NewEncoder(w).Encode(response.APIResponse{Success: true, Code: code, Message: message, Data: data})
}

func writeAuthFailure(w http.ResponseWriter, status int, code, message string) {
	w.Header().Set("Content-Type", "application/json")
	w.Header().Set("Cache-Control", "no-store")
	w.WriteHeader(status)
	_ = json.NewEncoder(w).Encode(response.APIResponse{Success: false, Code: code, Message: message, Error: map[string]string{"code": code, "message": message}})
}

func toAuthUserResponse(user *domain.User) authUserResponse {
	return authUserResponse{ID: user.ID, Email: user.Email, FullName: user.FullName, Role: user.Role, IsEmailVerified: user.IsEmailVerified}
}

func writeAuthError(w http.ResponseWriter, err error) {
	switch {
	case errors.Is(err, domain.ErrEmailAlreadyExists):
		writeAuthFailure(w, http.StatusConflict, "EMAIL_ALREADY_REGISTERED", "Email is already registered.")
	case errors.Is(err, domain.ErrInvalidCredentials):
		writeAuthFailure(w, http.StatusUnauthorized, "INVALID_CREDENTIALS", "Email or password is incorrect.")
	case errors.Is(err, domain.ErrEmailNotVerified):
		writeAuthFailure(w, http.StatusForbidden, "EMAIL_NOT_VERIFIED", "Verify your email before continuing.")
	case errors.Is(err, domain.ErrInvalidRegistration):
		writeAuthFailure(w, http.StatusBadRequest, "VALIDATION_ERROR", "Authentication details are invalid.")
	case errors.Is(err, domain.ErrInvalidAccessToken):
		writeAuthFailure(w, http.StatusUnauthorized, "SESSION_INVALID", "A valid access token is required.")
	case errors.Is(err, domain.ErrInvalidRefreshToken):
		writeAuthFailure(w, http.StatusUnauthorized, "REFRESH_TOKEN_INVALID", "The session has expired. Please sign in again.")
	case errors.Is(err, domain.ErrInvalidEmailLink):
		writeAuthFailure(w, http.StatusBadRequest, "EMAIL_LINK_INVALID", "The email link is invalid or expired.")
	case errors.Is(err, domain.ErrAuthRateLimited):
		writeAuthFailure(w, http.StatusTooManyRequests, "RATE_LIMITED", "Please wait before trying again.")
	case errors.Is(err, domain.ErrAuthConfiguration):
		log.Printf("auth configuration error: error_type=%T", err)
		writeAuthFailure(w, http.StatusServiceUnavailable, "AUTH_CONFIGURATION_ERROR", "Authentication is temporarily unavailable.")
	case errors.Is(err, domain.ErrAuthProviderDown):
		log.Printf("auth provider unavailable: error_type=%T", err)
		writeAuthFailure(w, http.StatusBadGateway, "AUTH_PROVIDER_UNAVAILABLE", "Authentication service is unavailable.")
	default:
		var pgErr *pgconn.PgError
		if errors.As(err, &pgErr) {
			log.Printf("auth profile synchronization failed: postgres_sqlstate=%s", pgErr.Code)
		} else {
			log.Printf("auth profile synchronization failed: error_type=%T", err)
		}
		writeAuthFailure(w, http.StatusServiceUnavailable, "PROFILE_SYNC_FAILED", "Your profile could not be synchronized. Please retry.")
	}
}
