# BitePin Next Phase Plan (After Sprint 1-4 / 8 Prompts)

Execution backlog derived from this plan:

- See docs/sprint5_6_execution_backlog.md

## 1) Current Baseline (Grounded from Existing Code)

### 1.0 Delivery status update (latest)

- Completed: API contract remediation for discovery badges (`has_vsattp`, `has_michelin`) end-to-end.
- Completed: Flutter infra abstraction (`BaseResponse`, `PaginatedResponse`, `handleApi`, `handleLocal`) and repository refactor to avoid manual envelope parsing.
- Completed: Certificate moderation backend (migration, domain/usecase/repository, admin + merchant endpoints, admin role guard) and runtime DB migration applied.
- Completed: Mobile admin moderation contract (Retrofit service, DTO, repository, use cases).
- Completed: Merchant moderation status UI/state flow in merchant dashboard.
- Completed: Internal admin moderation UI workflows (pending list, approve, reject).

### 1.1 Backend capabilities already implemented

- Auth: social login, phone OTP request/verify, refresh token, logout.
- Merchant KYC submit.
- Merchant store management: create/list/get/update/delete, open/close state.
- Media signing: R2 presign (image/file), Cloudinary video sign.
- Customer discovery: nearby search with radius filters, store detail endpoint.
- Unified response package exists (`pkg/response.APIResponse`) and is used in handlers.

### 1.2 Mobile capabilities already implemented

- Retrofit services for auth, merchant store/media, customer map.
- DTO mapping for auth session, merchant store/media payloads, customer map nearby/detail.
- Repository implementations centralized through `RemoteHandlerMixin.handleRemote`.
- No `setState()` usage found in `mobile/lib`.

### 1.3 Known architecture gaps to close before scaling

- Sprint 5 Week 2 features (QR Menu, Favorites, GPS-verified rating) are not started.

---

## 2) MVP Completion Plan (Sprint 5-6)

## Sprint 5 (Core Feature Completion)

### Epic A - Certificate Moderation (VSATTP / Michelin)

Objective:
Enable review workflow so merchant-submitted certificates can be approved/rejected and discovery trust signals become reliable.

Scope:

- Add moderation domain for certificates (review status, reviewer, reason, reviewed_at).
- Add admin/staff review endpoints and merchant certificate status query endpoint.
- Keep customer detail/nearby showing only approved certificates.

Backend tasks:

1. DB migration:
   - Add certificate review fields (or dedicated review table).
   - Index by `store_id`, `type`, `status`, `reviewed_at`.
2. New endpoints (all wrapped by APIResponse):
   - `GET /api/v1/admin/certificates/pending`
   - `PATCH /api/v1/admin/certificates/{id}/approve`
   - `PATCH /api/v1/admin/certificates/{id}/reject`
   - `GET /api/v1/merchant/stores/{id}/certificates`
3. Role guard:
   - Extend RBAC middleware for admin/staff roles.
4. Discovery response enrichment:
   - Include explicit booleans for approved trust badges per store in nearby payload.

Mobile tasks:

1. Merchant:
   - Certificate status page (pending/approved/rejected + reason).
2. Internal moderation app/screen:
   - Pending list, approve/reject actions.
3. Customer map:
   - Render verified badges from backend booleans instead of local fallback assumptions.

Acceptance criteria:

- Review action updates status within one request cycle.
- Rejected cert includes reason visible to merchant.
- Nearby and detail only expose approved certs to customers.

### Epic B - QR Menu At Store

Objective:
Allow customer to scan QR and open store menu/detail instantly.

Scope:

- Public deep-link endpoint for menu/detail (read-only).
- Generate QR payload per store and display in merchant app.

Backend tasks:

1. Add public endpoint:
   - `GET /api/v1/public/stores/{id}/menu`
2. Optional signed short-link endpoint:
   - `POST /api/v1/merchant/stores/{id}/qr-token`
3. Cache menu response (Redis) with short TTL.

Mobile tasks:

1. Merchant:
   - QR export/share page (image + printable layout).
2. Customer:
   - Deep link route handling (`/store/{id}` or `/menu/{id}`) into detail screen.

Acceptance criteria:

- Scan-to-open under 2s on 4G for warm cache.
- Invalid/disabled store QR returns clear error envelope.

### Epic C - Favorites + GPS-Verified Rating (Foundation)

Objective:
Start retention loop: save favorite stores and submit trusted ratings only when location proof is valid.

Backend tasks:

1. DB migration:
   - `favorites(user_id, store_id, created_at)` unique composite index.
   - `ratings(id, user_id, store_id, score, comment, visit_lat, visit_lng, verified, created_at)`.
2. Endpoints:
   - `POST /api/v1/customer/favorites/{store_id}`
   - `DELETE /api/v1/customer/favorites/{store_id}`
   - `GET /api/v1/customer/favorites`
   - `POST /api/v1/customer/stores/{store_id}/ratings`
   - `GET /api/v1/stores/{id}/ratings`
3. Verification rule:
   - Validate GPS proximity + freshness window before `verified=true`.

Mobile tasks:

1. Favorite toggle on map/detail.
2. Favorites list page.
3. Rating form with location permission and verification feedback.

Acceptance criteria:

- Duplicate favorite prevented at DB level.
- Rating verification is deterministic and auditable.

## Sprint 6 (Product Readiness + Hardening)

### Epic D - Responsive Tablet

Objective:
Deliver production-grade tablet UX for merchant and customer core flows.

Tasks:

1. Add responsive breakpoints + layout adapters in presentation core.
2. Refactor key pages to split pane/grid:
   - Merchant dashboard, store editor, map/detail.
3. Performance pass:
   - Const widgets, rebuild minimization, image caching tuning.

Acceptance criteria:

- Smooth UX on 8-11 inch tablets in portrait/landscape.
- No overflow/layout break in core journeys.

### Epic E - Production Security + Deploy Store

Objective:
Reach secure deployable baseline for production rollout.

Backend/DevOps tasks:

1. Security controls:
   - Strict CORS origin list by env.
   - Security headers middleware.
   - Per-endpoint rate limits for auth/discovery/write APIs.
   - JWT key rotation process and secret management (no hardcoded secrets).
2. Operational hardening:
   - Structured logs with request id.
   - Health/readiness endpoints for orchestration.
   - Alerting for 5xx spike, auth failures, Redis/Postgres latency.
3. Deploy pipeline:
   - CI build + migration gate + smoke test + staged rollout.
   - Container image versioning and rollback strategy.

Mobile tasks:

1. Build flavors and env separation (dev/stg/prod base URL).
2. Runtime config for API endpoints and feature flags.

Acceptance criteria:

- One-command/stable CI deploy to staging.
- Security checklist passed for auth, transport, and secret handling.

---

## 3) Phase 2 - Monetization Plan

## Stream M1 - BitePin Verified Pro

Objective:
Create paid merchant tier with value-based features.

Feature package proposal:

- Verified Pro badge.
- Advanced profile slot (priority media and trust indicators).
- Premium analytics access (from M3).

Implementation tasks:

1. Billing/subscription model in backend (`subscriptions`, `plans`, `invoices`).
2. Entitlement middleware and feature flag checks.
3. Merchant paywall and plan management UI.

KPIs:

- Trial-to-paid conversion.
- Monthly active Pro merchants.

## Stream M2 - Priority Pin in 1-2km Radius

Objective:
Boost paid merchant visibility while preserving discovery quality.

Implementation tasks:

1. Ranking policy service:
   - Within 1-2km, apply weighted boost for eligible Pro stores.
   - Keep hard caps to avoid overwhelming organic relevance.
2. Discovery query enhancement:
   - Return pin tier metadata for UI.
3. Abuse guard:
   - Limit simultaneous boosted slots per area/time window.

KPIs:

- CTR delta of boosted pins vs non-boosted.
- User retention impact on discovery sessions.

## Stream M3 - Merchant View Analytics

Objective:
Give merchants actionable visibility metrics.

Implementation tasks:

1. Event pipeline:
   - Track map impressions, detail opens, directions tap, call tap.
2. Aggregation tables/materialized views for daily/weekly summaries.
3. Merchant dashboard charts and export.

KPIs:

- Analytics page weekly active merchants.
- Correlation between insights usage and merchant retention.

---

## 4) API Contract Alignment Actions (Must-Fix Before Sprint 5 Dev Freeze)

1. Add `has_vsattp` and `has_michelin` to nearby response payload from backend for explicit parity with mobile DTOs.
2. Introduce common response parser in mobile infrastructure (`BaseResponse<T>`) to reduce envelope parsing duplication.
3. Keep all newly added endpoints returning `APIResponse` envelope; decide policy for `OPTIONS` responses (document exception or wrap consistently).

---

## 5) Execution Order Recommendation

1. Contract fixes + architecture baseline cleanup (2-3 days).
2. Sprint 5 Epics A-B-C implementation in parallel tracks:
   - Track 1: Backend + DB
   - Track 2: Mobile merchant flows
   - Track 3: Mobile customer flows
3. Sprint 6 readiness and hardening.
4. Phase 2 monetization behind feature flags, launched incrementally.

## 6) Definition of Done for This Plan

- Every new endpoint has DTO contract documented and mapped on both backend/mobile.
- Architecture checks pass: no `setState`, no duplicate Dio try/catch outside `RemoteHandlerMixin`, response envelope consistency verified.
- Staging demo covers: moderation, QR menu, favorites, verified ratings, tablet screens, secure deploy flow.
