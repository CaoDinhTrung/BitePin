package httpdelivery

import (
	"encoding/json"
	"errors"
	"io"
	"net/http"
	"strconv"

	"github.com/bitepin/backend/internal/domain"
	discoveryusecase "github.com/bitepin/backend/internal/usecase/discovery"
	"github.com/bitepin/backend/pkg/apperror"
	"github.com/bitepin/backend/pkg/response"
)

type DiscoveryHandler struct{ service *discoveryusecase.Service }

func NewDiscoveryHandler(s *discoveryusecase.Service) *DiscoveryHandler {
	return &DiscoveryHandler{service: s}
}

type createPostRequest struct {
	StoreID   string   `json:"store_id"`
	Content   string   `json:"content"`
	MediaType string   `json:"media_type"`
	MediaURLs []string `json:"media_urls"`
	Rating    int      `json:"rating"`
}

func (h *DiscoveryHandler) Create(w http.ResponseWriter, r *http.Request) {
	r.Body = http.MaxBytesReader(w, r.Body, 1<<20)
	var q createPostRequest
	d := json.NewDecoder(r.Body)
	d.DisallowUnknownFields()
	if err := d.Decode(&q); err != nil {
		response.WriteError(w, apperror.NewBadRequest("invalid request body", err))
		return
	}
	var extra any
	if err := d.Decode(&extra); !errors.Is(err, io.EOF) {
		response.WriteError(w, apperror.NewBadRequest("request body must contain one JSON object", err))
		return
	}
	c, _ := AuthClaimsFromContext(r.Context())
	p, err := h.service.Create(r.Context(), c.UserID, domain.DiscoveryPost{StoreID: q.StoreID, Content: q.Content, MediaType: q.MediaType, MediaURLs: q.MediaURLs, Rating: q.Rating})
	if err != nil {
		if errors.Is(err, discoveryusecase.ErrInvalidPost) {
			response.WriteError(w, apperror.NewBadRequest("invalid discovery post", err))
			return
		}
		response.WriteError(w, apperror.NewInternal("discovery post creation failed", err))
		return
	}
	response.WriteCreated(w, p, "discovery post created")
}
func (h *DiscoveryHandler) List(w http.ResponseWriter, r *http.Request) {
	v := r.URL.Query()
	for key, values := range v {
		if (key != "cursor" && key != "limit" && key != "category" && key != "store_id") || len(values) != 1 {
			response.WriteError(w, apperror.NewBadRequest("invalid discovery query", nil))
			return
		}
	}
	limit := 20
	if v.Has("limit") {
		n, e := strconv.Atoi(v.Get("limit"))
		if e != nil {
			response.WriteError(w, apperror.NewBadRequest("invalid limit", e))
			return
		}
		limit = n
	}
	p, e := h.service.List(r.Context(), domain.DiscoveryQuery{Cursor: v.Get("cursor"), Limit: limit, Category: domain.StoreCategory(v.Get("category")), StoreID: v.Get("store_id")})
	if e != nil {
		response.WriteError(w, apperror.NewBadRequest("invalid discovery query", e))
		return
	}
	response.WritePaginated(w, p.Posts, map[string]string{"next_cursor": p.NextCursor}, "discovery feed retrieved")
}
