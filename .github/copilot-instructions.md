# GitHub Copilot Instructions

Follow `AGENTS.md` at the repository root as the single source of truth for Orbit.

## Core Reminders
- Read `docs/checkpoint.md` to match the active module and avoid building future-phase features early.
- Use Context7 / connected tools to verify Spring Boot, Spring Security, JPA, and React APIs before writing code.
- Enforce Clean Code, DRY, and SOLID: thin controllers, constructor injection, Java `record` DTOs, `@RestControllerAdvice`, and zero plaintext secrets in logs or responses.
- Present short, scannable plans (max 15 lines) and wait for `GO` before making multi-file edits.
- Update `docs/checkpoint.md` after verifying each submodule.
