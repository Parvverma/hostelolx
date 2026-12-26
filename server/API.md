# HostelOLX REST API Documentation

Base URL: `http://localhost:5000/api/v1`

Authentication: Pass JWT access tokens on protected routes via header:
```http
Authorization: Bearer <token>
```

## Standard Response Envelope

Success:
```json
{
  "success": true,
  "message": "Optional human-readable message",
  "data": {},
  "meta": { "page": 1, "limit": 12, "total": 9, "totalPages": 1 }
}
```

Error:
```json
{
  "success": false,
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Validation failed.",
    "details": { "email": "A valid college email address is required." }
  }
}
```

---

## Health

### `GET /health`
Returns API and PostgreSQL connectivity status.
- **200**: `{ "success": true, "data": { "status": "ok", "database": "connected", "serverTime": "..." } }`
- **503**: `{ "success": false, "error": { "code": "DB_UNAVAILABLE", "message": "..." } }`

---

## Authentication (`/auth`)

Rate-limited (25 requests / 15 min per IP on register & login).

### `POST /auth/register`
Creates a `users` row and `student_profiles` row transactionally. Password is hashed with `bcrypt`.
- **Request Body**:
```json
{
  "email": "priya.nair@iitd.ac.in",
  "password": "StrongPassword123",
  "fullName": "Priya Nair",
  "collegeName": "IIT Delhi",
  "hostelName": "Himadri Hostel",
  "roomNumber": "118",
  "program": "B.Tech EE '26"
}
```
- **201 Response**:
```json
{
  "success": true,
  "message": "Account created successfully.",
  "data": {
    "token": "<jwt>",
    "user": {
      "id": "<uuid>",
      "email": "priya.nair@iitd.ac.in",
      "role": "student",
      "isEmailVerified": false,
      "accountStatus": "active",
      "profile": { "fullName": "Priya Nair", "collegeName": "IIT Delhi", "hostelName": "Himadri Hostel", "roomNumber": "118" }
    }
  }
}
```
- **409**: Email already exists
- **422**: Validation errors (domain check, password length, etc.)

### `POST /auth/login`
- **Request Body**: `{ "email": "priya.nair@iitd.ac.in", "password": "StrongPassword123" }`
- **200**: Returns `{ token, user }` (never returns `password_hash`)
- **401**: Invalid email or password

### `GET /auth/me` *(Protected)*
Returns the authenticated student's account + full profile.

---

## Profiles (`/profiles`)

### `GET /profiles/me` *(Protected)*
Returns full profile including private fields (`email`, `roomNumber`, `phoneNumber`, `isPhoneVisible`).

### `PATCH /profiles/me` *(Protected)*
Updates any subset of: `fullName`, `collegeName`, `hostelName`, `roomNumber`, `program`, `avatarUrl`, `phoneNumber`, `isPhoneVisible`.

### `GET /profiles/:userId` *(Public / Optional Auth)*
Returns public student profile. Excludes `email` and `roomNumber` unless the viewer is the owner or an admin. Excludes `phoneNumber` unless `isPhoneVisible` is `true`.

---

## Categories (`/categories`)

### `GET /categories`
Lists active categories ordered by `display_order`, including `activeListingCount`.

### `GET /categories/:slug`
Returns one category by slug (e.g., `/categories/electronics`). **404** if missing.

---

## Listings (`/listings`)

### `GET /listings` *(Public / Optional Auth)*
Supports search, multi-facet filtering, sorting, and pagination.

Query parameters:
- `q`: full-text search across title, hostel, description (`websearch_to_tsquery`)
- `category`: slug or name (e.g. `electronics`)
- `type`: comma-separated `sell,exchange,giveaway`
- `condition`: comma-separated `new,like_new,good,fair`
- `hostel`: exact hostel name (case-insensitive)
- `sellerId`: UUID
- `featured`: `true` or `false`
- `minPrice`, `maxPrice`: non-negative numbers
- `sort`: `newest` | `price_asc` | `price_desc` *(strictly whitelisted)*
- `page` (default `1`), `limit` (default `12`, max `50`)

- **200 Response**: `{ "success": true, "data": [ ...listings ], "meta": { "page": 1, "limit": 12, "total": 9, "totalPages": 1 } }`

### `GET /listings/:id` *(Public / Optional Auth)*
Returns full listing details, ordered `images` gallery, seller summary, and `isWishlisted` (when authenticated). Increments `view_count` for non-owners.

### `POST /listings` *(Protected)*
Creates a listing (`sell`, `exchange`, or `giveaway`) and optional `images` (max 5).
- **Request Body (Sell)**:
```json
{
  "categoryId": 1,
  "title": "Casio fx-991EX Scientific Calculator",
  "description": "Approved for semester exams, solar and battery both working.",
  "listingType": "sell",
  "condition": "like_new",
  "price": 650,
  "originalPrice": 1395,
  "hostelName": "Satpura Hostel",
  "pickupLocation": "Satpura Common Room",
  "images": [{ "imageUrl": "/assets/prod-calculator.jpg", "altText": "Calculator front" }]
}
```
- Note: `exchange` and `giveaway` require `price: 0`. `swapFor` is allowed only when `listingType: "exchange"`.

### `PATCH /listings/:id` *(Protected — Owner or Admin only)*
Updates listing fields or `status` (`draft`, `active`, `reserved`, `sold`, `archived`). Automatically manages `sold_at`.
- **403**: Returned when another user attempts to edit someone else's listing.

### `DELETE /listings/:id` *(Protected — Owner or Admin only)*
Deletes the listing (**204 No Content**).
- **403**: Returned when another user attempts to delete someone else's listing.

---

## Wishlist (`/wishlist`) *(All Protected)*

### `GET /wishlist`
Returns all listings saved by the authenticated student.

### `POST /wishlist/:listingId`
Saves a listing idempotently (**201**). **404** if listing doesn't exist.

### `DELETE /wishlist/:listingId`
Removes a listing from the wishlist (**200**).

---

## Conversations & Messages (`/conversations`, `/messages`) *(All Protected)*

Strict participant authorization: non-participants receive **403 Forbidden**.

### `GET /conversations`
Lists all threads the user participates in, with other participant summary, listing/report context, last message preview, and `unreadCount`.

### `POST /conversations`
Creates or reuses a thread between the caller and the listing seller / report reporter / recipient. Prevents chatting with yourself (**400**).
- **Request Body**:
```json
{
  "contextType": "listing",
  "listingId": "<uuid>",
  "initialMessage": "Hi! Is this still available?"
}
```

### `GET /conversations/:id/messages?page=1&limit=30`
Paginated message history for a conversation (**403** if not a participant).

### `POST /conversations/:id/messages`
Sends a `text` or `offer` message (and creates a `new_message` notification for the other participant).
- **Request Body**: `{ "body": "Can we meet at 5 PM?", "messageType": "text" }`
- For offers: `{ "body": "Would you take ₹3000?", "messageType": "offer", "offerAmount": 3000 }`

### `PATCH /conversations/:id/read`
Updates the caller's `last_read_at` cursor.

### `DELETE /messages/:id`
Soft-deletes a message (**204**). **403** if caller is not the message sender or an admin.

---

## Lost & Found (`/lost-found`) & Claims (`/claims`)

### `GET /lost-found?type=lost|found&status=open&q=...&page=1&limit=12`
Lists campus Lost & Found reports with optional type/status filter and full-text search.

### `GET /lost-found/:id`
Returns one report.

### `POST /lost-found` *(Protected)*
```json
{
  "reportType": "found",
  "title": "Milton Navy Insulated Bottle",
  "description": "Found on 2nd floor reading table of the Central Library.",
  "location": "Central Library, 2nd Floor",
  "hostelName": "Himadri Hostel",
  "incidentDate": "2026-12-22",
  "categoryId": 6,
  "imageUrl": "/assets/lost-bottle.jpg"
}
```

### `PATCH /lost-found/:id` *(Protected — Reporter or Admin only)*
Updates report fields or `status` (`open`, `claimed`, `resolved`, `closed`).

### `DELETE /lost-found/:id` *(Protected — Reporter or Admin only)*
Deletes report (**204**).

### `GET /lost-found/:id/claims` *(Protected)*
Reporter/admin sees all claims for the report; other students only see their own claim.

### `POST /lost-found/:id/claims` *(Protected)*
Submits an ownership claim (`proofMessage`, optional `proofImageUrl`). Prevents claiming own report (**400**) and duplicate claims (**409** via unique constraint). Creates a `claim_submitted` notification for the reporter.

### `PATCH /claims/:id/review` *(Protected — Report owner or Admin only)*
- **Request Body**: `{ "status": "approved", "reviewerNote": "Verified at hostel desk." }`
- Approving a claim atomically rejects competing pending claims, marks the report `claimed`, and notifies the claimant.

### `PATCH /claims/:id/withdraw` *(Protected — Claimant or Admin only)*
Withdraws a pending claim.

---

## Notifications (`/notifications`) *(All Protected)*

### `GET /notifications?unreadOnly=false&page=1&limit=20`
Returns notifications plus `meta.unreadCount`.

### `PATCH /notifications/read-all`
Marks all unread notifications for the authenticated user as read.

### `PATCH /notifications/:id/read`
Marks one notification belonging to the caller as read.

### `DELETE /notifications/:id`
Deletes one notification belonging to the caller (**204**).
