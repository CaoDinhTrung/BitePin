package merchant

import (
	"encoding/json"
	"net/http"

	"github.com/bitepin/backend/internal/delivery/http/middleware"
	domain "github.com/bitepin/backend/internal/domain/media"
	"github.com/bitepin/backend/pkg/apperror"
	"github.com/bitepin/backend/pkg/response"
)

type MediaHandler struct{ service domain.UseCase }

func NewMediaHandler(service domain.UseCase) *MediaHandler { return &MediaHandler{service: service} }

func (h *MediaHandler) R2(w http.ResponseWriter, r *http.Request) {
	claims, ok := middleware.ClaimsFromContext(r.Context())
	if !ok {
		response.WriteError(w, apperror.NewUnauthorized("Authentication required", nil))
		return
	}
	var req struct {
		Kind        string `json:"kind"`
		Filename    string `json:"filename"`
		ContentType string `json:"content_type"`
	}
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		response.WriteError(w, apperror.NewBadRequest("Invalid JSON body", err))
		return
	}
	out, err := h.service.PresignR2(r.Context(), claims.Subject, req.Kind, req.Filename, req.ContentType)
	if err != nil {
		response.WriteError(w, err)
		return
	}
	response.WriteSuccess(w, out, "R2 upload URL created")
}

func (h *MediaHandler) Video(w http.ResponseWriter, r *http.Request) {
	claims, ok := middleware.ClaimsFromContext(r.Context())
	if !ok {
		response.WriteError(w, apperror.NewUnauthorized("Authentication required", nil))
		return
	}
	storeID := r.PathValue("id")
	out, err := h.service.SignCloudinaryVideo(r.Context(), claims.Subject, storeID)
	if err != nil {
		response.WriteError(w, err)
		return
	}
	response.WriteSuccess(w, out, "Cloudinary video upload signed")
}
