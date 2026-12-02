package middleware

import (
	"net/http"

	"github.com/bitepin/backend/pkg/response"
)

func CORS(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Access-Control-Allow-Origin", "*")
		w.Header().Set("Access-Control-Allow-Methods", "GET, POST, PUT, PATCH, DELETE, OPTIONS")
		w.Header().Set("Access-Control-Allow-Headers", "Authorization, Content-Type, Accept, X-Request-ID")
		if r.Method == http.MethodOptions {
			response.WriteSuccess(w, map[string]bool{"ok": true}, "CORS preflight accepted")
			return
		}
		next.ServeHTTP(w, r)
	})
}
