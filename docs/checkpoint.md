# Orbit — Session Checkpoint

**Last Updated:** 2026-12-31
**Current Module:** Module 1 — Foundation & Identity
**Active Submodule:** 1.2 — Spring Security OAuth2 Resource Server (Supabase JWT validation) + `GET /api/v1/me`

## Completed
- [x] Repo scaffolded (`apps/api` Spring Boot Maven, `apps/web` Vite React TS)
- [x] Phase 1 requirements & use-case diagram (`docs/requirements/phase-1.md`)
- [x] Agent rules & checkpoint system configured
- [x] **1.1** Configured `apps/api/pom.xml` (Flyway + PostgreSQL + H2 test), `application.yaml` (Virtual Threads + `.env` import + Flyway), `V1__init.sql`, `src/test/resources/application.yaml`, `.gitignore`, and `.env.example` (`.\mvnw.cmd test` passing)
- [x] **DB Docs** Commented and committed `V1__init.sql` and `V2__updated_at_triggers.sql` (`7742f7f`); added [database-setup.md](file:///d:/orbit-ai/docs/database-setup.md) and [2026-12-31-postgres-migrations.md](file:///d:/orbit-ai/docs/checkpoints/2026-12-31-postgres-migrations.md)

## In Progress
- [ ] **1.2** Spring Security OAuth2 Resource Server (Supabase JWT validation) + `GET /api/v1/me`
- [ ] **1.3** Tenant isolation helper (`CurrentUserProvider`)

## Decisions / ADRs Logged
- *(None yet — next ADR: `001-auth-strategy.md` during Submodule 1.2)*

## Next Prompt / Action
Add your Supabase credentials to `.env` (see `.env.example`) and verify `.\mvnw.cmd spring-boot:run`, then start Submodule 1.2: propose the short plan for Spring Security OAuth2 Resource Server + `001-auth-strategy.md` + `GET /api/v1/me`.
