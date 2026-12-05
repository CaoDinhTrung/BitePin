ALTER TABLE public.users
    ALTER COLUMN id SET DEFAULT gen_random_uuid(),
    ADD COLUMN IF NOT EXISTS password_hash TEXT,
    ADD COLUMN IF NOT EXISTS full_name VARCHAR(120),
    ADD COLUMN IF NOT EXISTS is_email_verified BOOLEAN NOT NULL DEFAULT FALSE;

ALTER TABLE public.users
    ADD COLUMN IF NOT EXISTS supabase_user_id UUID;

UPDATE public.users
SET password_hash = ''
WHERE password_hash IS NULL;

UPDATE public.users
SET full_name = COALESCE(NULLIF(split_part(COALESCE(email, ''), '@', 1), ''), 'User')
WHERE full_name IS NULL;

ALTER TABLE public.users
    ALTER COLUMN password_hash SET DEFAULT '',
    ALTER COLUMN password_hash SET NOT NULL,
    ALTER COLUMN full_name SET DEFAULT '',
    ALTER COLUMN full_name SET NOT NULL,
    ALTER COLUMN is_email_verified SET DEFAULT FALSE,
    ALTER COLUMN is_email_verified SET NOT NULL;

ALTER TABLE public.users
    DROP CONSTRAINT IF EXISTS users_role_check;

DO $migration$
DECLARE
    role_data_type TEXT;
BEGIN
    SELECT data_type
    INTO role_data_type
    FROM information_schema.columns
    WHERE table_schema = 'public'
      AND table_name = 'users'
      AND column_name = 'role';

    IF role_data_type <> 'USER-DEFINED' THEN
        UPDATE public.users
        SET role = upper(role::TEXT);
    END IF;
END;
$migration$;

ALTER TABLE public.users
    ADD CONSTRAINT users_role_check
    CHECK (role::TEXT IN ('CUSTOMER', 'MERCHANT', 'ADMIN'));

DO $migration$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM information_schema.columns
        WHERE table_schema = 'public'
          AND table_name = 'users'
          AND column_name = 'auth_provider'
    ) THEN
        ALTER TABLE public.users
            ALTER COLUMN auth_provider SET DEFAULT 'supabase';

        ALTER TABLE public.users
            DROP CONSTRAINT IF EXISTS users_auth_provider_check;

        ALTER TABLE public.users
            ADD CONSTRAINT users_auth_provider_check
            CHECK (auth_provider IN ('google', 'facebook', 'phone', 'supabase'));
    END IF;
END;
$migration$;

CREATE UNIQUE INDEX IF NOT EXISTS idx_users_supabase_user_id
    ON public.users (supabase_user_id);

