-- Create password_reset_challenges table in isolated custom_auth schema
CREATE TABLE IF NOT EXISTS custom_auth.password_reset_challenges (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES custom_auth.app_users(id) ON DELETE CASCADE,
    otp_digest TEXT NOT NULL CHECK (length(otp_digest) > 10),
    failed_attempts INT NOT NULL DEFAULT 0 CHECK (failed_attempts >= 0),
    reset_token_hash TEXT,
    expires_at TIMESTAMPTZ NOT NULL,
    verified_at TIMESTAMPTZ,
    consumed_at TIMESTAMPTZ,
    invalidated_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_password_reset_challenges_user
    ON custom_auth.password_reset_challenges (user_id, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_password_reset_challenges_active
    ON custom_auth.password_reset_challenges (user_id)
    WHERE consumed_at IS NULL AND invalidated_at IS NULL;

ALTER TABLE custom_auth.password_reset_challenges ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE custom_auth.password_reset_challenges FROM PUBLIC, anon, authenticated;
GRANT ALL ON TABLE custom_auth.password_reset_challenges TO service_role, postgres;

