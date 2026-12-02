ALTER TABLE stores
    ADD CONSTRAINT stores_address_pair_check
    CHECK (address_before_merger IS NOT NULL OR address_after_merger IS NOT NULL);

CREATE UNIQUE INDEX IF NOT EXISTS idx_stores_merchant_limit_guard
    ON stores (merchant_id)
    WHERE false;

CREATE OR REPLACE FUNCTION enforce_store_count_limit()
RETURNS trigger AS $$
BEGIN
    IF (SELECT COUNT(*) FROM stores WHERE merchant_id = NEW.merchant_id) >= 3 THEN
        RAISE EXCEPTION 'merchant maximum 3 stores' USING ERRCODE = 'check_violation';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_store_count_limit ON stores;
CREATE TRIGGER trg_store_count_limit
BEFORE INSERT ON stores
FOR EACH ROW EXECUTE FUNCTION enforce_store_count_limit();

CREATE OR REPLACE FUNCTION enforce_store_video_limit()
RETURNS trigger AS $$
BEGIN
    IF NEW.video_url IS NOT NULL AND btrim(NEW.video_url) <> '' THEN
        IF COALESCE(array_length(STRING_TO_ARRAY(NEW.video_url, ','), 1), 1) > 1 THEN
            RAISE EXCEPTION 'maximum 1 video per store' USING ERRCODE = 'check_violation';
        END IF;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_store_video_limit ON stores;
CREATE TRIGGER trg_store_video_limit
BEFORE INSERT OR UPDATE OF video_url ON stores
FOR EACH ROW EXECUTE FUNCTION enforce_store_video_limit();
