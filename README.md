# HostelOLX

A student-exclusive campus marketplace for buying, selling, exchanging, and giving away hostel essentials — plus a campus Lost & Found hub, ownership claims workflow, real-time messaging, and live notifications.

## Features

- **Marketplace**: Browse, search, filter (category, listing type, condition, price range, hostel), sort, and paginate listings supporting **Sell**, **Exchange**, and **Giveaway** modes.
- **Listing Management**: Create, edit, delete, and mark listings as sold/reserved with seller-only authorization and direct **Cloudinary** signed image uploads.
- **Wishlist**: Server-backed wishlist synced per authenticated student, with live price-drop and sold alerts.
- **Authentication & Security**:
  - University-email domain allowlist (`.ac.in`, `.edu.in`, `.edu`)
  - `bcrypt` password hashing
  - Server-side PostgreSQL sessions stored as SHA-256 hashes in `HttpOnly`, `SameSite`, `Secure` cookies (zero auth tokens in `localStorage`)
  - Email verification and single-use password reset workflows (with all-session revocation on reset)
  - Rate limiting, parameterized SQL queries, strict CORS allowlist, security headers, and CSP
- **Real-Time Chat (Socket.IO)**: Buyer/seller and Lost & Found conversations with product context banners, offer messages, typing indicators, unread badges, and participant-only rooms.
- **Lost & Found + Claims**: Report lost/found items with photos, search/filter reports, submit ownership proof claims, and review/approve/reject claims with atomic conflict resolution.
- **Notifications**: Real-time alerts for new messages, wishlist price drops, sold items, and Lost & Found claim updates.

## Tech Stack

| Layer | Technology |
| :--- | :--- |
| Frontend | React 19, Vite 8, React Router DOM 7, Axios, Lucide React, Socket.IO Client |
| Backend | Node.js (≥ 20), Express 5, Socket.IO, `pg`, `bcrypt`, `jsonwebtoken`, `dotenv`, `cors` |
| Database | PostgreSQL (15 tables, 21 foreign keys, 160 `CHECK` constraints, GIN full-text search) |
| Media | Cloudinary (signed direct browser uploads) |
| Deployment | Vercel (frontend) · Render (backend) · Neon (PostgreSQL) |

## Project Structure

```text
hostelolx/
├── client/                  # React + Vite frontend
│   ├── public/assets/       # Static & seeded image assets
│   ├── src/
│   │   ├── assets/images/   # Bundled hero & media assets
│   │   ├── components/      # common/, forms/, layout/, marketplace/
│   │   ├── context/         # Auth, Notifications, Wishlist providers
│   │   ├── hooks/           # Custom React hooks
│   │   ├── layouts/         # MainLayout shell
│   │   ├── pages/           # Home, Marketplace, ListingDetails, Sell, Profile,
│   │   │                    # LostAndFound, Chat, Notifications, Auth screens
│   │   ├── services/        # Centralized Axios API & Socket.IO client
│   │   ├── styles/          # Design tokens & component/page CSS
│   │   └── utils/           # Constants & formatters
│   ├── vercel.json          # SPA routing fallback & headers
│   └── vite.config.js       # Local /api & /socket.io dev proxy
│
├── server/                  # Express 5 + Socket.IO backend
│   ├── migrations/          # Numbered SQL migrations (001–007) + dev seed
│   ├── src/
│   │   ├── config/          # env, PostgreSQL pool, Socket.IO
│   │   ├── controllers/     # HTTP route controllers
│   │   ├── middleware/      # auth, validation, rateLimit, errorHandler
│   │   ├── routes/          # /api/v1 resource routers
│   │   ├── services/        # Business logic & transactions
│   │   ├── utils/           # ApiError, tokens, jwt, password, migrate runner
│   │   ├── validators/      # Request body/query/param validators
│   │   └── app.js
│   ├── tests/               # Node test suites (API, auth, security)
│   ├── .env.example
│   ├── API.md               # REST API documentation
│   └── server.js
│
├── render.yaml              # Render Blueprint config
├── DEPLOYMENT.md            # Production deployment guide
└── README.md
```

## Local Development Setup

### Prerequisites
- **Node.js** 20+
- **PostgreSQL** (e.g., Postgres.app on macOS or local Postgres 14+)
- **Cloudinary** account (optional locally — needed for file uploads; hosted image URLs work without it)

### 1. Configure Environment Variables

Copy the backend template and fill in your values:

```bash
cp server/.env.example server/.env
```

Minimum required variables in `server/.env`:

```env
NODE_ENV=development
PORT=5000
DATABASE_URL=postgres://YOUR_USER@localhost:5432/hostelolx
PG_SSL=false
JWT_SECRET=your-random-secret-at-least-32-characters-long
ALLOWED_EMAIL_DOMAINS=ac.in,edu.in,edu
CORS_ORIGINS=http://localhost:5173,http://127.0.0.1:5173
CLIENT_URL=http://localhost:5173

# Optional — required for Cloudinary image uploads
CLOUDINARY_CLOUD_NAME=
CLOUDINARY_API_KEY=
CLOUDINARY_API_SECRET=
CLOUDINARY_FOLDER=hostelolx/listings
```

### 2. Install Dependencies, Migrate & Seed

```bash
# Backend
cd server
npm install
npm run migrate
npm run seed      # Optional sample data (development only)

# Frontend
cd ../client
npm install
```

### 3. Run Both Servers

In terminal 1 (backend — `http://localhost:5000`):
```bash
cd server
npm run dev
```

In terminal 2 (frontend — `http://localhost:5173`):
```bash
cd client
npm run dev
```

Health checks:
- Liveness: `http://localhost:5000/healthz`
- Readiness (DB): `http://localhost:5000/api/v1/health`

## Testing & Verification

```bash
# Backend unit, auth, and security tests
cd server
npm test

# Frontend lint & production build
cd ../client
npm run lint
npm run build
```

## Documentation

- **API Reference**: [server/API.md](server/API.md)
- **Database Migrations**: [server/migrations/README.md](server/migrations/README.md)
- **Production Deployment (Vercel + Render + Neon + Cloudinary)**: [DEPLOYMENT.md](DEPLOYMENT.md)

## Security Notes

- Never commit `.env` files (`server/.env` and `auth/.env` are gitignored).
- Real SMTP email delivery is not configured yet — in `development` and `test` modes, verification and password-reset links are logged to the server console and returned as dev preview URLs.
- Before deploying publicly, set `NODE_ENV=production`, `COOKIE_SECURE=true`, `COOKIE_SAME_SITE=none` (or `lax` with same-domain subdomains), `PG_SSL=true`, and follow the checklist in [DEPLOYMENT.md](DEPLOYMENT.md).

## License

ISC
