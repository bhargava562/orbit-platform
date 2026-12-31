# Orbit — Agent Operating Contract

## 1. Project Context
- **Project:** Orbit — Request-Time Credential-Failover Platform (external APIs: maps, email, weather, OCR, AI).
- **Repo Layout:**
  - `apps/api/` — Java + Spring Boot backend (Maven, Flyway, Spring Data JPA, Spring Security, Redis).
  - `apps/web/` — React + TypeScript + Vite frontend.
  - `docs/adr/` — Architecture Decision Records (`NNN-short-title.md`).
  - `docs/diagrams/` — Mermaid (`.mmd`) diagrams generated *after* code works.
  - `docs/checkpoint.md` — Live session memory and progress tracker.
- **Role Split:** The developer owns architecture, contracts, and learning. You handle planning, scaffolding, implementation, tests, and documentation inside the approved scope.

## 2. Session Memory Protocol (Mandatory)
- **On Start:** Always read `docs/checkpoint.md` before responding to any build request.
- **On Finish:** After tests pass for a submodule, update `docs/checkpoint.md` (completed items, files changed, next submodule, open blockers) before closing the task.

## 3. Connected Tools & Documentation Lookup
- **Always use Context7** (or connected doc MCPs) *before* writing code for Spring Boot, Spring Security, Spring Data JPA, Flyway, Redis, Supabase, or React to verify current APIs and avoid deprecated patterns (e.g., never use legacy Spring Security `WebSecurityConfigurerAdapter` or outdated annotations).
- Never guess library syntax or config properties—verify via tools first.

## 4. Plan Format (Strict — Keep It Short)
Before editing any code for a non-trivial task, show a plan using **this exact template** (max 15 lines total, no long paragraphs):

> **Module / Submodule:** `<name>`
> **Goal (1 line):** `<what works when done>`
> **Files to Create/Edit:**
> - `path/to/File.java` — `<1-line purpose>`
> **Concepts to Know (max 3 bullets):**
> - `<Spring/System concept>` — `<1-line plain English>`
> **How We Verify:** `<exact curl/Postman/test command>`
>
> *Reply **GO** to implement, or tell me what to change.*

Wait for explicit approval (`GO`) before writing code. Work on **one submodule at a time**.

## 5. Coding Standards (Clean Code, DRY, SOLID)
- **SOLID:**
  - *SRP:* Thin `@RestController`s (HTTP mapping + validation only). Business logic lives in `@Service`. Persistence lives in `@Repository`.
  - *OCP / DIP:* Depend on interfaces for swappable behaviors (e.g., `FailureRuleEvaluator`, `CredentialEncryptor`, `HealthStateStore`). Use constructor injection only—never field `@Autowired`.
- **Clean Code:**
  - Small, single-purpose methods (< 30 lines). Guard clauses over deep nesting.
  - Use Java `record` for Request/Response DTOs. Never expose JPA `@Entity` classes directly in API responses.
  - Centralized error handling via `@RestControllerAdvice` returning consistent error JSON.
- **DRY (without over-engineering):**
  - Extract shared logic only when duplicated 2+ times or when a real boundary exists. Do not invent speculative abstractions for future phases.
- **Security (Non-Negotiable):**
  - Never log, return, or commit plaintext API keys or secrets.
  - Derive `userId` strictly from the validated JWT (`sub` claim)—never trust a `userId` from the request body/params (prevent IDOR/BOLA).
  - Encrypt external API credentials at rest in the backend (AES-256-GCM) before saving to PostgreSQL.

## 6. ADRs & Documentation Rules
- **ADRs (`docs/adr/NNN-title.md`):** Create an ADR *only* when making a real architectural choice (e.g., Auth strategy, AES-GCM encryption, Redis vs. Postgres health state, Failure-domain model). Keep each ADR under 40 lines: *Context → Options → Decision → Trade-offs*.
- **Diagrams & Docs:** Do not write UML before coding. Once a module is working and tested, update `README.md` status and generate/update Mermaid diagrams in `docs/diagrams/` to match the actual code.

## 7. Local Database & Migration Checkpoints
- **PostgreSQL Container:** `orbit-postgres` (`postgres:18-trixie`, PostgreSQL 18.7) on port `5432` with volume `orbit_pgdata:/var/lib/postgresql/data`; variables loaded from `.env` (git-ignored).
- **Verified Objects (`orbit`):** `pgcrypto`, `users`, `integrations`, `credentials`, `ix_integrations_user_id`, `ix_credentials_integration_id`, `set_updated_at()`, `trg_users_updated_at`, `trg_integrations_updated_at`, `trg_credentials_updated_at`.
- **Migrations:** `V1__init.sql` and `V2__updated_at_triggers.sql` committed in `7742f7f`. Manual runner command: `powershell -ExecutionPolicy Bypass -File .\scripts\apply-migrations.ps1` (pipes via `Get-Content -Raw -Encoding UTF8` into `docker exec -i ... psql -v ON_ERROR_STOP=1`). Note: current checkout holds the untracked script at root `apply-migrations.ps1` while its `..\` paths expect `scripts/apply-migrations.ps1`.
- **Email Uniqueness Contract:** Lowercase-normalize `email` in the Spring Boot service layer; `uq_users_email` enforces DB uniqueness; map SQLState `23505` / `DataIntegrityViolationException` to `409 Conflict`.
- **Flyway Handoff Constraint:** Because `V1`/`V2` were applied manually to `orbit_pgdata`, enabling Flyway in `apps/api` requires either a fresh volume (`docker compose down -v`) or Flyway baseline/repair.
- **Docs:** See `docs/database-setup.md` and `docs/checkpoints/2026-12-31-postgres-migrations.md`. Never commit `.env` or reuse local dev credentials in shared/prod environments.
