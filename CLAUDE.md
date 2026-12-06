# Claude Code Instructions

Follow `AGENTS.md` as the single source of truth for all architecture, coding standards, tool usage, ADR formatting, and session memory rules.

## Claude-Specific Rules
- Read `docs/checkpoint.md` at the start of every session and update it when a submodule is verified.
- Always query Context7 before generating Spring Boot, Spring Security, or React code.
- Keep plans strictly within the 15-line template in `AGENTS.md` and wait for `GO` before editing files.
- Never rewrite untouched files or add unrequested abstractions.
