package httpdelivery

import (
	"bytes"
	"errors"
	"io"
	"net/http"

	"github.com/bitepin/backend/internal/domain"
	mediausecase "github.com/bitepin/backend/internal/usecase/media"
	"github.com/bitepin/backend/pkg/apperror"
	"github.com/bitepin/backend/pkg/response"
)

type MediaHandler struct{ service *mediausecase.Service }

func NewMediaHandler(service *mediausecase.Service) *MediaHandler {
	return &MediaHandler{service: service}
}
func (h *MediaHandler) UploadImage(w http.ResponseWriter, r *http.Request) {
	r.Body = http.MaxBytesReader(w, r.Body, mediausecase.MaxImageBytes+(1<<20))
	if err := r.ParseMultipartForm(mediausecase.MaxImageBytes); err != nil {
		response.WriteError(w, apperror.NewBadRequest("image exceeds upload limit or multipart body is invalid", err))
		return
	}
	if r.MultipartForm != nil {
		defer r.MultipartForm.RemoveAll()
	}
	file, _, err := r.FormFile("file")
	if err != nil {
		response.WriteError(w, apperror.NewBadRequest("image file is required", err))
		return
	}
	defer file.Close()
	content, readErr := io.ReadAll(io.LimitReader(file, mediausecase.MaxImageBytes+1))
	if readErr != nil {
		response.WriteError(w, apperror.NewBadRequest("image could not be read", readErr))
		return
	}
	contentType := detectedImageType(content)
	purpose := r.FormValue("purpose")
	claims, _ := AuthClaimsFromContext(r.Context())
	if (claims.Role == domain.RoleMerchant && purpose == "discovery") || (claims.Role == domain.RoleCustomer && purpose != "avatar" && purpose != "cover" && purpose != "discovery") {
		response.WriteError(w, apperror.NewBadRequest("invalid image purpose", nil))
		return
	}
	url, err := h.service.UploadImage(r.Context(), claims.UserID, purpose, contentType, bytes.NewReader(content), int64(len(content)))
	if err != nil {
		if errors.Is(err, mediausecase.ErrInvalidImage) {
			response.WriteError(w, apperror.NewBadRequest("image must be JPEG, PNG, or WebP and at most 10 MiB", err))
			return
		}
		response.WriteError(w, apperror.NewInternal("image upload failed", err))
		return
	}
	response.WriteCreated(w, map[string]string{"url": url}, "image uploaded")
}

func detectedImageType(content []byte) string {
	if len(content) >= 12 && string(content[:4]) == "RIFF" && string(content[8:12]) == "WEBP" {
		return "image/webp"
	}
	return http.DetectContentType(content)
}

func (h *MediaHandler) SignVideo(w http.ResponseWriter, r *http.Request) {
	claims, _ := AuthClaimsFromContext(r.Context())
	data, err := h.service.SignVideo(claims.UserID)
	if err != nil {
		response.WriteError(w, apperror.NewInternal("video upload signature failed", err))
		return
	}
	response.WriteSuccess(w, data, "video upload signature created")
}
