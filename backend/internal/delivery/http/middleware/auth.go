package middleware

import (
	"context"
	"crypto/rsa"
	"crypto/x509"
	"encoding/pem"
	"errors"
	"net/http"
	"strings"

	"github.com/bitepin/backend/pkg/apperror"
	"github.com/bitepin/backend/pkg/response"
	"github.com/golang-jwt/jwt/v5"
)

type contextKey string

const (
	ClaimsContextKey contextKey = "jwt_claims"
)

const (
	RoleMerchant = "merchant"
	RoleCustomer = "customer"
	RoleAdmin    = "admin"
)

type Claims struct {
	Role string `json:"role"`
	jwt.RegisteredClaims
}

func LoadRSAPublicKey(pemKey string) (*rsa.PublicKey, error) {
	pemKey = normalizePEM(pemKey)
	block, _ := pem.Decode([]byte(pemKey))
	if block == nil {
		return nil, errors.New("invalid RSA public key PEM")
	}
	if parsed, err := x509.ParsePKIXPublicKey(block.Bytes); err == nil {
		publicKey, ok := parsed.(*rsa.PublicKey)
		if !ok {
			return nil, errors.New("PEM does not contain an RSA public key")
		}
		return publicKey, nil
	}
	publicKey, err := x509.ParsePKCS1PublicKey(block.Bytes)
	if err != nil {
		return nil, err
	}
	return publicKey, nil
}

func normalizePEM(raw string) string {
	trimmed := strings.TrimSpace(raw)
	trimmed = strings.Trim(trimmed, `"`)
	// Support .env values that keep escaped newlines as literal "\\n".
	return strings.ReplaceAll(trimmed, `\n`, "\n")
}

func AuthMiddleware(publicKey *rsa.PublicKey, allowedRoles ...string) func(http.Handler) http.Handler {
	allowed := make(map[string]struct{}, len(allowedRoles))
	for _, role := range allowedRoles {
		allowed[role] = struct{}{}
	}

	return func(next http.Handler) http.Handler {
		return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			header := r.Header.Get("Authorization")
			parts := strings.SplitN(header, " ", 2)
			if len(parts) != 2 || !strings.EqualFold(parts[0], "Bearer") {
				response.WriteError(w, apperror.NewUnauthorized("Missing bearer token", nil))
				return
			}

			token, err := jwt.ParseWithClaims(parts[1], &Claims{}, func(token *jwt.Token) (interface{}, error) {
				if token.Method.Alg() != jwt.SigningMethodRS256.Alg() {
					return nil, errors.New("unexpected JWT signing method")
				}
				return publicKey, nil
			}, jwt.WithValidMethods([]string{jwt.SigningMethodRS256.Alg()}))
			if err != nil || !token.Valid {
				response.WriteError(w, apperror.NewUnauthorized("Invalid or expired token", err))
				return
			}

			claims, ok := token.Claims.(*Claims)
			if !ok {
				response.WriteError(w, apperror.NewUnauthorized("Invalid token claims", nil))
				return
			}
			if len(allowed) > 0 {
				if _, ok := allowed[claims.Role]; !ok {
					response.WriteError(w, apperror.NewForbidden("Insufficient role", nil))
					return
				}
			}

			ctx := context.WithValue(r.Context(), ClaimsContextKey, claims)
			next.ServeHTTP(w, r.WithContext(ctx))
		})
	}
}

func ClaimsFromContext(ctx context.Context) (*Claims, bool) {
	claims, ok := ctx.Value(ClaimsContextKey).(*Claims)
	return claims, ok
}
