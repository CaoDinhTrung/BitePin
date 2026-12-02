DROP TRIGGER IF EXISTS trg_store_video_limit ON stores;
DROP TRIGGER IF EXISTS trg_store_count_limit ON stores;
DROP FUNCTION IF EXISTS enforce_store_video_limit();
DROP FUNCTION IF EXISTS enforce_store_count_limit();
ALTER TABLE stores DROP CONSTRAINT IF EXISTS stores_address_pair_check;
