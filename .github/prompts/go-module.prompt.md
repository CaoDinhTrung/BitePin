---
agent: agent
description: Scaffold a complete Go Clean Architecture module (Domain, Repository, UseCase, HTTP Handler) using unified APIResponse.
---

# Scaffold the Go backend module requested by the user strictly following `.github/instructions/go-clean-arch.instructions.md`

1. `internal/domain/`: Entity struct + Repository & UseCase interfaces.
2. `internal/repository/`: PostgreSQL (`pgxpool`/PostGIS) implementation.
3. `internal/usecase/`: Business logic with validation and `pkg/apperror`.
4. `internal/delivery/http/`: Handler + DTOs using `pkg/response.WriteSuccess` / `WriteError`.
Do NOT generate `*_test.go` files.
