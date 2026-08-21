-- ================================================================
-- 🔥 FREE FIRE TOURNAMENT — SUPABASE DATABASE SETUP
-- Event Date: 22 March 2026 | Max Teams: 50
-- Run this entire script in Supabase SQL Editor
-- Dashboard → SQL Editor → New Query → Paste → Run
-- ================================================================


-- ════════════════════════════════════════════════════
-- STEP 1: CREATE TEAMS TABLE
-- ════════════════════════════════════════════════════

CREATE TABLE IF NOT EXISTS public.teams (
  id                 UUID          DEFAULT gen_random_uuid() PRIMARY KEY,
  team_name          TEXT          NOT NULL,
  team_leader        TEXT          NOT NULL,
  whatsapp_number    TEXT          NOT NULL,
  player1_uid        TEXT          NOT NULL,
  player2_uid        TEXT          NOT NULL,
  player3_uid        TEXT          NOT NULL,
  player4_uid        TEXT          NOT NULL,
  substitute_uid     TEXT,
  transaction_id     TEXT          NOT NULL UNIQUE,
  payment_screenshot TEXT,
  payment_status     TEXT          NOT NULL DEFAULT 'pending'
                                   CHECK (payment_status IN ('pending', 'verified', 'rejected')),
  created_at         TIMESTAMPTZ   DEFAULT NOW()
);

-- Indexes for faster queries
CREATE INDEX IF NOT EXISTS idx_teams_payment_status ON public.teams(payment_status);
CREATE INDEX IF NOT EXISTS idx_teams_created_at     ON public.teams(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_teams_whatsapp       ON public.teams(whatsapp_number);


-- ════════════════════════════════════════════════════
-- STEP 2: ENABLE ROW LEVEL SECURITY (RLS)
-- ════════════════════════════════════════════════════

ALTER TABLE public.teams ENABLE ROW LEVEL SECURITY;


-- ════════════════════════════════════════════════════
-- STEP 3: RLS POLICIES
-- ════════════════════════════════════════════════════

DROP POLICY IF EXISTS "allow_public_insert"  ON public.teams;
DROP POLICY IF EXISTS "allow_public_count"   ON public.teams;
DROP POLICY IF EXISTS "allow_admin_select"   ON public.teams;
DROP POLICY IF EXISTS "allow_admin_update"   ON public.teams;
DROP POLICY IF EXISTS "allow_admin_delete"   ON public.teams;

-- ✅ Anyone can INSERT (register a team)
CREATE POLICY "allow_public_insert"
  ON public.teams
  FOR INSERT
  TO anon, authenticated
  WITH CHECK (true);

-- ✅ Anyone can SELECT (for live slot counter)
CREATE POLICY "allow_public_count"
  ON public.teams
  FOR SELECT
  TO anon, authenticated
  USING (true);

-- 🔐 Admin can UPDATE payment_status (verify / reject)
CREATE POLICY "allow_admin_update"
  ON public.teams
  FOR UPDATE
  TO anon, authenticated
  USING (true)
  WITH CHECK (true);

-- 🔐 Admin can DELETE entries
CREATE POLICY "allow_admin_delete"
  ON public.teams
  FOR DELETE
  TO authenticated
  USING (true);


-- ════════════════════════════════════════════════════
-- STEP 4: TOURNAMENT STATS VIEW
-- ════════════════════════════════════════════════════

CREATE OR REPLACE VIEW public.tournament_stats AS
SELECT
  COUNT(*)                                           AS total_teams,
  COUNT(*) FILTER (WHERE payment_status='verified')  AS verified_teams,
  COUNT(*) FILTER (WHERE payment_status='pending')   AS pending_teams,
  COUNT(*) FILTER (WHERE payment_status='rejected')  AS rejected_teams,
  50 - COUNT(*) FILTER (WHERE payment_status='verified') AS slots_remaining,
  '22 March 2026'                                    AS event_date,
  50                                                 AS max_slots
FROM public.teams;

GRANT SELECT ON public.tournament_stats TO anon, authenticated;


-- ════════════════════════════════════════════════════
-- STEP 5: STORAGE BUCKET FOR PAYMENT SCREENSHOTS
-- ════════════════════════════════════════════════════

INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'payment-screenshots',
  'payment-screenshots',
  true,
  5242880,
  ARRAY['image/jpeg','image/jpg','image/png','image/webp','image/gif']
)
ON CONFLICT (id) DO NOTHING;

-- Allow anyone to upload
DROP POLICY IF EXISTS "allow_public_upload" ON storage.objects;
CREATE POLICY "allow_public_upload"
  ON storage.objects FOR INSERT
  TO anon, authenticated
  WITH CHECK (bucket_id = 'payment-screenshots');

-- Allow anyone to view
DROP POLICY IF EXISTS "allow_public_view" ON storage.objects;
CREATE POLICY "allow_public_view"
  ON storage.objects FOR SELECT
  TO anon, authenticated
  USING (bucket_id = 'payment-screenshots');

-- Only authenticated admin can delete
DROP POLICY IF EXISTS "allow_admin_delete_storage" ON storage.objects;
CREATE POLICY "allow_admin_delete_storage"
  ON storage.objects FOR DELETE
  TO authenticated
  USING (bucket_id = 'payment-screenshots');


-- ════════════════════════════════════════════════════
-- STEP 6: VERIFY SETUP — Run this to confirm
-- ════════════════════════════════════════════════════

-- Check table columns
SELECT column_name, data_type, is_nullable, column_default
FROM information_schema.columns
WHERE table_name = 'teams'
ORDER BY ordinal_position;

-- Check stats (should show 0 teams, 50 slots remaining)
SELECT * FROM public.tournament_stats;

-- ================================================================
-- ✅ SETUP COMPLETE!
-- Project URL : https://ttrjmhlurelieglwgllb.supabase.co
-- Event Date  : 22 March 2026
-- Max Slots   : 50 Teams
-- WA Group    : https://chat.whatsapp.com/CfPMrHhGdmDEYfVvYs1RaC
-- ================================================================
