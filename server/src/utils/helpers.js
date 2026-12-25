const UUID_REGEX =
  /^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;
const EMAIL_REGEX = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
const SAFE_URL_REGEX = /^(https?:\/\/|\/(?!\/))/i;
const PHONE_REGEX = /^\+?[0-9][0-9\s-]{7,17}$/;
const ISO_DATE_REGEX = /^\d{4}-\d{2}-\d{2}$/;

function isUuid(value) {
  return typeof value === "string" && UUID_REGEX.test(value.trim());
}

function isEmail(value) {
  return typeof value === "string" && EMAIL_REGEX.test(value.trim());
}

function isSafeUrl(value) {
  if (typeof value !== "string") return false;
  const trimmed = value.trim();
  if (!trimmed || trimmed.length > 1000) return false;
  return SAFE_URL_REGEX.test(trimmed);
}

function isValidPhone(value) {
  return typeof value === "string" && PHONE_REGEX.test(value.trim());
}

function isIsoDate(value) {
  if (typeof value !== "string" || !ISO_DATE_REGEX.test(value.trim())) return false;
  const date = new Date(`${value.trim()}T00:00:00Z`);
  return !Number.isNaN(date.getTime()) && date.toISOString().startsWith(value.trim());
}

function parsePagination(query = {}, { defaultLimit = 20, maxLimit = 100 } = {}) {
  const rawPage = Number.parseInt(query.page, 10);
  const rawLimit = Number.parseInt(query.limit, 10);
  const page = Number.isFinite(rawPage) && rawPage > 0 ? rawPage : 1;
  const limit =
    Number.isFinite(rawLimit) && rawLimit > 0
      ? Math.min(rawLimit, maxLimit)
      : defaultLimit;
  return {
    page,
    limit,
    offset: (page - 1) * limit,
  };
}

function buildPaginationMeta({ page, limit, total }) {
  const totalCount = Number(total) || 0;
  return {
    page,
    limit,
    total: totalCount,
    totalPages: Math.max(1, Math.ceil(totalCount / limit)),
  };
}

function cleanString(value) {
  return typeof value === "string" ? value.trim() : "";
}

function isAllowedEmailDomain(email, allowedDomains = []) {
  if (!allowedDomains.length) return true;
  const domain = email.toLowerCase().split("@")[1] || "";
  return allowedDomains.some(
    (allowed) => domain === allowed || domain.endsWith(`.${allowed}`)
  );
}

module.exports = {
  isUuid,
  isEmail,
  isSafeUrl,
  isValidPhone,
  isIsoDate,
  parsePagination,
  buildPaginationMeta,
  cleanString,
  isAllowedEmailDomain,
};
