package merchant

import (
	"encoding/json"
	"net/http"

	"github.com/bitepin/backend/internal/delivery/http/middleware"
	domain "github.com/bitepin/backend/internal/domain/kyc"
	"github.com/bitepin/backend/pkg/apperror"
	"github.com/bitepin/backend/pkg/response"
)

type KYCHandler struct{ service domain.UseCase }

func NewKYCHandler(service domain.UseCase) *KYCHandler { return &KYCHandler{service: service} }

type kycRequest struct {
	FullName         string `json:"full_name"`
	Gender           string `json:"gender"`
	Phone            string `json:"phone"`
	BirthYear        int    `json:"birth_year"`
	PermanentAddress string `json:"permanent_address"`
}

func (h *KYCHandler) Submit(w http.ResponseWriter, r *http.Request) {
	claims, ok := middleware.ClaimsFromContext(r.Context())
	if !ok {
		response.WriteError(w, apperror.NewUnauthorized("Authentication required", nil))
		return
	}
	var req kycRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		response.WriteError(w, apperror.NewBadRequest("Invalid JSON body", err))
		return
	}
	profile, err := h.service.Submit(r.Context(), claims.Subject, req.FullName, req.Gender, req.Phone, req.PermanentAddress, req.BirthYear)
	if err != nil {
		response.WriteError(w, err)
		return
	}
	response.WriteSuccess(w, map[string]interface{}{"full_name": profile.FullName, "gender": profile.Gender, "birth_year": profile.BirthYear}, "Merchant KYC submitted")
}
