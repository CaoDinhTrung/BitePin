DROP INDEX IF EXISTS public.idx_discovery_feed_cursor;
DELETE FROM public.badges WHERE code IN ('FIRST_STEP','EXPLORER_5') AND NOT EXISTS (SELECT 1 FROM public.user_badges WHERE badge_id=badges.id);
