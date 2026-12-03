---
name: bitepin-go-clean-module
description: Scaffolds or implements a single BitePin Golang back-end module following strict Clean Architecture, PostGIS geo-queries, RBAC security, Cloudflare R2 / Cloudinary media separation, and zero-test-file rules.
---

# Workflow for Implementing a Single BitePin Go Module

## 1. Pre-Flight Guardrails (Mandatory)

- **Single-Module Scope:** Implement ONLY the single module requested in the current sprint/prompt. Do not modify or pre-build unrelated domains.
- **Approval Gate:** Before running database migrations, adding new Go dependencies (`go get`), or changing shared contracts/interfaces, STOP and present a concise bullet-point plan for user approval.
- **Zero Test Files:** NEVER create or modify `*_test.go`, `test/`, `tests/`, or `mocks/` files.
- **Environment Sync:** Any new secret, bucket name, or API key MUST be loaded from `.env` and mirrored with dummy values in `.env.example`.

## 2. Layer-by-Layer Implementation Order

Build strictly from the inside out so outer layers depend only on inner abstractions:

1. **Database Migrations (`migrations/` — only when schema changes are approved):**
   - Write paired `NNNNNN_<name>.up.sql` and `NNNNNN_<name>.down.sql`.
   - Use WGS84 `GEOGRAPHY(Point, 4326)` with `GIST` index for store coordinates and include `country_code` (default `'VN'`) for international scalability.
2. **Domain Layer (`internal/domain/` — zero third-party framework imports):**
   - Define pure structs (`User`, `Store`, `DiscoveryPost`, `Badge`), typed constants (`Role`: `CUSTOMER`/`MERCHANT`; `Category`: `FOOD`/`DRINK`/`SPA`/`BARBER`/`NAIL`; `StoreStatus`: `OPEN`/`TEMP_CLOSED`/`HOLIDAY`), sentinel domain errors, and repository/storage interfaces.
3. **Repository & Infrastructure Layer (`internal/repository/`, `internal/infrastructure/`):**
   - `postgres/`: Parameterized SQL via `pgx` (`$1, $2...`) — never string-concatenate queries. Return minimal projections (`id`, `name`, `category`, `status`, `lat`, `lng`, `thumbnail_url`) for Mapbox marker endpoints.
   - `redis/`: Handle OTP TTL/cooldowns, refresh token rotation, rate limiting, and geo-query cache invalidation when store status changes.
   - `infrastructure/storage/r2/`: Handle image uploads/presigned URLs (`image/jpeg`, `image/png`, `image/webp`) on Cloudflare R2.
   - `infrastructure/storage/cloudinary/`: Handle video uploads/signatures on Cloudinary.
4. **Usecase Layer (`internal/usecase/`):**
   - Enforce all business invariants here:
     - **Merchant Store Quota:** Reject store creation if the merchant already owns 3 stores.
     - **Ownership Check:** Verify `store.MerchantID == authenticatedUserID` before updating store info or toggling status (`OPEN`, `TEMP_CLOSED`, `HOLIDAY`).
     - **Realtime Verification:** Validate Redis OTP before marking `is_email_verified = true`.
5. **Delivery HTTP Layer (`internal/delivery/http/`):**
   - Bind and validate request DTOs, extract `user_id` and `role` strictly from verified JWT context (never trust client payload IDs), apply `RequireRole(...)` RBAC middleware, and return the standardized JSON envelope.
6. **Dependency Wiring (`cmd/api/main.go`):**
   - Wire repositories, infrastructure clients, usecases, and HTTP handlers cleanly without circular imports.

## 3. Self-Audit Before Finishing

- Verify `0` `*_test.go` files exist.
- Verify no raw SQL string interpolation and no hardcoded credentials.
- Verify `.env.example` contains every key referenced by config loader.
- Verify code compiles cleanly (`go vet ./...`).
