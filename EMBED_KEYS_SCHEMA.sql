-- ═══════════════════════════════════════════════════════════════════
-- FUMOCA V56 — White-Label Embed Keys Schema
-- Run this in your Supabase SQL editor
-- ═══════════════════════════════════════════════════════════════════

-- API keys for white-label / enterprise clients
CREATE TABLE IF NOT EXISTS embed_keys (
  id               uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  key              text UNIQUE NOT NULL DEFAULT encode(gen_random_bytes(24), 'hex'),
  client_name      text,
  active           boolean DEFAULT true,
  -- Brand config
  accent_color     text DEFAULT '#c8ff00',
  logo_url         text,
  logo_text        text,
  font_family      text,
  hide_powered_by  boolean DEFAULT false,
  -- Commerce config
  cta_label        text,
  cta_url          text,
  cta_color        text,
  -- Permissions
  allow_download   boolean DEFAULT false,
  allow_share      boolean DEFAULT true,
  watermark_text   text,
  -- Security: restrict to these domains (null = allow all)
  allowed_domains  text[],
  -- Billing
  plan             text DEFAULT 'basic',  -- basic | pro | enterprise
  monthly_view_limit integer DEFAULT 10000,
  -- Metadata
  owner_user_id    uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  notes            text,
  created_at       timestamptz DEFAULT now(),
  updated_at       timestamptz DEFAULT now()
);

-- Usage metering per embed key
CREATE TABLE IF NOT EXISTS embed_key_usage (
  id           bigserial PRIMARY KEY,
  key_id       uuid REFERENCES embed_keys(id) ON DELETE CASCADE,
  splat_id     uuid,
  embed_domain text,
  ua           text,
  ts           timestamptz DEFAULT now()
);

-- Index for fast usage queries
CREATE INDEX IF NOT EXISTS embed_key_usage_key_id_idx ON embed_key_usage(key_id);
CREATE INDEX IF NOT EXISTS embed_key_usage_ts_idx ON embed_key_usage(ts);

-- RLS: owners can read their own keys; service role can write usage
ALTER TABLE embed_keys ENABLE ROW LEVEL SECURITY;
ALTER TABLE embed_key_usage ENABLE ROW LEVEL SECURITY;

CREATE POLICY "owners read own keys"
  ON embed_keys FOR SELECT
  USING (owner_user_id = auth.uid());

CREATE POLICY "owners manage own keys"
  ON embed_keys FOR ALL
  USING (owner_user_id = auth.uid());

-- Usage is insert-only from the embed (public insert, no delete)
CREATE POLICY "public insert usage"
  ON embed_key_usage FOR INSERT
  WITH CHECK (true);

CREATE POLICY "owners read own usage"
  ON embed_key_usage FOR SELECT
  USING (
    key_id IN (
      SELECT id FROM embed_keys WHERE owner_user_id = auth.uid()
    )
  );

-- Function to generate a new API key for a user
CREATE OR REPLACE FUNCTION fumoca_create_embed_key(
  p_client_name text DEFAULT 'My Brand',
  p_plan text DEFAULT 'basic'
)
RETURNS TABLE(id uuid, key text, client_name text, plan text) 
LANGUAGE plpgsql SECURITY DEFINER AS $$
BEGIN
  RETURN QUERY
  INSERT INTO embed_keys (client_name, plan, owner_user_id)
  VALUES (p_client_name, p_plan, auth.uid())
  RETURNING embed_keys.id, embed_keys.key, embed_keys.client_name, embed_keys.plan;
END;
$$;

-- View: daily usage per key (useful for billing dashboard)
CREATE OR REPLACE VIEW embed_key_daily_usage AS
  SELECT
    key_id,
    date_trunc('day', ts) AS day,
    COUNT(*) AS views,
    COUNT(DISTINCT embed_domain) AS unique_domains
  FROM embed_key_usage
  GROUP BY key_id, date_trunc('day', ts);

-- ═══════════════════════════════════════════════════════════════════
-- How to create a key for a client (run as admin):
--   SELECT fumoca_create_embed_key('Nike SA', 'enterprise');
--   -- Returns: { id, key, client_name, plan }
--   -- Give the key to the client. They embed it as data-api-key="..."
--
-- To check usage:
--   SELECT * FROM embed_key_daily_usage WHERE key_id = 'their-key-uuid';
-- ═══════════════════════════════════════════════════════════════════
