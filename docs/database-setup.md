# Orbit — Local Database Setup & Migrations

This document covers the local PostgreSQL Docker environment, schema migrations, Flyway handoff, and credential hygiene for Orbit.

## 1. PostgreSQL Container (`docker-compose.yml`)

| Setting | Value |
| --- | --- |
| Image | `postgres:18-trixie` (PostgreSQL 18.7) |
| Container name | `orbit-postgres` |
| Host port | `${POSTGRES_PORT:-5432}` -> `5432` |
| Volume | `orbit_pgdata:/var/lib/postgresql/data` |
| Database / User | `${POSTGRES_DB:-orbit}` / `${POSTGRES_USER:-orbit_user}` |
| Password | `${POSTGRES_PASSWORD}` (required in `.env`; no default) |

All values are read from `.env` via `env_file`. Keep `.env` untracked in git.

## 2. Verified Schema Objects in `orbit`

Applied from `apps/api/src/main/resources/db/migration/`:

- **Extension:** `pgcrypto` (enables `gen_random_uuid()`)
- **Tables:**
  - `users` — accounts with `uq_users_user_name`, `uq_users_email`, and `ck_users_role` (`USER`, `ADMIN`)
  - `integrations` — provider configs with `fk_integrations_users` (`ON DELETE CASCADE`), `uq_integrations_user_display_name`, `ck_integrations_category`, `ck_integrations_auth_type`, `ck_integrations_status`
  - `credentials` — encrypted keys (`ciphertext`, `iv`, `key_suffix`, `key_version`) with `fk_credentials_integrations` (`ON DELETE CASCADE`), `uq_credentials_integration_label`, `ck_credentials_state` (`ACTIVE`, `REVOKED`, `ROTATED`)
- **Foreign-key indexes:**
  - `ix_integrations_user_id` on `integrations(user_id)`
  - `ix_credentials_integration_id` on `credentials(integration_id)`
- **Function:** `set_updated_at()` — sets `NEW.updated_at = NOW()` in `BEFORE UPDATE` triggers
- **Triggers:**
  - `trg_users_updated_at`
  - `trg_integrations_updated_at`
  - `trg_credentials_updated_at`

## 3. Running Migrations with PowerShell

The PowerShell runner (`scripts/apply-migrations.ps1`) reads local `.env` values (falling back to `orbit-postgres`, `orbit_user`, `orbit`), verifies the container is running, sorts `*.sql` files by name, and pipes each file via `Get-Content -Raw -Encoding UTF8` into `docker exec -i <container> psql -v ON_ERROR_STOP=1 -U <user> -d <db>`.

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\apply-migrations.ps1
```

> **Path note:** In the current checkout, the file sits at the repository root (`apply-migrations.ps1`) rather than under `scripts/`, while its internal `$PSScriptRoot\..\` paths expect it to live one directory deep (such as `scripts/apply-migrations.ps1`). Move or invoke it accordingly before running.

## 4. Email Normalization & Conflict Handling

- **Application layer:** Normalize `email` to lowercase in the Spring Boot service layer before persistence and lookup.
- **Database layer:** `uq_users_email` enforces uniqueness on `users(email)`.
- **Error mapping:** Catch PostgreSQL unique-violation error `23505` (surfaced by Spring as `DataIntegrityViolationException`) and return HTTP `409 Conflict`.

## 5. Flyway Handoff Note

`V1__init.sql` and `V2__updated_at_triggers.sql` were applied manually against the `orbit_pgdata` volume. When Flyway is enabled in `apps/api`, `flyway_schema_history` will not yet exist in that volume. Choose one before starting the API with Flyway enabled:

1. **Fresh volume (preferred for local dev):** run `docker compose down -v`, restart Postgres, and let Flyway run `V1` and `V2` from scratch.
2. **Existing volume:** run Flyway baseline/repair so Flyway records `V1`/`V2` as already applied.

## 6. Security Hygiene

- Keep `.env` out of version control (`.gitignore`).
- Never commit database passwords, API keys, JWT secrets, or encryption keys.
- Never reuse local development credentials in shared, staging, or production environments.
