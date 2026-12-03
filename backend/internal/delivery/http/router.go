package httpdelivery

import (
	"net/http"
	"time"

	"github.com/bitepin/backend/internal/infrastructure/config"
	"github.com/bitepin/backend/pkg/apperror"
	"github.com/bitepin/backend/pkg/response"
)

func NewRouter(cfg *config.Config) http.Handler {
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

	return Chain(
		mux,
		Recovery,
		SecurityHeaders,
		CORS(cfg.Origins),
		RateLimiter(cfg.RateLimitPerMinute, time.Minute),
	)
}
