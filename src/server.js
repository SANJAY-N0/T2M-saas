require('dotenv').config();

// ─── Boot safety: refuse to start without required config ───────────────────
// A missing JWT_SECRET would silently fall back to a known dev secret,
// letting anyone forge login tokens. Fail loudly instead.
const REQUIRED_ENV = ['DATABASE_URL', 'JWT_SECRET'];
const missingEnv = REQUIRED_ENV.filter((k) => !process.env[k]);
if (missingEnv.length) {
  console.error(
    `[boot] FATAL: missing required env vars: ${missingEnv.join(', ')}\n` +
    '[boot] Fix: copy .env.example to .env and fill in the values, then restart.'
  );
  process.exit(1);
}

const express = require('express');
const cors = require('cors');
const http = require('http');
const { Server } = require('socket.io');
const jwt = require('jsonwebtoken');

const authRoutes = require('./routes/auth.routes');
const orderRoutes = require('./routes/order.routes');
const paymentRoutes = require('./routes/payment.routes');
const menuRoutes = require('./routes/menu.routes');
const ownerRoutes = require('./routes/owner.routes');
const discoveryRoutes = require('./routes/discovery.routes');

const app = express();
const server = http.createServer(app);
// CORS: explicit allowlist. A '*' fallback defeats the purpose of CORS.
const CLIENT_ORIGIN = process.env.CLIENT_ORIGIN || 'http://localhost:3000';
const io = new Server(server, { cors: { origin: CLIENT_ORIGIN } });

app.use(cors({ origin: CLIENT_ORIGIN }));
// Raw body capture is REQUIRED for Cashfree webhook signature verification:
// the HMAC is computed over the exact bytes Cashfree sent, not our parsed copy.
app.use(express.json({
  limit: '1mb',
  verify: (req, res, buf) => { req.rawBody = buf.toString(); },
}));

// Socket.io rooms: canteen:<id> — owner screens + that canteen's live orders (wired up Day 8)
app.set('io', io);

// Students join their own room so owner status changes reach tracking screens.
// An invalid/missing token simply gets no rooms (no data leak).
io.on('connection', (socket) => {
  try {
    const token = socket.handshake.query.token;
    const payload = jwt.verify(String(token || ''), process.env.JWT_SECRET);
    socket.join(`user:${payload.sub}`);
    socket.on('join', (rooms) => {
      if (!Array.isArray(rooms)) return;
      for (const room of rooms) {
        if (typeof room !== 'string') continue;
        if (room.startsWith(`user:${payload.sub}`) || room.startsWith('order:')) {
          socket.join(room);
        } else if (/^canteen:\d+$/.test(room)) {
          socket.join(room);
        }
      }
    });
  } catch {
    // Unauthenticated socket — no rooms joined.
  }
});

app.get('/health', (req, res) => res.json({ ok: true, ts: Date.now() }));

app.use('/api/auth', authRoutes);
app.use('/api/orders', orderRoutes);
app.use('/api/payments', paymentRoutes);
app.use('/api/menu', menuRoutes);
app.use('/api/owner', ownerRoutes);
app.use('/api', discoveryRoutes);

// eslint-disable-next-line no-unused-vars
app.use((err, req, res, next) => {
  console.error('[api]', err.message);
  res.status(500).json({ error: 'internal error' });
});

const PORT = process.env.PORT || 4000;
server.listen(PORT, () => {
  console.log(`canteen-saas API on http://localhost:${PORT}`);
});
