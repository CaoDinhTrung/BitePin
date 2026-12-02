package admin

import (
	"encoding/json"
	"net/http"
	"strconv"

	"github.com/bitepin/backend/internal/delivery/http/middleware"
	domain "github.com/bitepin/backend/internal/domain/moderation"
	"github.com/bitepin/backend/pkg/apperror"
	"github.com/bitepin/backend/pkg/response"
)

type CertificateHandler struct {
	service domain.UseCase
}

func NewCertificateHandler(service domain.UseCase) *CertificateHandler {
	return &CertificateHandler{service: service}
}

func (h *CertificateHandler) Pending(w http.ResponseWriter, r *http.Request) {
	limit := 20
	offset := 0
	if v := r.URL.Query().Get("limit"); v != "" {
		parsed, err := strconv.Atoi(v)
		if err != nil {
			response.WriteError(w, apperror.NewBadRequest("limit must be a number", err))
			return
		}
		limit = parsed
	}
	if v := r.URL.Query().Get("offset"); v != "" {
		parsed, err := strconv.Atoi(v)
		if err != nil {
			response.WriteError(w, apperror.NewBadRequest("offset must be a number", err))
			return
		}
		offset = parsed
	}

	out, err := h.service.ListPending(r.Context(), limit, offset)
	if err != nil {
		response.WriteError(w, err)
		return
	}
	response.WriteSuccess(w, out, "Pending certificates retrieved")
}

func (h *CertificateHandler) Approve(w http.ResponseWriter, r *http.Request) {
	claims, ok := middleware.ClaimsFromContext(r.Context())
	if !ok {
		response.WriteError(w, apperror.NewUnauthorized("Authentication required", nil))
		return
	}

	out, err := h.service.Approve(r.Context(), r.PathValue("id"), claims.Subject)
	if err != nil {
		response.WriteError(w, err)
		return
	}
	response.WriteSuccess(w, out, "Certificate approved")
}

func (h *CertificateHandler) Reject(w http.ResponseWriter, r *http.Request) {
	claims, ok := middleware.ClaimsFromContext(r.Context())
	if !ok {
		response.WriteError(w, apperror.NewUnauthorized("Authentication required", nil))
		return
	}
	var req struct {
		ReviewNote string `json:"review_note"`
	}
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		response.WriteError(w, apperror.NewBadRequest("Invalid JSON body", err))
		return
	}

	out, err := h.service.Reject(r.Context(), r.PathValue("id"), claims.Subject, req.ReviewNote)
	if err != nil {
		response.WriteError(w, err)
		return
	}
	response.WriteSuccess(w, out, "Certificate rejected")
}
