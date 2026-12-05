ALTER TABLE public.users ADD COLUMN IF NOT EXISTS avatar_url TEXT NOT NULL DEFAULT '';
ALTER TABLE public.users ADD COLUMN IF NOT EXISTS cover_url TEXT NOT NULL DEFAULT '';
CREATE INDEX IF NOT EXISTS idx_discovery_feed_cursor ON public.discovery_posts(created_at DESC, id DESC);
INSERT INTO public.badges(code,name,description) VALUES ('FIRST_STEP','First Step','Welcome to BitePin') ON CONFLICT (code) DO NOTHING;
INSERT INTO public.badges(code,name,description) VALUES ('EXPLORER_5','Explorer','Published five experience posts') ON CONFLICT (code) DO NOTHING;
