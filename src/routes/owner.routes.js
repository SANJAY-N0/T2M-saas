// Owner routes — menu CRUD + order queue + status state machine.
// All routes require JWT + owner role.
const express = require('express');
const { query } = require('../db');
const { authRequired, requireRole } = require('../auth');
const { notifyStatusChange } = require('../notification-service');

const router = express.Router();
router.use(authRequired, requireRole('owner'));

// The owner's canteen — helper for every handler
async function myCanteen(userId) {
  const { rows } = await query('SELECT id FROM canteens WHERE owner_user_id = $1 LIMIT 1', [userId]);
  return rows[0] || null;
}

const PRICES = {
  // PUT body validation, money in paise
  name: (v) => typeof v === 'string' && v.trim().length >= 2 && v.trim().length <= 60,
  price_paise: (v) => Number.isInteger(v) && v > 0 && v <= 10_000_00,
  stock_qty: (v) => Number.isInteger(v) && v >= 0 && v <= 10000,
};

// ─── Menu CRUD ──────────────────────────────────────────────────────────────
router.get('/menu', async (req, res, next) => {
  try {
    const canteen = await myCanteen(req.user.sub);
    if (!canteen) return res.status(404).json({ error: 'no canteen for this owner' });
    const { rows } = await query(
      `SELECT id, name, price_paise, stock_qty, is_available, image_url, category, is_veg, description
         FROM menu_items WHERE canteen_id = $1 ORDER BY id`,
      [canteen.id]
    );
    res.json({ canteenId: canteen.id, items: rows });
  } catch (err) { next(err); }
});

router.post('/menu', async (req, res, next) => {
  try {
    const canteen = await myCanteen(req.user.sub);
    if (!canteen) return res.status(404).json({ error: 'no canteen for this owner' });
    const b = req.body || {};
    if (!PRICES.name(b.name)) return res.status(400).json({ error: 'name required (2-60 chars)' });
    if (!PRICES.price_paise(b.price_paise)) return res.status(400).json({ error: 'price_paise must be a positive integer (paise!)' });
    if (!PRICES.stock_qty(b.stock_qty ?? 50)) return res.status(400).json({ error: 'invalid stock_qty' });
    const { rows } = await query(
      `INSERT INTO menu_items (canteen_id, name, price_paise, stock_qty, category, is_veg, description, is_available)
       VALUES ($1, $2, $3, $4, $5, $6, $7, true)
       RETURNING *`,
      [canteen.id, b.name.trim(), b.price_paise, b.stock_qty ?? 50,
       (b.category || 'Main Course').trim(), b.is_veg !== false, String(b.description || '').slice(0, 300)]
    );
    res.status(201).json({ item: rows[0] });
  } catch (err) { next(err); }
});

router.put('/menu/:itemId', async (req, res, next) => {
  try {
    const canteen = await myCanteen(req.user.sub);
    if (!canteen) return res.status(404).json({ error: 'no canteen for this owner' });
    // Ownership check: the item must belong to this owner's canteen
    const { rows: own } = await query(
      'SELECT id FROM menu_items WHERE id = $1 AND canteen_id = $2',
      [req.params.itemId, canteen.id]
    );
    if (!own[0]) return res.status(404).json({ error: 'menu item not found' });

    const b = req.body || {};
    const sets = [];
    const vals = [];
    if (b.name !== undefined) {
      if (!PRICES.name(b.name)) return res.status(400).json({ error: 'invalid name' });
      sets.push(`name = $${sets.length + 1}`); vals.push(b.name.trim());
    }
    if (b.price_paise !== undefined) {
      if (!PRICES.price_paise(b.price_paise)) return res.status(400).json({ error: 'price_paise must be positive paise' });
      sets.push(`price_paise = $${sets.length + 1}`); vals.push(b.price_paise);
    }
    if (b.stock_qty !== undefined) {
      if (!PRICES.stock_qty(b.stock_qty)) return res.status(400).json({ error: 'invalid stock_qty' });
      sets.push(`stock_qty = $${sets.length + 1}`); vals.push(b.stock_qty);
    }
    if (b.is_available !== undefined) {
      sets.push(`is_available = $${sets.length + 1}`); vals.push(Boolean(b.is_available));
    }
    if (b.category !== undefined) { sets.push(`category = $${sets.length + 1}`); vals.push(String(b.category).trim()); }
    if (b.is_veg !== undefined) { sets.push(`is_veg = $${sets.length + 1}`); vals.push(Boolean(b.is_veg)); }
    if (b.description !== undefined) { sets.push(`description = $${sets.length + 1}`); vals.push(String(b.description).slice(0, 300)); }
    if (!sets.length) return res.status(400).json({ error: 'nothing to update' });

    vals.push(own[0].id);
    const { rows } = await query(
      `UPDATE menu_items SET ${sets.map((s) => s.replace(/\$(\d+)/, (m, n) => `$${n}`)).join(', ')}
        WHERE id = $${vals.length} RETURNING *`,
      vals
    );
    // Students watching this canteen see availability changes live.
    const io = req.app.get('io');
    io.to(`canteen:${canteen.id}`).emit('food:availability', {
      foodId: rows[0].id,
      canteenId: canteen.id,
      isAvailable: rows[0].is_available,
      stockQty: rows[0].stock_qty,
      pricePaise: rows[0].price_paise,
    });
    res.json({ item: rows[0] });
  } catch (err) { next(err); }
});

// ─── Order queue + state machine ────────────────────────────────────────────
// Legal transitions (Day 6 formalises the flow, enforced here too)
const NEXT = {
  PLACED: ['ACCEPTED', 'CANCELLED'],
  ACCEPTED: ['PREPARING', 'CANCELLED'],
  PREPARING: ['READY'],
  READY: ['COMPLETED'],
  COMPLETED: [], CANCELLED: [], REFUNDED: [],
};

router.get('/orders', async (req, res, next) => {
  try {
    const canteen = await myCanteen(req.user.sub);
    if (!canteen) return res.status(404).json({ error: 'no canteen for this owner' });
    const { rows } = await query(
      `SELECT o.id, o.token_no, o.status, o.payment_status, o.total_paise,
              o.placed_at, u.name AS student_name, u.phone AS student_phone
         FROM orders o JOIN users u ON u.id = o.user_id
        WHERE o.canteen_id = $1
          AND o.order_day = (now() AT TIME ZONE 'utc')::date
        ORDER BY o.placed_at ASC`,
      [canteen.id]
    );
    // Item summary per order for the queue card
    const { rows: itemRows } = await query(
      `SELECT oi.order_id, oi.qty, m.name
         FROM order_items oi JOIN menu_items m ON m.id = oi.menu_item_id
        WHERE oi.order_id = ANY($1::int[])`,
      [rows.map((r) => r.id)]
    );
    const byOrder = {};
    for (const it of itemRows) (byOrder[it.order_id] ||= []).push(`${it.qty}× ${it.name}`);
    res.json({
      canteenId: canteen.id,
      orders: rows.map((o) => ({ ...o, items: byOrder[o.id] || [], next: NEXT[o.status] || [] })),
    });
  } catch (err) { next(err); }
});

router.patch('/orders/:id/status', async (req, res, next) => {
  try {
    const canteen = await myCanteen(req.user.sub);
    if (!canteen) return res.status(404).json({ error: 'no canteen for this owner' });
    const to = req.body && req.body.status;
    if (!to) return res.status(400).json({ error: 'status required' });

    const { rows } = await query(
      'SELECT id, status, canteen_id, user_id, token_no FROM orders WHERE id = $1 AND canteen_id = $2',
      [req.params.id, canteen.id]
    );
    const order = rows[0];
    if (!order) return res.status(404).json({ error: 'order not found' });
    if (!(NEXT[order.status] || []).includes(to)) {
      return res.status(409).json({ error: `cannot go from ${order.status} to ${to}` });
    }
    const { rows: up } = await query(
      'UPDATE orders SET status = $1 WHERE id = $2 RETURNING id, token_no, status, payment_status',
      [to, order.id]
    );
    // Realtime: canteen room (owner queue) + the student's personal room.
    const io = req.app.get('io');
    io.to(`canteen:${canteen.id}`).emit('order:status', up[0]);
    await notifyStatusChange(
      io,
      { ...order, payment_status: up[0].payment_status },
      to,
    );
    res.json({ order: up[0], next: NEXT[to] });
  } catch (err) { next(err); }
});

module.exports = router;
