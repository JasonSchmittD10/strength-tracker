-- Phase 7 — RLS policies for user_program_configs
--
-- Context: Phases 3–6 deliberately shipped user-owned tables WITHOUT RLS,
-- relying on client-side `.eq('user_id', auth.uid())` filtering (see the header
-- comments in 2026_phase3_program_configs.sql etc.). At some point RLS was
-- ENABLED on `user_program_configs` directly in Supabase (e.g. via the dashboard
-- Security Advisor) but no policies were added. With RLS on and zero policies,
-- Postgres denies every operation — so starting a program failed with:
--   "new row violates row-level security policy for table user_program_configs"
-- on the INSERT in useStartProgram(). (SELECTs didn't error, they just returned
-- no rows, which is why the failure only surfaced on submit.)
--
-- Fix: keep RLS ON (the secure choice) and add owner-scoped policies so each user
-- can read/write only their own rows. This matches the data the app already sends
-- (user_id = auth.uid() on every insert) and is strictly safer than disabling RLS.
--
-- Idempotent: safe to re-run.

ALTER TABLE user_program_configs ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can view their own program configs" ON user_program_configs;
CREATE POLICY "Users can view their own program configs"
  ON user_program_configs
  FOR SELECT
  USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can insert their own program configs" ON user_program_configs;
CREATE POLICY "Users can insert their own program configs"
  ON user_program_configs
  FOR INSERT
  WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can update their own program configs" ON user_program_configs;
CREATE POLICY "Users can update their own program configs"
  ON user_program_configs
  FOR UPDATE
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can delete their own program configs" ON user_program_configs;
CREATE POLICY "Users can delete their own program configs"
  ON user_program_configs
  FOR DELETE
  USING (auth.uid() = user_id);
