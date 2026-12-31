# Claude Code Instructions

Follow `AGENTS.md` as the single source of truth for all architecture, coding standards, tool usage, ADR formatting, and session memory rules.

## Claude-Specific Rules
- Read `docs/checkpoint.md` at the start of every session and update it when a submodule is verified.
- Always query Context7 before generating Spring Boot, Spring Security, or React code.
- Keep plans strictly within the 15-line template in `AGENTS.md` and wait for `GO` before editing files.
- Never rewrite untouched files or add unrequested abstractions.

## Database & Migration Context
- Local DB: `orbit-postgres` (`postgres:18-trixie`, PostgreSQL 18.7), port `5432`, volume `orbit_pgdata:/var/lib/postgresql/data`, `.env` ignored by git.
- Schema checkpoint (`7742f7f`): `pgcrypto`, `users`, `integrations`, `credentials`, FK indexes, `set_updated_at()`, and `trg_*_updated_at` triggers in `V1__init.sql` / `V2__updated_at_triggers.sql`.
- Manual runner: `powershell -ExecutionPolicy Bypass -File .\scripts\apply-migrations.ps1` (currently untracked at root `apply-migrations.ps1` with `..\` relative paths).
- Constraints: Normalize `email` to lowercase in Spring Boot service layer (`23505` / `DataIntegrityViolationException` -> `409 Conflict`). Before enabling Flyway on `orbit_pgdata`, reset with `docker compose down -v` or baseline/repair.
- Reference: `docs/database-setup.md` and `docs/checkpoints/2026-12-31-postgres-migrations.md`.
