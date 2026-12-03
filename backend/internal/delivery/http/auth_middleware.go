package httpdelivery

import (
	"context"
	"net/http"
	"strings"

	"github.com/bitepin/backend/internal/domain"
	"github.com/bitepin/backend/pkg/apperror"
	"github.com/bitepin/backend/pkg/response"
)

type authContextKey struct{}

func AuthMiddleware(verifier domain.AccessTokenVerifier) Middleware {
	return func(next http.Handler) http.Handler {
		return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			header := strings.TrimSpace(r.Header.Get("Authorization"))
			scheme, token, found := strings.Cut(header, " ")
			if !found || !strings.EqualFold(scheme, "Bearer") || strings.TrimSpace(token) == "" {
				response.WriteError(w, apperror.NewUnauthorized("bearer access token required", nil))
				return
			}

			claims, err := verifier.VerifyAccessToken(strings.TrimSpace(token))
			if err != nil {
				response.WriteError(w, apperror.NewUnauthorized("invalid or expired access token", err))
				return
			}
			ctx := context.WithValue(r.Context(), authContextKey{}, claims)
			next.ServeHTTP(w, r.WithContext(ctx))
		})
	}
}

func RequireRole(roles ...domain.Role) Middleware {
	allowed := make(map[domain.Role]struct{}, len(roles))
	for _, role := range roles {
		allowed[role] = struct{}{}
	}

	return func(next http.Handler) http.Handler {
		return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			claims, ok := r.Context().Value(authContextKey{}).(*domain.AccessTokenClaims)
			if !ok || claims == nil {
				response.WriteError(w, apperror.NewUnauthorized("authentication required", nil))
				return
			}
			if _, ok := allowed[claims.Role]; !ok {
				response.WriteError(w, apperror.NewForbidden("insufficient role permissions", nil))
				return
			}
			next.ServeHTTP(w, r)
		})
	}
}

func AuthClaimsFromContext(ctx context.Context) (*domain.AccessTokenClaims, bool) {
	claims, ok := ctx.Value(authContextKey{}).(*domain.AccessTokenClaims)
	return claims, ok && claims != nil
}
