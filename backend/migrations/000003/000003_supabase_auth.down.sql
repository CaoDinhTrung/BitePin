DROP INDEX IF EXISTS idx_users_supabase_user_id;

ALTER TABLE users
    DROP COLUMN IF EXISTS supabase_user_id;
