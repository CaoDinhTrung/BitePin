package auth

import (
	"encoding/json"
	"net/http"

	domain "github.com/bitepin/backend/internal/domain/auth"
	"github.com/bitepin/backend/pkg/apperror"
	"github.com/bitepin/backend/pkg/response"
)

type Handler struct{ service domain.UseCase }

func NewHandler(service domain.UseCase) *Handler { return &Handler{service: service} }

type socialRequest struct {
	Provider    string `json:"provider"`
	AccessToken string `json:"access_token"`
	Role        string `json:"role"`
}
type phoneRequest struct {
	Phone string `json:"phone"`
}
type verifyRequest struct {
	Phone string `json:"phone"`
	Code  string `json:"code"`
	Role  string `json:"role"`
}
type refreshRequest struct {
	RefreshToken string `json:"refresh_token"`
}

func (h *Handler) Social(w http.ResponseWriter, r *http.Request) {
	var req socialRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		response.WriteError(w, apperror.NewBadRequest("Invalid JSON body", err))
		return
	}
	tokens, err := h.service.SocialLogin(r.Context(), req.Provider, req.AccessToken, req.Role)
	if err != nil {
		response.WriteError(w, err)
		return
	}
	response.WriteSuccess(w, tokens, "Login successful")
}

func (h *Handler) RequestOTP(w http.ResponseWriter, r *http.Request) {
	var req phoneRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		response.WriteError(w, apperror.NewBadRequest("Invalid JSON body", err))
		return
	}
	if err := h.service.RequestPhoneOTP(r.Context(), req.Phone); err != nil {
		response.WriteError(w, err)
		return
	}
	response.WriteSuccess(w, map[string]bool{"sent": true}, "OTP sent")
}

func (h *Handler) VerifyOTP(w http.ResponseWriter, r *http.Request) {
	var req verifyRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		response.WriteError(w, apperror.NewBadRequest("Invalid JSON body", err))
		return
	}
	tokens, err := h.service.VerifyPhoneOTP(r.Context(), req.Phone, req.Code, req.Role)
	if err != nil {
		response.WriteError(w, err)
		return
	}
	response.WriteSuccess(w, tokens, "Login successful")
}

func (h *Handler) Refresh(w http.ResponseWriter, r *http.Request) {
	var req refreshRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		response.WriteError(w, apperror.NewBadRequest("Invalid JSON body", err))
		return
	}
	tokens, err := h.service.Refresh(r.Context(), req.RefreshToken)
	if err != nil {
		response.WriteError(w, err)
		return
	}
	response.WriteSuccess(w, tokens, "Token refreshed")
}

func (h *Handler) Logout(w http.ResponseWriter, r *http.Request) {
	var req refreshRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		response.WriteError(w, apperror.NewBadRequest("Invalid JSON body", err))
		return
	}
	if err := h.service.Logout(r.Context(), req.RefreshToken); err != nil {
		response.WriteError(w, err)
		return
	}
	response.WriteSuccess(w, nil, "Logged out")
}
