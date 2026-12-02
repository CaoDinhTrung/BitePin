---
applyTo: "**/Dockerfile*,**/docker-compose*.yml,**/*.sql"
---

# Docker & PostgreSQL/PostGIS Skill (BitePin)

- **Dockerfile (Go):** Always use multi-stage builds (`golang:alpine` builder -> `alpine` or `scratch` final image). Run as a non-root user (`USER nonroot`).
- **Docker Compose:** Isolate PostgreSQL (`postgis/postgis:16-3.4-alpine`) and Redis in an internal `private_net` without exposing ports `5432`/`6379` in production. Expose only HTTP/HTTPS through Nginx.
- **SQL Migrations:**
  - Store coordinates as `GEOGRAPHY(POINT, 4326)` and ALWAYS create a `GIST` index on the location column.
  - Store both `address_before_merger` and `address_after_merger` for Vietnamese administrative addresses.
  - Add `CHECK` or trigger/usecase constraints for Merchant max 3 stores and max 1 video per store.
