CREATE EXTENSION IF NOT EXISTS postgis;

CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY,
    role VARCHAR(20) NOT NULL CHECK (role IN ('merchant', 'customer', 'admin')),
    email VARCHAR(255),
    phone_encrypted TEXT,
    auth_provider VARCHAR(20) NOT NULL CHECK (auth_provider IN ('google', 'facebook', 'phone')),
    provider_subject VARCHAR(255),
    is_kyc_completed BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (email),
    UNIQUE (auth_provider, provider_subject)
);

CREATE TABLE IF NOT EXISTS merchant_profiles (
    user_id UUID PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
    full_name VARCHAR(255) NOT NULL,
    gender VARCHAR(20) NOT NULL,
    birth_year SMALLINT NOT NULL,
    permanent_address_encrypted TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS stores (
    id UUID PRIMARY KEY,
    merchant_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name VARCHAR(255) NOT NULL,
    category VARCHAR(100) NOT NULL,
    address_before_merger TEXT,
    address_after_merger TEXT,
    location GEOGRAPHY(POINT, 4326),
    phone TEXT,
    video_url TEXT,
    is_open BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_stores_location_gist ON stores USING GIST (location);
CREATE INDEX IF NOT EXISTS idx_stores_merchant_id ON stores (merchant_id);

CREATE TABLE IF NOT EXISTS menu_items (
    id UUID PRIMARY KEY,
    store_id UUID NOT NULL REFERENCES stores(id) ON DELETE CASCADE,
    name VARCHAR(255) NOT NULL,
    price NUMERIC(12,2) NOT NULL CHECK (price >= 0),
    description TEXT,
    image_url TEXT,
    duration_minutes SMALLINT CHECK (duration_minutes IS NULL OR duration_minutes > 0)
);

CREATE TABLE IF NOT EXISTS certificates (
    id UUID PRIMARY KEY,
    store_id UUID NOT NULL REFERENCES stores(id) ON DELETE CASCADE,
    type VARCHAR(20) NOT NULL CHECK (type IN ('vsattp', 'michelin', 'halal', 'other')),
    file_url TEXT NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected'))
);

CREATE INDEX IF NOT EXISTS idx_certificates_store_id ON certificates (store_id);
