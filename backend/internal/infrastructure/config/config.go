package config

import (
	"errors"
	"os"
	"strconv"
	"strings"

	"github.com/joho/godotenv"
)

type Config struct {
	AppName string
	AppEnv  string
	AppPort string
	Origins []string

	DatabaseURL string
	DBMaxConns  int32
	DBMinConns  int32

	RedisURL string

	RateLimitPerMinute int

	JWTPrivateKey            string
	JWTPublicKey             string
	JWTAccessTokenTTLMinutes int
	JWTRefreshTokenTTLHours  int
	JWTIssuer                string

	SMTPHost      string
	SMTPPort      string
	SMTPUser      string
	SMTPPassword  string
	SMTPFromEmail string
	SMTPFromName  string

	R2AccountID       string
	R2AccessKeyID     string
	R2SecretAccessKey string
	R2BucketName      string
	R2PublicBaseURL   string

	CloudinaryCloudName    string
	CloudinaryAPIKey       string
	CloudinaryAPISecret    string
	CloudinaryUploadFolder string
}

func Load() *Config {
	if err := godotenv.Load(); errors.Is(err, os.ErrNotExist) {
		_ = godotenv.Load("../.env")
	}

	return &Config{
		AppName: getEnv("APP_NAME", "bitepin-api"),
		AppEnv:  getEnv("APP_ENV", "development"),
		AppPort: getEnv("APP_PORT", "8080"),
		Origins: parseCSV(getEnv("ALLOWED_ORIGINS", "http://localhost:3000,http://localhost:8080")),

		DatabaseURL: getEnv("DATABASE_URL", "postgres://bitepin_user:change_me@localhost:5432/bitepin_db?sslmode=disable"),
		DBMaxConns:  int32(getEnvAsInt("DB_MAX_CONNS", 25)),
		DBMinConns:  int32(getEnvAsInt("DB_MIN_CONNS", 5)),

		RedisURL: getEnv("REDIS_URL", "redis://localhost:6379/0"),

		RateLimitPerMinute: getEnvAsInt("RATE_LIMIT_PER_MINUTE", 120),

		JWTPrivateKey:            getEnv("JWT_PRIVATE_KEY", ""),
		JWTPublicKey:             getEnv("JWT_PUBLIC_KEY", ""),
		JWTAccessTokenTTLMinutes: getEnvAsInt("JWT_ACCESS_TOKEN_TTL_MINUTES", 15),
		JWTRefreshTokenTTLHours:  getEnvAsInt("JWT_REFRESH_TOKEN_TTL_HOURS", 720),
		JWTIssuer:                getEnv("JWT_ISSUER", "bitepin-auth"),

		SMTPHost:      getEnv("SMTP_HOST", "smtp.gmail.com"),
		SMTPPort:      getEnv("SMTP_PORT", "587"),
		SMTPUser:      getEnv("SMTP_USER", ""),
		SMTPPassword:  getEnv("SMTP_PASSWORD", ""),
		SMTPFromEmail: getEnv("SMTP_FROM_EMAIL", ""),
		SMTPFromName:  getEnv("SMTP_FROM_NAME", "BitePin"),

		R2AccountID:       getEnv("R2_ACCOUNT_ID", ""),
		R2AccessKeyID:     getEnv("R2_ACCESS_KEY_ID", ""),
		R2SecretAccessKey: getEnv("R2_SECRET_ACCESS_KEY", ""),
		R2BucketName:      getEnv("R2_BUCKET_NAME", "bitepin-images"),
		R2PublicBaseURL:   getEnv("R2_PUBLIC_BASE_URL", ""),

		CloudinaryCloudName:    getEnv("CLOUDINARY_CLOUD_NAME", ""),
		CloudinaryAPIKey:       getEnv("CLOUDINARY_API_KEY", ""),
		CloudinaryAPISecret:    getEnv("CLOUDINARY_API_SECRET", ""),
		CloudinaryUploadFolder: getEnv("CLOUDINARY_UPLOAD_FOLDER", "bitepin/discovery_videos"),
	}
}

func getEnv(key, fallback string) string {
	value := strings.TrimSpace(os.Getenv(key))
	if value == "" {
		return fallback
	}
	return value
}

func getEnvAsInt(key string, fallback int) int {
	value := strings.TrimSpace(os.Getenv(key))
	if value == "" {
		return fallback
	}
	parsed, err := strconv.Atoi(value)
	if err != nil {
		return fallback
	}
	return parsed
}

func parseCSV(value string) []string {
	parts := strings.Split(value, ",")
	result := make([]string, 0, len(parts))
	for _, part := range parts {
		item := strings.TrimSpace(part)
		if item != "" {
			result = append(result, item)
		}
	}
	return result
}
