package main

import (
	"context"
	"log"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	"github.com/bitepin/backend/internal/delivery/http/auth"
	"github.com/bitepin/backend/internal/delivery/http/merchant"
	"github.com/bitepin/backend/internal/delivery/http/middleware"
	"github.com/bitepin/backend/internal/repository"
	authrepo "github.com/bitepin/backend/internal/repository/auth"
	kycrepo "github.com/bitepin/backend/internal/repository/kyc"
	authusecase "github.com/bitepin/backend/internal/usecase/auth"
	kycusecase "github.com/bitepin/backend/internal/usecase/kyc"
	crypto "github.com/bitepin/backend/pkg/crypto"
	"github.com/bitepin/backend/pkg/response"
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
	mux.Handle("/api/v1/merchant/", middleware.AuthMiddleware(publicKey, middleware.RoleMerchant)(kycMux))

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
