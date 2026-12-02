DROP INDEX IF EXISTS idx_certificates_store_status;
DROP INDEX IF EXISTS idx_certificates_status_reviewed_at;

ALTER TABLE certificates
    DROP COLUMN IF EXISTS review_note,
    DROP COLUMN IF EXISTS reviewed_at,
    DROP COLUMN IF EXISTS reviewed_by;
