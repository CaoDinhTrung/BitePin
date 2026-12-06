BEGIN;

DO $migration$
BEGIN
    CREATE TYPE public.post_media_type AS ENUM ('IMAGE', 'VIDEO');
EXCEPTION
    WHEN duplicate_object THEN NULL;
END;
$migration$;

CREATE TABLE IF NOT EXISTS public.discovery_posts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    author_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    store_id UUID NOT NULL REFERENCES public.stores(id) ON DELETE CASCADE,
    content TEXT NOT NULL,
    media_type public.post_media_type NOT NULL,
    media_urls JSONB NOT NULL DEFAULT '{}'::jsonb,
    rating SMALLINT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_discovery_posts_store_id
    ON public.discovery_posts (store_id);
CREATE INDEX IF NOT EXISTS idx_discovery_posts_author_id
    ON public.discovery_posts (author_id);
CREATE INDEX IF NOT EXISTS idx_discovery_posts_created_at_desc
    ON public.discovery_posts (created_at DESC);
CREATE INDEX IF NOT EXISTS idx_discovery_feed_cursor
    ON public.discovery_posts (created_at DESC, id DESC);

COMMIT;
