// Order routes — Day 3 minimal scaffold so payments can be tested end-to-end.
// Day 6 upgrades this to the full one-transaction version (stock deduction,
// daily token reset logic). Keep this file small until then.
const express = require('express');
const crypto = require('crypto');
const { query } = require('../db');
const { authRequired } = require('../auth');
const { collegeClock, isWithinHours } = require('../canteen-hours');

const router = express.Router();

// POST /api/orders  { items: [{ menuItemId, qty }] }
router.post('/', authRequired, async (req, res, next) => {
  try {
    const items = (req.body && req.body.items) || [];
    if (!Array.isArray(items) || items.length === 0) {
      return res.status(400).json({ error: 'items required' });
    }
    for (const it of items) {
      if (!Number.isInteger(it.menuItemId) || !Number.isInteger(it.qty) || it.qty < 1 || it.qty > 10) {
        return res.status(400).json({ error: 'each item needs menuItemId (int) and qty (1-10)' });
      }
    }

    // Prices come from the DB, never from the client (money in paise)
    const ids = items.map((i) => i.menuItemId);
    const { rows: menuRows } = await query(
      `SELECT id, canteen_id, price_paise, is_available, stock_qty
         FROM menu_items WHERE id = ANY($1::int[])`,
      [ids]
    );
    if (menuRows.length !== ids.length) {
      return res.status(400).json({ error: 'unknown menu item in list' });
    }

    let total = 0;
    for (const it of items) {
      const m = menuRows.find((r) => r.id === it.menuItemId);
      if (!m.is_available) return res.status(409).json({ error: `item ${m.id} unavailable` });
      if (m.stock_qty < it.qty) return res.status(409).json({ error: `item ${m.id} out of stock` });
      total += m.price_paise * it.qty;
    }
    const canteenId = menuRows[0].canteen_id;

    // Ordering window is enforced server-side with the college clock.
    const { rows: canteenRows } = await query(
      'SELECT opens_at, closes_at, is_active FROM canteens WHERE id = $1',
      [canteenId],
    );
    const canteen = canteenRows[0];
    if (!canteen || !canteen.is_active) {
      return res.status(409).json({ error: 'this canteen is not active' });
    }
    if (!isWithinHours(collegeClock(), canteen.opens_at, canteen.closes_at)) {
      return res.status(409).json({ error: 'this canteen is closed for ordering' });
    }

    // Daily token: max existing + 1. The unique index (canteen_id, order_day,
    // token_no) makes races impossible; retry once on a tie.
    for (let attempt = 0; attempt < 2; attempt++) {
      try {
        const { rows: t } = await query(
          `SELECT COALESCE(MAX(token_no), 0) + 1 AS next
             FROM orders WHERE canteen_id = $1 AND order_day = (now() AT TIME ZONE 'utc')::date`,
          [canteenId]
        );
        const tokenNo = t[0].next;
        const qr = crypto.randomBytes(24).toString('hex');
        const { rows: o } = await query(
          `INSERT INTO orders (canteen_id, user_id, token_no, total_paise, qr_code)
           VALUES ($1, $2, $3, $4, $5)
           RETURNING id, canteen_id, user_id, token_no, total_paise,
                    payment_status, status, placed_at, qr_code`,
          [canteenId, req.user.sub, tokenNo, total, qr]
        );
        const order = o[0];
        for (const it of items) {
          const m = menuRows.find((r) => r.id === it.menuItemId);
          await query(
            `INSERT INTO order_items (order_id, menu_item_id, qty, price_paise_snapshot)
             VALUES ($1, $2, $3, $4)`,
            [order.id, m.id, it.qty, m.price_paise]
          );
        }
        return res.status(201).json({ order });
      } catch (err) {
        if (err.code === '23505' && attempt === 0) continue; // token tie → retry
        throw err;
      }
    }
  } catch (err) {
    next(err);
  }
});

// GET /api/orders — my order history (student)
router.get('/', authRequired, async (req, res, next) => {
  try {
    const { rows } = await query(
      `SELECT id, canteen_id, token_no, total_paise, status, payment_status, placed_at
         FROM orders WHERE user_id = $1 ORDER BY placed_at DESC LIMIT 50`,
      [req.user.sub]
    );
    res.json({ orders: rows });
  } catch (err) {
    next(err);
  }
});

// GET /api/orders/:id — owner of the order (or admin) can view it
router.get('/:id', authRequired, async (req, res, next) => {
  try {
    const { rows } = await query(
      `SELECT o.*, u.name AS student_name
         FROM orders o JOIN users u ON u.id = o.user_id
        WHERE o.id = $1`,
      [req.params.id]
    );
    if (!rows[0]) return res.status(404).json({ error: 'order not found' });
    const order = rows[0];
    if (order.user_id !== req.user.sub && req.user.role !== 'admin') {
      return res.status(403).json({ error: 'forbidden' });
    }
    const { rows: items } = await query(
      `SELECT oi.menu_item_id, oi.qty, oi.price_paise_snapshot, m.name
         FROM order_items oi JOIN menu_items m ON m.id = oi.menu_item_id
        WHERE oi.order_id = $1`,
      [order.id]
    );
    res.json({ order, items });
  } catch (err) {
    next(err);
  }
});

module.exports = router;
