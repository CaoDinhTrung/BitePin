-- The legacy schema cannot represent HOLIDAY, thumbnail_url or country_code.
-- Refuse destructive rollback instead of silently discarding Store data.
-- On a database initialized with 000001, the up migration was a no-op.
DO $migration$
BEGIN
    IF EXISTS (
        SELECT 1 FROM information_schema.columns
        WHERE table_schema = 'public' AND table_name = 'stores' AND column_name = 'is_open'
    ) AND EXISTS (
        SELECT 1 FROM information_schema.columns
        WHERE table_schema = 'public' AND table_name = 'stores' AND column_name = 'status'
    ) THEN
        RAISE EXCEPTION 'Store compatibility migration cannot be rolled back safely; retain the additive schema or restore a verified backup';
    END IF;
END;
$migration$;