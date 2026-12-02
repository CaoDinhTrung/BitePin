package customer

import (
	"net/http"
	"strconv"
	"strings"

	domain "github.com/bitepin/backend/internal/domain/discovery"
	"github.com/bitepin/backend/pkg/apperror"
	"github.com/bitepin/backend/pkg/response"
)

type DiscoveryHandler struct{ service domain.UseCase }

func NewDiscoveryHandler(service domain.UseCase) *DiscoveryHandler {
	return &DiscoveryHandler{service: service}
}

func (h *DiscoveryHandler) Nearby(w http.ResponseWriter, r *http.Request) {
	query := r.URL.Query()
	lat, err := strconv.ParseFloat(query.Get("lat"), 64)
	if err != nil {
		response.WriteError(w, apperror.NewBadRequest("lat must be a valid number", err))
		return
	}
	lng, err := strconv.ParseFloat(query.Get("lng"), 64)
	if err != nil {
		response.WriteError(w, apperror.NewBadRequest("lng must be a valid number", err))
		return
	}
	radius, err := strconv.Atoi(query.Get("radius_km"))
	if err != nil {
		response.WriteError(w, apperror.NewBadRequest("radius_km must be 1, 2, 4, 6, 8, or 10", err))
		return
	}

	var hasVSATTP, hasMichelin bool
	if value := query.Get("has_vsattp"); value != "" {
		hasVSATTP, err = strconv.ParseBool(value)
		if err != nil {
			response.WriteError(w, apperror.NewBadRequest("has_vsattp must be true or false", err))
			return
		}
	}
	if value := query.Get("has_michelin"); value != "" {
		hasMichelin, err = strconv.ParseBool(value)
		if err != nil {
			response.WriteError(w, apperror.NewBadRequest("has_michelin must be true or false", err))
			return
		}
	}

	filter := domain.NearbyFilter{Latitude: lat, Longitude: lng, RadiusKM: radius,
		Category: query.Get("category"), HasVSATTP: hasVSATTP, HasMichelin: hasMichelin}
	clientKey := extractClientKey(r)

	stores, err := h.service.Nearby(r.Context(), filter, clientKey)
	if err != nil {
		response.WriteError(w, err)
		return
	}
	response.WriteSuccess(w, stores, "Nearby stores retrieved")
}

func (h *DiscoveryHandler) Detail(w http.ResponseWriter, r *http.Request) {
	store, err := h.service.GetDetail(r.Context(), r.PathValue("id"), extractClientKey(r))
	if err != nil {
		response.WriteError(w, err)
		return
	}
	response.WriteSuccess(w, store, "Store details retrieved")
}

func extractClientKey(r *http.Request) string {
	if forwarded := strings.TrimSpace(r.Header.Get("X-Forwarded-For")); forwarded != "" {
		parts := strings.Split(forwarded, ",")
		if len(parts) > 0 {
			candidate := strings.TrimSpace(parts[0])
			if candidate != "" {
				return candidate
			}
		}
	}
	if realIP := strings.TrimSpace(r.Header.Get("X-Real-IP")); realIP != "" {
		return realIP
	}
	return r.RemoteAddr
}
