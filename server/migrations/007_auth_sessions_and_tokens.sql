-- 007_auth_sessions_and_tokens.sql
-- Server-side opaque sessions (HttpOnly cookie backing store) and
-- single-use tokens for student email verification & password reset.
-- Only SHA-256 hashes of raw tokens are stored; raw secrets are never persisted.

CREATE TABLE IF NOT EXISTS auth_sessions (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id     UUID NOT NULL,
  token_hash  CHAR(64) NOT NULL,
  user_agent  VARCHAR(500),
  ip_address  VARCHAR(64),
  expires_at  TIMESTAMPTZ NOT NULL,
  revoked_at  TIMESTAMPTZ,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  CONSTRAINT uq_auth_sessions_token_hash UNIQUE (token_hash),
  CONSTRAINT fk_auth_sessions_user
    FOREIGN KEY (user_id)
    REFERENCES users(id)
    ON DELETE CASCADE,
  CONSTRAINT chk_auth_sessions_token_hash_hex CHECK (
    token_hash ~ '^[0-9a-f]{64}$'
  ),
  CONSTRAINT chk_auth_sessions_expiry CHECK (expires_at > created_at)
);

DROP TRIGGER IF EXISTS trg_auth_sessions_updated_at ON auth_sessions;
CREATE TRIGGER trg_auth_sessions_updated_at
  BEFORE UPDATE ON auth_sessions
  FOR EACH ROW
  EXECUTE FUNCTION set_updated_at();

CREATE INDEX IF NOT EXISTS idx_auth_sessions_user_active
  ON auth_sessions (user_id, expires_at DESC)
  WHERE revoked_at IS NULL;

CREATE INDEX IF NOT EXISTS idx_auth_sessions_expires_at
  ON auth_sessions (expires_at);


CREATE TABLE IF NOT EXISTS auth_tokens (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id     UUID NOT NULL,
  purpose     VARCHAR(30) NOT NULL,
  token_hash  CHAR(64) NOT NULL,
  expires_at  TIMESTAMPTZ NOT NULL,
  used_at     TIMESTAMPTZ,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  CONSTRAINT uq_auth_tokens_token_hash UNIQUE (token_hash),
  CONSTRAINT fk_auth_tokens_user
    FOREIGN KEY (user_id)
    REFERENCES users(id)
    ON DELETE CASCADE,
  CONSTRAINT chk_auth_tokens_purpose CHECK (
    purpose IN ('email_verification', 'password_reset')
  ),
  CONSTRAINT chk_auth_tokens_token_hash_hex CHECK (
    token_hash ~ '^[0-9a-f]{64}$'
  ),
  CONSTRAINT chk_auth_tokens_expiry CHECK (expires_at > created_at)
);

DROP TRIGGER IF EXISTS trg_auth_tokens_updated_at ON auth_tokens;
CREATE TRIGGER trg_auth_tokens_updated_at
  BEFORE UPDATE ON auth_tokens
  FOR EACH ROW
  EXECUTE FUNCTION set_updated_at();

CREATE INDEX IF NOT EXISTS idx_auth_tokens_user_purpose_active
  ON auth_tokens (user_id, purpose, expires_at DESC)
  WHERE used_at IS NULL;
