// Read-only discovery endpoints for the Flutter student app.
// These are additive: they do not change any existing auth/order/payment route.
const express = require('express');
const { query } = require('../db');
const { authRequired } = require('../auth');
const { collegeClock, isWithinHours } = require('../canteen-hours');

const router = express.Router();

function canteenView(row, now) {
  const isOpen = isWithinHours(now, row.opens_at, row.closes_at);
  return {
    id: row.id,
    campus_id: row.campus_id,
    name: row.name,
    location: null, // schema has no canteen location column yet
    is_active: row.is_active,
    opens_at: String(row.opens_at).slice(0, 5),
    closes_at: String(row.closes_at).slice(0, 5),
    is_open: isOpen,
    ordering_enabled: isOpen && row.is_active,
    food_availability: Number(row.available_count) > 0 ? 'available' : 'unavailable',
    available_item_count: Number(row.available_count),
    estimated_prep_minutes: null, // not stored yet; surfaced honestly as null
    image_url: null,
  };
}

const CANTEEN_SELECT = `
  SELECT c.id, c.campus_id, c.name, c.is_active, c.opens_at, c.closes_at,
         COUNT(m.id) FILTER (WHERE m.is_available = true AND m.stock_qty > 0) AS available_count
    FROM canteens c
    LEFT JOIN menu_items m ON m.canteen_id = c.id
   WHERE c.is_active = true
   GROUP BY c.id
   ORDER BY c.id`;

// GET /api/canteens
router.get('/canteens', async (req, res, next) => {
  try {
    const { rows } = await query(CANTEEN_SELECT);
    const now = collegeClock();
    res.json({ canteens: rows.map((row) => canteenView(row, now)) });
  } catch (err) { next(err); }
});

// GET /api/canteens/:id
router.get('/canteens/:id', async (req, res, next) => {
  try {
    const id = Number(req.params.id);
    const { rows } = await query(
      `${CANTEEN_SELECT.replace('WHERE c.is_active = true', 'WHERE c.is_active = true AND c.id = $1')}`,
      [id],
    );
    if (!rows[0]) return res.status(404).json({ error: 'canteen not found' });
    res.json({ canteen: canteenView(rows[0], collegeClock()) });
  } catch (err) { next(err); }
});

function foodView(row) {
  return {
    id: row.id,
    canteen_id: row.canteen_id,
    name: row.name,
    description: row.description || '',
    price_paise: row.price_paise,
    category: row.category || 'Other',
    image_url: row.image_url || null,
    is_veg: row.is_veg,
    is_available: row.is_available,
    stock_qty: row.stock_qty,
    rating_avg: null, // ratings table not deployed yet
    rating_count: 0,
    prep_minutes: null,
  };
}

const FOOD_SELECT = `
  SELECT id, canteen_id, name, price_paise, stock_qty, image_url,
         category, is_veg, description, is_available
    FROM menu_items`;

// GET /api/categories?canteenId=1
router.get('/categories', async (req, res, next) => {
  try {
    const canteenId = Number(req.query.canteenId) || 1;
    const { rows } = await query(
      `SELECT category, COUNT(*)::int AS item_count
         FROM menu_items
        WHERE canteen_id = $1 AND is_available = true AND stock_qty > 0
        GROUP BY category ORDER BY category`,
      [canteenId],
    );
    res.json({
      canteenId,
      categories: rows.map((row) => ({ name: row.category, itemCount: row.item_count })),
    });
  } catch (err) { next(err); }
});

// GET /api/foods?canteenId=&category=&q=
router.get('/foods', async (req, res, next) => {
  try {
    const canteenId = Number(req.query.canteenId) || 1;
    const clauses = ['canteen_id = $1', 'is_available = true', 'stock_qty > 0'];
    const params = [canteenId];
    if (req.query.category && String(req.query.category).toLowerCase() !== 'all') {
      params.push(String(req.query.category));
      clauses.push(`category = $${params.length}`);
    }
    if (req.query.q && String(req.query.q).trim()) {
      params.push(`%${String(req.query.q).trim()}%`);
      clauses.push(`(name ILIKE $${params.length} OR description ILIKE $${params.length})`);
    }
    const { rows } = await query(
      `${FOOD_SELECT} WHERE ${clauses.join(' AND ')} ORDER BY id`,
      params,
    );
    res.json({ canteenId, items: rows.map(foodView) });
  } catch (err) { next(err); }
});

// GET /api/foods/:id
router.get('/foods/:id', async (req, res, next) => {
  try {
    const { rows } = await query(`${FOOD_SELECT} WHERE id = $1`, [Number(req.params.id)]);
    if (!rows[0]) return res.status(404).json({ error: 'food not found' });
    res.json({ item: foodView(rows[0]) });
  } catch (err) { next(err); }
});

// POST /api/cart/validate — server-authoritative re-check before checkout.
// The app sends ids + quantities only; prices, availability and canteen come
// from the database. A cart may never mix canteens.
router.post('/cart/validate', authRequired, async (req, res, next) => {
  try {
    const items = (req.body && req.body.items) || [];
    if (!Array.isArray(items) || items.length === 0) {
      return res.status(400).json({ error: 'items required' });
    }
    for (const it of items) {
      if (!Number.isInteger(it.menuItemId) || !Number.isInteger(it.qty) ||
          it.qty < 1 || it.qty > 10) {
        return res.status(400).json({ error: 'each item needs menuItemId (int) and qty (1-10)' });
      }
    }
    const ids = [...new Set(items.map((i) => i.menuItemId))];
    const { rows } = await query(
      `SELECT id, canteen_id, name, price_paise, is_available, stock_qty
         FROM menu_items WHERE id = ANY($1::int[])`,
      [ids],
    );
    const problems = [];
    if (rows.length !== ids.length) problems.push('One or more items no longer exist.');

    const canteenIds = [...new Set(rows.map((r) => r.canteen_id))];
    if (canteenIds.length > 1) problems.push('Cart items belong to different canteens.');
    const canteenId = canteenIds[0] || null;

    const validated = [];
    let totalPaise = 0;
    for (const it of items) {
      const row = rows.find((r) => r.id === it.menuItemId);
      if (!row) continue;
      if (!row.is_available) {
        problems.push(`${row.name} is unavailable.`);
      } else if (Number(row.stock_qty) < it.qty) {
        problems.push(`${row.name} has only ${row.stock_qty} left.`);
      } else {
        const lineTotal = row.price_paise * it.qty;
        totalPaise += lineTotal;
        validated.push({
          menuItemId: row.id,
          name: row.name,
          qty: it.qty,
          pricePaise: row.price_paise,
          lineTotalPaise: lineTotal,
          availability: Number(row.stock_qty) <= 10 ? 'low_stock' : 'available',
        });
      }
    }

    if (problems.length) {
      return res.json({ valid: false, problems, canteenId, items: validated, totalPaise });
    }
    return res.json({ valid: true, problems: [], canteenId, items: validated, totalPaise });
  } catch (err) { next(err); }
});

// GET /api/orders/:id/status — lightweight poll fallback when sockets drop.
router.get('/orders/:id/status', authRequired, async (req, res, next) => {
  try {
    const { rows } = await query(
      `SELECT id, token_no, status, payment_status FROM orders WHERE id = $1 AND user_id = $2`,
      [Number(req.params.id), req.user.sub],
    );
    if (!rows[0]) return res.status(404).json({ error: 'order not found' });
    const row = rows[0];
    res.json({
      orderId: row.id,
      tokenNo: row.token_no,
      status: row.status,
      paymentStatus: row.payment_status,
    });
  } catch (err) { next(err); }
});

// GET /api/notifications — backend-authored inbox for the signed-in student.
router.get('/notifications', authRequired, async (req, res, next) => {
  try {
    const limit = Math.min(Math.max(Number(req.query.limit) || 50, 1), 100);
    const { rows } = await query(
      `SELECT id, type, title, body, is_read, related_order_id, created_at
         FROM notifications WHERE user_id = $1
        ORDER BY created_at DESC LIMIT $2`,
      [req.user.sub, limit],
    );
    const { rows: count } = await query(
      'SELECT COUNT(*)::int AS unread FROM notifications WHERE user_id = $1 AND is_read = false',
      [req.user.sub],
    );
    res.json({ notifications: rows, unreadCount: count[0].unread });
  } catch (err) { next(err); }
});

// PATCH /api/notifications/:id/read — only the owner may mark a notification read.
router.patch('/notifications/:id/read', authRequired, async (req, res, next) => {
  try {
    const { rows } = await query(
      `UPDATE notifications SET is_read = true
        WHERE id = $1 AND user_id = $2
        RETURNING id, type, title, body, is_read, related_order_id, created_at`,
      [Number(req.params.id), req.user.sub],
    );
    if (!rows[0]) return res.status(404).json({ error: 'notification not found' });
    res.json({ notification: rows[0] });
  } catch (err) { next(err); }
});

// GET /api/favorites — persistent favorites of the signed-in student.
router.get('/favorites', authRequired, async (req, res, next) => {
  try {
    const { rows } = await query(
      `SELECT m.id AS food_id, m.name, m.price_paise, m.category, m.is_veg,
              m.image_url, m.is_available, m.stock_qty, f.created_at
         FROM favorites f JOIN menu_items m ON m.id = f.menu_item_id
        WHERE f.user_id = $1 ORDER BY f.created_at DESC`,
      [req.user.sub],
    );
    res.json({ favorites: rows });
  } catch (err) { next(err); }
});

// POST /api/favorites/:foodId
router.post('/favorites/:foodId', authRequired, async (req, res, next) => {
  try {
    const foodId = Number(req.params.foodId);
    const { rows: item } = await query('SELECT id FROM menu_items WHERE id = $1', [foodId]);
    if (!item[0]) return res.status(404).json({ error: 'food not found' });
    await query(
      `INSERT INTO favorites (user_id, menu_item_id) VALUES ($1, $2)
       ON CONFLICT (user_id, menu_item_id) DO NOTHING`,
      [req.user.sub, foodId],
    );
    res.status(201).json({ foodId });
  } catch (err) { next(err); }
});

// DELETE /api/favorites/:foodId
router.delete('/favorites/:foodId', authRequired, async (req, res, next) => {
  try {
    await query('DELETE FROM favorites WHERE user_id = $1 AND menu_item_id = $2', [
      req.user.sub,
      Number(req.params.foodId),
    ]);
    res.json({ ok: true });
  } catch (err) { next(err); }
});

async function loadRatedOrder(orderId, userId) {
  const { rows } = await query(
    `SELECT id, user_id, canteen_id, status, token_no, total_paise
       FROM orders WHERE id = $1`,
    [orderId],
  );
  const order = rows[0];
  if (!order) return { error: 'order not found', status: 404 };
  if (order.user_id !== userId) return { error: 'forbidden', status: 403 };
  if (order.status !== 'COMPLETED') {
    return { error: 'only completed orders can be rated', status: 409 };
  }
  return { order };
}

// POST /api/orders/:id/rating — one rating per order; duplicates rejected.
router.post('/orders/:id/rating', authRequired, async (req, res, next) => {
  try {
    const check = await loadRatedOrder(Number(req.params.id), req.user.sub);
    if (check.error) return res.status(check.status).json({ error: check.error });
    const { stars, review, taste, quality, value } = req.body || {};
    if (!Number.isInteger(stars) || stars < 1 || stars > 5) {
      return res.status(400).json({ error: 'stars must be an integer 1-5' });
    }
    const { rows } = await query(
      `INSERT INTO ratings (order_id, user_id, stars, review, taste, quality, value)
       VALUES ($1, $2, $3, $4, $5, $6, $7)
       ON CONFLICT (order_id, user_id) DO NOTHING
       RETURNING id, order_id, stars, review, taste, quality, value, created_at`,
      [
        check.order.id, req.user.sub, stars,
        typeof review === 'string' ? review.slice(0, 1000) : null,
        taste ?? null, quality ?? null, value ?? null,
      ],
    );
    if (!rows[0]) return res.status(409).json({ error: 'order already rated' });
    res.status(201).json({ rating: rows[0] });
  } catch (err) { next(err); }
});

// GET /api/orders/:id/rating
router.get('/orders/:id/rating', authRequired, async (req, res, next) => {
  try {
    const { rows } = await query(
      'SELECT id, order_id, stars, review, taste, quality, value FROM ratings WHERE order_id = $1 AND user_id = $2',
      [Number(req.params.id), req.user.sub],
    );
    res.json({ rating: rows[0] || null });
  } catch (err) { next(err); }
});

// GET /api/orders/:id/receipt — derived from authoritative order data.
router.get('/orders/:id/receipt', authRequired, async (req, res, next) => {
  try {
    const id = Number(req.params.id);
    const { rows: orders } = await query(
      `SELECT o.id, o.user_id, o.token_no, o.total_paise, o.status, o.payment_status, o.placed_at,
              o.canteen_id, c.name AS canteen_name, u.name AS student_name
         FROM orders o
         JOIN canteens c ON c.id = o.canteen_id
         JOIN users u ON u.id = o.user_id
        WHERE o.id = $1`,
      [id],
    );
    const order = orders[0];
    if (!order) return res.status(404).json({ error: 'order not found' });
    if (order.user_id !== req.user.sub) return res.status(403).json({ error: 'forbidden' });
    const { rows: items } = await query(
      `SELECT oi.menu_item_id, oi.qty, oi.price_paise_snapshot, m.name
         FROM order_items oi JOIN menu_items m ON m.id = oi.menu_item_id
        WHERE oi.order_id = $1 ORDER BY oi.id`,
      [id],
    );
    res.json({
      receipt: {
        orderId: order.id,
        canteenName: order.canteen_name,
        studentName: order.student_name,
        placedAt: order.placed_at,
        tokenNo: order.token_no,
        status: order.status,
        paymentStatus: order.payment_status,
        items,
        totalPaise: order.total_paise,
      },
    });
  } catch (err) { next(err); }
});

module.exports = router;
