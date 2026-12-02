package main

import (
	"context"
	"log"
	"net/http"
	"os"
	"os/signal"
	"strconv"
	"syscall"
	"time"

	"github.com/bitepin/backend/internal/delivery/http/admin"
	"github.com/bitepin/backend/internal/delivery/http/auth"
	"github.com/bitepin/backend/internal/delivery/http/customer"
	"github.com/bitepin/backend/internal/delivery/http/merchant"
	"github.com/bitepin/backend/internal/delivery/http/middleware"
	"github.com/bitepin/backend/internal/repository"
	authrepo "github.com/bitepin/backend/internal/repository/auth"
	discoveryrepo "github.com/bitepin/backend/internal/repository/discovery"
	kycrepo "github.com/bitepin/backend/internal/repository/kyc"
	moderationrepo "github.com/bitepin/backend/internal/repository/moderation"
	storerepo "github.com/bitepin/backend/internal/repository/store"
	authusecase "github.com/bitepin/backend/internal/usecase/auth"
	discoveryusecase "github.com/bitepin/backend/internal/usecase/discovery"
	kycusecase "github.com/bitepin/backend/internal/usecase/kyc"
	mediausecase "github.com/bitepin/backend/internal/usecase/media"
	moderationusecase "github.com/bitepin/backend/internal/usecase/moderation"
	storeusecase "github.com/bitepin/backend/internal/usecase/store"
	crypto "github.com/bitepin/backend/pkg/crypto"
	"github.com/bitepin/backend/pkg/response"
	"github.com/bitepin/backend/pkg/storage"
	"github.com/joho/godotenv"
)

func main() {
	_ = godotenv.Load()
	ctx := context.Background()

	databaseURL := os.Getenv("DATABASE_URL")
	redisURL := os.Getenv("REDIS_URL")
	if databaseURL == "" || redisURL == "" {
		log.Fatal("DATABASE_URL and REDIS_URL are required")
	}

	pool, err := repository.NewPostgresPool(ctx, databaseURL)
	if err != nil {
		log.Fatalf("postgres: %v", err)
	}
	defer pool.Close()
	redisClient, err := repository.NewRedisClient(ctx, redisURL)
	if err != nil {
		log.Fatalf("redis: %v", err)
	}
	defer redisClient.Close()

	privateKeyPEM := os.Getenv("JWT_PRIVATE_KEY")
	publicKeyPEM := os.Getenv("JWT_PUBLIC_KEY")
	if privateKeyPEM == "" || publicKeyPEM == "" {
		log.Fatal("JWT_PRIVATE_KEY and JWT_PUBLIC_KEY are required")
	}
	publicKey, err := middleware.LoadRSAPublicKey(publicKeyPEM)
	if err != nil {
		log.Fatalf("JWT public key: %v", err)
	}

	aesKey := os.Getenv("AES_256_GCM_KEY")
	cipher, err := crypto.NewAESGCMFromBase64(aesKey)
	if err != nil {
		log.Fatalf("AES-256-GCM key: %v", err)
	}

	authUsers := authrepo.NewPostgresRepository(pool)
	authSessions := authrepo.NewRedisRepository(redisClient)
	authService, err := authusecase.NewService(authUsers, authSessions, privateKeyPEM)
	if err != nil {
		log.Fatalf("auth service: %v", err)
	}
	authHandler := auth.NewHandler(authService)

	kycRepo := kycrepo.NewPostgresRepository(pool)
	kycService := kycusecase.NewService(kycRepo, cipher)
	kycHandler := merchant.NewKYCHandler(kycService)

	storeRepo := storerepo.NewPostgresRepository(pool)
	storeService := storeusecase.NewService(storeRepo)
	storeHandler := merchant.NewStoreHandler(storeService)

	r2, err := storage.NewR2(storage.R2Config{
		AccountID:       os.Getenv("R2_ACCOUNT_ID"),
		AccessKeyID:     os.Getenv("R2_ACCESS_KEY_ID"),
		SecretAccessKey: os.Getenv("R2_SECRET_ACCESS_KEY"),
		Bucket:          firstNonEmptyEnv("R2_BUCKET", "R2_BUCKET_NAME"),
		PublicBaseURL:   firstNonEmptyEnv("R2_PUBLIC_BASE_URL", "R2_PUBLIC_URL"),
	})
	if err != nil {
		log.Fatalf("R2: %v", err)
	}
	cloudinary, err := storage.NewCloudinary(os.Getenv("CLOUDINARY_CLOUD_NAME"), os.Getenv("CLOUDINARY_API_KEY"), os.Getenv("CLOUDINARY_API_SECRET"))
	if err != nil {
		log.Fatalf("Cloudinary: %v", err)
	}
	mediaService := mediausecase.NewService(r2, cloudinary)
	mediaHandler := merchant.NewMediaHandler(mediaService)

	moderationRepository := moderationrepo.NewPostgresRepository(pool)
	moderationService := moderationusecase.NewService(moderationRepository)
	merchantCertificateHandler := merchant.NewCertificateHandler(moderationService)
	adminCertificateHandler := admin.NewCertificateHandler(moderationService)

	discoveryDB := discoveryrepo.NewPostgresRepository(pool)
	discoveryCache := discoveryrepo.NewRedisRepository(redisClient)
	discoveryService := discoveryusecase.NewService(discoveryDB, discoveryCache, discoveryusecase.Config{
		NearbyCacheTTL:  envDurationSeconds("DISCOVERY_NEARBY_CACHE_TTL_SECONDS", 60),
		DetailCacheTTL:  envDurationSeconds("DISCOVERY_DETAIL_CACHE_TTL_SECONDS", 60),
		NearbyRateLimit: envInt("DISCOVERY_NEARBY_RATE_LIMIT_PER_MINUTE", 60),
		DetailRateLimit: envInt("DISCOVERY_DETAIL_RATE_LIMIT_PER_MINUTE", 120),
		RateLimitWindow: envDurationSeconds("DISCOVERY_RATE_LIMIT_WINDOW_SECONDS", 60),
	})
	discoveryHandler := customer.NewDiscoveryHandler(discoveryService)

	mux := http.NewServeMux()
	mux.HandleFunc("/health", func(w http.ResponseWriter, r *http.Request) {
		response.WriteSuccess(w, map[string]string{"status": "ok"}, "API is healthy")
	})
	mux.HandleFunc("POST /api/v1/auth/social", authHandler.Social)
	mux.HandleFunc("POST /api/v1/auth/phone/otp", authHandler.RequestOTP)
	mux.HandleFunc("POST /api/v1/auth/phone/verify", authHandler.VerifyOTP)
	mux.HandleFunc("POST /api/v1/auth/refresh", authHandler.Refresh)
	mux.HandleFunc("POST /api/v1/auth/logout", authHandler.Logout)

	kycMux := http.NewServeMux()
	kycMux.HandleFunc("POST /api/v1/merchant/kyc", kycHandler.Submit)
	kycMux.HandleFunc("POST /api/v1/merchant/stores", storeHandler.Create)
	kycMux.HandleFunc("GET /api/v1/merchant/stores", storeHandler.List)
	kycMux.HandleFunc("GET /api/v1/merchant/stores/{id}", storeHandler.Get)
	kycMux.HandleFunc("PUT /api/v1/merchant/stores/{id}", storeHandler.Update)
	kycMux.HandleFunc("DELETE /api/v1/merchant/stores/{id}", storeHandler.Delete)
	kycMux.HandleFunc("PATCH /api/v1/merchant/stores/{id}/open", storeHandler.SetOpen)
	kycMux.HandleFunc("GET /api/v1/merchant/stores/{id}/certificates", merchantCertificateHandler.ListByStore)
	kycMux.HandleFunc("POST /api/v1/media/r2/presign", mediaHandler.R2)
	kycMux.HandleFunc("POST /api/v1/media/stores/{id}/video/sign", mediaHandler.Video)
	mux.Handle("/api/v1/merchant/", middleware.AuthMiddleware(publicKey, middleware.RoleMerchant)(kycMux))

	adminMux := http.NewServeMux()
	adminMux.HandleFunc("GET /api/v1/admin/certificates/pending", adminCertificateHandler.Pending)
	adminMux.HandleFunc("PATCH /api/v1/admin/certificates/{id}/approve", adminCertificateHandler.Approve)
	adminMux.HandleFunc("PATCH /api/v1/admin/certificates/{id}/reject", adminCertificateHandler.Reject)
	mux.Handle("/api/v1/admin/", middleware.AuthMiddleware(publicKey, middleware.RoleAdmin)(adminMux))

	mux.HandleFunc("GET /api/v1/stores/nearby", discoveryHandler.Nearby)
	mux.HandleFunc("GET /api/v1/stores/{id}", discoveryHandler.Detail)

	customerMux := http.NewServeMux()
	mux.Handle("/api/v1/customer/", middleware.AuthMiddleware(publicKey, middleware.RoleCustomer)(customerMux))

	handler := middleware.Recovery(middleware.RequestLogger(middleware.CORS(mux)))
	server := &http.Server{
		Addr:              ":8080",
		Handler:           handler,
		ReadHeaderTimeout: 10 * time.Second,
	}

	go func() {
		log.Printf("BitePin API listening on %s", server.Addr)
		if err := server.ListenAndServe(); err != nil && err != http.ErrServerClosed {
			log.Printf("HTTP server error: %v", err)
		}
	}()

	stop := make(chan os.Signal, 1)
	signal.Notify(stop, os.Interrupt, syscall.SIGTERM)
	<-stop
	shutdownCtx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()
	if err := server.Shutdown(shutdownCtx); err != nil {
		log.Printf("shutdown error: %v", err)
	}
	log.Println("BitePin API stopped")
}

func firstNonEmptyEnv(keys ...string) string {
	for _, key := range keys {
		value := os.Getenv(key)
		if value != "" {
			return value
		}
	}
	return ""
}

func envInt(key string, fallback int) int {
	raw := os.Getenv(key)
	if raw == "" {
		return fallback
	}
	parsed, err := strconv.Atoi(raw)
	if err != nil || parsed <= 0 {
		return fallback
	}
	return parsed
}

func envDurationSeconds(key string, fallbackSeconds int) time.Duration {
	seconds := envInt(key, fallbackSeconds)
	return time.Duration(seconds) * time.Second
}
