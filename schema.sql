-- Kingmor PostgreSQL schema.
-- Mirrors initPostgres() in server.js, which also creates these tables on startup.
-- Safe to run more than once:  psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -f schema.sql

BEGIN;

-- JSON data store: scripts, keys, botconfig, guilds, premium, and so on (one row each).
CREATE TABLE IF NOT EXISTS app_store (
  key TEXT PRIMARY KEY,
  value JSONB NOT NULL,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Protected Lua source, one row per script.
CREATE TABLE IF NOT EXISTS script_sources (
  script_id TEXT PRIMARY KEY,
  protected_source TEXT NOT NULL,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Discord accounts.
CREATE TABLE IF NOT EXISTS users (
  discord_id TEXT PRIMARY KEY,
  username TEXT NOT NULL,
  avatar TEXT,
  selected_bot TEXT,
  first_login TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  last_login TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
ALTER TABLE users ADD COLUMN IF NOT EXISTS selected_bot TEXT;

-- Login sessions (express-session).
CREATE TABLE IF NOT EXISTS user_sessions (
  sid TEXT PRIMARY KEY,
  sess JSONB NOT NULL,
  expire TIMESTAMPTZ NOT NULL
);
CREATE INDEX IF NOT EXISTS user_sessions_expire_idx ON user_sessions (expire);

-- Premium key sharing requests.
CREATE TABLE IF NOT EXISTS premium_key_shares (
  key_hash TEXT PRIMARY KEY,
  owner_discord_id TEXT NOT NULL,
  recipient_discord_id TEXT NOT NULL,
  recipient_username TEXT NOT NULL,
  plan TEXT NOT NULL CHECK (plan IN ('premium', 'ultra')),
  status TEXT NOT NULL CHECK (status IN ('pending', 'approved', 'denied', 'revoked')),
  expires_at TIMESTAMPTZ,
  requested_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  decided_at TIMESTAMPTZ,
  blocked_attempts JSONB NOT NULL DEFAULT '[]'::jsonb,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS premium_key_shares_owner_idx
  ON premium_key_shares (owner_discord_id, status, requested_at DESC);
CREATE INDEX IF NOT EXISTS premium_key_shares_recipient_idx
  ON premium_key_shares (recipient_discord_id, status, expires_at);

COMMIT;
