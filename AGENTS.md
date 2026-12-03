# BITEPIN AI AGENT GLOBAL RULES & GUARDRAILS

## 1. CRITICAL EXECUTION CONSTRAINTS (MANDATORY)

- **NO TEST FILES:** Strictly FORBIDDEN from creating, modifying, or scaffolding any test files (`*_test.dart`, `*_test.go`, `test/`, `tests/`, `mocks/`).
- **HUMAN APPROVAL GATE:** Before executing any major update—including database schema changes, new third-party dependencies, folder restructuring, or cross-module edits—STOP, present a concise bullet-point plan, and wait for explicit user approval (`OK` / `Duyệt`).
- **SINGLE-MODULE FOCUS:** Execute ONLY the single module or feature specified in the current prompt. Do NOT touch, refactor, or pre-build unrelated modules.
- **TOKEN & ERROR OPTIMIZATION:** Read only files directly relevant to the active module. Never output redundant boilerplate, unused imports, or placeholder `TODO` functions. Write complete, compilable, production-grade code.

## 2. SECURITY & ENVIRONMENT

- All secrets, API keys, endpoints, and bucket credentials MUST be read from `.env`.
- Always keep `.env.example` synchronized with dummy keys whenever a new variable is added to `.env`. Never commit `.env`.
