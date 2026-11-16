const express = require('express');
const bcrypt = require('bcryptjs');
const rateLimit = require('express-rate-limit');
const { query } = require('../db');
const { signToken } = require('../auth');

const router = express.Router();
const EMAIL_RE = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

// Brute-force protection: max 10 login attempts per 15 min per IP.
// Only the login route is limited — register/me stay usable.
const loginLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  max: 10,
  standardHeaders: true,
  legacyHeaders: false,
  message: { error: 'too many login attempts, try again in 15 minutes' },
});

// POST /api/auth/register  — students self-register. Owner/admin are created by admin (Day 10).
router.post('/register', async (req, res, next) => {
  try {
    const { name, email, phone, password } = req.body || {};
    if (!name || String(name).trim().length < 2) {
      return res.status(400).json({ error: 'name required (min 2 chars)' });
    }
    if (!EMAIL_RE.test(email || '')) return res.status(400).json({ error: 'valid email required' });
    if (!phone || !/^[0-9]{10}$/.test(String(phone))) return res.status(400).json({ error: '10-digit phone required' });
    if (!password || String(password).length < 8) return res.status(400).json({ error: 'password min 8 chars' });

    const hash = await bcrypt.hash(String(password), 10);
    // Single insert — no wallet table in the no-wallet (pay-per-order) design.
    // If this fails, nothing is left half-created.
    const { rows } = await query(
      `INSERT INTO users (role, name, email, phone, pass_hash)
       VALUES ('student', $1, $2, $3, $4)
       RETURNING id, role, name, email, campus_id`,
      [name.trim(), email.toLowerCase().trim(), phone, hash]
    );
    const user = rows[0];
    res.status(201).json({ user, token: signToken(user) });
  } catch (err) {
    if (err.code === '23505') return res.status(409).json({ error: 'email already registered' });
    next(err);
  }
});

// POST /api/auth/login — all 3 roles login the same way; role drives what they see
router.post('/login', loginLimiter, async (req, res, next) => {
  try {
    const { email, password } = req.body || {};
    if (!EMAIL_RE.test(email || '') || !password) {
      return res.status(400).json({ error: 'email and password required' });
    }
    const { rows } = await query(
      'SELECT id, role, name, email, campus_id, pass_hash FROM users WHERE email = $1',
      [email.toLowerCase().trim()]
    );
    const user = rows[0];
    // Same generic message for no-user and bad-password (no account enumeration)
    if (!user || !(await bcrypt.compare(String(password), user.pass_hash))) {
      return res.status(401).json({ error: 'invalid email or password' });
    }
    delete user.pass_hash;
    res.json({ user, token: signToken(user) });
  } catch (err) {
    next(err);
  }
});

// GET /api/auth/me — the client calls this on boot to restore the session
router.get('/me', require('../auth').authRequired, async (req, res) => {
  const { rows } = await query(
    'SELECT id, role, name, email, campus_id FROM users WHERE id = $1',
    [req.user.sub]
  );
  if (!rows[0]) return res.status(404).json({ error: 'user not found' });
  res.json({ user: rows[0] });
});

module.exports = router;
