const { Pool } = require("pg");
const { env } = require("./env");

let pool = null;

function createPoolConfig() {
  if (!env.databaseUrl) {
    return null;
  }
  const config = {
    connectionString: env.databaseUrl,
    max: env.pgPoolMax,
    idleTimeoutMillis: env.pgIdleTimeoutMs,
    connectionTimeoutMillis: env.pgConnectionTimeoutMs,
  };

  if (env.pgSsl) {
    config.ssl = {
      rejectUnauthorized: env.pgSslRejectUnauthorized,
    };
  }
  return config;
}

function getPool() {
  if (!pool) {
    const config = createPoolConfig();
    if (!config) {
      const error = new Error(
        "Database is not configured. Set DATABASE_URL in server/.env."
      );
      error.statusCode = 503;
      error.code = "DB_NOT_CONFIGURED";
      throw error;
    }
    pool = new Pool(config);

    pool.on("error", (err) => {
      console.error("[pg] Unexpected idle client error:", err.message);
    });
  }
  return pool;
}

async function query(text, params = []) {
  return getPool().query(text, params);
}

async function withTransaction(callback) {
  const client = await getPool().connect();
  try {
    await client.query("BEGIN");
    const result = await callback(client);
    await client.query("COMMIT");
    return result;
  } catch (error) {
    await client.query("ROLLBACK");
    throw error;
  } finally {
    client.release();
  }
}

async function checkConnection() {
  const result = await query("SELECT NOW() AS server_time");
  return result.rows[0];
}

async function closePool() {
  if (pool) {
    await pool.end();
    pool = null;
  }
}

module.exports = {
  getPool,
  query,
  withTransaction,
  checkConnection,
  closePool,
};
