# Orbit — Agent Memory & Architectural Guidelines

> **Memory Checkpoint Date**: September 2026  
> **Repository**: `orbit-platform` (`orbit-ai`)  
> **Current Phase**: **Phase 1 — Secure Integration Management (Foundation)**  
> **Status**: Architecture & Scaffolding Phase Completed; Ready for Core Backend & Frontend Feature Implementation.

---

## 1. Project Overview & Vision

**Orbit** is a developer-focused integration and gateway platform designed to simplify and secure how applications communicate with external AI services (e.g., Groq, OpenAI, Anthropic).

### Core Problem
Developers juggling multiple external AI providers must repeatedly handle disparate APIs, varying request formats, model identifiers, API key rotation, quota tracking, and security vulnerabilities associated with distributing sensitive provider credentials across applications.

### Solution
Orbit serves as a unified intermediate integration layer:
- Client applications authenticate with Orbit using an **Orbit API Key**.
- Client requests specify the target **provider** and **model** alongside standard payload structures.
- Orbit securely authenticates the developer, resolves the configured integration, decrypts the provider credential, and forwards the request.
- Centralizes credential management, auditing, security isolation, and in future phases, intelligent provider selection and resilience.

---

## 2. Monorepo Architecture & Directory Structure

```text
orbit-ai/
├── .github/
│   └── copilot-instructions.md    # Instructions and context for GitHub Copilot
├── apps/
│   ├── api/                       # Spring Boot 3+ backend (Java 21/25, Maven)
│   │   ├── pom.xml                # Spring Data JPA, Spring Security, Validation, WebMVC, Lombok, Postgres
│   │   └── src/
│   │       ├── main/java/com/orbit/api/ApiApplication.java
│   │       └── main/resources/application.yaml
│   └── web/                       # React 19 frontend (Vite, TypeScript, Tailwind)
│       ├── package.json
│       ├── vite.config.ts
│       └── src/
├── docs/
│   ├── requirements/              # Phase requirements specifications (phase-1.md)
│   ├── diagrams/                  # Mermaid & rendered diagrams (use-case, activity, sequence, class, component, deployment)
│   └── adr/                       # Architectural Decision Records
├── AGENTS.md                      # AI pair-programmer instructions & memory checkpoint
├── CLAUDE.md                      # Claude-specific CLI & project guidelines
├── README.md                      # Primary developer entry point and project blueprint
└── .gitignore                     # Monorepo git ignore rules
```

---

## 3. Current Progress Checkpoint (What Is Currently Done)

### Completed
- [x] **Project Architecture & Vision Defined**: Complete architectural blueprints, problem definition, and 5-phase roadmap documented in `README.md`.
- [x] **Phase 1 Requirements Specification**: Comprehensive functional requirements (FR-01 to FR-07), non-functional requirements (NFR-01 to NFR-09), user stories (US-01 to US-08), failure cases, and completion criteria authored in `docs/requirements/phase-1.md`.
- [x] **Phase 1 Use Case Modeling**: Use case diagram specified in Mermaid (`docs/diagrams/use-case/phase-1-use-case.mmd`) and rendered to PNG (`phase-1-use-case.png`).
- [x] **Repository Skeleton & Monorepo Setup**:
  - Root configuration (`.gitignore`, memory files).
  - Directory structure initialized (`apps/api`, `apps/web`, `docs/requirements`, `docs/diagrams`, `docs/adr`).
- [x] **Backend Starter (`apps/api`)**:
  - Maven project initialized with Spring Boot starter parent and Maven wrapper (`mvnw`, `mvnw.cmd`).
  - Core dependencies configured in `pom.xml`: `spring-boot-starter-data-jpa`, `spring-boot-starter-security`, `spring-boot-starter-validation`, `spring-boot-starter-webmvc`, `postgresql`, `lombok`, and test starters.
  - Base application entry point created (`ApiApplication.java`).
  - Base `application.yaml` created.
- [x] **Frontend Starter (`apps/web`)**:
  - Vite + React 19 + TypeScript project initialized.
  - `package.json`, `tsconfig.json`, `eslint.config.js`, and Vite configuration configured.

### In Progress / Upcoming Next in Phase 1
- [ ] **Flyway Migration & DB Schema**: Setup migrations for `developers`, `integrations`, and `credentials` tables in PostgreSQL.
- [ ] **Stateless Authentication**: Implement Supabase JWT verification filter chain in Spring Security; extract developer identity.
- [ ] **Credential Encryption Service**: Implement AES-GCM-256 symmetric encryption/decryption for credentials at rest.
- [ ] **Integration Management CRUD**:
  - `POST /api/v1/integrations`: Store integration with encrypted credential.
  - `GET /api/v1/integrations`: List integrations for authenticated developer (credentials masked as `sk-...xxxx`).
  - `GET /api/v1/integrations/{id}`: View specific integration (masked).
  - `PUT /api/v1/integrations/{id}`: Update integration details or credentials.
  - `DELETE /api/v1/integrations/{id}`: Soft/hard delete owned integration.
- [ ] **Ownership Authorization**: Enforce developer boundary so no developer can view or mutate another's integration.
- [ ] **Orbit Gateway Request Ingress**: Endpoint accepting Orbit API Key + target provider and model, resolving the integration, decrypting credential, and routing to provider.
- [ ] **Web UI**: Developer workspace dashboard, login/signup flows, integration CRUD modals, and masked key viewing.
- [ ] **Architecture Diagrams**: Populate activity, class, sequence, component, and deployment diagrams in `docs/diagrams/`.

---

## 4. Strict Architectural Invariants & Rules

Any agent or contributor modifying this codebase must adhere strictly to the following rules:

### Backend Invariants (`apps/api`)
1. **Layer Isolation**: 
   `Controller` ➔ `Service` ➔ `Repository`.
   Controllers must **never** access repositories directly. All business logic, authorization checks, and transactional boundaries belong in the service layer.
2. **DTO Rule**: 
   Never expose or return `@Entity` domain models directly to HTTP clients. Always map domain entities to explicit Request / Response DTOs.
3. **Stateless Security**: 
   Validate authentication tokens (Supabase JWT) via a stateless Spring Security filter chain. Never maintain user sessions or HTTP sessions in server memory.
4. **Secret Handling & Confidentiality**:
   - Provider credentials and API keys must be encrypted at rest using **AES-GCM-256**.
   - Plaintext credentials must **never** be logged in application logs.
   - On read endpoints, credentials must always be masked (e.g. `sk-...xxxx`).
   - Plaintext credentials should only be decrypted in memory at the exact moment of external provider dispatch.
5. **Portability & Decoupling**:
   Keep core business logic independent of specific infrastructure providers (such as Supabase or specific cloud DBs) so the data layer remains portable standard PostgreSQL.

### Frontend Invariants (`apps/web`)
1. **Strict Types**: 
   No `any`. Explicitly type all component props, state objects, hooks, and API request/response payloads.
2. **Explicit UI States**: 
   Always explicitly handle and represent `idle`, `loading`, `error`, and `success` states on every asynchronous operation or data-fetching view.
3. **Hook Rules**: 
   Keep `useEffect` dependencies comprehensive and explicit. Avoid stale closures and hidden state mutations.

---

## 5. Development & Build Commands

### Backend (`apps/api`)
```powershell
# Windows
cd apps/api
.\mvnw.cmd clean compile
.\mvnw.cmd test
.\mvnw.cmd spring-boot:run

# Linux / macOS
cd apps/api
./mvnw clean compile
./mvnw test
./mvnw spring-boot:run
```

### Frontend (`apps/web`)
```bash
cd apps/web
npm install
npm run dev        # Starts Vite dev server
npm run build      # Runs typecheck (tsc -b) & vite build
npm run lint       # Runs ESLint
```

---

## 6. Long-Term Roadmap Summary
- **Phase 1**: Foundation (Auth, Integrations CRUD, Secure Credentials, Orbit API Key).
- **Phase 2**: Provider Communication (Provider abstraction adapters, unified request/response model).
- **Phase 3**: Credential Intelligence (Multiple credentials, rotation, quota management).
- **Phase 4**: Resilience (Health monitoring, rate-limit awareness, automatic failover).
- **Phase 5**: Intelligent Routing (Capability-based routing, cost/latency optimization, dynamic provider selection).