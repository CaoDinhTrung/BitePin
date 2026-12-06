package httpdelivery

import (
	"net/http"
	"time"

	"github.com/bitepin/backend/internal/domain"
	"github.com/bitepin/backend/internal/infrastructure/config"
	"github.com/bitepin/backend/pkg/apperror"
	"github.com/bitepin/backend/pkg/response"
)

func NewRouter(
	cfg *config.Config,
	authHandler *AuthHandler,
	storeHandler *StoreHandler,
	tokenVerifier domain.AccessTokenVerifier,
	profiles authProfileRepository,
	mediaHandler *MediaHandler,
	discoveryHandler *DiscoveryHandler,
	profileHandler *ProfileHandler,
) http.Handler {
	mux := http.NewServeMux()

	mux.HandleFunc("GET /healthz", func(w http.ResponseWriter, r *http.Request) {
		response.WriteSuccess(w, map[string]string{"status": "ok", "service": cfg.AppName, "env": cfg.AppEnv}, "service healthy")
	})

	mux.HandleFunc("/", func(w http.ResponseWriter, r *http.Request) {
		if r.URL.Path != "/" {
			response.WriteError(w, apperror.NewNotFound("resource not found", nil))
			return
		}
		response.WriteSuccess(w, map[string]string{"name": cfg.AppName}, "bitepin api")
	})

	session := Chain(http.HandlerFunc(authHandler.Session), SupabaseTokenMiddleware(tokenVerifier))
	mux.Handle("POST /api/v1/auth/session", session)
	mux.HandleFunc("POST /api/v1/auth/register", authHandler.Register)
	mux.HandleFunc("POST /api/v1/auth/login", authHandler.Login)
	mux.HandleFunc("POST /api/v1/auth/email/verify", authHandler.VerifyEmail)
	mux.HandleFunc("POST /api/v1/auth/email/resend", authHandler.ResendConfirmation)
	mux.HandleFunc("POST /api/v1/auth/session/refresh", authHandler.Refresh)
	mux.Handle("POST /api/v1/auth/logout", Chain(http.HandlerFunc(authHandler.Logout), SupabaseTokenMiddleware(tokenVerifier)))

	merchant := func(handler http.HandlerFunc) http.Handler {
		return Chain(handler, AuthMiddleware(tokenVerifier, profiles), RequireRole(domain.RoleMerchant))
	}
	customer := func(handler http.HandlerFunc) http.Handler {
		return Chain(handler, AuthMiddleware(tokenVerifier, profiles), RequireRole(domain.RoleCustomer))
	}
	member := func(handler http.HandlerFunc) http.Handler {
		return Chain(handler, AuthMiddleware(tokenVerifier, profiles), RequireRole(domain.RoleCustomer, domain.RoleMerchant))
	}
	mux.Handle("POST /api/v1/stores", merchant(storeHandler.Create))
	mux.Handle("GET /api/v1/stores/mine", merchant(storeHandler.Mine))
	mux.Handle("PATCH /api/v1/stores/{id}", merchant(storeHandler.Update))
	mux.Handle("PATCH /api/v1/stores/{id}/status", merchant(storeHandler.UpdateStatus))
	mux.HandleFunc("GET /api/v1/stores/search", storeHandler.Search)
	mux.HandleFunc("GET /api/v1/stores/{id}", storeHandler.Get)
	mux.Handle("POST /api/v1/media/images", member(mediaHandler.UploadImage))
	mux.Handle("POST /api/v1/media/videos/signature", customer(mediaHandler.SignVideo))
	mux.Handle("POST /api/v1/discovery/posts", customer(discoveryHandler.Create))
	mux.Handle("GET /api/v1/discovery/posts", member(discoveryHandler.List))
	mux.Handle("GET /api/v1/profile/me", member(profileHandler.Get))
	mux.Handle("PATCH /api/v1/profile/me", member(profileHandler.Update))
	mux.Handle("GET /api/v1/profile/me/badges", customer(profileHandler.Badges))

	return Chain(
		mux,
		Recovery,
		SecurityHeaders,
		CORS(cfg.Origins, cfg.AppEnv == "development"),
		RateLimiter(cfg.RateLimitPerMinute, time.Minute),
	)
}
