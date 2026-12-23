-- 006_indexes.sql
-- Targeted indexes for marketplace discovery, messaging, Lost & Found, and notifications.
-- All statements use IF NOT EXISTS so migrations stay idempotent.

-- Users & Student Profiles
CREATE INDEX IF NOT EXISTS idx_users_account_status
  ON users (account_status)
  WHERE account_status <> 'deleted';

CREATE INDEX IF NOT EXISTS idx_student_profiles_hostel
  ON student_profiles (hostel_name);

CREATE INDEX IF NOT EXISTS idx_student_profiles_college_hostel
  ON student_profiles (college_name, hostel_name);

-- Categories
CREATE INDEX IF NOT EXISTS idx_categories_active_order
  ON categories (display_order, name)
  WHERE is_active = TRUE;

-- Listings (core Marketplace filters, sorting, seller dashboard, full-text search)
CREATE INDEX IF NOT EXISTS idx_listings_active_newest
  ON listings (created_at DESC)
  WHERE status = 'active';

CREATE INDEX IF NOT EXISTS idx_listings_active_category_created
  ON listings (category_id, created_at DESC)
  WHERE status = 'active';

CREATE INDEX IF NOT EXISTS idx_listings_active_type_price
  ON listings (listing_type, price ASC)
  WHERE status = 'active';

CREATE INDEX IF NOT EXISTS idx_listings_active_condition_hostel
  ON listings (condition, hostel_name)
  WHERE status = 'active';

CREATE INDEX IF NOT EXISTS idx_listings_featured
  ON listings (created_at DESC)
  WHERE status = 'active' AND is_featured = TRUE;

CREATE INDEX IF NOT EXISTS idx_listings_seller_status
  ON listings (seller_id, status, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_listings_search_vector
  ON listings USING GIN (search_vector);

-- Listing Images (enforce single primary image per listing + fast gallery fetch)
CREATE UNIQUE INDEX IF NOT EXISTS uq_listing_images_single_primary
  ON listing_images (listing_id)
  WHERE is_primary = TRUE;

CREATE INDEX IF NOT EXISTS idx_listing_images_listing_sort
  ON listing_images (listing_id, sort_order ASC);

-- Wishlists (PK covers user_id lookup; add reverse index for listing save counts)
CREATE INDEX IF NOT EXISTS idx_wishlists_listing_id
  ON wishlists (listing_id);

-- Lost & Found Reports
CREATE INDEX IF NOT EXISTS idx_lost_found_open_type_date
  ON lost_found_reports (report_type, incident_date DESC)
  WHERE status = 'open';

CREATE INDEX IF NOT EXISTS idx_lost_found_reporter
  ON lost_found_reports (reporter_id, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_lost_found_category
  ON lost_found_reports (category_id)
  WHERE category_id IS NOT NULL;

CREATE INDEX IF NOT EXISTS idx_lost_found_search_vector
  ON lost_found_reports USING GIN (search_vector);

-- Item Claims (enforce at most one approved claimant per report + reviewer queue)
CREATE UNIQUE INDEX IF NOT EXISTS uq_item_claims_one_approved_per_report
  ON item_claims (report_id)
  WHERE status = 'approved';

CREATE INDEX IF NOT EXISTS idx_item_claims_report_status
  ON item_claims (report_id, status, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_item_claims_claimant
  ON item_claims (claimant_id, created_at DESC);

-- Conversations & Participants
CREATE INDEX IF NOT EXISTS idx_conversations_last_message
  ON conversations (last_message_at DESC NULLS LAST);

CREATE INDEX IF NOT EXISTS idx_conversations_listing
  ON conversations (listing_id)
  WHERE listing_id IS NOT NULL;

CREATE INDEX IF NOT EXISTS idx_conversations_report
  ON conversations (report_id)
  WHERE report_id IS NOT NULL;

CREATE INDEX IF NOT EXISTS idx_conv_participants_user_active
  ON conversation_participants (user_id, is_archived, last_read_at);

-- Messages (cursor pagination inside a conversation)
CREATE INDEX IF NOT EXISTS idx_messages_conversation_created
  ON messages (conversation_id, created_at DESC)
  WHERE deleted_at IS NULL;

CREATE INDEX IF NOT EXISTS idx_messages_sender
  ON messages (sender_id)
  WHERE sender_id IS NOT NULL;

-- Notifications (unread badge count + inbox feed)
CREATE INDEX IF NOT EXISTS idx_notifications_user_unread
  ON notifications (user_id, created_at DESC)
  WHERE is_read = FALSE;

CREATE INDEX IF NOT EXISTS idx_notifications_user_created
  ON notifications (user_id, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_notifications_entity
  ON notifications (entity_type, entity_id)
  WHERE entity_type IS NOT NULL;
