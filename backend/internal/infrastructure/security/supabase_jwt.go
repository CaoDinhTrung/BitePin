package security

import (
	"context"
	"crypto/ecdsa"
	"crypto/ed25519"
	"crypto/elliptic"
	"crypto/rsa"
	"encoding/base64"
	"encoding/json"
	"fmt"
	"io"
	"math/big"
	"net/http"
	"strings"
	"sync"
	"time"

	"github.com/bitepin/backend/internal/domain"
	"github.com/golang-jwt/jwt/v5"
)

type SupabaseJWTVerifier struct {
	issuer    string
	client    *http.Client
	mu        sync.RWMutex
	keys      map[string]interface{}
	expiresAt time.Time
}

type supabaseJWTClaims struct {
	Email       string `json:"email"`
	Role        string `json:"role"`
	IsAnonymous bool   `json:"is_anonymous"`
	jwt.RegisteredClaims
}

type jsonWebKeySet struct {
	Keys []jsonWebKey `json:"keys"`
}

type jsonWebKey struct {
	KeyID string `json:"kid"`
	Type  string `json:"kty"`
	Alg   string `json:"alg"`
	N     string `json:"n"`
	E     string `json:"e"`
	Curve string `json:"crv"`
	X     string `json:"x"`
	Y     string `json:"y"`
}

func NewSupabaseJWTVerifier(projectURL string) (*SupabaseJWTVerifier, error) {
	projectURL = strings.TrimRight(strings.TrimSpace(projectURL), "/")
	if projectURL == "" || !strings.HasPrefix(projectURL, "https://") {
		return nil, fmt.Errorf("Supabase URL must be an HTTPS URL")
	}
	return &SupabaseJWTVerifier{
		issuer: projectURL + "/auth/v1",
		client: &http.Client{Timeout: 5 * time.Second},
	}, nil
}

func (v *SupabaseJWTVerifier) VerifyAccessToken(rawToken string) (*domain.SupabaseIdentity, error) {
	claims := &supabaseJWTClaims{}
	token, err := jwt.ParseWithClaims(rawToken, claims, func(token *jwt.Token) (interface{}, error) {
		if token.Method.Alg() != "RS256" && token.Method.Alg() != "ES256" &&
			token.Method.Alg() != "ES384" && token.Method.Alg() != "ES512" &&
			token.Method.Alg() != "EdDSA" {
			return nil, fmt.Errorf("unsupported Supabase JWT signing algorithm")
		}
		keyID, ok := token.Header["kid"].(string)
		if !ok || keyID == "" {
			return nil, fmt.Errorf("Supabase JWT key ID is missing")
		}
		return v.keyForID(keyID)
	}, jwt.WithIssuer(v.issuer), jwt.WithAudience("authenticated"), jwt.WithValidMethods([]string{"RS256", "ES256", "ES384", "ES512", "EdDSA"}))
	if err != nil {
		return nil, fmt.Errorf("verify Supabase JWT: %w", err)
	}
	if !token.Valid || claims.Subject == "" || claims.Email == "" || claims.Role != "authenticated" || claims.IsAnonymous {
		return nil, domain.ErrInvalidAccessToken
	}
	return &domain.SupabaseIdentity{UserID: claims.Subject, Email: claims.Email}, nil
}

func (v *SupabaseJWTVerifier) keyForID(keyID string) (interface{}, error) {
	v.mu.RLock()
	key, exists := v.keys[keyID]
	validCache := time.Now().Before(v.expiresAt)
	v.mu.RUnlock()
	if exists && validCache {
		return key, nil
	}
	if err := v.refreshKeys(context.Background()); err != nil {
		return nil, err
	}
	v.mu.RLock()
	key, exists = v.keys[keyID]
	v.mu.RUnlock()
	if !exists {
		return nil, fmt.Errorf("Supabase JWT signing key was not found")
	}
	return key, nil
}

func (v *SupabaseJWTVerifier) refreshKeys(ctx context.Context) error {
	request, err := http.NewRequestWithContext(ctx, http.MethodGet, v.issuer+"/.well-known/jwks.json", nil)
	if err != nil {
		return err
	}
	response, err := v.client.Do(request)
	if err != nil {
		return fmt.Errorf("load Supabase signing keys: %w", err)
	}
	defer response.Body.Close()
	if response.StatusCode != http.StatusOK {
		return fmt.Errorf("load Supabase signing keys: unexpected status %d", response.StatusCode)
	}
	var set jsonWebKeySet
	if err := json.NewDecoder(io.LimitReader(response.Body, 1<<20)).Decode(&set); err != nil {
		return fmt.Errorf("decode Supabase signing keys: %w", err)
	}
	keys := make(map[string]interface{}, len(set.Keys))
	for _, item := range set.Keys {
		parsed, err := parseJSONWebKey(item)
		if err == nil && item.KeyID != "" {
			keys[item.KeyID] = parsed
		}
	}
	if len(keys) == 0 {
		return fmt.Errorf("Supabase signing key set is empty or unsupported")
	}
	v.mu.Lock()
	v.keys = keys
	v.expiresAt = time.Now().Add(10 * time.Minute)
	v.mu.Unlock()
	return nil
}

func parseJSONWebKey(key jsonWebKey) (interface{}, error) {
	switch key.Type {
	case "RSA":
		modulus, err := decodeBase64URLInteger(key.N)
		if err != nil {
			return nil, err
		}
		exponentBytes, err := base64.RawURLEncoding.DecodeString(key.E)
		if err != nil || len(exponentBytes) == 0 || len(exponentBytes) > 4 {
			return nil, fmt.Errorf("invalid RSA exponent")
		}
		exponent := 0
		for _, part := range exponentBytes {
			exponent = exponent<<8 | int(part)
		}
		if exponent < 3 || exponent%2 == 0 {
			return nil, fmt.Errorf("invalid RSA exponent")
		}
		return &rsa.PublicKey{N: modulus, E: exponent}, nil
	case "EC":
		curve, err := jwtCurve(key.Curve)
		if err != nil {
			return nil, err
		}
		x, err := decodeBase64URLInteger(key.X)
		if err != nil {
			return nil, err
		}
		y, err := decodeBase64URLInteger(key.Y)
		if err != nil || !curve.IsOnCurve(x, y) {
			return nil, fmt.Errorf("invalid EC public key")
		}
		return &ecdsa.PublicKey{Curve: curve, X: x, Y: y}, nil
	case "OKP":
		if key.Curve != "Ed25519" {
			return nil, fmt.Errorf("unsupported OKP curve")
		}
		publicKey, err := base64.RawURLEncoding.DecodeString(key.X)
		if err != nil || len(publicKey) != ed25519.PublicKeySize {
			return nil, fmt.Errorf("invalid Ed25519 public key")
		}
		return ed25519.PublicKey(publicKey), nil
	default:
		return nil, fmt.Errorf("unsupported JSON web key type")
	}
}

func jwtCurve(name string) (elliptic.Curve, error) {
	switch name {
	case "P-256":
		return elliptic.P256(), nil
	case "P-384":
		return elliptic.P384(), nil
	case "P-521":
		return elliptic.P521(), nil
	default:
		return nil, fmt.Errorf("unsupported EC curve")
	}
}

func decodeBase64URLInteger(value string) (*big.Int, error) {
	decoded, err := base64.RawURLEncoding.DecodeString(value)
	if err != nil || len(decoded) == 0 {
		return nil, fmt.Errorf("invalid base64url integer")
	}
	return new(big.Int).SetBytes(decoded), nil
}
