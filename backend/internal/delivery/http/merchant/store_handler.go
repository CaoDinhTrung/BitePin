package merchant

import (
	"encoding/json"
	"net/http"

	"github.com/bitepin/backend/internal/delivery/http/middleware"
	domain "github.com/bitepin/backend/internal/domain/store"
	"github.com/bitepin/backend/pkg/apperror"
	"github.com/bitepin/backend/pkg/response"
)

type StoreHandler struct{ service domain.UseCase }

func NewStoreHandler(service domain.UseCase) *StoreHandler { return &StoreHandler{service: service} }

type storeRequest struct {
	Name                string               `json:"name"`
	Category            string               `json:"category"`
	AddressBeforeMerger string               `json:"address_before_merger"`
	AddressAfterMerger  string               `json:"address_after_merger"`
	Latitude            float64              `json:"latitude"`
	Longitude           float64              `json:"longitude"`
	Phone               string               `json:"phone"`
	VideoURL            string               `json:"video_url"`
	MenuItems           []domain.MenuItem    `json:"menu_items"`
	Certificates        []domain.Certificate `json:"certificates"`
}

func (h *StoreHandler) merchantID(w http.ResponseWriter, r *http.Request) (string, bool) {
	claims, ok := middleware.ClaimsFromContext(r.Context())
	if !ok {
		response.WriteError(w, apperror.NewUnauthorized("Authentication required", nil))
		return "", false
	}
	return claims.Subject, true
}

func (h *StoreHandler) Create(w http.ResponseWriter, r *http.Request) {
	id, ok := h.merchantID(w, r)
	if !ok {
		return
	}
	var req storeRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		response.WriteError(w, apperror.NewBadRequest("Invalid JSON body", err))
		return
	}
	out, err := h.service.Create(r.Context(), id, &domain.CreateInput{Name: req.Name, Category: req.Category, AddressBeforeMerger: req.AddressBeforeMerger, AddressAfterMerger: req.AddressAfterMerger, Latitude: req.Latitude, Longitude: req.Longitude, Phone: req.Phone, VideoURL: req.VideoURL, MenuItems: req.MenuItems, Certificates: req.Certificates})
	if err != nil {
		response.WriteError(w, err)
		return
	}
	response.WriteCreated(w, out, "Store created")
}
func (h *StoreHandler) List(w http.ResponseWriter, r *http.Request) {
	id, ok := h.merchantID(w, r)
	if !ok {
		return
	}
	out, err := h.service.List(r.Context(), id)
	if err != nil {
		response.WriteError(w, err)
		return
	}
	response.WriteSuccess(w, out, "Stores retrieved")
}
func (h *StoreHandler) Get(w http.ResponseWriter, r *http.Request) {
	id, ok := h.merchantID(w, r)
	if !ok {
		return
	}
	out, err := h.service.Get(r.Context(), id, r.PathValue("id"))
	if err != nil {
		response.WriteError(w, err)
		return
	}
	response.WriteSuccess(w, out, "Store retrieved")
}
func (h *StoreHandler) Update(w http.ResponseWriter, r *http.Request) {
	id, ok := h.merchantID(w, r)
	if !ok {
		return
	}
	var req storeRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		response.WriteError(w, apperror.NewBadRequest("Invalid JSON body", err))
		return
	}
	out, err := h.service.Update(r.Context(), id, r.PathValue("id"), &domain.UpdateInput{Name: req.Name, Category: req.Category, AddressBeforeMerger: req.AddressBeforeMerger, AddressAfterMerger: req.AddressAfterMerger, Latitude: req.Latitude, Longitude: req.Longitude, Phone: req.Phone, VideoURL: req.VideoURL, MenuItems: req.MenuItems, Certificates: req.Certificates})
	if err != nil {
		response.WriteError(w, err)
		return
	}
	response.WriteSuccess(w, out, "Store updated")
}
func (h *StoreHandler) Delete(w http.ResponseWriter, r *http.Request) {
	id, ok := h.merchantID(w, r)
	if !ok {
		return
	}
	if err := h.service.Delete(r.Context(), id, r.PathValue("id")); err != nil {
		response.WriteError(w, err)
		return
	}
	response.WriteSuccess(w, map[string]string{"id": r.PathValue("id")}, "Store deleted")
}
func (h *StoreHandler) SetOpen(w http.ResponseWriter, r *http.Request) {
	id, ok := h.merchantID(w, r)
	if !ok {
		return
	}
	var req struct {
		IsOpen bool `json:"is_open"`
	}
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		response.WriteError(w, apperror.NewBadRequest("Invalid JSON body", err))
		return
	}
	out, err := h.service.SetOpen(r.Context(), id, r.PathValue("id"), req.IsOpen)
	if err != nil {
		response.WriteError(w, err)
		return
	}
	response.WriteSuccess(w, out, "Store status updated")
}
