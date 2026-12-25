const path = require("path");
const dotenv = require("dotenv");

// Load server/.env first without overriding explicit process environment variables.
dotenv.config({ path: path.resolve(__dirname, "../../.env") });

function parseCsv(value, fallback = []) {
  if (!value || !value.trim()) return fallback;
  return value
    .split(",")
    .map((item) => item.trim().toLowerCase())
    .filter(Boolean);
}

function parseIntOrDefault(value, fallback) {
  const parsed = Number.parseInt(value, 10);
  return Number.isFinite(parsed) && parsed > 0 ? parsed : fallback;
}

const nodeEnv = process.env.NODE_ENV || "development";
const isProduction = nodeEnv === "production";
const rawSameSite = (process.env.COOKIE_SAME_SITE || "lax").trim().toLowerCase();
const cookieSameSite = ["strict", "lax", "none"].includes(rawSameSite)
  ? rawSameSite
  : "lax";

const env = {
  nodeEnv,
  isProduction,
  port: parseIntOrDefault(process.env.PORT, 5000),
  trustProxy:
    process.env.TRUST_PROXY !== undefined
      ? process.env.TRUST_PROXY === "true"
        ? 1
        : Number.parseInt(process.env.TRUST_PROXY, 10) || false
      : isProduction
      ? 1
      : false,
  clientUrl: (process.env.CLIENT_URL || "http://localhost:5173").replace(/\/+$/, ""),
  databaseUrl: process.env.DATABASE_URL || "",
  pgPoolMax: parseIntOrDefault(process.env.PG_POOL_MAX, 15),
  pgIdleTimeoutMs: parseIntOrDefault(process.env.PG_IDLE_TIMEOUT_MS, 30000),
  pgConnectionTimeoutMs: parseIntOrDefault(process.env.PG_CONNECTION_TIMEOUT_MS, 5000),
  pgSsl: process.env.PG_SSL === "true",
  pgSslRejectUnauthorized: process.env.PG_SSL_REJECT_UNAUTHORIZED !== "false",
  jwtSecret: process.env.JWT_SECRET || "",
  jwtExpiresIn: process.env.JWT_EXPIRES_IN || "7d",
  sessionCookieName: process.env.SESSION_COOKIE_NAME || "hostelolx_session",
  sessionTtlDays: parseIntOrDefault(process.env.SESSION_TTL_DAYS, 7),
  cookieSecure:
    process.env.COOKIE_SECURE !== undefined
      ? process.env.COOKIE_SECURE === "true"
      : isProduction || cookieSameSite === "none",
  cookieSameSite,
  emailVerificationTtlHours: parseIntOrDefault(
    process.env.EMAIL_VERIFICATION_TTL_HOURS,
    24
  ),
  passwordResetTtlMinutes: parseIntOrDefault(
    process.env.PASSWORD_RESET_TTL_MINUTES,
    30
  ),
  bcryptRounds: parseIntOrDefault(process.env.BCRYPT_ROUNDS, 12),
  allowedEmailDomains: parseCsv(process.env.ALLOWED_EMAIL_DOMAINS, []),
  corsOrigins: (process.env.CORS_ORIGINS || "http://localhost:5173,http://127.0.0.1:5173")
    .split(",")
    .map((origin) => origin.trim())
    .filter(Boolean),
  cloudinary: {
    cloudName: process.env.CLOUDINARY_CLOUD_NAME || "",
    apiKey: process.env.CLOUDINARY_API_KEY || "",
    apiSecret: process.env.CLOUDINARY_API_SECRET || "",
    folder: process.env.CLOUDINARY_FOLDER || "hostelolx/listings",
  },
};

function assertRequiredEnv() {
  const missing = [];
  if (!env.databaseUrl) missing.push("DATABASE_URL");
  if (!env.jwtSecret || env.jwtSecret.length < 32) {
    missing.push("JWT_SECRET (min 32 characters)");
  }
  if (isProduction) {
    if (env.corsOrigins.includes("*")) {
      throw new Error("CORS_ORIGINS must not contain wildcard '*' when credentials are enabled.");
    }
    if (!env.cookieSecure) {
      console.warn("[config] Warning: COOKIE_SECURE is false in production.");
    }
    if (!env.pgSsl) {
      console.warn("[config] Warning: PG_SSL is false in production (Neon requires TLS).");
    }
    if (
      !env.cloudinary.cloudName ||
      !env.cloudinary.apiKey ||
      !env.cloudinary.apiSecret
    ) {
      console.warn("[config] Warning: Cloudinary variables are incomplete; uploads will return 503.");
    }
    if (missing.length > 0) {
      throw new Error(`Missing required environment variables: ${missing.join(", ")}`);
    }
  }
  return missing;
}

module.exports = { env, assertRequiredEnv };
