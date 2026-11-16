require('dotenv').config();
const { Pool } = require('pg');

const pool = new Pool({ connectionString: process.env.DATABASE_URL });

// Fail fast on boot if DB is unreachable
pool.on('error', (err) => {
  console.error('[db] idle client error:', err.message);
});

module.exports = {
  query: (text, params) => pool.query(text, params),
  // Used for multi-statement transactions (e.g. order + stock deduction, Day 4)
  withTx: async (fn) => {
    const client = await pool.connect();
    try {
      await client.query('BEGIN');
      const result = await fn(client);
      await client.query('COMMIT');
      return result;
    } catch (e) {
      await client.query('ROLLBACK');
      throw e;
    } finally {
      client.release();
    }
  },
};
