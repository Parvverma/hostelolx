const { Server } = require("socket.io");
const db = require("./db");
const { env } = require("./env");
const { hashToken, parseCookies } = require("../utils/tokens");
const { isUuid } = require("../utils/helpers");

let ioInstance = null;

async function authenticateSocket(socket) {
  const cookies = parseCookies(socket.handshake.headers?.cookie);
  const rawToken = cookies[env.sessionCookieName];
  if (!rawToken) {
    throw new Error("AUTH_REQUIRED");
  }

  const tokenHash = hashToken(rawToken);
  const result = await db.query(
    `SELECT s.id AS session_id, s.expires_at, s.revoked_at,
            u.id, u.email, u.role, u.is_email_verified, u.account_status
     FROM auth_sessions s
     JOIN users u ON u.id = s.user_id
     WHERE s.token_hash = $1`,
    [tokenHash]
  );

  const row = result.rows[0];
  if (
    !row ||
    row.revoked_at ||
    new Date(row.expires_at).getTime() <= Date.now() ||
    row.account_status !== "active"
  ) {
    throw new Error("SESSION_INVALID");
  }

  return {
    id: row.id,
    email: row.email,
    role: row.role,
    isEmailVerified: Boolean(row.is_email_verified),
  };
}

function initSocket(httpServer) {
  const io = new Server(httpServer, {
    cors: {
      origin(origin, callback) {
        if (!origin) return callback(null, true);
        const normalized = origin.replace(/\/+$/, "");
        if (env.corsOrigins.some((o) => o.replace(/\/+$/, "") === normalized)) {
          return callback(null, true);
        }
        return callback(new Error("Origin not allowed by CORS"));
      },
      credentials: true,
    },
  });

  io.use(async (socket, next) => {
    try {
      socket.user = await authenticateSocket(socket);
      return next();
    } catch (err) {
      const error = new Error(
        err.message === "AUTH_REQUIRED"
          ? "Authentication required for real-time connection."
          : "Invalid or expired session."
      );
      error.data = { code: "UNAUTHORIZED" };
      return next(error);
    }
  });

  io.on("connection", (socket) => {
    const userId = socket.user.id;
    socket.join(`user:${userId}`);

    socket.on("conversation:join", async (conversationId, ack) => {
      try {
        if (!isUuid(conversationId)) {
          return ack?.({ ok: false, error: "Invalid conversation ID." });
        }
        const check = await db.query(
          `SELECT 1 FROM conversation_participants
           WHERE conversation_id = $1 AND user_id = $2`,
          [conversationId, userId]
        );
        if (!check.rows[0]) {
          return ack?.({ ok: false, error: "Forbidden: not a participant." });
        }
        socket.join(`conversation:${conversationId}`);
        return ack?.({ ok: true });
      } catch {
        return ack?.({ ok: false, error: "Failed to join conversation." });
      }
    });

    socket.on("conversation:leave", (conversationId) => {
      if (isUuid(conversationId)) {
        socket.leave(`conversation:${conversationId}`);
      }
    });

    socket.on("typing:start", ({ conversationId } = {}) => {
      if (isUuid(conversationId) && socket.rooms.has(`conversation:${conversationId}`)) {
        socket.to(`conversation:${conversationId}`).emit("typing:update", {
          conversationId,
          userId,
          isTyping: true,
        });
      }
    });

    socket.on("typing:stop", ({ conversationId } = {}) => {
      if (isUuid(conversationId) && socket.rooms.has(`conversation:${conversationId}`)) {
        socket.to(`conversation:${conversationId}`).emit("typing:update", {
          conversationId,
          userId,
          isTyping: false,
        });
      }
    });
  });

  ioInstance = io;
  return io;
}

function getIo() {
  return ioInstance;
}

function emitToUser(userId, event, payload) {
  if (!ioInstance || !userId) return;
  ioInstance.to(`user:${userId}`).emit(event, payload);
}

function emitToConversation(conversationId, event, payload) {
  if (!ioInstance || !conversationId) return;
  ioInstance.to(`conversation:${conversationId}`).emit(event, payload);
}

module.exports = {
  initSocket,
  getIo,
  emitToUser,
  emitToConversation,
};
