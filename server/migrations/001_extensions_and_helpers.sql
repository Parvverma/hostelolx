-- 001_extensions_and_helpers.sql
-- Shared extensions and trigger functions for HostelOLX.
-- Safe to re-run without destroying existing data.

-- Ensures gen_random_uuid() is available on PostgreSQL 12+ as well as managed PG 14+.
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- Keeps updated_at synchronized on every row update.
CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$;
