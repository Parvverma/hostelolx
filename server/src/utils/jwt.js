const jwt = require("jsonwebtoken");
const { env } = require("../config/env");
const ApiError = require("./ApiError");

const JWT_ISSUER = "hostelolx-api";
const JWT_ALGORITHM = "HS256";

function getSecret() {
  if (!env.jwtSecret) {
    throw new ApiError(503, "JWT authentication is not configured on the server.", {
      code: "AUTH_NOT_CONFIGURED",
    });
  }
  return env.jwtSecret;
}

function signAccessToken(user) {
  return jwt.sign(
    {
      sub: user.id,
      role: user.role,
      verified: Boolean(user.is_email_verified),
    },
    getSecret(),
    {
      algorithm: JWT_ALGORITHM,
      issuer: JWT_ISSUER,
      expiresIn: env.jwtExpiresIn,
    }
  );
}

function verifyAccessToken(token) {
  return jwt.verify(token, getSecret(), {
    algorithms: [JWT_ALGORITHM],
    issuer: JWT_ISSUER,
  });
}

module.exports = {
  signAccessToken,
  verifyAccessToken,
};
