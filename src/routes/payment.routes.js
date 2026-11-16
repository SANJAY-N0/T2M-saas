// Payment routes — Cashfree pay-per-order (no-wallet design).
// Golden rule: NEVER trust the redirect. Only the webhook, with a verified
// signature, marks an order PAID.
const express = require('express');
const crypto = require('crypto');
const { query } = require('../db');
const { authRequired } = require('../auth');

const router = express.Router();

const CF_BASE = process.env.CASHFREE_API_URL;
const CF_APP_ID = process.env.CASHFREE_APP_ID;
const CF_SECRET = process.env.CASHFREE_SECRET_KEY;
const CF_API_VERSION = process.env.CASHFREE_API_VERSION || '2023-09-01';

function cfHeaders() {
  return {
    'x-client-id': CF_APP_ID,
    'x-client-secret': CF_SECRET,
    'x-api-version': CF_API_VERSION,
    'Content-Type': 'application/json',
  };
}

// POST /api/payments/create  { orderId }  (student)
// Creates a Cashfree order + returns the payment session for the Checkout SDK.
router.post('/create', authRequired, async (req, res, next) => {
  try {
    const orderId = Number(req.body && req.body.orderId);
    if (!Number.isInteger(orderId)) return res.status(400).json({ error: 'orderId required' });

    const { rows } = await query(
      `SELECT o.id, o.total_paise, o.payment_status, o.cashfree_order_id, o.user_id,
              u.name AS customer_name, u.email AS customer_email, u.phone AS customer_phone
         FROM orders o JOIN users u ON u.id = o.user_id
        WHERE o.id = $1`,
      [orderId]
    );
    const order = rows[0];
    if (!order) return res.status(404).json({ error: 'order not found' });
    if (order.user_id !== req.user.sub) return res.status(403).json({ error: 'forbidden' });
    if (order.payment_status !== 'PENDING') {
      return res.status(409).json({ error: `order already ${order.payment_status}` });
    }
    if (order.cashfree_order_id) {
      return res.status(409).json({ error: 'payment already initiated for this order' });
    }

    const cfOrderId = `ttm-${orderId}-${crypto.randomBytes(4).toString('hex')}`;
    // Cashfree takes rupees; we store paise. Integer divide, never float math.
    const amountRupees = order.total_paise / 100;

    const cfRes = await fetch(`${CF_BASE}/orders`, {
      method: 'POST',
      headers: cfHeaders(),
      body: JSON.stringify({
        order_id: cfOrderId,
        order_amount: amountRupees,
        order_currency: 'INR',
        customer_details: {
          customer_id: `u${order.user_id}`,
          customer_email: order.customer_email,
          customer_phone: String(order.customer_phone),
          customer_name: order.customer_name,
        },
        order_note: `TTM order #${orderId}`,
        order_meta: {
          // Where Cashfree redirects the student's browser after payment.
          return_url: `${process.env.CLIENT_ORIGIN}/orders?paid=${orderId}`,
        },
      }),
    });
    const cfBody = await cfRes.json();
    if (!cfRes.ok) {
      console.error('[payments] Cashfree create-order failed:', cfBody);
      return res.status(502).json({ error: 'payment gateway error', detail: cfBody.message || 'unknown' });
    }

    await query('UPDATE orders SET cashfree_order_id = $1 WHERE id = $2', [cfOrderId, orderId]);
    await query(
      `INSERT INTO payments (order_id, cf_order_id, amount_paise, status)
       VALUES ($1, $2, $3, 'pending')`,
      [orderId, cfOrderId, order.total_paise]
    );

    res.status(201).json({
      orderId,
      cfOrderId,
      paymentSessionId: cfBody.payment_session_id,
      amountRupees,
    });
  } catch (err) {
    next(err);
  }
});

// POST /api/payments/webhook  (public — Cashfree servers only, signature-verified)
// Signature: base64( HMAC-SHA256(timestamp + rawBody, clientSecret) )
router.post('/webhook', async (req, res) => {
  const timestamp = req.get('x-webhook-timestamp') || '';
  const signature = req.get('x-webhook-signature') || '';
  const rawBody = req.rawBody || '';

  if (!timestamp || !signature || !rawBody) {
    return res.status(400).json({ error: 'missing webhook headers/body' });
  }

  const expected = crypto
    .createHmac('sha256', CF_SECRET)
    .update(`${timestamp}${rawBody}`)
    .digest('base64');
  const ok =
    signature.length === expected.length &&
    crypto.timingSafeEqual(Buffer.from(signature), Buffer.from(expected));
  if (!ok) {
    console.error('[webhook] INVALID signature — rejected');
    return res.status(401).json({ error: 'invalid signature' });
  }

  let event;
  try {
    event = JSON.parse(rawBody);
  } catch {
    return res.status(400).json({ error: 'invalid json' });
  }

  // Event shapes (PG v2): { type, data: { order: {order_id}, payment: {...} } }
  const type = event.type || '';
  const cfOrderId = event.data && event.data.order && event.data.order.order_id;
  const payment = (event.data && event.data.payment) || {};

  if (!cfOrderId) {
    console.error('[webhook] event without order id:', type);
    return res.status(200).json({ ok: true, ignored: 'no order id' });
  }

  const { rows } = await query('SELECT id, payment_status, canteen_id FROM orders WHERE cashfree_order_id = $1', [cfOrderId]);
  const order = rows[0];
  if (!order) {
    // Unknown order — acknowledge so Cashfree stops retrying, but log loudly.
    console.error('[webhook] payment for UNKNOWN cf order:', cfOrderId);
    return res.status(200).json({ ok: true, ignored: 'unknown order' });
  }

  // Record the payment attempt (audit trail keeps every raw webhook)
  await query(
    `UPDATE payments
        SET cf_payment_id = COALESCE($1, cf_payment_id),
            method = COALESCE($2, method),
            status = $3,
            raw_webhook = $4
      WHERE cf_order_id = $5`,
    [
      payment.payment_id ? String(payment.payment_id) : null,
      payment.payment_method || null,
      type === 'PAYMENT_SUCCESS_WEBHOOK' ? 'success'
        : type === 'PAYMENT_FAILED_WEBHOOK' ? 'failed'
        : type === 'PAYMENT_USER_DROPPED_WEBHOOK' ? 'failed'
        : 'pending',
      event,
      cfOrderId,
    ]
  );

  // Idempotent PAID transition: a repeated success webhook must not re-emit.
  if (type === 'PAYMENT_SUCCESS_WEBHOOK' && order.payment_status !== 'PAID') {
    await query(`UPDATE orders SET payment_status = 'PAID' WHERE id = $1`, [order.id]);
    const io = req.app.get('io');
    io.to(`canteen:${order.canteen_id}`).emit('order:paid', { orderId: order.id });
    console.log(`[webhook] order ${order.id} → PAID`);
  } else if (type.startsWith('PAYMENT_') && type !== 'PAYMENT_SUCCESS_WEBHOOK') {
    console.log(`[webhook] order ${order.id} event ${type} (status stays ${order.payment_status})`);
  }

  res.status(200).json({ ok: true });
});

// GET /api/payments/status/:orderId  (student polls while paying)
// Backup verification path: webhooks can't reach localhost during dev, so the
// poll also asks Cashfree's own API (server-to-server, with our secret key).
// Still never trusts the browser — only Cashfree's authenticated answer.
router.get('/status/:orderId', authRequired, async (req, res, next) => {
  try {
    const { rows } = await query(
      'SELECT id, payment_status, cashfree_order_id FROM orders WHERE id = $1',
      [req.params.orderId]
    );
    if (!rows[0]) return res.status(404).json({ error: 'order not found' });
    const order = rows[0];

    if (order.payment_status === 'PENDING' && order.cashfree_order_id) {
      try {
        const cfRes = await fetch(`${CF_BASE}/orders/${order.cashfree_order_id}`, {
          headers: cfHeaders(),
        });
        if (cfRes.ok) {
          const cf = await cfRes.json();
          if (cf.order_status === 'PAID') {
            await query(`UPDATE orders SET payment_status = 'PAID' WHERE id = $1`, [order.id]);
            await query(
              `UPDATE payments SET status = 'success' WHERE cf_order_id = $1`,
              [order.cashfree_order_id]
            );
            order.payment_status = 'PAID';
            const io = req.app.get('io');
            io.to(`canteen:1`).emit('order:paid', { orderId: order.id });
          }
        }
      } catch (e) {
        console.error('[payments] CF status check failed:', e.message);
      }
    }

    res.json({ orderId: order.id, paymentStatus: order.payment_status });
  } catch (err) {
    next(err);
  }
});

module.exports = router;
