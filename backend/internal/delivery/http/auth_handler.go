package httpdelivery

import (
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"log"
	"net/http"

	"github.com/bitepin/backend/internal/domain"
	authusecase "github.com/bitepin/backend/internal/usecase/auth"
	"github.com/bitepin/backend/pkg/apperror"
	"github.com/bitepin/backend/pkg/response"
	requestvalidator "github.com/bitepin/backend/pkg/validator"
)

type AuthHandler struct {
	service   *authusecase.Service
	validator *requestvalidator.Validator
}

func NewAuthHandler(service *authusecase.Service) *AuthHandler {
	return &AuthHandler{service: service, validator: requestvalidator.New()}
}

type registerRequest struct {
	Email    string      `json:"email" validate:"required,email,max=255"`
	Password string      `json:"password" validate:"required,min=8,max=128"`
	FullName string      `json:"full_name" validate:"required,max=120"`
	Role     domain.Role `json:"role" validate:"required,oneof=CUSTOMER MERCHANT"`
}

type verifyEmailRequest struct {
	Email string `json:"email" validate:"required,email,max=255"`
	Code  string `json:"code" validate:"required,len=6,numeric"`
}

type resendOTPRequest struct {
	Email string `json:"email" validate:"required,email,max=255"`
}

type loginRequest struct {
	Email    string `json:"email" validate:"required,email,max=255"`
	Password string `json:"password" validate:"required"`
}

type refreshRequest struct {
	RefreshToken string `json:"refresh_token" validate:"required"`
}

type logoutRequest struct {
	RefreshToken string `json:"refresh_token" validate:"required"`
}

type authUserResponse struct {
	ID              string      `json:"id"`
	Email           string      `json:"email"`
	FullName        string      `json:"full_name"`
	Role            domain.Role `json:"role"`
	IsEmailVerified bool        `json:"is_email_verified"`
}

func (h *AuthHandler) Register(w http.ResponseWriter, r *http.Request) {
	var request registerRequest
	if !h.decodeAndValidate(w, r, &request) {
		return
	}

	user, err := h.service.Register(r.Context(), request.Email, request.Password, request.FullName, request.Role)
	if err != nil {
		writeAuthError(w, err)
		return
	}
	response.WriteCreated(w, map[string]interface{}{
		"user":                        toAuthUserResponse(user),
		"email_verification_required": true,
	}, "account registered; verification code sent")
}

func (h *AuthHandler) VerifyEmail(w http.ResponseWriter, r *http.Request) {
	var request verifyEmailRequest
	if !h.decodeAndValidate(w, r, &request) {
		return
	}
	if err := h.service.VerifyEmailRealtime(r.Context(), request.Email, request.Code); err != nil {
		writeAuthError(w, err)
		return
	}
	response.WriteSuccess(w, map[string]bool{"is_email_verified": true}, "email verified")
}

func (h *AuthHandler) ResendOTP(w http.ResponseWriter, r *http.Request) {
	var request resendOTPRequest
	if !h.decodeAndValidate(w, r, &request) {
		return
	}
	if err := h.service.SendVerificationOTP(r.Context(), request.Email); err != nil {
		writeAuthError(w, err)
		return
	}
	response.WriteSuccess(w, nil, "verification code sent")
}

func (h *AuthHandler) Login(w http.ResponseWriter, r *http.Request) {
	var request loginRequest
	if !h.decodeAndValidate(w, r, &request) {
		return
	}
	user, tokens, err := h.service.Login(r.Context(), request.Email, request.Password)
	if err != nil {
		writeAuthError(w, err)
		return
	}
	response.WriteSuccess(w, map[string]interface{}{
		"access_token":  tokens.AccessToken,
		"refresh_token": tokens.RefreshToken,
		"user":          toAuthUserResponse(user),
	}, "login successful")
}

func (h *AuthHandler) Refresh(w http.ResponseWriter, r *http.Request) {
	var request refreshRequest
	if !h.decodeAndValidate(w, r, &request) {
		return
	}
	tokens, err := h.service.Refresh(r.Context(), request.RefreshToken)
	if err != nil {
		writeAuthError(w, err)
		return
	}
	response.WriteSuccess(w, map[string]string{
		"access_token":  tokens.AccessToken,
		"refresh_token": tokens.RefreshToken,
	}, "tokens refreshed")
}

func (h *AuthHandler) Logout(w http.ResponseWriter, r *http.Request) {
	var request logoutRequest
	if !h.decodeAndValidate(w, r, &request) {
		return
	}
	if err := h.service.Logout(r.Context(), request.RefreshToken); err != nil {
		writeAuthError(w, err)
		return
	}
	response.WriteSuccess(w, nil, "logged out")
}

func (h *AuthHandler) decodeAndValidate(w http.ResponseWriter, r *http.Request, destination interface{}) bool {
	decoder := json.NewDecoder(http.MaxBytesReader(w, r.Body, 1<<20))
	decoder.DisallowUnknownFields()
	if err := decoder.Decode(destination); err != nil {
		response.WriteError(w, apperror.NewBadRequest("invalid request body", err))
		return false
	}
	var trailing interface{}
	if err := decoder.Decode(&trailing); !errors.Is(err, io.EOF) {
		response.WriteError(w, apperror.NewBadRequest("request body must contain one JSON object", err))
		return false
	}
	if problems := h.validator.Validate(destination); len(problems) > 0 {
		response.WriteError(w, apperror.NewBadRequest("request validation failed", fmt.Errorf("%v", problems)))
		return false
	}
	return true
}

func toAuthUserResponse(user *domain.User) authUserResponse {
	return authUserResponse{
		ID:              user.ID,
		Email:           user.Email,
		FullName:        user.FullName,
		Role:            user.Role,
		IsEmailVerified: user.IsEmailVerified,
	}
}

func writeAuthError(w http.ResponseWriter, err error) {
	switch {
	case errors.Is(err, domain.ErrEmailAlreadyExists):
		response.WriteError(w, apperror.NewConflict("email already registered", err))
	case errors.Is(err, domain.ErrEmailAlreadyVerified):
		response.WriteError(w, apperror.NewConflict("email is already verified", err))
	case errors.Is(err, domain.ErrOTPCooldown):
		response.WriteError(w, apperror.NewTooManyRequests("please wait before requesting another verification code", err))
	case errors.Is(err, domain.ErrInvalidOTP):
		response.WriteError(w, apperror.NewBadRequest("invalid or expired verification code", err))
	case errors.Is(err, domain.ErrInvalidCredentials):
		response.WriteError(w, apperror.NewUnauthorized("invalid email or password", err))
	case errors.Is(err, domain.ErrEmailNotVerified):
		response.WriteError(w, apperror.NewForbidden("verify your email before logging in", err))
	case errors.Is(err, domain.ErrInvalidRefresh):
		response.WriteError(w, apperror.NewUnauthorized("invalid or expired refresh token", err))
	case errors.Is(err, domain.ErrUserNotFound):
		response.WriteError(w, apperror.NewNotFound("account not found", err))
	case errors.Is(err, domain.ErrInvalidRegistration):
		response.WriteError(w, apperror.NewBadRequest("invalid registration details", err))
	default:
		log.Printf("auth request failed: %v", err)
		response.WriteError(w, apperror.NewInternal("authentication request failed", err))
	}
}
