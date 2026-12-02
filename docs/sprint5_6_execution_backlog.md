# Sprint 5-6 Execution Backlog

## Scope

This backlog converts the plan into execution-ready tasks with dependency order for Backend, Mobile, Database, and DevOps.

## Priority Legend

- P0: Blocker for MVP completion
- P1: Core feature completion in sprint
- P2: Hardening or optimization

---

## Sprint 5 - Week 1 (Contract + Certificate Moderation)

## DB

- [x] P0 - Add migration for certificate moderation fields
  - Add: reviewer_id, reviewed_at, review_note, status_transition_reason
  - Ensure enum/status constraints: pending, approved, rejected
  - Add indexes: (store_id, type, status), (reviewed_at)

## Backend

- [x] P0 - Add admin moderation use case and repository contracts
  - New domain package: internal/domain/moderation
  - New usecase package: internal/usecase/moderation
  - New repository package: internal/repository/moderation
- [x] P0 - Expose admin moderation HTTP endpoints
  - GET /api/v1/admin/certificates/pending
  - PATCH /api/v1/admin/certificates/{id}/approve
  - PATCH /api/v1/admin/certificates/{id}/reject
- [x] P0 - Extend middleware role constants for admin/staff
- [x] P0 - Route wiring in cmd/api/main.go with AuthMiddleware role guard
- [x] P1 - Merchant endpoint for own certificate status
  - GET /api/v1/merchant/stores/{id}/certificates

## Mobile

- [x] P1 - Add DTO + service contracts for moderation endpoints
  - infrastructure/services/admin_moderation_api_service.dart
  - infrastructure/dtos/certificate_moderation_dto.dart
- [x] P1 - Add repository + use case contracts for moderation actions
  - domain/i_repositories/admin_moderation_repository.dart
  - application/use_cases/admin_moderation_use_cases.dart
  - infrastructure/repositories_impl/admin_moderation_repository_impl.dart
- [x] P1 - Merchant certificate status screen and state management
  - pending/approved/rejected with rejection reason
- [x] P1 - Admin moderation pending list and approve/reject UI screen
  - internal moderation interface for operation team

## Acceptance Gate

- [x] All new endpoints return APIResponse envelope
- [x] Mobile can render exact backend status with no local fallback assumption

---

## Sprint 5 - Week 2 (QR Menu + Favorites + GPS Rating)

## DB

- [ ] P0 - Add migration for favorites
  - favorites(user_id, store_id, created_at)
  - unique index (user_id, store_id)
- [ ] P0 - Add migration for ratings
  - ratings(id, user_id, store_id, score, comment, visit_lat, visit_lng, verified, created_at)
  - index (store_id, created_at), (user_id, created_at)

## Backend

- [ ] P0 - Public QR menu endpoint
  - GET /api/v1/public/stores/{id}/menu
- [ ] P0 - Favorites endpoints
  - POST /api/v1/customer/favorites/{store_id}
  - DELETE /api/v1/customer/favorites/{store_id}
  - GET /api/v1/customer/favorites
- [ ] P0 - Ratings endpoints with GPS verification
  - POST /api/v1/customer/stores/{store_id}/ratings
  - GET /api/v1/stores/{id}/ratings
- [ ] P1 - Cache QR menu payload in Redis (short TTL)
- [ ] P1 - Rate limiting for write endpoints

## Mobile

- [ ] P1 - QR deep-link routing into store detail/menu
- [ ] P1 - Favorite toggle in map and detail screens
- [ ] P1 - Favorites list page
- [ ] P1 - Rating form with location permission and verification feedback

## Acceptance Gate

- [ ] Duplicate favorites prevented at DB + API level
- [ ] Rating verified flag based on deterministic location rule
- [ ] QR open flow under target response time for warm cache

---

## Sprint 6 - Week 1 (Tablet Responsive + UI Performance)

## Mobile

- [ ] P0 - Introduce responsive breakpoints and helper utilities in presentation/core
- [ ] P0 - Refactor key pages for tablet layout
  - merchant dashboard
  - store editor
  - customer map/detail split layout
- [ ] P1 - Performance pass
  - const optimization
  - rebuild reduction with BlocSelector/buildWhen
  - image loading/caching tuning

## Acceptance Gate

- [ ] No overflow in portrait/landscape tablet scenarios
- [ ] Stable FPS and no visible layout jank in core flows

---

## Sprint 6 - Week 2 (Security + Deploy Readiness)

## Backend

- [ ] P0 - Restrictive CORS by environment allowlist
- [ ] P0 - Add security headers middleware
- [ ] P0 - Centralized request id propagation in logs
- [ ] P0 - Endpoint-level rate limit policy table and enforcement
- [ ] P1 - Readiness endpoint for container orchestration

## DevOps

- [ ] P0 - CI pipeline stages
  - lint/analyze
  - build
  - migration check
  - smoke test
  - deploy staging
- [ ] P0 - Rollback strategy with image tag pinning
- [ ] P1 - Alerts for 5xx, auth failures, Redis/Postgres latency

## Mobile

- [ ] P0 - Build flavors and env separation (dev/stg/prod)
- [ ] P0 - Runtime base URL and feature-flag wiring

## Acceptance Gate

- [ ] Staging deploy can run with one pipeline trigger
- [ ] Security checklist completed for auth, secrets, transport

---

## Cross-Cutting Engineering Tasks

- [ ] P0 - API contract docs for every new endpoint (request/response samples)
- [ ] P0 - Keep repository error handling centralized in RemoteHandlerMixin
- [ ] P0 - Keep delivery layer using response.WriteSuccess/WriteError/WriteCreated
- [ ] P1 - Observability fields in logs: request_id, user_id, role, endpoint, latency_ms

---

## Dependency Order (Critical Path)

1. DB migrations for moderation/favorites/ratings.
2. Backend domain/usecase/repository implementation.
3. Backend delivery routes and middleware role guards.
4. Mobile service/DTO integration.
5. Mobile screens and UX states.
6. Security/deploy hardening and production readiness checks.

---

## Suggested Owners

- Backend Lead: moderation, favorites, ratings, security middleware.
- Mobile Lead: tablet responsiveness, QR/deeplink, favorites/rating UX.
- DevOps Lead: CI/CD, observability, rollout and rollback.
- Tech Lead: contract review, acceptance gate sign-off.
