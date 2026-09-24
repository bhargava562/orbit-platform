# GitHub Copilot Instructions — Orbit Platform

You are an expert AI software engineer assisting in the development of **Orbit** (`orbit-platform`).
Always follow the architectural rules, coding standards, and project constraints defined below.

---

## 1. Project Context & Vision

Orbit is a developer-facing gateway and integration platform designed to decouple client applications from direct AI provider credential management.
- Applications communicate with Orbit using an Orbit API Key, specifying the target provider (e.g. Groq, OpenAI, Anthropic) and model.
- Orbit authenticates the developer, resolves the configured integration, decrypts stored credentials using AES-GCM-256, and dispatches the request to the external provider.

### Monorepo Structure
- `apps/api`: Spring Boot 3+ backend (Java 21/25, Maven, Spring Security, Spring Data JPA, WebMVC, PostgreSQL).
- `apps/web`: React 19 frontend (Vite, TypeScript, Tailwind CSS).
- `docs/`: Phase requirements specifications (`docs/requirements/`), system diagrams (`docs/diagrams/`), and architecture decision records (`docs/adr/`).

### Current Status Checkpoint
- **Current Phase**: **Phase 1 — Secure Integration Management (Foundation)**.
- **Done**: Architectural design, Phase 1 requirements (`phase-1.md`), use-case diagrams, monorepo setup, Spring Boot starter skeleton with core dependencies, and React/Vite template.
- **Next Up**: Database migrations (Flyway), stateless JWT authentication, AES-GCM-256 credential encryption service, Integrations CRUD API, ownership authorization, and React developer workspace.

---

## 2. Critical Architectural Invariants (Non-Negotiable)

When generating code, you MUST adhere strictly to these invariants:

### Backend Invariants (`apps/api`)
1. **Layer Isolation**:
   - `Controller` ➔ `Service` ➔ `Repository`.
   - Controllers MUST NEVER inject or call repositories directly. All business rules, transactions, and ownership checks belong in the `Service` layer.
2. **DTO Rule**:
   - NEVER return JPA `@Entity` domain models directly to HTTP callers.
   - Always map entities to explicit Request/Response DTOs (using Java `record`s or Lombok DTOs).
3. **Stateless Security**:
   - Authentication must be stateless (Supabase JWT verified via Spring Security filter chains).
   - NEVER store user state or session objects in server memory.
4. **Secret Handling & Confidentiality**:
   - Provider API keys and credentials MUST be encrypted at rest using AES-GCM-256 before database persistence.
   - Plaintext credentials MUST NEVER be written to application logs.
   - Read/query endpoints must always return masked credentials (e.g., `sk-...xxxx`), never plaintext.
   - Plaintext credentials must only exist ephemerally in memory during provider request execution.
5. **Ownership & Tenant Isolation**:
   - Every integration belongs to an authenticated developer. Always enforce ownership verification on get, update, and delete operations.

### Frontend Invariants (`apps/web`)
1. **Strict Typing**:
   - NEVER use `any`. Always provide explicit TypeScript types for component props, hook return types, and API payloads.
2. **Explicit UI States**:
   - Always handle and explicitly represent `idle`, `loading`, `error`, and `success` states on asynchronous actions and fetch requests.
3. **Hook Safety**:
   - Ensure all dependencies are explicitly listed in `useEffect` and `useCallback` dependency arrays. Avoid stale closures.

---

## 3. Technology Stack & Coding Standards

### Java / Spring Boot (`apps/api`)
- **Java Version**: Java 21 / 25.
- **Dependency Injection**: Use constructor injection via Lombok `@RequiredArgsConstructor(onConstructor_ = @Autowired)` or explicit constructors. Avoid field injection (`@Autowired` on fields).
- **Validation**: Use Bean Validation annotations (`@Valid`, `@NotNull`, `@NotBlank`, `@Size`) on incoming request DTOs.
- **Error Handling**: Use centralized `@RestControllerAdvice` and standard HTTP status codes (e.g. using RFC 7807 `ProblemDetail`).

### TypeScript / React (`apps/web`)
- **React Version**: React 19 with TypeScript.
- **Components**: Functional components typed with `React.FC<Props>` or standard function declarations with typed props.
- **Styling**: Tailwind CSS / modern CSS utility patterns.
- **State Management**: Keep UI state local or in dedicated custom hooks; type all API clients and responses.

---

## 4. Security & Environment Constraints
- NEVER generate hardcoded credentials, API keys, database passwords, or JWT secrets in source code or configuration files.
- Configuration values must be loaded from environment variables or Spring application properties (e.g. `System.getenv(...)` or `@Value("${...}")`).
