-- Upgrade the legacy stores table without removing its original columns.
-- A database already created from 000001 is left unchanged.
DO $migration$
DECLARE
    invalid_count bigint;
BEGIN
    IF to_regclass('public.stores') IS NULL THEN
        RAISE EXCEPTION 'stores table not found; initialize the schema first';
    END IF;

    -- The API writes the consolidated `address` column. Remove the legacy
    -- constraint so it does not require old merger columns on new inserts.
    ALTER TABLE public.stores
        DROP CONSTRAINT IF EXISTS stores_address_pair_check;

    IF EXISTS (
        SELECT 1 FROM information_schema.columns
        WHERE table_schema = 'public' AND table_name = 'stores' AND column_name = 'status'
    ) THEN
        RETURN;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns
        WHERE table_schema = 'public' AND table_name = 'stores' AND column_name = 'is_open'
    ) OR NOT EXISTS (
        SELECT 1 FROM information_schema.columns
        WHERE table_schema = 'public' AND table_name = 'stores' AND column_name = 'address_before_merger'
    ) OR NOT EXISTS (
        SELECT 1 FROM information_schema.columns
        WHERE table_schema = 'public' AND table_name = 'stores' AND column_name = 'address_after_merger'
    ) THEN
        RAISE EXCEPTION 'unrecognized stores schema; manual inspection required';
    END IF;

    SELECT count(*) INTO invalid_count FROM public.stores
    WHERE category IS NULL OR category::text NOT IN ('FOOD', 'DRINK', 'SPA', 'BARBER', 'NAIL');
    IF invalid_count > 0 THEN
        RAISE EXCEPTION 'migration stopped: % stores have unsupported categories', invalid_count;
    END IF;

    SELECT count(*) INTO invalid_count FROM public.stores WHERE location IS NULL;
    IF invalid_count > 0 THEN
        RAISE EXCEPTION 'migration stopped: % stores have no location', invalid_count;
    END IF;

    IF to_regtype('public.store_category') IS NULL THEN
        CREATE TYPE public.store_category AS ENUM ('FOOD', 'DRINK', 'SPA', 'BARBER', 'NAIL');
    END IF;
    IF to_regtype('public.store_status') IS NULL THEN
        CREATE TYPE public.store_status AS ENUM ('OPEN', 'TEMP_CLOSED', 'HOLIDAY');
    END IF;

    ALTER TABLE public.stores ALTER COLUMN category DROP DEFAULT;
    ALTER TABLE public.stores ALTER COLUMN category TYPE public.store_category
        USING category::text::public.store_category;
    ALTER TABLE public.stores ALTER COLUMN id SET DEFAULT gen_random_uuid();
    ALTER TABLE public.stores ALTER COLUMN location SET NOT NULL;
    ALTER TABLE public.stores ADD COLUMN status public.store_status;
    ALTER TABLE public.stores ADD COLUMN address text;
    ALTER TABLE public.stores ADD COLUMN country_code char(2) NOT NULL DEFAULT 'VN';
    ALTER TABLE public.stores ADD COLUMN thumbnail_url text NOT NULL DEFAULT '';
    ALTER TABLE public.stores ADD COLUMN updated_at timestamptz;

    UPDATE public.stores SET
        status = CASE WHEN is_open THEN 'OPEN'::public.store_status ELSE 'TEMP_CLOSED'::public.store_status END,
        address = COALESCE(NULLIF(address_after_merger, ''), address_before_merger, ''),
        updated_at = created_at;

    ALTER TABLE public.stores ALTER COLUMN status SET DEFAULT 'OPEN';
    ALTER TABLE public.stores ALTER COLUMN status SET NOT NULL;
    ALTER TABLE public.stores ALTER COLUMN address SET NOT NULL;
    ALTER TABLE public.stores ALTER COLUMN updated_at SET DEFAULT now();
    ALTER TABLE public.stores ALTER COLUMN updated_at SET NOT NULL;

    CREATE FUNCTION public.trigger_set_store_updated_at()
    RETURNS trigger LANGUAGE plpgsql AS $function$
    BEGIN
        NEW.updated_at = now();
        RETURN NEW;
    END;
    $function$;
    CREATE TRIGGER set_stores_updated_at BEFORE UPDATE ON public.stores
        FOR EACH ROW EXECUTE FUNCTION public.trigger_set_store_updated_at();

    CREATE INDEX IF NOT EXISTS idx_stores_location_gist ON public.stores USING gist (location);
    CREATE INDEX IF NOT EXISTS idx_stores_merchant_id ON public.stores (merchant_id);
    CREATE INDEX IF NOT EXISTS idx_stores_category_status ON public.stores (category, status);
    CREATE INDEX IF NOT EXISTS idx_stores_country_code ON public.stores (country_code);
END;
$migration$;
