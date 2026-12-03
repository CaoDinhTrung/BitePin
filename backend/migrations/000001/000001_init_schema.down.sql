DROP TABLE IF EXISTS user_badges;
DROP TABLE IF EXISTS badges;
DROP TABLE IF EXISTS discovery_posts;

DROP TRIGGER IF EXISTS set_stores_updated_at ON stores;
DROP TRIGGER IF EXISTS validate_and_sync_store_before_write ON stores;
DROP FUNCTION IF EXISTS trigger_validate_and_sync_store();
DROP TABLE IF EXISTS stores;

DROP TRIGGER IF EXISTS set_users_updated_at ON users;
DROP TABLE IF EXISTS users;

DROP FUNCTION IF EXISTS trigger_set_updated_at();