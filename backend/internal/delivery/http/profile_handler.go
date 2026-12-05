package httpdelivery

import (
	"encoding/json"
	"errors"
	"github.com/bitepin/backend/internal/domain"
	profileusecase "github.com/bitepin/backend/internal/usecase/profile"
	"github.com/bitepin/backend/pkg/apperror"
	"github.com/bitepin/backend/pkg/response"
	"net/http"
)

type ProfileHandler struct{ service *profileusecase.Service }

func NewProfileHandler(s *profileusecase.Service) *ProfileHandler { return &ProfileHandler{service: s} }
func (h *ProfileHandler) Get(w http.ResponseWriter, r *http.Request) {
	c, _ := AuthClaimsFromContext(r.Context())
	p, e := h.service.Get(r.Context(), c.UserID)
	if e != nil {
		response.WriteError(w, apperror.NewInternal("profile retrieval failed", e))
		return
	}
	response.WriteSuccess(w, p, "profile retrieved")
}

type profileUpdateRequest struct {
	FullName  *string `json:"full_name"`
	AvatarURL *string `json:"avatar_url"`
	CoverURL  *string `json:"cover_url"`
}

func (h *ProfileHandler) Update(w http.ResponseWriter, r *http.Request) {
	var q profileUpdateRequest
	d := json.NewDecoder(http.MaxBytesReader(w, r.Body, 1<<20))
	d.DisallowUnknownFields()
	if e := d.Decode(&q); e != nil {
		response.WriteError(w, apperror.NewBadRequest("invalid profile update", e))
		return
	}
	c, _ := AuthClaimsFromContext(r.Context())
	p, e := h.service.Update(r.Context(), c.UserID, domain.ProfileUpdate{FullName: q.FullName, AvatarURL: q.AvatarURL, CoverURL: q.CoverURL})
	if e != nil {
		if errors.Is(e, profileusecase.ErrInvalidProfile) {
			response.WriteError(w, apperror.NewBadRequest("invalid profile update", e))
			return
		}
		response.WriteError(w, apperror.NewInternal("profile update failed", e))
		return
	}
	response.WriteSuccess(w, p, "profile updated")
}
func (h *ProfileHandler) Badges(w http.ResponseWriter, r *http.Request) {
	c, _ := AuthClaimsFromContext(r.Context())
	b, e := h.service.Badges(r.Context(), c.UserID)
	if e != nil {
		response.WriteError(w, apperror.NewInternal("badge retrieval failed", e))
		return
	}
	response.WriteSuccess(w, b, "badges retrieved")
}
