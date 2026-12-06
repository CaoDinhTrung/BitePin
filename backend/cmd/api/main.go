package main

import (
	"context"
	"errors"
	"log"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	httpdelivery "github.com/bitepin/backend/internal/delivery/http"
	"github.com/bitepin/backend/internal/infrastructure/config"
	"github.com/bitepin/backend/internal/infrastructure/security"
	cloudinaryinfra "github.com/bitepin/backend/internal/infrastructure/storage/cloudinary"
	mediainfra "github.com/bitepin/backend/internal/infrastructure/storage/r2"
	"github.com/bitepin/backend/internal/repository/postgres"
	redisrepo "github.com/bitepin/backend/internal/repository/redis"
	authusecase "github.com/bitepin/backend/internal/usecase/auth"
	discoveryusecase "github.com/bitepin/backend/internal/usecase/discovery"
	mediausecase "github.com/bitepin/backend/internal/usecase/media"
	profileusecase "github.com/bitepin/backend/internal/usecase/profile"
	storeusecase "github.com/bitepin/backend/internal/usecase/store"
	"github.com/bitepin/backend/pkg/storage"
)

func main() {
	cfg := config.Load()

	ctx, cancel := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	defer cancel()

	pgPool, err := postgres.NewPool(ctx, cfg.DatabaseURL, cfg.DBMaxConns, cfg.DBMinConns)
	if err != nil {
		log.Fatalf("postgres connect failed: %v", err)
	}
	defer pgPool.Close()

	redisClient, err := redisrepo.NewClient(ctx, cfg.RedisURL)
	if err != nil {
		log.Fatalf("redis connect failed: %v", err)
	}
	defer func() {
		_ = redisClient.Close()
	}()

	tokenVerifier, err := security.NewSupabaseJWTVerifier(cfg.SupabaseURL)
	if err != nil {
		log.Fatalf("Supabase JWT configuration invalid: %v", err)
	}
	supabaseUserClient, err := security.NewSupabaseUserClient(cfg.SupabaseURL, cfg.SupabasePublishableKey, cfg.SupabaseAuthRedirectURL)
	if err != nil {
		log.Fatalf("Supabase Auth configuration invalid: %v", err)
	}
	authRepository := postgres.NewAuthRepository(pgPool)
	authService := authusecase.NewService(authRepository, supabaseUserClient)
	storeService := storeusecase.NewService(postgres.NewStoreRepository(pgPool), redisrepo.NewStoreCache(redisClient))
	r2Client, err := mediainfra.New(storage.R2Config{AccountID: cfg.R2AccountID, AccessKeyID: cfg.R2AccessKeyID, SecretAccessKey: cfg.R2SecretAccessKey, Bucket: cfg.R2BucketName, PublicBaseURL: cfg.R2PublicBaseURL})
	if err != nil {
		log.Fatalf("R2 configuration invalid: %v", err)
	}
	cloudinaryClient, err := cloudinaryinfra.New(cfg.CloudinaryCloudName, cfg.CloudinaryAPIKey, cfg.CloudinaryAPISecret)
	if err != nil {
		log.Fatalf("Cloudinary configuration invalid: %v", err)
	}
	discoveryRepository := postgres.NewDiscoveryRepository(pgPool)
	profileRepository := postgres.NewProfileRepository(pgPool)
	router := httpdelivery.NewRouter(
		cfg,
		httpdelivery.NewAuthHandler(authService, supabaseUserClient),
		httpdelivery.NewStoreHandler(storeService),
		tokenVerifier,
		authRepository,
		httpdelivery.NewMediaHandler(mediausecase.New(r2Client, cloudinaryClient, cfg.CloudinaryUploadFolder)),
		httpdelivery.NewDiscoveryHandler(discoveryusecase.New(discoveryRepository)),
		httpdelivery.NewProfileHandler(profileusecase.New(profileRepository)),
	)

	server := &http.Server{
		Addr:              ":" + cfg.AppPort,
		Handler:           router,
		ReadHeaderTimeout: 5 * time.Second,
		ReadTimeout:       15 * time.Second,
		WriteTimeout:      30 * time.Second,
		IdleTimeout:       60 * time.Second,
	}

	go func() {
		<-ctx.Done()
		shutdownCtx, shutdownCancel := context.WithTimeout(context.Background(), 10*time.Second)
		defer shutdownCancel()
		if err := server.Shutdown(shutdownCtx); err != nil {
			log.Printf("graceful shutdown failed: %v", err)
		}
	}()

	log.Printf("%s listening on :%s", cfg.AppName, cfg.AppPort)
	if err := server.ListenAndServe(); err != nil && !errors.Is(err, http.ErrServerClosed) {
		log.Fatalf("http server failed: %v", err)
	}
}
