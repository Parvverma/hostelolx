class ApiError extends Error {
  constructor(statusCode, message, { code = null, details = null } = {}) {
    super(message);
    this.name = "ApiError";
    this.statusCode = statusCode;
    this.code = code;
    this.details = details;
    this.isOperational = true;
    Error.captureStackTrace?.(this, this.constructor);
  }

  static badRequest(message = "Invalid request", details = null) {
    return new ApiError(400, message, { code: "BAD_REQUEST", details });
  }

  static unauthorized(message = "Authentication required") {
    return new ApiError(401, message, { code: "UNAUTHORIZED" });
  }

  static forbidden(message = "You do not have permission to perform this action") {
    return new ApiError(403, message, { code: "FORBIDDEN" });
  }

  static notFound(message = "Resource not found") {
    return new ApiError(404, message, { code: "NOT_FOUND" });
  }

  static conflict(message = "Resource conflict") {
    return new ApiError(409, message, { code: "CONFLICT" });
  }

  static unprocessable(message = "Validation failed", details = null) {
    return new ApiError(422, message, { code: "VALIDATION_ERROR", details });
  }

  static tooManyRequests(message = "Too many requests. Please try again later.") {
    return new ApiError(429, message, { code: "RATE_LIMITED" });
  }

  static internal(message = "Internal server error") {
    return new ApiError(500, message, { code: "INTERNAL_ERROR" });
  }
}

module.exports = ApiError;
