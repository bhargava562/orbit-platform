-- ============================================================================
-- Extensions
-- Required for gen_random_uuid() primary key defaults across core tables.
-- ============================================================================
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- ============================================================================
-- Table: users
-- Purpose: Orbit developer accounts and authentication identity records.
-- Constraints: Unique user_name and email; role restricted to USER/ADMIN.
-- Note: Normalize email to lowercase in the Spring Boot service layer so
--       uq_users_email prevents case-variant duplicates (23505 -> 409 Conflict).
-- ============================================================================
CREATE TABLE IF NOT EXISTS users (
    user_id       UUID         PRIMARY KEY DEFAULT gen_random_uuid(),
    user_name     VARCHAR(255) NOT NULL,
    email         VARCHAR(255) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role          VARCHAR(50)  NOT NULL DEFAULT 'USER',
    first_name    VARCHAR(255) NOT NULL,
    last_name     VARCHAR(255),
    phone_e64     VARCHAR(20),
    created_at    TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at    TIMESTAMPTZ  NOT NULL DEFAULT NOW(),

    CONSTRAINT uq_users_user_name
        UNIQUE (user_name),

    CONSTRAINT uq_users_email
        UNIQUE (email),

    CONSTRAINT ck_users_role
        CHECK (role IN ('USER', 'ADMIN'))
);

-- ============================================================================
-- Table: integrations
-- Purpose: External API provider configurations owned by a user.
-- Constraints: Cascades on user delete; unique (user_id, display_name);
--              category, auth_type, and status restricted to allowed enums.
-- ============================================================================
CREATE TABLE IF NOT EXISTS integrations (
    integration_id  UUID         PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID         NOT NULL,
    display_name    VARCHAR(255) NOT NULL,
    category        VARCHAR(50) NOT NULL,
    base_url        VARCHAR(255) NOT NULL,
    auth_type       VARCHAR(50)  NOT NULL,
    status          VARCHAR(50)  NOT NULL DEFAULT 'ACTIVE',
    failure_rule    VARCHAR(255),
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_integrations_users
        FOREIGN KEY (user_id)
        REFERENCES users(user_id)
        ON DELETE CASCADE,

    CONSTRAINT uq_integrations_user_display_name
        UNIQUE (user_id, display_name),

    CONSTRAINT ck_integrations_category
        CHECK(category IN ('LLM', 'MAPS', 'PAYMENT', 'EMAIL', 'STORAGE', 'OTHER')),

    CONSTRAINT ck_integrations_auth_type
        CHECK(auth_type IN ('API_KEY', 'BEARER', 'BASIC', 'OAUTH2', 'NONE')),

    CONSTRAINT ck_integrations_status
        CHECK(status IN ('ACTIVE', 'DISABLED', 'ARCHIVED')) 
);

-- ============================================================================
-- Table: credentials
-- Purpose: Encrypted external API credentials linked to an integration.
-- Security: Stores ciphertext + IV + key_suffix + key_version only (no plaintext).
-- Constraints: Cascades on integration delete; unique (integration_id, label);
--              state restricted to ACTIVE, REVOKED, or ROTATED.
-- ============================================================================
CREATE TABLE IF NOT EXISTS credentials (
    credential_id   UUID         PRIMARY KEY DEFAULT gen_random_uuid(),
    integration_id  UUID         NOT NULL,
    label           VARCHAR(255) NOT NULL,
    ciphertext      TEXT         NOT NULL,
    iv              VARCHAR(255) NOT NULL,
    key_suffix      VARCHAR(32) NOT NULL,
    key_version     INT          NOT NULL DEFAULT 1,
    state           VARCHAR(50)  NOT NULL DEFAULT 'ACTIVE',
    failure_domain  VARCHAR(255),
    expires_at      TIMESTAMPTZ,
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_credentials_integrations
        FOREIGN KEY (integration_id)
        REFERENCES integrations(integration_id)
        ON DELETE CASCADE,

    CONSTRAINT uq_credentials_integration_label
        UNIQUE (integration_id, label),
    
    CONSTRAINT ck_credentials_state
        CHECK(state IN ('ACTIVE', 'REVOKED', 'ROTATED'))
);

-- ============================================================================
-- Indexes
-- Foreign-key indexes to speed up joins and cascading deletes.
-- ============================================================================
CREATE INDEX IF NOT EXISTS ix_integrations_user_id ON integrations(user_id);
CREATE INDEX IF NOT EXISTS ix_credentials_integration_id ON credentials(integration_id);