-- 002_users_and_profiles.sql
-- Core authentication table (users) and 1:1 public/campus profile (student_profiles).

CREATE TABLE IF NOT EXISTS users (
  id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email             VARCHAR(255) NOT NULL,
  password_hash     TEXT NOT NULL,
  role              VARCHAR(20) NOT NULL DEFAULT 'student',
  is_email_verified BOOLEAN NOT NULL DEFAULT FALSE,
  email_verified_at TIMESTAMPTZ,
  account_status    VARCHAR(20) NOT NULL DEFAULT 'active',
  last_login_at     TIMESTAMPTZ,
  created_at        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at        TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  CONSTRAINT uq_users_email UNIQUE (email),
  CONSTRAINT chk_users_email_format CHECK (
    email = LOWER(BTRIM(email))
    AND email ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$'
  ),
  CONSTRAINT chk_users_password_hash_len CHECK (char_length(password_hash) >= 20),
  CONSTRAINT chk_users_role CHECK (role IN ('student', 'moderator', 'admin')),
  CONSTRAINT chk_users_account_status CHECK (
    account_status IN ('active', 'suspended', 'deleted')
  ),
  CONSTRAINT chk_users_verified_timestamp CHECK (
    (is_email_verified = FALSE AND email_verified_at IS NULL)
    OR (is_email_verified = TRUE AND email_verified_at IS NOT NULL)
  )
);

DROP TRIGGER IF EXISTS trg_users_updated_at ON users;
CREATE TRIGGER trg_users_updated_at
  BEFORE UPDATE ON users
  FOR EACH ROW
  EXECUTE FUNCTION set_updated_at();


CREATE TABLE IF NOT EXISTS student_profiles (
  user_id           UUID PRIMARY KEY,
  full_name         VARCHAR(120) NOT NULL,
  college_name      VARCHAR(150) NOT NULL,
  hostel_name       VARCHAR(100) NOT NULL,
  room_number       VARCHAR(20),
  program           VARCHAR(100),
  avatar_url        TEXT,
  phone_number      VARCHAR(20),
  is_phone_visible  BOOLEAN NOT NULL DEFAULT FALSE,
  rating_avg        NUMERIC(2,1) NOT NULL DEFAULT 0.0,
  items_sold_count  INTEGER NOT NULL DEFAULT 0,
  created_at        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at        TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  CONSTRAINT fk_student_profiles_user
    FOREIGN KEY (user_id)
    REFERENCES users(id)
    ON DELETE CASCADE,

  CONSTRAINT chk_student_profiles_full_name CHECK (
    char_length(BTRIM(full_name)) >= 2
  ),
  CONSTRAINT chk_student_profiles_college_nonempty CHECK (
    char_length(BTRIM(college_name)) >= 2
  ),
  CONSTRAINT chk_student_profiles_hostel_nonempty CHECK (
    char_length(BTRIM(hostel_name)) >= 2
  ),
  CONSTRAINT chk_student_profiles_avatar_url CHECK (
    avatar_url IS NULL OR avatar_url ~* '^(https?://|/)'
  ),
  CONSTRAINT chk_student_profiles_phone CHECK (
    phone_number IS NULL OR phone_number ~ '^\+?[0-9][0-9\s\-]{7,17}$'
  ),
  CONSTRAINT chk_student_profiles_rating CHECK (
    rating_avg >= 0.0 AND rating_avg <= 5.0
  ),
  CONSTRAINT chk_student_profiles_items_sold CHECK (items_sold_count >= 0)
);

DROP TRIGGER IF EXISTS trg_student_profiles_updated_at ON student_profiles;
CREATE TRIGGER trg_student_profiles_updated_at
  BEFORE UPDATE ON student_profiles
  FOR EACH ROW
  EXECUTE FUNCTION set_updated_at();
