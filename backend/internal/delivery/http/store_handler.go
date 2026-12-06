package httpdelivery

import (
	"encoding/json"
	"errors"
	"io"
	"log"
	"net/http"
	"net/url"
	"strconv"

	"github.com/bitepin/backend/internal/domain"
	storeusecase "github.com/bitepin/backend/internal/usecase/store"
	"github.com/bitepin/backend/pkg/apperror"
	"github.com/bitepin/backend/pkg/response"
	requestvalidator "github.com/bitepin/backend/pkg/validator"
	"github.com/jackc/pgx/v5/pgconn"
)

type StoreHandler struct {
	service   *storeusecase.Service
	validator *requestvalidator.Validator
}

func NewStoreHandler(service *storeusecase.Service) *StoreHandler {
	return &StoreHandler{service: service, validator: requestvalidator.New()}
}

type createStoreRequest struct {
	Name         string               `json:"name" validate:"required,max=150"`
	Category     domain.StoreCategory `json:"category" validate:"required,oneof=FOOD DRINK SPA BARBER NAIL"`
	Address      string               `json:"address" validate:"required"`
	CountryCode  string               `json:"country_code" validate:"omitempty,len=2"`
	Lat          *float64             `json:"lat" validate:"required,gte=-90,lte=90"`
	Lng          *float64             `json:"lng" validate:"required,gte=-180,lte=180"`
	ThumbnailURL string               `json:"thumbnail_url"`
}

type updateStoreRequest struct {
	Name         *string               `json:"name" validate:"omitempty,min=1,max=150"`
	Category     *domain.StoreCategory `json:"category" validate:"omitempty,oneof=FOOD DRINK SPA BARBER NAIL"`
	Address      *string               `json:"address" validate:"omitempty,min=1"`
	CountryCode  *string               `json:"country_code" validate:"omitempty,len=2"`
	Lat          *float64              `json:"lat" validate:"omitempty,gte=-90,lte=90"`
	Lng          *float64              `json:"lng" validate:"omitempty,gte=-180,lte=180"`
	ThumbnailURL *string               `json:"thumbnail_url"`
}

type updateStoreStatusRequest struct {
	Status domain.StoreStatus `json:"status" validate:"required,oneof=OPEN TEMP_CLOSED HOLIDAY"`
}

func (h *StoreHandler) decode(w http.ResponseWriter, r *http.Request, destination any) bool {
	decoder := json.NewDecoder(http.MaxBytesReader(w, r.Body, 1<<20))
	decoder.DisallowUnknownFields()
	if err := decoder.Decode(destination); err != nil {
		response.WriteError(w, apperror.NewBadRequest("invalid request body", err))
		return false
	}
	var trailing any
	if err := decoder.Decode(&trailing); !errors.Is(err, io.EOF) {
		response.WriteError(w, apperror.NewBadRequest("request body must contain one JSON object", err))
		return false
	}
	if problems := h.validator.Validate(destination); len(problems) != 0 {
		response.WriteError(w, apperror.NewBadRequest("request validation failed", nil))
		return false
	}
	return true
}

func storeMerchant(r *http.Request) string {
	claims, ok := AuthClaimsFromContext(r.Context())
	if !ok {
		return ""
	}
	return claims.UserID
}

func (h *StoreHandler) Create(w http.ResponseWriter, r *http.Request) {
	var request createStoreRequest
	if !h.decode(w, r, &request) {
		return
	}
	store, err := h.service.Create(r.Context(), storeMerchant(r), domain.StoreInput{Name: request.Name, Category: request.Category, Address: request.Address, CountryCode: request.CountryCode, Lat: *request.Lat, Lng: *request.Lng, ThumbnailURL: request.ThumbnailURL})
	if err != nil {
		writeStoreError(w, err)
		return
	}
	response.WriteCreated(w, store, "store created")
}

func (h *StoreHandler) Mine(w http.ResponseWriter, r *http.Request) {
	stores, err := h.service.ListByMerchant(r.Context(), storeMerchant(r))
	if err != nil {
		writeStoreError(w, err)
		return
	}
	response.WriteSuccess(w, stores, "merchant stores retrieved")
}

func (h *StoreHandler) Get(w http.ResponseWriter, r *http.Request) {
	store, err := h.service.Get(r.Context(), r.PathValue("id"))
	if err != nil {
		writeStoreError(w, err)
		return
	}
	response.WriteSuccess(w, store, "store retrieved")
}

func (h *StoreHandler) Update(w http.ResponseWriter, r *http.Request) {
	var request updateStoreRequest
	if !h.decode(w, r, &request) {
		return
	}
	store, err := h.service.Update(r.Context(), storeMerchant(r), r.PathValue("id"), domain.StoreUpdate{Name: request.Name, Category: request.Category, Address: request.Address, CountryCode: request.CountryCode, Lat: request.Lat, Lng: request.Lng, ThumbnailURL: request.ThumbnailURL})
	if err != nil {
		writeStoreError(w, err)
		return
	}
	response.WriteSuccess(w, store, "store updated")
}

func (h *StoreHandler) UpdateStatus(w http.ResponseWriter, r *http.Request) {
	var request updateStoreStatusRequest
	if !h.decode(w, r, &request) {
		return
	}
	store, err := h.service.UpdateStatus(r.Context(), storeMerchant(r), r.PathValue("id"), request.Status)
	if err != nil {
		writeStoreError(w, err)
		return
	}
	response.WriteSuccess(w, store, "store status updated")
}

func parseSearch(values url.Values) (domain.StoreSearch, error) {
	allowed := map[string]bool{"min_lng": true, "min_lat": true, "max_lng": true, "max_lat": true, "lat": true, "lng": true, "radius_km": true, "category": true, "limit": true, "offset": true}
	for key, value := range values {
		if !allowed[key] || len(value) != 1 || value[0] == "" {
			return domain.StoreSearch{}, domain.ErrInvalidStoreSearch
		}
	}
	var query domain.StoreSearch
	query.Category = domain.StoreCategory(values.Get("category"))
	query.Limit = 100
	for _, key := range []string{"limit", "offset"} {
		if values.Has(key) {
			value, err := strconv.Atoi(values.Get(key))
			if err != nil {
				return query, domain.ErrInvalidStoreSearch
			}
			if key == "limit" {
				query.Limit = value
			} else {
				query.Offset = value
			}
		}
	}
	bbox := []string{"min_lng", "min_lat", "max_lng", "max_lat"}
	radius := []string{"lat", "lng", "radius_km"}
	bboxCount, radiusCount := 0, 0
	for _, key := range bbox {
		if values.Has(key) {
			bboxCount++
		}
	}
	for _, key := range radius {
		if values.Has(key) {
			radiusCount++
		}
	}
	if (bboxCount != 4 || radiusCount != 0) && (bboxCount != 0 || radiusCount != 3) {
		return query, domain.ErrInvalidStoreSearch
	}
	query.BoundingBox = bboxCount == 4
	keys := radius
	if query.BoundingBox {
		keys = bbox
	}
	parsed := make([]float64, len(keys))
	for i, key := range keys {
		value, err := strconv.ParseFloat(values.Get(key), 64)
		if err != nil {
			return query, domain.ErrInvalidStoreSearch
		}
		parsed[i] = value
	}
	if query.BoundingBox {
		query.MinLng, query.MinLat, query.MaxLng, query.MaxLat = parsed[0], parsed[1], parsed[2], parsed[3]
	} else {
		query.Lat, query.Lng, query.RadiusKM = parsed[0], parsed[1], parsed[2]
	}
	return query, nil
}

func (h *StoreHandler) Search(w http.ResponseWriter, r *http.Request) {
	query, err := parseSearch(r.URL.Query())
	if err != nil {
		writeStoreError(w, err)
		return
	}
	result, err := h.service.Search(r.Context(), query)
	if err != nil {
		writeStoreError(w, err)
		return
	}
	response.WritePaginated(w, result.Markers, map[string]any{"limit": query.Limit, "offset": query.Offset, "has_more": result.HasMore}, "stores retrieved")
}

func writeStoreError(w http.ResponseWriter, err error) {
	switch {
	case errors.Is(err, domain.ErrStoreNotFound):
		response.WriteError(w, apperror.NewNotFound("store not found", err))
	case errors.Is(err, domain.ErrStoreLimit):
		response.WriteError(w, apperror.NewConflict("merchant can create at most 3 stores", err))
	case errors.Is(err, domain.ErrInvalidStore), errors.Is(err, domain.ErrInvalidStoreSearch):
		response.WriteError(w, apperror.NewBadRequest("invalid store request", err))
	default:
		var pgErr *pgconn.PgError
		if errors.As(err, &pgErr) {
			log.Printf("store request failed: postgres_sqlstate=%s", pgErr.Code)
		} else {
			log.Printf("store request failed: error_type=%T", err)
		}
		response.WriteError(w, apperror.NewInternal("store request failed", err))
	}
}
