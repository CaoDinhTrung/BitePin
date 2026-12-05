package httpdelivery

import (
	"errors"
	"log"
	"net/http"
	"strings"

	"github.com/bitepin/backend/internal/domain"
	authusecase "github.com/bitepin/backend/internal/usecase/auth"
	"github.com/bitepin/backend/pkg/apperror"
	"github.com/bitepin/backend/pkg/response"
	"github.com/jackc/pgx/v5/pgconn"
)

type AuthHandler struct {
	service      *authusecase.Service
	userProvider domain.SupabaseUserInfoProvider
}

func NewAuthHandler(
	service *authusecase.Service,
	userProvider domain.SupabaseUserInfoProvider,
) *AuthHandler {
	return &AuthHandler{service: service, userProvider: userProvider}
}

type authUserResponse struct {
	ID              string      `json:"id"`
	Email           string      `json:"email"`
	FullName        string      `json:"full_name"`
	Role            domain.Role `json:"role"`
	IsEmailVerified bool        `json:"is_email_verified"`
}

func (h *AuthHandler) Session(w http.ResponseWriter, r *http.Request) {
	identity, ok := SupabaseIdentityFromContext(r.Context())
	if !ok {
		response.WriteError(w, apperror.NewUnauthorized("authentication required", nil))
		return
	}
	_, token, _ := strings.Cut(strings.TrimSpace(r.Header.Get("Authorization")), " ")
	userInfo, err := h.userProvider.GetUser(r.Context(), strings.TrimSpace(token))
	if err != nil {
		log.Printf("auth Supabase user lookup failed: error_type=%T", err)
		response.WriteError(w, apperror.NewInternal("Supabase Auth is unavailable or rejected the session", nil))
		return
	}
	if userInfo.UserID != identity.UserID || !strings.EqualFold(userInfo.Email, identity.Email) {
		response.WriteError(w, apperror.NewUnauthorized("Supabase user identity did not match the access token", nil))
		return
	}
	if !userInfo.EmailConfirmed {
		response.WriteError(w, apperror.NewForbidden("verify your email before continuing", domain.ErrEmailNotVerified))
		return
	}
	user, err := h.service.SyncSupabaseUser(
		r.Context(),
		userInfo.UserID,
		userInfo.Email,
		userInfo.FullName,
	)
	if err != nil {
		writeAuthError(w, err)
		return
	}
	response.WriteSuccess(w, map[string]authUserResponse{"user": toAuthUserResponse(user)}, "session ready")
}

func toAuthUserResponse(user *domain.User) authUserResponse {
	return authUserResponse{
		ID:              user.ID,
		Email:           user.Email,
		FullName:        user.FullName,
		Role:            user.Role,
		IsEmailVerified: user.IsEmailVerified,
	}
}

func writeAuthError(w http.ResponseWriter, err error) {
	switch {
	case errors.Is(err, domain.ErrEmailAlreadyExists):
		response.WriteError(w, apperror.NewConflict("email is already associated with another BitePin account", err))
	case errors.Is(err, domain.ErrEmailNotVerified):
		response.WriteError(w, apperror.NewForbidden("verify your email before continuing", err))
	case errors.Is(err, domain.ErrInvalidRegistration):
		response.WriteError(w, apperror.NewBadRequest("invalid Supabase account details", err))
	default:
		var pgErr *pgconn.PgError
		if errors.As(err, &pgErr) {
			log.Printf("auth profile synchronization failed: postgres_sqlstate=%s", pgErr.Code)
		} else {
			log.Printf("auth profile synchronization failed: error_type=%T", err)
		}
		response.WriteError(w, apperror.NewInternal("authentication profile synchronization failed", err))
	}
}
