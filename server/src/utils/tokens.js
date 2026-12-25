const crypto = require("crypto");

function generateOpaqueToken(bytes = 32) {
  return crypto.randomBytes(bytes).toString("hex");
}

function hashToken(rawToken) {
  return crypto.createHash("sha256").update(String(rawToken)).digest("hex");
}

function parseCookies(cookieHeader) {
  const cookies = {};
  if (!cookieHeader || typeof cookieHeader !== "string") return cookies;

  for (const part of cookieHeader.split(";")) {
    const eqIdx = part.indexOf("=");
    if (eqIdx === -1) continue;
    const key = part.slice(0, eqIdx).trim();
    const rawVal = part.slice(eqIdx + 1).trim();
    if (!key) continue;
    try {
      cookies[key] = decodeURIComponent(rawVal);
    } catch {
      cookies[key] = rawVal;
    }
  }
  return cookies;
}

function getSessionCookieOptions(env, { maxAgeMs = null } = {}) {
  const options = {
    httpOnly: true,
    secure: env.cookieSecure,
    sameSite: env.cookieSameSite,
    path: "/",
  };
  if (maxAgeMs !== null) {
    options.maxAge = maxAgeMs;
  }
  return options;
}

function setSessionCookie(res, token, env, maxAgeMs) {
  res.cookie(env.sessionCookieName, token, getSessionCookieOptions(env, { maxAgeMs }));
}

function clearSessionCookie(res, env) {
  res.clearCookie(env.sessionCookieName, getSessionCookieOptions(env));
}

module.exports = {
  generateOpaqueToken,
  hashToken,
  parseCookies,
  getSessionCookieOptions,
  setSessionCookie,
  clearSessionCookie,
};
