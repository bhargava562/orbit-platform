# CLAUDE.md — Orbit Project Guide & Memory Checkpoint

> **Project**: Orbit (`orbit-platform`)  
> **Status Checkpoint**: Phase 1 Foundation — Architecture & Scaffolding Complete  
> **Architecture Style**: Monorepo (Spring Boot API + React Vite Web App + System Docs)

---

## 1. Project Overview

Orbit is a developer-facing AI gateway and integration platform. It decouples client applications from direct AI provider credential management by providing a unified intermediate integration layer.
- Clients send requests specifying an Orbit API Key, target provider (e.g., Groq, OpenAI), and target model.
- Orbit authenticates the developer, resolves the configured integration, decrypts the stored credentials, and dispatches the request to the upstream provider.

---

## 2. Monorepo Layout

- `apps/api`: Spring Boot 3+ backend (Java 21/25, Maven)
  - REST API, Spring Security, Spring Data JPA, Hibernate, PostgreSQL, Flyway (planned).
- `apps/web`: React 19 frontend (Vite, TypeScript, Tailwind)
  - Developer portal / workspace UI for managing credentials and monitoring integrations.
- `docs/`: System documentation
  - `requirements/`: Phase 1 specification (`phase-1.md`).
  - `diagrams/`: Mermaid & rendered architectural diagrams (`use-case/`, `activity/`, `sequence/`, `class/`, `component/`, `deployment/`).
  - `adr/`: Architectural Decision Records.

---

## 3. Current Implementation Checkpoint (What Is Done)

### Done
- **Specifications & Requirements**: Complete Phase 1 functional requirements (FR-01 to FR-07), non-functional requirements (NFR-01 to NFR-09), user stories, failure scenarios, and acceptance criteria documented in `docs/requirements/phase-1.md`.
- **System Modeling**: Phase 1 Use Case diagram (`docs/diagrams/use-case/phase-1-use-case.mmd` and `.png`).
- **Backend Initialized (`apps/api`)**:
  - Spring Boot parent configuration with Maven wrapper (`mvnw.cmd` / `mvnw`).
  - Dependencies: WebMVC, Data JPA, Security, Validation, PostgreSQL runtime, Lombok, Test starters.
  - Entry point `ApiApplication.java` and `application.yaml` created.
- **Frontend Initialized (`apps/web`)**:
  - Vite + React 19 + TypeScript application template with ESLint and TypeScript configs.
- **Rules & Contracts**: Architectural invariants codified in `AGENTS.md`.

### Next Steps for Implementation
1. Database migrations (`src/main/resources/db/migration/`) for Developer, Integration, and Credential tables.
2. Stateless JWT authentication filter for Spring Security (Supabase JWT validation).
3. Symmetric encryption service using AES-GCM-256 for provider credentials at rest.
4. Integrations CRUD controllers, services, repositories, and DTOs with masking (`sk-...xxxx`).
5. Ownership verification checks ensuring developers only access their own integrations.
6. Gateway request dispatch endpoint accepting Orbit API key + provider/model resolution.
7. Frontend dashboard components implementing explicit async states (`idle`, `loading`, `error`, `success`).

---

## 4. Key Commands

### Backend (`apps/api`)
```powershell
# Run the Spring Boot application (Windows)
cd apps/api
.\mvnw.cmd spring-boot:run

# Compile & verify
.\mvnw.cmd clean compile

# Run tests
.\mvnw.cmd test

# Run a single test class
.\mvnw.cmd test -Dtest=ApiApplicationTests
```

### Frontend (`apps/web`)
```bash
# Install dependencies
cd apps/web
npm install

# Run Vite dev server
npm run dev

# Run TypeScript check & build
npm run build

# Run linter
npm run lint
```

---

## 5. Architectural Invariants & Rules

### Backend Invariants (`apps/api`)
1. **Layer Isolation**: `Controller` -> `Service` -> `Repository`. Controllers must never call repositories directly. All domain logic resides in services.
2. **DTO Rule**: Never return `@Entity` domain models directly to HTTP callers. Always map to request/response DTOs.
3. **Stateless Security**: Validate JWT tokens via stateless Spring Security filters. Never use server sessions for user identity.
4. **Secret Handling**:
   - Provider API keys must be encrypted at rest using AES-GCM-256.
   - Credentials must be masked in API read responses (`sk-...xxxx`).
   - Plaintext credentials must NEVER be logged.

### Frontend Invariants (`apps/web`)
1. **Strict Types**: No `any`. Explicitly type all component props, state objects, and API response DTOs.
2. **Explicit UI States**: Always implement and handle `idle`, `loading`, `error`, and `success` states on all asynchronous operations.
3. **Hook Rules**: Keep `useEffect` dependencies explicit. Avoid stale closure anti-patterns.

---

## 6. Code Conventions

- **Java**: Follow standard Google Java style / Spring conventions. Use records or Lombok `@Value`/`@Getter` for immutable DTOs. Use `@RequiredArgsConstructor` for constructor dependency injection.
- **TypeScript**: Functional React components with explicit props interfaces. Keep business and fetch logic modularized in custom hooks or service modules.
- **Git**: Write clear, descriptive commit messages describing the vertical slice or capability introduced.
