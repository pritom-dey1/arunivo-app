-- 1. Lock down the temporary public upload policy on storage.objects so public/anon cannot upload or overwrite branding assets
ALTER POLICY "Public Upload to Branding" ON storage.objects
TO service_role
WITH CHECK (false);

-- 2. Create atomic rate limit increment function in custom_auth schema to prevent race conditions
CREATE OR REPLACE FUNCTION custom_auth.increment_rate_limit(
    p_key TEXT,
    p_window_seconds INT
)
RETURNS TABLE (
    current_points INT,
    expire_at TIMESTAMPTZ
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = custom_auth, pg_temp
AS $$
DECLARE
    v_now TIMESTAMPTZ := clock_timestamp();
    v_expire TIMESTAMPTZ := v_now + (p_window_seconds || ' seconds')::INTERVAL;
BEGIN
    RETURN QUERY
    INSERT INTO custom_auth.auth_rate_limits AS rl (key, points, expire_at, created_at)
    VALUES (p_key, 1, v_expire, v_now)
    ON CONFLICT (key) DO UPDATE
    SET
        points = CASE
            WHEN rl.expire_at < v_now THEN 1
            ELSE rl.points + 1
        END,
        expire_at = CASE
            WHEN rl.expire_at < v_now THEN v_expire
            ELSE rl.expire_at
        END,
        created_at = CASE
            WHEN rl.expire_at < v_now THEN v_now
            ELSE rl.created_at
        END
    RETURNING rl.points, rl.expire_at;
END;
$$;

REVOKE ALL ON FUNCTION custom_auth.increment_rate_limit(TEXT, INT) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION custom_auth.increment_rate_limit(TEXT, INT) TO service_role, postgres;

