# Checkpoint — 2026-12-31 — PostgreSQL Migrations & Documentation

## Summary
- Local PostgreSQL 18.7 (`postgres:18-trixie`) container `orbit-postgres` configured via `docker-compose.yml` on port `5432` with named volume `orbit_pgdata:/var/lib/postgresql/data` and `.env`-referenced variables (`.env` ignored by git).
- Migration files `V1__init.sql` and `V2__updated_at_triggers.sql` commented (section headers, purpose, constraints, no DDL changes) and committed.

## Verified Objects in `orbit`
- Extension: `pgcrypto`
- Tables: `users`, `integrations`, `credentials`
- Foreign-key indexes: `ix_integrations_user_id`, `ix_credentials_integration_id`
- Function: `set_updated_at()`
- Triggers: `trg_users_updated_at`, `trg_integrations_updated_at`, `trg_credentials_updated_at`

## Migration Runner
- PowerShell script intended invocation:
  `powershell -ExecutionPolicy Bypass -File .\scripts\apply-migrations.ps1`
- Pipes SQL files via `Get-Content -Raw -Encoding UTF8` into `docker exec -i` running `psql -v ON_ERROR_STOP=1`.
- Note: In this checkout the untracked script file resides at `apply-migrations.ps1` (root), while its internal `$PSScriptRoot\..\` paths expect a subdirectory such as `scripts/apply-migrations.ps1`.

## Contracts & Handoff Notes
- **Email uniqueness:** Normalize `email` to lowercase in the Spring Boot service layer; rely on `uq_users_email` in Postgres; map SQLState `23505` / `DataIntegrityViolationException` to `409 Conflict`.
- **Flyway handoff:** Because `V1` and `V2` were applied manually against `orbit_pgdata`, enabling Flyway in `apps/api` requires either a fresh volume (`docker compose down -v`) or Flyway baseline/repair.
- **Security hygiene:** Keep `.env` out of git and never reuse local dev credentials in shared or production environments.

## Commit Reference
- `7742f7f` — `feat(db): document schema and updated_at trigger migrations` (comments-only update + initial commit of `V1__init.sql` and `V2__updated_at_triggers.sql`).

## Next Steps
- Align `apply-migrations.ps1` path if keeping manual execution.
- Proceed with Spring Boot integration and Flyway handoff (`docker compose down -v` or baseline/repair).
