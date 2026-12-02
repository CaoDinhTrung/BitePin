ALTER TABLE certificates
    ADD COLUMN IF NOT EXISTS reviewed_by UUID REFERENCES users(id) ON DELETE SET NULL,
    ADD COLUMN IF NOT EXISTS reviewed_at TIMESTAMPTZ,
    ADD COLUMN IF NOT EXISTS review_note TEXT;

CREATE INDEX IF NOT EXISTS idx_certificates_status_reviewed_at
    ON certificates (status, reviewed_at DESC);

CREATE INDEX IF NOT EXISTS idx_certificates_store_status
    ON certificates (store_id, status);
