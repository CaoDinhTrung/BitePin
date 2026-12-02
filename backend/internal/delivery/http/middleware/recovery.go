package middleware

import (
	"log"
	"net/http"

	"github.com/bitepin/backend/pkg/apperror"
	"github.com/bitepin/backend/pkg/response"
)

func Recovery(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		defer func() {
			if recovered := recover(); recovered != nil {
				log.Printf("panic recovered: %v", recovered)
				response.WriteError(w, apperror.NewInternal("Internal server error", nil))
			}
		}()
		next.ServeHTTP(w, r)
	})
}
