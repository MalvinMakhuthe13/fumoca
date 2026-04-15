-- FUMOCA V57 — Run this ONCE in Supabase SQL Editor
ALTER TABLE public.splats
  ADD COLUMN IF NOT EXISTS ambient_audio_url     text,
  ADD COLUMN IF NOT EXISTS ambient_audio_volume  float DEFAULT 0.35,
  ADD COLUMN IF NOT EXISTS ambient_audio_loop    boolean DEFAULT true;

-- Verify
SELECT column_name, data_type, column_default
FROM information_schema.columns
WHERE table_name = 'splats'
  AND column_name IN ('ambient_audio_url', 'ambient_audio_volume', 'ambient_audio_loop')
ORDER BY column_name;
