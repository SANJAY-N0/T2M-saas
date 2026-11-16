const jwt = require('jsonwebtoken');

// Boot-time check lives in server.js — by the time this module loads,
// JWT_SECRET is guaranteed to exist (server.js exits otherwise).
const JWT_SECRET = process.env.JWT_SECRET;

function signToken(user) {
  return jwt.sign(
    { sub: user.id, role: user.role, campus_id: user.campus_id },
    JWT_SECRET,
    { expiresIn: '7d' }
  );
}

// Blocks the request unless a valid JWT is present
function authRequired(req, res, next) {
  const header = req.headers.authorization || '';
  const token = header.startsWith('Bearer ') ? header.slice(7) : null;
  if (!token) return res.status(401).json({ error: 'missing token' });
  try {
    req.user = jwt.verify(token, JWT_SECRET); // { sub, role, campus_id }
    next();
  } catch {
    return res.status(401).json({ error: 'invalid token' });
  }
}

// Usage: router.get('/admin-only', authRequired, requireRole('admin'), handler)
const requireRole = (...roles) => (req, res, next) => {
  if (!roles.includes(req.user.role)) {
    return res.status(403).json({ error: 'forbidden' });
  }
  next();
};

module.exports = { signToken, authRequired, requireRole };
