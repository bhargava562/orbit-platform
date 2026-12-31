# Orbit

<div align="center">

<img src="https://img.icons8.com/fluency/96/connected-people.png" width="72" alt="Orbit">

# Orbit

### A unified integration layer for developer-facing AI services.

**Manage provider credentials once. Communicate through a unified interface.**

[![Status](https://img.shields.io/badge/status-in%20development-orange?style=for-the-badge)](#project-status)
[![Phase](https://img.shields.io/badge/phase-1-blue?style=for-the-badge)](#development-status)
[![Java](https://img.shields.io/badge/Java-21-orange?style=for-the-badge\&logo=openjdk)](#technology-stack)
[![Spring Boot](https://img.shields.io/badge/Spring%20Boot-3.x-6DB33F?style=for-the-badge\&logo=springboot)](#technology-stack)
[![React](https://img.shields.io/badge/React-TypeScript-61DAFB?style=for-the-badge\&logo=react)](#technology-stack)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-Database-4169E1?style=for-the-badge\&logo=postgresql)](#technology-stack)

</div>

---

## Overview

**Orbit** is a developer-focused integration and gateway platform designed to simplify how applications communicate with external AI services.

Instead of requiring an application to directly manage provider-specific credentials and integrations, Orbit provides a unified layer between the application and external service providers.

```text
┌─────────────────────┐
│     Developer      │
│     Application     │
└──────────┬──────────┘
           │
           │ Orbit API
           │
           ▼
┌─────────────────────────────┐
│            Orbit            │
│                             │
│  Authentication             │
│  Integration Management     │
│  Credential Management      │
│  Provider / Model Resolution│
└────────────┬────────────────┘
             │
       ┌─────┼─────┐
       ▼     ▼     ▼
    Provider A  Provider B  Provider C
```

Orbit is being developed incrementally through **vertical slices**, with each phase introducing a focused set of capabilities.

---

# Problem

Modern applications increasingly depend on external AI and API providers.

A developer may need to manage:

* Provider-specific credentials
* Different provider APIs
* Different models
* Different request formats
* Credential security
* Provider configuration
* Integration lifecycle

As the number of external services increases, this integration layer can become part of the application's operational complexity.

Orbit explores a unified approach where provider integrations can be managed centrally while the consuming application interacts with Orbit through a consistent interface.

---

# Solution

Orbit introduces an intermediate integration layer.

```text
Application
     │
     │ Orbit API Key
     │ Provider + Model
     ▼
   Orbit
     │
     ├── Authenticate request
     ├── Identify developer
     ├── Resolve integration
     ├── Retrieve protected credential
     │
     ▼
External Provider
```

The long-term goal is to evolve this foundation into a system capable of handling more sophisticated provider and credential management.

---

# Project Status

> 🚧 **Orbit is currently under active development.**

The project is intentionally being developed in phases rather than attempting to implement the complete platform immediately.

## Current Phase — Phase 1

Phase 1 establishes the secure foundation:

* Developer authentication
* Developer workspace
* Integration CRUD
* Integration ownership
* Secure credential handling
* Basic Orbit API authentication
* Provider and model identification

Advanced routing capabilities are intentionally deferred.

---

# Phase 1 Scope

### Included

| Capability                 | Status     |
| -------------------------- | ---------- |
| Developer Signup           | 🟡 Planned |
| Developer Login            | 🟡 Planned |
| Developer Logout           | 🟡 Planned |
| Workspace                  | 🟡 Planned |
| Create Integration         | 🟡 Planned |
| View Integration           | 🟡 Planned |
| Update Integration         | 🟡 Planned |
| Delete Integration         | 🟡 Planned |
| Ownership Authorization    | 🟡 Planned |
| Secure Credential Handling | 🟡 Planned |
| Orbit API Authentication   | 🟡 Planned |

### Not Yet Implemented

The following are deliberately outside Phase 1:

* Automatic API-key rotation
* Provider health monitoring
* Automatic failover
* Multi-provider routing
* Rate-limit detection
* Load balancing
* Credential pooling
* AI-based routing
* Automatic model selection
* Advanced analytics

These capabilities belong to later development phases.

---

# Architecture Direction

Orbit is being designed around clear separation between application concerns.

```text
┌────────────────────────────────────────────┐
│                 Web Client                 │
│                 React / TS                 │
└──────────────────────┬─────────────────────┘
                       │
                       │ HTTP / REST
                       ▼
┌────────────────────────────────────────────┐
│               Spring Boot API              │
│                                            │
│  Controller                                │
│      ↓                                     │
│  Service                                   │
│      ↓                                     │
│  Repository                                │
│      ↓                                     │
│  PostgreSQL                                │
└──────────────────────┬─────────────────────┘
                       │
                       ▼
              External Providers
```

The architecture will evolve as new Orbit capabilities are introduced.

The project deliberately avoids introducing abstractions solely for the sake of architectural complexity. New abstractions should appear when a real variation or responsibility boundary requires them.

---

# Technology Stack

| Layer                   | Technology         |
| ----------------------- | ------------------ |
| Frontend                | React + TypeScript |
| Backend                 | Java + Spring Boot |
| Security                | Spring Security    |
| Database                | PostgreSQL         |
| Database Infrastructure | Supabase initially |
| Database Migration      | Flyway             |
| API                     | REST               |
| Documentation           | Markdown           |
| Architecture Diagrams   | Mermaid            |
| Version Control         | Git + GitHub       |

The initial infrastructure should not unnecessarily couple the application to Supabase-specific application logic.

The objective is to keep the core application portable enough to support future infrastructure changes.

---

# Security Direction

Security is a first-class concern because Orbit manages external service credentials.

Phase 1 focuses on:

* Authentication
* Authorization
* Ownership isolation
* Secure credential storage
* Credential encryption at rest
* Avoiding plaintext credential exposure
* Avoiding sensitive information in logs
* Input validation

Conceptually:

```text
Developer
    │
    │ Authentication
    ▼
Orbit Security Layer
    │
    │ Authorization
    ▼
Integration
    │
    │ Protected Credential
    ▼
External Provider
```

Provider credentials should never be treated as ordinary application data.

---

# Development Philosophy

Orbit is being developed as a **learning-driven production-style project**.

The objective is not simply to make the application work.

The development process focuses on understanding:

* Why a particular architectural decision is made
* How the framework implements that decision
* What security assumptions exist
* Where failure can occur
* How the system can evolve
* How to verify AI-generated implementation

The project follows a **specify → design → implement → verify → iterate** workflow.

```text
Requirement
     ↓
Use Case
     ↓
Design
     ↓
Implementation
     ↓
Testing
     ↓
Review
     ↓
Iteration
```

AI-assisted development is used as a productivity multiplier, while architectural decisions, requirements, code review, and verification remain human-controlled.

---

# Repository Structure

```text
orbit-ai/
│
├── .github/
│
├── apps/
│   │
│   ├── api/
│   │   └── Spring Boot application
│   │
│   └── web/
│       └── React application
│
├── docs/
│   │
│   ├── requirements/
│   │   └── phase-1.md
│   │
│   ├── diagrams/
│   │   └── phase-1/
│   │
│   └── adr/
│
├── AGENTS.md
├── CLAUDE.md
├── README.md
└── .gitignore
```

---

# Documentation

Orbit keeps engineering documentation alongside the source code.

### Requirements

Phase-specific functional and non-functional requirements:

```text
docs/requirements/
```

### Architecture Diagrams

Architecture and behavioral diagrams:

```text
docs/diagrams/
```

Current Phase 1 diagrams include:

* Use Case Diagram
* Activity Diagrams
* Sequence Diagrams
* Class Diagram
* Component Diagram
* ERD
* Deployment Diagram

Diagrams are added when they provide useful architectural communication rather than being created purely for documentation volume.

### Architecture Decision Records

Significant architectural decisions are recorded under:

```text
docs/adr/
```

Examples of decisions that may require ADRs:

* Authentication approach
* Credential encryption strategy
* Database migration strategy
* Provider abstraction strategy
* Infrastructure decisions

---

# Development Workflow

Orbit follows incremental vertical-slice development.

```text
┌───────────────────────────┐
│ Define Phase              │
└─────────────┬─────────────┘
              ↓
┌───────────────────────────┐
│ Requirements              │
└─────────────┬─────────────┘
              ↓
┌───────────────────────────┐
│ Architecture & Diagrams   │
└─────────────┬─────────────┘
              ↓
┌───────────────────────────┐
│ Implementation             │
└─────────────┬─────────────┘
              ↓
┌───────────────────────────┐
│ Tests & Verification      │
└─────────────┬─────────────┘
              ↓
┌───────────────────────────┐
│ Review & Refactor         │
└─────────────┬─────────────┘
              ↓
        Next Vertical Slice
```

---

# Roadmap

## Phase 1 — Foundation

* [ ] Authentication
* [ ] Workspace
* [ ] Integration CRUD
* [ ] Ownership authorization
* [ ] Secure credential storage
* [ ] Basic Orbit API authentication

## Phase 2 — Provider Communication

* [ ] Provider abstraction
* [ ] Unified request model
* [ ] Provider adapters
* [ ] Unified response handling
* [ ] Provider-specific error handling

## Phase 3 — Credential Intelligence

* [ ] Multiple credentials
* [ ] Credential lifecycle management
* [ ] Credential rotation
* [ ] Credential validation

## Phase 4 — Resilience

* [ ] Provider health monitoring
* [ ] Rate-limit awareness
* [ ] Automatic failover
* [ ] Retry strategies

## Phase 5 — Intelligent Routing

* [ ] Capability-based routing
* [ ] Provider selection
* [ ] Model selection
* [ ] Intelligent routing policies
* [ ] Advanced observability

> Roadmap items are directional and may change as the system evolves.

---

# Getting Started

## Prerequisites

* Java 21+
* Maven
* Node.js
* npm
* PostgreSQL-compatible database

## Clone

```bash
git clone <repository-url>
cd orbit-ai
```

## Backend

```bash
cd apps/api
./mvnw spring-boot:run
```

On Windows:

```powershell
cd apps/api
.\mvnw.cmd spring-boot:run
```

## Local Database & Migrations

Orbit uses PostgreSQL 18.7 (`postgres:18-trixie`) in Docker container `orbit-postgres` on port `5432` with volume `orbit_pgdata:/var/lib/postgresql/data` and configuration loaded from `.env`.

Verified schema objects in `orbit` (`apps/api/src/main/resources/db/migration/V1__init.sql` and `V2__updated_at_triggers.sql`): `pgcrypto`, `users`, `integrations`, `credentials`, FK indexes (`ix_integrations_user_id`, `ix_credentials_integration_id`), `set_updated_at()`, and triggers `trg_users_updated_at`, `trg_integrations_updated_at`, `trg_credentials_updated_at`.

To apply migrations manually on Windows:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\apply-migrations.ps1
```

> **Path note:** The runner script is currently untracked at the repository root (`apply-migrations.ps1`) with relative `..\` paths pointing to `apps/api/src/main/resources/db/migration` and `.env`.

**Email uniqueness & conflicts:** Emails should be normalized to lowercase in the Spring Boot service layer; `uq_users_email` enforces uniqueness in PostgreSQL, and `23505` / `DataIntegrityViolationException` maps to `409 Conflict`.

**Flyway handoff:** Because `V1` and `V2` were applied manually against `orbit_pgdata`, enabling Flyway in `apps/api` requires either a fresh volume (`docker compose down -v`) or running Flyway baseline/repair.

**Credential hygiene:** Keep `.env` out of git and never reuse local development credentials in shared or production environments. See [docs/database-setup.md](docs/database-setup.md) and [docs/checkpoints/2026-12-31-postgres-migrations.md](docs/checkpoints/2026-12-31-postgres-migrations.md) for details.

## Frontend

```bash
cd apps/web
npm install
npm run dev
```

Environment-specific configuration should be supplied through environment variables rather than committed secrets.

---

# Environment Configuration

Never commit:

```text
API keys
Database passwords
JWT secrets
OAuth client secrets
Encryption keys
Production credentials
```

Use environment-specific configuration for sensitive values.

Example:

```text
DATABASE_URL=...
DATABASE_USERNAME=...
DATABASE_PASSWORD=...
ENCRYPTION_KEY=...
```

The actual values must remain outside version control.

---

# Testing

Testing will be introduced alongside each vertical slice.

The project aims to cover:

* Unit tests
* Integration tests
* API tests
* Security/authorization tests
* Database behavior
* Failure scenarios
* End-to-end flows where appropriate

The objective is to verify behavior rather than merely maximize code coverage.

---

# Engineering Principles

Orbit follows a few practical principles:

### 1. Understand before generating

AI may accelerate implementation, but the developer should understand the resulting system.

### 2. Design for the current problem

Avoid speculative abstractions and unnecessary complexity.

### 3. Security by design

Credentials and authorization are architectural concerns, not final-stage additions.

### 4. Explicit boundaries

Authentication, business logic, persistence, and provider communication should have clear responsibilities.

### 5. Incremental architecture

Architecture evolves as requirements evolve.

### 6. Verify generated code

AI-generated code is reviewed, tested, and understood before being accepted.

---

# Project Documentation

| Document                       | Purpose                                    |
| ------------------------------ | ------------------------------------------ |
| `README.md`                    | Project overview and developer entry point |
| `docs/requirements/phase-1.md` | Phase 1 requirements                       |
| `docs/diagrams/`               | System and behavioral diagrams             |
| `docs/adr/`                    | Significant architectural decisions        |
| `AGENTS.md`                    | AI-agent development instructions          |
| `CLAUDE.md`                    | Claude-specific development context        |

---

# Current Focus

> **Phase 1 — Secure Integration Management**

The immediate objective is to build a small but complete vertical slice before expanding Orbit's intelligent routing capabilities.

```text
Authentication
      +
Integration CRUD
      +
Ownership Authorization
      +
Secure Credential Handling
      ↓
Phase 1 Foundation
```

---

<div align="center">

### Orbit

**Build the foundation first. Route intelligently later.**

</div>
