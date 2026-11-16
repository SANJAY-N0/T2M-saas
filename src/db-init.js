// DB initializer — runs schema.sql + seed.sql via pg, no psql needed.
// Usage: node src/db-init.js   (or: npm run db:init)
require('dotenv').config();
const fs = require('fs');
const path = require('path');
const { Pool } = require('pg');

if (!process.env.DATABASE_URL) {
  console.error('[db-init] FATAL: DATABASE_URL not set. Copy .env.example to .env first.');
  process.exit(1);
}

const pool = new Pool({ connectionString: process.env.DATABASE_URL });

async function runFile(label, file) {
  const sql = fs.readFileSync(path.join(__dirname, '..', 'db', file), 'utf8');
  const t0 = Date.now();
  await pool.query(sql); // pg can execute multi-statement scripts in one call
  console.log(`[db-init] ✔ ${label} (${file}) — ${Date.now() - t0}ms`);
}

(async () => {
  try {
    await runFile('schema', 'schema.sql');
    await runFile('seed', 'seed.sql');

    // Sanity check: counts prove both schema and seed landed
    const { rows } = await pool.query(
      `SELECT
         (SELECT count(*) FROM users)    AS users,
         (SELECT count(*) FROM canteens) AS canteens,
         (SELECT count(*) FROM menu_items) AS menu_items`
    );
    const c = rows[0];
    console.log(`[db-init] ✔ verified: ${c.users} users, ${c.canteens} canteen(s), ${c.menu_items} menu items`);
    console.log('[db-init] DONE — run `npm run dev` and log in with the seed accounts (password: test1234)');
  } catch (err) {
    console.error('[db-init] FAILED:', err.message);
    process.exitCode = 1;
  } finally {
    await pool.end();
  }
})();
