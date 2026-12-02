CREATE TABLE IF NOT EXISTS store_photos (
    id UUID PRIMARY KEY,
    store_id UUID NOT NULL REFERENCES stores(id) ON DELETE CASCADE,
    image_url TEXT NOT NULL,
    sort_order SMALLINT NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_store_photos_store_id ON store_photos (store_id, sort_order);
CREATE INDEX IF NOT EXISTS idx_certificates_type_status_store ON certificates (store_id, type, status);
