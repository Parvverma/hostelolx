-- 005_messaging_and_notifications.sql
-- In-app chat (conversations, conversation_participants, messages) and notifications.

CREATE TABLE IF NOT EXISTS conversations (
  id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  listing_id       UUID,
  report_id        UUID,
  context_type     VARCHAR(20) NOT NULL DEFAULT 'listing',
  last_message_at  TIMESTAMPTZ,
  created_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  -- SET NULL preserves chat history if the referenced listing or report is deleted.
  CONSTRAINT fk_conversations_listing
    FOREIGN KEY (listing_id)
    REFERENCES listings(id)
    ON DELETE SET NULL,

  CONSTRAINT fk_conversations_report
    FOREIGN KEY (report_id)
    REFERENCES lost_found_reports(id)
    ON DELETE SET NULL,

  CONSTRAINT chk_conversations_context_type CHECK (
    context_type IN ('listing', 'lost_found', 'general')
  ),
  CONSTRAINT chk_conversations_single_context CHECK (
    NOT (listing_id IS NOT NULL AND report_id IS NOT NULL)
  )
);

DROP TRIGGER IF EXISTS trg_conversations_updated_at ON conversations;
CREATE TRIGGER trg_conversations_updated_at
  BEFORE UPDATE ON conversations
  FOR EACH ROW
  EXECUTE FUNCTION set_updated_at();


CREATE TABLE IF NOT EXISTS conversation_participants (
  conversation_id  UUID NOT NULL,
  user_id          UUID NOT NULL,
  last_read_at     TIMESTAMPTZ,
  is_muted         BOOLEAN NOT NULL DEFAULT FALSE,
  is_archived      BOOLEAN NOT NULL DEFAULT FALSE,
  joined_at        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  created_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  CONSTRAINT pk_conversation_participants PRIMARY KEY (conversation_id, user_id),
  CONSTRAINT fk_conv_participants_conversation
    FOREIGN KEY (conversation_id)
    REFERENCES conversations(id)
    ON DELETE CASCADE,
  CONSTRAINT fk_conv_participants_user
    FOREIGN KEY (user_id)
    REFERENCES users(id)
    ON DELETE CASCADE
);

DROP TRIGGER IF EXISTS trg_conversation_participants_updated_at ON conversation_participants;
CREATE TRIGGER trg_conversation_participants_updated_at
  BEFORE UPDATE ON conversation_participants
  FOR EACH ROW
  EXECUTE FUNCTION set_updated_at();


CREATE TABLE IF NOT EXISTS messages (
  id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  conversation_id  UUID NOT NULL,
  sender_id        UUID,
  body             TEXT NOT NULL,
  message_type     VARCHAR(20) NOT NULL DEFAULT 'text',
  offer_amount     NUMERIC(10,2),
  edited_at        TIMESTAMPTZ,
  deleted_at       TIMESTAMPTZ,
  created_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  CONSTRAINT fk_messages_conversation
    FOREIGN KEY (conversation_id)
    REFERENCES conversations(id)
    ON DELETE CASCADE,

  -- SET NULL preserves conversation context if a sender deletes their account.
  CONSTRAINT fk_messages_sender
    FOREIGN KEY (sender_id)
    REFERENCES users(id)
    ON DELETE SET NULL,

  CONSTRAINT chk_messages_body_len CHECK (
    char_length(BTRIM(body)) >= 1 AND char_length(body) <= 2000
  ),
  CONSTRAINT chk_messages_type CHECK (
    message_type IN ('text', 'system', 'offer')
  ),
  CONSTRAINT chk_messages_offer_amount CHECK (
    (message_type = 'offer' AND offer_amount IS NOT NULL AND offer_amount > 0)
    OR (message_type <> 'offer' AND offer_amount IS NULL)
  )
);

DROP TRIGGER IF EXISTS trg_messages_updated_at ON messages;
CREATE TRIGGER trg_messages_updated_at
  BEFORE UPDATE ON messages
  FOR EACH ROW
  EXECUTE FUNCTION set_updated_at();

-- Keep conversations.last_message_at current for inbox sorting.
CREATE OR REPLACE FUNCTION sync_conversation_last_message()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  UPDATE conversations
  SET last_message_at = GREATEST(COALESCE(last_message_at, NEW.created_at), NEW.created_at),
      updated_at = NOW()
  WHERE id = NEW.conversation_id;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_messages_sync_conversation ON messages;
CREATE TRIGGER trg_messages_sync_conversation
  AFTER INSERT ON messages
  FOR EACH ROW
  EXECUTE FUNCTION sync_conversation_last_message();


CREATE TABLE IF NOT EXISTS notifications (
  id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id      UUID NOT NULL,
  actor_id     UUID,
  type         VARCHAR(40) NOT NULL,
  title        VARCHAR(140) NOT NULL,
  body         TEXT NOT NULL,
  entity_type  VARCHAR(30),
  entity_id    UUID,
  action_url   VARCHAR(255),
  is_read      BOOLEAN NOT NULL DEFAULT FALSE,
  read_at      TIMESTAMPTZ,
  created_at   TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at   TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  CONSTRAINT fk_notifications_user
    FOREIGN KEY (user_id)
    REFERENCES users(id)
    ON DELETE CASCADE,

  CONSTRAINT fk_notifications_actor
    FOREIGN KEY (actor_id)
    REFERENCES users(id)
    ON DELETE SET NULL,

  CONSTRAINT chk_notifications_type CHECK (
    type IN (
      'new_message',
      'wishlist_price_drop',
      'listing_sold',
      'claim_submitted',
      'claim_approved',
      'claim_rejected',
      'report_resolved',
      'verification',
      'system'
    )
  ),
  CONSTRAINT chk_notifications_entity_type CHECK (
    entity_type IS NULL OR entity_type IN (
      'listing',
      'conversation',
      'lost_found_report',
      'item_claim',
      'user'
    )
  ),
  CONSTRAINT chk_notifications_entity_pair CHECK (
    (entity_type IS NULL AND entity_id IS NULL)
    OR (entity_type IS NOT NULL AND entity_id IS NOT NULL)
  ),
  CONSTRAINT chk_notifications_read_state CHECK (
    (is_read = FALSE AND read_at IS NULL)
    OR (is_read = TRUE AND read_at IS NOT NULL)
  )
);

DROP TRIGGER IF EXISTS trg_notifications_updated_at ON notifications;
CREATE TRIGGER trg_notifications_updated_at
  BEFORE UPDATE ON notifications
  FOR EACH ROW
  EXECUTE FUNCTION set_updated_at();
