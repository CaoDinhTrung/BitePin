DROP TRIGGER IF EXISTS ensure_customer_badge_before_write ON user_badges;
DROP FUNCTION IF EXISTS trigger_ensure_customer_badge();

DROP TABLE IF EXISTS user_badges;
DROP TABLE IF EXISTS badges;
DROP TABLE IF EXISTS discovery_posts;

DROP TRIGGER IF EXISTS set_stores_updated_at ON stores;
DROP TABLE IF EXISTS stores;

DROP TRIGGER IF EXISTS set_users_updated_at ON users;
DROP TABLE IF EXISTS users;

DROP FUNCTION IF EXISTS trigger_set_updated_at();

DROP TYPE IF EXISTS post_media_type;
DROP TYPE IF EXISTS store_status;
DROP TYPE IF EXISTS store_category;
DROP TYPE IF EXISTS user_role;