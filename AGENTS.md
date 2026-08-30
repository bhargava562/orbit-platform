# Orbit Project Rules & Architectural Contracts

## Monorepo Architecture
- `apps/api`: Spring Boot 3 backend (Java 21, Maven).
- `apps/web`: React frontend (Vite, TypeScript, Tailwind).
- `docs/`: System specs, ADRs, and Mermaid diagrams.

## Backend Invariants (apps/api)
1. Layer Isolation: `Controller` -> `Service` -> `Repository`. Controllers never call repositories directly.
2. DTO Rule: Never return `@Entity` domain models directly to the HTTP client. Map them to Request/Response DTOs.
3. Stateless Security: Validate Supabase JWTs via stateless filter chains. Do not store user sessions in server memory.
4. Secret Handling: API keys must be encrypted at rest (AES-GCM-256) and masked on read endpoints (`sk-...xxxx`).

## Frontend Invariants (apps/web)
1. Strict Types: No `any`. Explicitly type all component props and API responses.
2. Explicit UI States: Always handle `idle`, `loading`, `error`, and `success` states on asynchronous fetch calls.
3. Hook Rules: Keep `useEffect` dependencies explicit. Avoid stale closure anti-patterns.