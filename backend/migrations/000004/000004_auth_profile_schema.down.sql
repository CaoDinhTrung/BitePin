DO $migration$
DECLARE
    role_data_type TEXT;
BEGIN
    IF EXISTS (
        SELECT 1
        FROM public.users
        WHERE supabase_user_id IS NOT NULL
    ) THEN
        RAISE EXCEPTION 'cannot roll back auth profile compatibility while Supabase-linked users exist';
    END IF;

    ALTER TABLE public.users
        DROP CONSTRAINT IF EXISTS users_role_check;

    SELECT data_type
    INTO role_data_type
    FROM information_schema.columns
    WHERE table_schema = 'public'
      AND table_name = 'users'
      AND column_name = 'role';

    IF role_data_type <> 'USER-DEFINED' THEN
        UPDATE public.users
        SET role = lower(role::TEXT);

        ALTER TABLE public.users
            ADD CONSTRAINT users_role_check
            CHECK (role IN ('customer', 'merchant', 'admin'));
    END IF;

    IF EXISTS (
        SELECT 1
        FROM information_schema.columns
        WHERE table_schema = 'public'
          AND table_name = 'users'
          AND column_name = 'auth_provider'
    ) THEN
        ALTER TABLE public.users
            DROP CONSTRAINT IF EXISTS users_auth_provider_check;

        ALTER TABLE public.users
            ALTER COLUMN auth_provider DROP DEFAULT;

        ALTER TABLE public.users
            ADD CONSTRAINT users_auth_provider_check
            CHECK (auth_provider IN ('google', 'facebook', 'phone'));
    END IF;
END;
$migration$;

