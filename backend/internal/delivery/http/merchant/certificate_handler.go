package merchant

import (
	"net/http"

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

func (h *CertificateHandler) ListByStore(w http.ResponseWriter, r *http.Request) {
	claims, ok := middleware.ClaimsFromContext(r.Context())
	if !ok {
		response.WriteError(w, apperror.NewUnauthorized("Authentication required", nil))
		return
	}
	out, err := h.service.ListByMerchantStore(r.Context(), claims.Subject, r.PathValue("id"))
	if err != nil {
		response.WriteError(w, err)
		return
	}
	response.WriteSuccess(w, out, "Store certificates retrieved")
}
