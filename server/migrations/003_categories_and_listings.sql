-- 003_categories_and_listings.sql
-- Marketplace catalog: categories, listings (Sell / Exchange / Giveaway),
-- listing_images, and wishlists.

CREATE TABLE IF NOT EXISTS categories (
  id             SMALLSERIAL PRIMARY KEY,
  name           VARCHAR(60) NOT NULL,
  slug           VARCHAR(60) NOT NULL,
  icon_name      VARCHAR(40) NOT NULL DEFAULT 'Package',
  display_order  SMALLINT NOT NULL DEFAULT 0,
  is_active      BOOLEAN NOT NULL DEFAULT TRUE,
  created_at     TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at     TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  CONSTRAINT uq_categories_name UNIQUE (name),
  CONSTRAINT uq_categories_slug UNIQUE (slug),
  CONSTRAINT chk_categories_slug_format CHECK (
    slug ~ '^[a-z0-9]+(?:-[a-z0-9]+)*$'
  ),
  CONSTRAINT chk_categories_display_order CHECK (display_order >= 0)
);

DROP TRIGGER IF EXISTS trg_categories_updated_at ON categories;
CREATE TRIGGER trg_categories_updated_at
  BEFORE UPDATE ON categories
  FOR EACH ROW
  EXECUTE FUNCTION set_updated_at();


CREATE TABLE IF NOT EXISTS listings (
  id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  seller_id        UUID NOT NULL,
  category_id      SMALLINT NOT NULL,
  title            VARCHAR(140) NOT NULL,
  description      TEXT NOT NULL,
  listing_type     VARCHAR(20) NOT NULL,
  condition        VARCHAR(20) NOT NULL,
  price            NUMERIC(10,2) NOT NULL DEFAULT 0.00,
  original_price   NUMERIC(10,2),
  swap_for         VARCHAR(160),
  hostel_name      VARCHAR(100) NOT NULL,
  pickup_location  VARCHAR(160) NOT NULL,
  status           VARCHAR(20) NOT NULL DEFAULT 'active',
  is_featured      BOOLEAN NOT NULL DEFAULT FALSE,
  view_count       INTEGER NOT NULL DEFAULT 0,
  sold_at          TIMESTAMPTZ,
  search_vector    TSVECTOR GENERATED ALWAYS AS (
    setweight(to_tsvector('english', COALESCE(title, '')), 'A') ||
    setweight(to_tsvector('english', COALESCE(hostel_name, '')), 'B') ||
    setweight(to_tsvector('english', COALESCE(description, '')), 'C')
  ) STORED,
  created_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  CONSTRAINT fk_listings_seller
    FOREIGN KEY (seller_id)
    REFERENCES users(id)
    ON DELETE CASCADE,

  -- RESTRICT prevents accidentally wiping out listings when removing a category.
  CONSTRAINT fk_listings_category
    FOREIGN KEY (category_id)
    REFERENCES categories(id)
    ON DELETE RESTRICT,

  CONSTRAINT chk_listings_title_len CHECK (char_length(BTRIM(title)) >= 3),
  CONSTRAINT chk_listings_desc_len CHECK (char_length(BTRIM(description)) >= 10),
  CONSTRAINT chk_listings_type CHECK (
    listing_type IN ('sell', 'exchange', 'giveaway')
  ),
  CONSTRAINT chk_listings_condition CHECK (
    condition IN ('new', 'like_new', 'good', 'fair')
  ),
  CONSTRAINT chk_listings_status CHECK (
    status IN ('draft', 'active', 'reserved', 'sold', 'archived')
  ),
  CONSTRAINT chk_listings_price_nonneg CHECK (price >= 0),
  CONSTRAINT chk_listings_price_by_type CHECK (
    (listing_type = 'sell' AND price > 0)
    OR (listing_type IN ('exchange', 'giveaway') AND price = 0)
  ),
  CONSTRAINT chk_listings_original_price CHECK (
    original_price IS NULL OR (original_price >= 0 AND original_price >= price)
  ),
  CONSTRAINT chk_listings_swap_for CHECK (
    listing_type = 'exchange' OR swap_for IS NULL
  ),
  CONSTRAINT chk_listings_view_count CHECK (view_count >= 0),
  CONSTRAINT chk_listings_sold_at_status CHECK (
    sold_at IS NULL OR status IN ('sold', 'archived')
  )
);

DROP TRIGGER IF EXISTS trg_listings_updated_at ON listings;
CREATE TRIGGER trg_listings_updated_at
  BEFORE UPDATE ON listings
  FOR EACH ROW
  EXECUTE FUNCTION set_updated_at();


CREATE TABLE IF NOT EXISTS listing_images (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  listing_id  UUID NOT NULL,
  image_url   TEXT NOT NULL,
  alt_text    VARCHAR(200),
  sort_order  SMALLINT NOT NULL DEFAULT 0,
  is_primary  BOOLEAN NOT NULL DEFAULT FALSE,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  CONSTRAINT fk_listing_images_listing
    FOREIGN KEY (listing_id)
    REFERENCES listings(id)
    ON DELETE CASCADE,

  CONSTRAINT uq_listing_images_order UNIQUE (listing_id, sort_order),
  CONSTRAINT chk_listing_images_url CHECK (
    image_url ~* '^(https?://|/)'
  ),
  CONSTRAINT chk_listing_images_sort_order CHECK (
    sort_order >= 0 AND sort_order <= 9
  )
);

DROP TRIGGER IF EXISTS trg_listing_images_updated_at ON listing_images;
CREATE TRIGGER trg_listing_images_updated_at
  BEFORE UPDATE ON listing_images
  FOR EACH ROW
  EXECUTE FUNCTION set_updated_at();


CREATE TABLE IF NOT EXISTS wishlists (
  user_id     UUID NOT NULL,
  listing_id  UUID NOT NULL,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  CONSTRAINT pk_wishlists PRIMARY KEY (user_id, listing_id),
  CONSTRAINT fk_wishlists_user
    FOREIGN KEY (user_id)
    REFERENCES users(id)
    ON DELETE CASCADE,
  CONSTRAINT fk_wishlists_listing
    FOREIGN KEY (listing_id)
    REFERENCES listings(id)
    ON DELETE CASCADE
);

DROP TRIGGER IF EXISTS trg_wishlists_updated_at ON wishlists;
CREATE TRIGGER trg_wishlists_updated_at
  BEFORE UPDATE ON wishlists
  FOR EACH ROW
  EXECUTE FUNCTION set_updated_at();
