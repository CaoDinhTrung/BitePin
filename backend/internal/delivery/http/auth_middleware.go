package httpdelivery

import (
	"context"
	"errors"
	"net/http"
	"strings"

	"github.com/bitepin/backend/internal/domain"
	"github.com/bitepin/backend/pkg/apperror"
	"github.com/bitepin/backend/pkg/response"
)

type authContextKey struct{}
type supabaseIdentityContextKey struct{}

type authProfileRepository interface {
	FindBySupabaseUserID(context.Context, string) (*domain.User, error)
}

func SupabaseTokenMiddleware(verifier domain.AccessTokenVerifier) Middleware {
	return func(next http.Handler) http.Handler {
		return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			identity, err := verifyBearerToken(r, verifier)
			if err != nil {
				response.WriteError(w, apperror.NewUnauthorized("valid Supabase access token required", nil))
				return
			}
			ctx := context.WithValue(r.Context(), supabaseIdentityContextKey{}, identity)
			next.ServeHTTP(w, r.WithContext(ctx))
		})
	}
}

func AuthMiddleware(verifier domain.AccessTokenVerifier, profiles authProfileRepository) Middleware {
	return func(next http.Handler) http.Handler {
		return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			identity, err := verifyBearerToken(r, verifier)
			if err != nil {
				response.WriteError(w, apperror.NewUnauthorized("valid Supabase access token required", nil))
				return
			}
			user, err := profiles.FindBySupabaseUserID(r.Context(), identity.UserID)
			if errors.Is(err, domain.ErrUserNotFound) || (err == nil && (user == nil || !user.IsEmailVerified)) {
				response.WriteError(w, apperror.NewUnauthorized("verified BitePin profile required", nil))
				return
			}
			if err != nil {
				response.WriteError(w, apperror.NewInternal("could not load authenticated profile", nil))
				return
			}
			claims := &domain.AccessTokenClaims{UserID: user.ID, Role: user.Role}
			ctx := context.WithValue(r.Context(), authContextKey{}, claims)
			next.ServeHTTP(w, r.WithContext(ctx))
		})
	}
}

func verifyBearerToken(r *http.Request, verifier domain.AccessTokenVerifier) (*domain.SupabaseIdentity, error) {
	header := strings.TrimSpace(r.Header.Get("Authorization"))
	scheme, token, found := strings.Cut(header, " ")
	if !found || !strings.EqualFold(scheme, "Bearer") || strings.TrimSpace(token) == "" {
		return nil, domain.ErrInvalidAccessToken
	}
	return verifier.VerifyAccessToken(strings.TrimSpace(token))
}

func SupabaseIdentityFromContext(ctx context.Context) (*domain.SupabaseIdentity, bool) {
	identity, ok := ctx.Value(supabaseIdentityContextKey{}).(*domain.SupabaseIdentity)
	return identity, ok && identity != nil
}

func RequireRole(roles ...domain.Role) Middleware {
	allowed := make(map[domain.Role]struct{}, len(roles))
	for _, role := range roles {
		allowed[role] = struct{}{}
	}
	return func(next http.Handler) http.Handler {
		return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			claims, ok := AuthClaimsFromContext(r.Context())
			if !ok {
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
