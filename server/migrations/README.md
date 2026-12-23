# HostelOLX PostgreSQL Migrations

Non-destructive, idempotent SQL migrations for PostgreSQL (PG 12+, optimized for PG 14+).

## Migration Order

1. `001_extensions_and_helpers.sql` — `pgcrypto` extension and `set_updated_at()` trigger helper
2. `002_users_and_profiles.sql` — `users`, `student_profiles`
3. `003_categories_and_listings.sql` — `categories`, `listings`, `listing_images`, `wishlists`
4. `004_lost_found_and_claims.sql` — `lost_found_reports`, `item_claims`
5. `005_messaging_and_notifications.sql` — `conversations`, `conversation_participants`, `messages`, `notifications`, and `sync_conversation_last_message()` trigger
6. `006_indexes.sql` — B-tree, partial, unique partial, and GIN full-text search indexes

Optional development seed:
- `seeds/dev_seed.sql` — sample student accounts, listings, Lost & Found reports, claims, chat threads, and notifications (dev only).

## Running Safely with `psql`

```bash
export DATABASE_URL="postgres://USER:PASSWORD@localhost:5432/hostelolx"

for file in server/migrations/00*.sql; do
  echo "Applying $file..."
  psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -f "$file"
done

# Optional — local development only:
psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -f server/migrations/seeds/dev_seed.sql
```

## Operational Notes

- Every table uses `CREATE TABLE IF NOT EXISTS` and every index uses `CREATE INDEX IF NOT EXISTS`, so re-running does not drop or truncate existing data.
- For production schema versioning later, track applied filenames in a `schema_migrations` table via a small Node runner using `pg`.
