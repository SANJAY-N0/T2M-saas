// Writes student notifications from authoritative backend events and pushes
// them into the student's Socket.io room. No client can create these.
const { query } = require('./db');

const MESSAGES = {
  ACCEPTED: {
    type: 'order_accepted',
    title: 'Order accepted',
    body: 'The canteen has accepted your order.',
  },
  PREPARING: {
    type: 'preparing',
    title: 'Food is being prepared',
    body: 'Your order is currently being prepared.',
  },
  READY: {
    type: 'ready',
    title: 'Ready for pickup',
    body: (token) => `Your order ${token} is ready for pickup.`,
  },
  COMPLETED: {
    type: 'completed',
    title: 'Order completed',
    body: 'Your order has been completed. Enjoy your meal!',
  },
};

async function notifyStatusChange(io, order, status) {
  const message = MESSAGES[status];
  if (!message) return null;
  const body = typeof message.body === 'function'
    ? message.body(`A${String(order.token_no).padStart(2, '0')}`)
    : message.body;
  const { rows } = await query(
    `INSERT INTO notifications (user_id, type, title, body, related_order_id)
     VALUES ($1, $2, $3, $4, $5)
     RETURNING id, user_id, type, title, body, is_read, related_order_id, created_at`,
    [order.user_id, message.type, message.title, body, order.id],
  );
  const notification = rows[0];
  if (io) {
    io.to(`user:${order.user_id}`).emit('order:status', {
      id: order.id,
      token_no: order.token_no,
      status,
      payment_status: order.payment_status,
    });
    io.to(`user:${order.user_id}`).emit('notification', notification);
  }
  return notification;
}

module.exports = { notifyStatusChange };
