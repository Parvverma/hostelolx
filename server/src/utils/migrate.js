const fs = require("fs");
const path = require("path");
const { closePool, getPool } = require("../config/db");

const MIGRATIONS_DIR = path.resolve(__dirname, "../../migrations");
const SEED_FILE = path.join(MIGRATIONS_DIR, "seeds", "dev_seed.sql");

async function runMigrations() {
  const pool = getPool();
  const files = fs
    .readdirSync(MIGRATIONS_DIR)
    .filter((f) => /^\d+_.*\.sql$/.test(f))
    .sort();

  const client = await pool.connect();
  try {
    await client.query(`
      CREATE TABLE IF NOT EXISTS schema_migrations (
        filename   VARCHAR(255) PRIMARY KEY,
        applied_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
      )
    `);

    const appliedRes = await client.query("SELECT filename FROM schema_migrations");
    const applied = new Set(appliedRes.rows.map((r) => r.filename));

    for (const file of files) {
      if (applied.has(file)) {
        console.log(`[migrate] Skipping already applied: ${file}`);
        continue;
      }
      const sql = fs.readFileSync(path.join(MIGRATIONS_DIR, file), "utf8");
      console.log(`[migrate] Applying: ${file}`);
      await client.query("BEGIN");
      try {
        await client.query(sql);
        await client.query(
          "INSERT INTO schema_migrations (filename) VALUES ($1)",
          [file]
        );
        await client.query("COMMIT");
      } catch (err) {
        await client.query("ROLLBACK");
        throw new Error(`Migration ${file} failed: ${err.message}`);
      }
    }
    console.log("[migrate] All migrations complete.");
  } finally {
    client.release();
  }
}

async function runSeed() {
  if (process.env.NODE_ENV === "production") {
    throw new Error("Refusing to run dev_seed.sql in production.");
  }
  const sql = fs.readFileSync(SEED_FILE, "utf8");
  const pool = getPool();
  console.log("[seed] Applying seeds/dev_seed.sql...");
  await pool.query(sql);
  console.log("[seed] Development seed complete.");
}

async function main() {
  const command = process.argv[2] || "migrate";
  try {
    if (command === "seed") {
      await runSeed();
    } else {
      await runMigrations();
    }
  } finally {
    await closePool();
  }
}

if (require.main === module) {
  main().catch((err) => {
    console.error(err.message);
    process.exit(1);
  });
}

module.exports = { runMigrations, runSeed };
