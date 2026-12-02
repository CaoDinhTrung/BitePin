---
applyTo: "backend/**/*.go"
---

# Go Clean Architecture & Security Skill (BitePin)

## 1. Strict Layer Separation (Under `backend/`)

- `cmd/api/`: `main.go`, config loading, DI wiring, graceful HTTP server shutdown.
- `internal/domain/`: Pure structs (Entities), domain error sentinels, Repository & UseCase interfaces. ZERO external framework/DB imports.
- `internal/usecase/`: Business rules orchestration (enforce max 3 stores/merchant, max 1 video/store, mandatory Merchant KYC).
- `internal/repository/`: PostgreSQL (`pgxpool` + PostGIS) and Redis implementations.
- `internal/delivery/http/`: Handlers, Request/Response DTOs, Middlewares (JWT RS256, RBAC, Redis Rate Limiter, Recovery).
- `pkg/`: Shared reusable packages (`response`, `apperror`, `crypto`, `storage`, `logger`, `validator`).

## 2. Unified Response & Error Handling

- ALL HTTP endpoints MUST return the single `APIResponse` struct from `pkg/response` via `response.WriteSuccess(w, ...)` and `response.WriteError(w, err)`:
  `{ "success": bool, "code": string, "message": string, "data": any, "meta": any, "error": any }`
- Centralize all error definitions and HTTP status mappings in `pkg/apperror.AppError`. Handlers must never manually format error JSON.

## 3. Performance & Security Mandates

- Always pass `ctx context.Context` as the first parameter across Handler -> UseCase -> Repository.
- Use parameterized SQL queries only (`$1, $2`). Use PostGIS `ST_DWithin` with `GIST` index for radius filtering (`<1km` to `10km`).
- Encrypt Merchant PII (phone, permanent address) with `pkg/crypto` (AES-256-GCM) before DB writes.
- Use Presigned URLs (`aws-sdk-go-v2` for Cloudflare R2, `cloudinary-go` for video) so media uploads bypass the Go server.
- **NO TEST FILES:** Never generate `*_test.go` files unless explicitly asked.
