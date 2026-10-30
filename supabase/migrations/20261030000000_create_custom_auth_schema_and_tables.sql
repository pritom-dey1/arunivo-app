-- 1. Create dedicated schema isolated from public Data API
CREATE SCHEMA IF NOT EXISTS custom_auth;

-- Revoke all permissions on custom_auth from anon and authenticated roles
REVOKE ALL ON SCHEMA custom_auth FROM PUBLIC, anon, authenticated;
GRANT USAGE ON SCHEMA custom_auth TO service_role, postgres;
GRANT ALL ON ALL TABLES IN SCHEMA custom_auth TO service_role, postgres;
GRANT ALL ON ALL SEQUENCES IN SCHEMA custom_auth TO service_role, postgres;
GRANT ALL ON ALL ROUTINES IN SCHEMA custom_auth TO service_role, postgres;
ALTER DEFAULT PRIVILEGES IN SCHEMA custom_auth GRANT ALL ON TABLES TO service_role, postgres;
ALTER DEFAULT PRIVILEGES IN SCHEMA custom_auth GRANT ALL ON ROUTINES TO service_role, postgres;

-- 2. app_users table
CREATE TABLE IF NOT EXISTS custom_auth.app_users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    full_name TEXT NOT NULL CHECK (length(trim(full_name)) >= 2 AND length(full_name) <= 100),
    email TEXT NOT NULL CHECK (email = lower(trim(email)) AND email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'),
    phone TEXT NOT NULL CHECK (phone ~ '^\+8801[3-9][0-9]{8}$'),
    password_hash TEXT NOT NULL CHECK (length(password_hash) > 10),
    role TEXT NOT NULL CHECK (role IN ('patient', 'doctor')),
    account_status TEXT NOT NULL DEFAULT 'pending' CHECK (account_status IN ('pending', 'active', 'suspended')),
    email_verified_at TIMESTAMPTZ,
    doctor_approval_status TEXT CHECK (doctor_approval_status IN ('pending', 'approved', 'rejected')),
    terms_version TEXT NOT NULL DEFAULT '1.0',
    privacy_policy_version TEXT NOT NULL DEFAULT '1.0',
    terms_accepted_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    password_changed_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT doctor_approval_status_consistency CHECK (
        (role = 'doctor' AND doctor_approval_status IS NOT NULL) OR
        (role = 'patient' AND doctor_approval_status IS NULL)
    )
);

CREATE UNIQUE INDEX IF NOT EXISTS idx_app_users_email ON custom_auth.app_users (email);
CREATE INDEX IF NOT EXISTS idx_app_users_phone ON custom_auth.app_users (phone);
CREATE INDEX IF NOT EXISTS idx_app_users_role_status ON custom_auth.app_users (role, account_status);

ALTER TABLE custom_auth.app_users ENABLE ROW LEVEL SECURITY;

-- 3. signup_verification_challenges table
CREATE TABLE IF NOT EXISTS custom_auth.signup_verification_challenges (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES custom_auth.app_users(id) ON DELETE CASCADE,
    purpose TEXT NOT NULL DEFAULT 'signup_email_verification' CHECK (purpose = 'signup_email_verification'),
    otp_digest TEXT NOT NULL CHECK (length(otp_digest) > 10),
    failed_attempts INT NOT NULL DEFAULT 0 CHECK (failed_attempts >= 0),
    expires_at TIMESTAMPTZ NOT NULL,
    consumed_at TIMESTAMPTZ,
    invalidated_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_signup_challenges_user ON custom_auth.signup_verification_challenges (user_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_signup_challenges_active ON custom_auth.signup_verification_challenges (user_id) WHERE consumed_at IS NULL AND invalidated_at IS NULL;

ALTER TABLE custom_auth.signup_verification_challenges ENABLE ROW LEVEL SECURITY;

-- 4. auth_sessions table
CREATE TABLE IF NOT EXISTS custom_auth.auth_sessions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES custom_auth.app_users(id) ON DELETE CASCADE,
    session_family_id UUID NOT NULL,
    access_token_hash TEXT NOT NULL,
    access_expires_at TIMESTAMPTZ NOT NULL,
    refresh_token_hash TEXT NOT NULL,
    refresh_expires_at TIMESTAMPTZ NOT NULL,
    absolute_expires_at TIMESTAMPTZ NOT NULL,
    revoked_at TIMESTAMPTZ,
    revocation_reason TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    last_used_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE UNIQUE INDEX IF NOT EXISTS idx_auth_sessions_access_hash ON custom_auth.auth_sessions (access_token_hash);
CREATE UNIQUE INDEX IF NOT EXISTS idx_auth_sessions_refresh_hash ON custom_auth.auth_sessions (refresh_token_hash);
CREATE INDEX IF NOT EXISTS idx_auth_sessions_family ON custom_auth.auth_sessions (session_family_id);
CREATE INDEX IF NOT EXISTS idx_auth_sessions_user ON custom_auth.auth_sessions (user_id);
CREATE INDEX IF NOT EXISTS idx_auth_sessions_active ON custom_auth.auth_sessions (user_id, session_family_id) WHERE revoked_at IS NULL;

ALTER TABLE custom_auth.auth_sessions ENABLE ROW LEVEL SECURITY;

-- 5. auth_rate_limits table
CREATE TABLE IF NOT EXISTS custom_auth.auth_rate_limits (
    key TEXT PRIMARY KEY,
    points INT NOT NULL DEFAULT 1 CHECK (points >= 0),
    expire_at TIMESTAMPTZ NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_auth_rate_limits_expire ON custom_auth.auth_rate_limits (expire_at);

ALTER TABLE custom_auth.auth_rate_limits ENABLE ROW LEVEL SECURITY;

-- 6. auth_audit_events table
CREATE TABLE IF NOT EXISTS custom_auth.auth_audit_events (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    event_type TEXT NOT NULL,
    user_id UUID REFERENCES custom_auth.app_users(id) ON DELETE SET NULL,
    ip_address TEXT,
    user_agent TEXT,
    metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_auth_audit_user ON custom_auth.auth_audit_events (user_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_auth_audit_type ON custom_auth.auth_audit_events (event_type, created_at DESC);

ALTER TABLE custom_auth.auth_audit_events ENABLE ROW LEVEL SECURITY;
