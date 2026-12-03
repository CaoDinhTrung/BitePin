-- 1. Kích hoạt Extensions cần thiết
CREATE EXTENSION IF NOT EXISTS "pgcrypto";
CREATE EXTENSION IF NOT EXISTS "postgis";

-- 2. Hàm Trigger tự động cập nhật cột updated_at
CREATE OR REPLACE FUNCTION trigger_set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 3. Bảng USERS (Hỗ trợ 2 vai trò CUSTOMER và MERCHANT)
CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash TEXT NOT NULL,
    full_name VARCHAR(120) NOT NULL,
    role VARCHAR(20) NOT NULL CHECK (role IN ('CUSTOMER', 'MERCHANT')),
    bio VARCHAR(300) NOT NULL DEFAULT '',
    avatar_url TEXT NOT NULL DEFAULT '',
    cover_url TEXT NOT NULL DEFAULT '',
    is_email_verified BOOLEAN NOT NULL DEFAULT FALSE,
    country_code CHAR(2) NOT NULL DEFAULT 'VN',
    preferred_locale VARCHAR(10) NOT NULL DEFAULT 'vi-VN',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_users_role ON users(role);
CREATE INDEX idx_users_country_code ON users(country_code);

CREATE TRIGGER set_users_updated_at
    BEFORE UPDATE ON users
    FOR EACH ROW
    EXECUTE FUNCTION trigger_set_updated_at();

-- 4. Bảng STORES (Tối ưu cho Mapbox Marker & PostGIS)
CREATE TABLE IF NOT EXISTS stores (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    merchant_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name VARCHAR(150) NOT NULL,
    category VARCHAR(20) NOT NULL CHECK (category IN ('FOOD', 'DRINK', 'SPA', 'BARBER', 'NAIL')),
    status VARCHAR(20) NOT NULL DEFAULT 'OPEN' CHECK (status IN ('OPEN', 'TEMP_CLOSED', 'HOLIDAY')),
    description TEXT NOT NULL DEFAULT '',
    address TEXT NOT NULL,
    country_code CHAR(2) NOT NULL DEFAULT 'VN',
    latitude DOUBLE PRECISION NOT NULL CHECK (latitude BETWEEN -90 AND 90),
    longitude DOUBLE PRECISION NOT NULL CHECK (longitude BETWEEN -180 AND 180),
    location GEOGRAPHY(Point, 4326) NOT NULL,
    thumbnail_url TEXT NOT NULL DEFAULT '',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Indexes tối ưu truy vấn không gian Mapbox & bộ lọc danh mục
CREATE INDEX idx_stores_location_gist ON stores USING GIST (location);
CREATE INDEX idx_stores_category_status ON stores(category, status);
CREATE INDEX idx_stores_merchant_id ON stores(merchant_id);
CREATE INDEX idx_stores_country_code ON stores(country_code);

-- Trigger bảo vệ quy tắc: Chỉ MERCHANT mới được tạo quán, tối đa 3 quán/Merchant, và tự đồng bộ PostGIS Point
CREATE OR REPLACE FUNCTION trigger_validate_and_sync_store()
RETURNS TRIGGER AS $$
DECLARE
    user_role VARCHAR(20);
    current_store_count INT;
BEGIN
    -- Tự động đồng bộ cột PostGIS geography từ latitude/longitude
    NEW.location := ST_SetSRID(ST_MakePoint(NEW.longitude, NEW.latitude), 4326)::geography;

    IF TG_OP = 'INSERT' THEN
        SELECT role INTO user_role FROM users WHERE id = NEW.merchant_id;
        IF user_role IS DISTINCT FROM 'MERCHANT' THEN
            RAISE EXCEPTION 'Only users with MERCHANT role can create stores'
                USING ERRCODE = 'check_violation';
        END IF;

        SELECT COUNT(*) INTO current_store_count FROM stores WHERE merchant_id = NEW.merchant_id;
        IF current_store_count >= 3 THEN
            RAISE EXCEPTION 'Merchant has reached the maximum limit of 3 stores'
                USING ERRCODE = 'check_violation';
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER validate_and_sync_store_before_write
    BEFORE INSERT OR UPDATE OF latitude, longitude, merchant_id ON stores
    FOR EACH ROW
    EXECUTE FUNCTION trigger_validate_and_sync_store();

CREATE TRIGGER set_stores_updated_at
    BEFORE UPDATE ON stores
    FOR EACH ROW
    EXECUTE FUNCTION trigger_set_updated_at();

-- 5. Bảng DISCOVERY_POSTS (Bài viết trải nghiệm ảnh R2 & video Cloudinary)
CREATE TABLE IF NOT EXISTS discovery_posts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    author_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    store_id UUID NOT NULL REFERENCES stores(id) ON DELETE CASCADE,
    content TEXT NOT NULL,
    rating SMALLINT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    media_type VARCHAR(10) NOT NULL DEFAULT 'NONE' CHECK (media_type IN ('NONE', 'IMAGE', 'VIDEO')),
    media_items JSONB NOT NULL DEFAULT '[]'::jsonb,
    country_code CHAR(2) NOT NULL DEFAULT 'VN',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_discovery_posts_store_id ON discovery_posts(store_id);
CREATE INDEX idx_discovery_posts_author_id ON discovery_posts(author_id);
CREATE INDEX idx_discovery_posts_created_at_desc ON discovery_posts(created_at DESC);
CREATE INDEX idx_discovery_posts_country_code ON discovery_posts(country_code);

CREATE TRIGGER set_discovery_posts_updated_at
    BEFORE UPDATE ON discovery_posts
    FOR EACH ROW
    EXECUTE FUNCTION trigger_set_updated_at();

-- 6. Bảng BADGES & USER_BADGES (Huy hiệu dành riêng cho Customer)
CREATE TABLE IF NOT EXISTS badges (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code VARCHAR(50) NOT NULL UNIQUE,
    name VARCHAR(100) NOT NULL,
    description TEXT NOT NULL,
    icon_url TEXT NOT NULL DEFAULT '',
    required_posts INT NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS user_badges (
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    badge_id UUID NOT NULL REFERENCES badges(id) ON DELETE CASCADE,
    awarded_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (user_id, badge_id)
);

-- Seed dữ liệu Badges mặc định cho Customer
INSERT INTO badges (code, name, description, required_posts) VALUES
    ('PIONEER', 'Người Tiên Phong', 'Hoàn tất xác thực tài khoản Khách hàng trên BitePin', 0),
    ('FIRST_PIN', 'Dấu Chân Đầu Tiên', 'Đăng tải bài viết trải nghiệm đầu tiên', 1),
    ('LOCAL_GUIDE', 'Thổ Địa Khám Phá', 'Chia sẻ 10 bài viết trải nghiệm thực tế tại các cửa hàng', 10),
    ('TOP_REVIEWER', 'Chuyên Gia Trải Nghiệm', 'Đạt mốc 30 bài đánh giá chất lượng cho cộng đồng', 30)
ON CONFLICT (code) DO NOTHING;