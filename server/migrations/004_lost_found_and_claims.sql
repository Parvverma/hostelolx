-- 004_lost_found_and_claims.sql
-- Campus Lost & Found reports and ownership claim workflow.

CREATE TABLE IF NOT EXISTS lost_found_reports (
  id             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  reporter_id    UUID NOT NULL,
  category_id    SMALLINT,
  report_type    VARCHAR(10) NOT NULL,
  title          VARCHAR(140) NOT NULL,
  description    TEXT NOT NULL,
  location       VARCHAR(160) NOT NULL,
  hostel_name    VARCHAR(100),
  incident_date  DATE NOT NULL,
  image_url      TEXT,
  status         VARCHAR(20) NOT NULL DEFAULT 'open',
  resolved_at    TIMESTAMPTZ,
  search_vector  TSVECTOR GENERATED ALWAYS AS (
    setweight(to_tsvector('english', COALESCE(title, '')), 'A') ||
    setweight(to_tsvector('english', COALESCE(location, '')), 'B') ||
    setweight(to_tsvector('english', COALESCE(description, '')), 'C')
  ) STORED,
  created_at     TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at     TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  CONSTRAINT fk_lost_found_reporter
    FOREIGN KEY (reporter_id)
    REFERENCES users(id)
    ON DELETE CASCADE,

  CONSTRAINT fk_lost_found_category
    FOREIGN KEY (category_id)
    REFERENCES categories(id)
    ON DELETE SET NULL,

  CONSTRAINT chk_lost_found_type CHECK (report_type IN ('lost', 'found')),
  CONSTRAINT chk_lost_found_title_len CHECK (char_length(BTRIM(title)) >= 3),
  CONSTRAINT chk_lost_found_desc_len CHECK (char_length(BTRIM(description)) >= 10),
  CONSTRAINT chk_lost_found_location_nonempty CHECK (
    char_length(BTRIM(location)) >= 2
  ),
  CONSTRAINT chk_lost_found_image_url CHECK (
    image_url IS NULL OR image_url ~* '^(https?://|/)'
  ),
  CONSTRAINT chk_lost_found_status CHECK (
    status IN ('open', 'claimed', 'resolved', 'closed')
  ),
  CONSTRAINT chk_lost_found_resolved_at CHECK (
    resolved_at IS NULL OR status IN ('resolved', 'closed')
  )
);

DROP TRIGGER IF EXISTS trg_lost_found_reports_updated_at ON lost_found_reports;
CREATE TRIGGER trg_lost_found_reports_updated_at
  BEFORE UPDATE ON lost_found_reports
  FOR EACH ROW
  EXECUTE FUNCTION set_updated_at();


CREATE TABLE IF NOT EXISTS item_claims (
  id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  report_id        UUID NOT NULL,
  claimant_id      UUID NOT NULL,
  proof_message    TEXT NOT NULL,
  proof_image_url  TEXT,
  status           VARCHAR(20) NOT NULL DEFAULT 'pending',
  reviewed_by      UUID,
  reviewer_note    TEXT,
  reviewed_at      TIMESTAMPTZ,
  created_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  CONSTRAINT fk_item_claims_report
    FOREIGN KEY (report_id)
    REFERENCES lost_found_reports(id)
    ON DELETE CASCADE,

  CONSTRAINT fk_item_claims_claimant
    FOREIGN KEY (claimant_id)
    REFERENCES users(id)
    ON DELETE CASCADE,

  CONSTRAINT fk_item_claims_reviewer
    FOREIGN KEY (reviewed_by)
    REFERENCES users(id)
    ON DELETE SET NULL,

  -- Prevent duplicate claims from the same student on the same report.
  CONSTRAINT uq_item_claims_report_claimant UNIQUE (report_id, claimant_id),
  CONSTRAINT chk_item_claims_proof_len CHECK (
    char_length(BTRIM(proof_message)) >= 10
  ),
  CONSTRAINT chk_item_claims_proof_url CHECK (
    proof_image_url IS NULL OR proof_image_url ~* '^(https?://|/)'
  ),
  CONSTRAINT chk_item_claims_status CHECK (
    status IN ('pending', 'approved', 'rejected', 'withdrawn')
  ),
  CONSTRAINT chk_item_claims_review_state CHECK (
    (status IN ('approved', 'rejected') AND reviewed_at IS NOT NULL)
    OR (status IN ('pending', 'withdrawn'))
  )
);

DROP TRIGGER IF EXISTS trg_item_claims_updated_at ON item_claims;
CREATE TRIGGER trg_item_claims_updated_at
  BEFORE UPDATE ON item_claims
  FOR EACH ROW
  EXECUTE FUNCTION set_updated_at();
