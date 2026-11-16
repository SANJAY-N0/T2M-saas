// Tiny API helper: all frontend → backend calls go through here (Pattern 1).
const TOKEN_KEY = 'ttm_token';

export function getToken() {
  return localStorage.getItem(TOKEN_KEY);
}
export function setToken(t) {
  localStorage.setItem(TOKEN_KEY, t);
}
export function clearToken() {
  localStorage.removeItem(TOKEN_KEY);
}

async function call(path, { method = 'GET', body } = {}) {
  const headers = { 'Content-Type': 'application/json' };
  const token = getToken();
  if (token) headers.Authorization = `Bearer ${token}`;
  const res = await fetch(path, {
    method,
    headers,
    body: body ? JSON.stringify(body) : undefined,
  });
  const data = await res.json().catch(() => ({}));
  if (!res.ok) throw new Error(data.error || `HTTP ${res.status}`);
  return data;
}

export const api = {
  register: (b) => call('/api/auth/register', { method: 'POST', body: b }),
  login: (b) => call('/api/auth/login', { method: 'POST', body: b }),
  me: () => call('/api/auth/me'),
  menu: (canteenId = 1) => call(`/api/menu/${canteenId}`),
  createOrder: (items) => call('/api/orders', { method: 'POST', body: { items } }),
  myOrders: () => call('/api/orders'),
  getOrder: (id) => call(`/api/orders/${id}`),
  createPayment: (orderId) => call('/api/payments/create', { method: 'POST', body: { orderId } }),
  paymentStatus: (orderId) => call(`/api/payments/status/${orderId}`),
};
