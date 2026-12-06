BEGIN;

ALTER TABLE public.stores
    DROP CONSTRAINT IF EXISTS stores_address_pair_check;

COMMIT;
