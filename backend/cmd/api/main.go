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
	"github.com/bitepin/backend/internal/infrastructure/mailer"
	"github.com/bitepin/backend/internal/infrastructure/security"
	"github.com/bitepin/backend/internal/repository/postgres"
	redisrepo "github.com/bitepin/backend/internal/repository/redis"
	authusecase "github.com/bitepin/backend/internal/usecase/auth"
	storeusecase "github.com/bitepin/backend/internal/usecase/store"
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

	jwtService, err := security.NewJWTService(
		cfg.JWTPrivateKey,
		cfg.JWTPublicKey,
		cfg.JWTIssuer,
		time.Duration(cfg.JWTAccessTokenTTLMinutes)*time.Minute,
	)
	if err != nil {
		log.Fatalf("JWT configuration invalid: %v", err)
	}

	authStore := redisrepo.NewAuthStore(redisClient)
	authService, err := authusecase.NewService(
		postgres.NewAuthRepository(pgPool),
		authStore,
		authStore,
		security.Argon2idPasswordHasher{},
		jwtService,
		mailer.NewSMTPMailer(
			cfg.SMTPHost,
			cfg.SMTPPort,
			cfg.SMTPUser,
			cfg.SMTPPassword,
			cfg.SMTPFromEmail,
			cfg.SMTPFromName,
		),
		time.Duration(cfg.JWTRefreshTokenTTLHours)*time.Hour,
	)
	if err != nil {
		log.Fatalf("Auth configuration invalid: %v", err)
	}
	storeService := storeusecase.NewService(postgres.NewStoreRepository(pgPool), redisrepo.NewStoreCache(redisClient))
	router := httpdelivery.NewRouter(cfg, httpdelivery.NewAuthHandler(authService), httpdelivery.NewStoreHandler(storeService), jwtService)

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
