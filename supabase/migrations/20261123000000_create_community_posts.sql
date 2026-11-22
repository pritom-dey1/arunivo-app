-- Migration: Create public.community_posts for Admin & Doctor Community Health Publishing

CREATE TABLE IF NOT EXISTS public.community_posts (
  id text PRIMARY KEY,
  title text NOT NULL,
  excerpt text NOT NULL,
  topic text NOT NULL DEFAULT 'everydayWellness',
  topic_badge text NOT NULL DEFAULT 'General Health',
  author_id text NOT NULL DEFAULT 'admin_editorial',
  author_name text NOT NULL DEFAULT 'Arunivo Editorial Desk',
  author_role text NOT NULL DEFAULT 'Verified Healthcare Editorial',
  author_is_doctor boolean NOT NULL DEFAULT true,
  author_avatar text,
  published_date text NOT NULL DEFAULT 'Today',
  reading_time_minutes integer NOT NULL DEFAULT 3,
  cover_image_asset text NOT NULL DEFAULT 'assets/images/post_bp_habits.jpg',
  intro text NOT NULL,
  sections jsonb NOT NULL DEFAULT '[]'::jsonb,
  takeaway text NOT NULL,
  like_count integer NOT NULL DEFAULT 0,
  comments jsonb NOT NULL DEFAULT '[]'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_community_posts_created
  ON public.community_posts(created_at DESC);

ALTER TABLE public.community_posts ENABLE ROW LEVEL SECURITY;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE tablename = 'community_posts' AND policyname = 'Allow all community_posts'
  ) THEN
    CREATE POLICY "Allow all community_posts"
      ON public.community_posts
      FOR ALL
      TO anon, authenticated
      USING (true)
      WITH CHECK (true);
  END IF;
END $$;

GRANT ALL ON public.community_posts TO anon, authenticated, service_role;

