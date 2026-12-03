---
applyTo: "**/*.go"
---
# BITEPIN GOLANG CLEAN ARCHITECTURE & SECURITY STANDARDS

Follow `AGENTS.md` strictly. Every Go file generated MUST obey these rules:

## 1. CLEAN ARCHITECTURE LAYERS

- `cmd/api/main.go`: Entrypoint, config loader, dependency wiring, graceful shutdown.
- `internal/domain/`: Pure entities (`User`, `Store`, `DiscoveryPost`, `Badge`), domain errors, constants (`Role`, `Category`, `StoreStatus`), and repository/storage interfaces. Zero external framework imports.
- `internal/usecase/`: Business rules (e.g., max 3 stores per Merchant, store ownership check, realtime email OTP verification, badge awarding).
- `internal/repository/postgres/`: Parameterized SQL (`pgx` / `sqlc`) + PostGIS spatial queries (`ST_DWithin`, `ST_MakeEnvelope`) optimized for Mapbox markers.
- `internal/repository/redis/`: Token refresh rotation, OTP codes, rate limiting, and geospatial/feed caching.
- `internal/infrastructure/`:
  - `storage/r2/`: Cloudflare R2 S3-compatible client for image uploads/presigned URLs.
  - `storage/cloudinary/`: Cloudinary SDK/signature client for video uploads.
  - `mailer/`: Realtime email verification sender.
- `internal/delivery/http/`: Handlers, request/response DTOs, validation, and middlewares (JWT Auth, RBAC `CUSTOMER`/`MERCHANT`, Rate Limiter, Secure Headers).
- `migrations/`: Sequential `*.up.sql` and `*.down.sql` files.

## 2. SECURITY & PERFORMANCE

- Validate all inputs at delivery layer and enforce business invariants at usecase layer.
- Never trust client-supplied `user_id` or `role`; extract strictly from verified JWT claims.
- Optimize Mapbox marker endpoints to return minimal lightweight JSON (`id`, `name`, `category`, `status`, `lat`, `lng`, `thumbnail_url`).
