CREATE EXTENSION IF NOT EXISTS "pgcrypto";
CREATE EXTENSION IF NOT EXISTS "postgis";

CREATE TYPE user_role AS ENUM ('CUSTOMER', 'MERCHANT');
CREATE TYPE store_category AS ENUM ('FOOD', 'DRINK', 'SPA', 'BARBER', 'NAIL');
CREATE TYPE store_status AS ENUM ('OPEN', 'TEMP_CLOSED', 'HOLIDAY');
CREATE TYPE post_media_type AS ENUM ('IMAGE', 'VIDEO');

CREATE OR REPLACE FUNCTION trigger_set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash TEXT NOT NULL,
    full_name VARCHAR(120) NOT NULL,
    role user_role NOT NULL,
    avatar_url TEXT NOT NULL DEFAULT '',
    cover_url TEXT NOT NULL DEFAULT '',
    is_email_verified BOOLEAN NOT NULL DEFAULT FALSE,
    country_code CHAR(2) NOT NULL DEFAULT 'VN',
    locale VARCHAR(10) NOT NULL DEFAULT 'vi-VN',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_users_role ON users(role);
CREATE INDEX idx_users_country_code ON users(country_code);

CREATE TRIGGER set_users_updated_at
    BEFORE UPDATE ON users
    FOR EACH ROW
    EXECUTE FUNCTION trigger_set_updated_at();

CREATE TABLE IF NOT EXISTS stores (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    merchant_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name VARCHAR(150) NOT NULL,
    category store_category NOT NULL,
    status store_status NOT NULL DEFAULT 'OPEN',
    address TEXT NOT NULL,
    country_code CHAR(2) NOT NULL DEFAULT 'VN',
    location GEOGRAPHY(Point, 4326) NOT NULL,
    thumbnail_url TEXT NOT NULL DEFAULT '',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_stores_location_gist ON stores USING GIST (location);
CREATE INDEX idx_stores_category_status ON stores(category, status);
CREATE INDEX idx_stores_merchant_id ON stores(merchant_id);
CREATE INDEX idx_stores_country_code ON stores(country_code);

CREATE TRIGGER set_stores_updated_at
    BEFORE UPDATE ON stores
    FOR EACH ROW
    EXECUTE FUNCTION trigger_set_updated_at();

CREATE TABLE IF NOT EXISTS discovery_posts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    author_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    store_id UUID NOT NULL REFERENCES stores(id) ON DELETE CASCADE,
    content TEXT NOT NULL,
    media_type post_media_type NOT NULL,
    media_urls JSONB NOT NULL DEFAULT '{}'::jsonb,
    rating SMALLINT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_discovery_posts_store_id ON discovery_posts(store_id);
CREATE INDEX idx_discovery_posts_author_id ON discovery_posts(author_id);
CREATE INDEX idx_discovery_posts_created_at_desc ON discovery_posts(created_at DESC);

CREATE TABLE IF NOT EXISTS badges (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code VARCHAR(50) NOT NULL UNIQUE,
    name VARCHAR(100) NOT NULL,
    description TEXT NOT NULL,
    icon_url TEXT NOT NULL DEFAULT '',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS user_badges (
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    badge_id UUID NOT NULL REFERENCES badges(id) ON DELETE CASCADE,
    awarded_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (user_id, badge_id)
);

CREATE OR REPLACE FUNCTION trigger_ensure_customer_badge()
RETURNS TRIGGER AS $$
DECLARE
    target_role user_role;
BEGIN
    SELECT role INTO target_role
    FROM users
    WHERE id = NEW.user_id;

    IF target_role IS DISTINCT FROM 'CUSTOMER' THEN
        RAISE EXCEPTION 'badges can only be assigned to CUSTOMER users'
            USING ERRCODE = 'check_violation';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER ensure_customer_badge_before_write
    BEFORE INSERT OR UPDATE ON user_badges
    FOR EACH ROW
    EXECUTE FUNCTION trigger_ensure_customer_badge();