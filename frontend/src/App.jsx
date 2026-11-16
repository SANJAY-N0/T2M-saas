import React, { useEffect, useState } from 'react';
import { api, setToken, clearToken, getToken } from './api.js';

// ─── Screens ────────────────────────────────────────────────────────────────
function LoginScreen({ onLoggedIn }) {
  const [mode, setMode] = useState('login'); // login | register
  const [form, setForm] = useState({ name: '', email: '', phone: '', password: '' });
  const [error, setError] = useState('');
  const [busy, setBusy] = useState(false);

  const set = (k) => (e) => setForm({ ...form, [k]: e.target.value });

  async function submit(e) {
    e.preventDefault();
    setError('');
    setBusy(true);
    try {
      const data =
        mode === 'login'
          ? await api.login({ email: form.email, password: form.password })
          : await api.register(form);
      setToken(data.token);
      onLoggedIn(data.user);
    } catch (err) {
      setError(err.message);
    } finally {
      setBusy(false);
    }
  }

  return (
    <div className="auth">
      <h1>🍱 Time To Meal</h1>
      <p className="sub">Campus canteen — pay by UPI, skip the queue</p>
      <form onSubmit={submit}>
        {mode === 'register' && (
          <>
            <input placeholder="Full name" value={form.name} onChange={set('name')} />
            <input placeholder="Phone (10 digits)" value={form.phone} onChange={set('phone')} />
          </>
        )}
        <input placeholder="Email" type="email" value={form.email} onChange={set('email')} />
        <input placeholder="Password (min 8 chars)" type="password" value={form.password} onChange={set('password')} />
        {error && <div className="err">{error}</div>}
        <button disabled={busy}>{busy ? '…' : mode === 'login' ? 'Login' : 'Create account'}</button>
      </form>
      <button className="link" onClick={() => { setMode(mode === 'login' ? 'register' : 'login'); setError(''); }}>
        {mode === 'login' ? 'New student? Register here' : 'Have an account? Login'}
      </button>
    </div>
  );
}

function MenuScreen({ onLogout }) {
  const [items, setItems] = useState([]);
  const [cart, setCart] = useState({}); // menuItemId → qty
  const [me, setMe] = useState(null);
  const [error, setError] = useState('');
  const [paying, setPaying] = useState(null); // {orderId, sessionId, tokenNo}
  const [paid, setPaid] = useState(null); // {orderId, tokenNo}

  useEffect(() => {
    api.me().then((d) => setMe(d.user)).catch(() => { clearToken(); location.reload(); });
    api.menu(1).then((d) => setItems(d.items)).catch((e) => setError(e.message));
  }, []);

  const rupees = (paise) => `₹${(paise / 100).toFixed(2)}`;
  const cartCount = Object.values(cart).reduce((a, b) => a + b, 0);
  const cartTotalPaise = items.reduce((sum, it) => sum + (cart[it.id] || 0) * it.price_paise, 0);

  function addToCart(id) {
    setCart({ ...cart, [id]: (cart[id] || 0) + 1 });
  }
  function removeFromCart(id) {
    const q = (cart[id] || 0) - 1;
    const next = { ...cart };
    if (q <= 0) delete next[id]; else next[id] = q;
    setCart(next);
  }

  async function payNow() {
    setError('');
    try {
      const items = Object.entries(cart).map(([id, qty]) => ({ menuItemId: Number(id), qty }));
      const { order } = await api.createOrder(items);
      const pay = await api.createPayment(order.id);
      setPaying({ orderId: order.id, sessionId: pay.paymentSessionId, tokenNo: order.token_no });
    } catch (err) {
      setError(err.message);
    }
  }

  // Opens the REAL Cashfree UPI checkout modal (sandbox)
  function openCashfree() {
    if (!window.Cashfree) { setError('Cashfree SDK not loaded'); return; }
    const cashfree = window.Cashfree({ mode: 'sandbox' });
    cashfree.checkout({
      paymentSessionId: paying.sessionId,
      redirectTarget: '_modal',
    }).then(async (result) => {
      // Poll our status endpoint (it re-verifies with Cashfree server-side)
      for (let i = 0; i < 6; i++) {
        const s = await api.paymentStatus(paying.orderId);
        if (s.paymentStatus === 'PAID') {
          setPaid({ orderId: paying.orderId, tokenNo: paying.tokenNo });
          setPaying(null);
          setCart({});
          return;
        }
        await new Promise((r) => setTimeout(r, 1500));
      }
      setError('Payment still pending — check My Orders in a minute.');
      setPaying(null);
    }).catch((e) => {
      setError('Payment window closed or failed.');
      setPaying(null);
    });
  }

  if (paid) {
    return (
      <div className="paid">
        <h1>✅ Payment successful!</h1>
        <p>Show this token at the counter</p>
        <div className="token">#{paid.tokenNo}</div>
        <button onClick={() => setPaid(null)}>Back to menu</button>
        <button className="link" onClick={onLogout}>Logout</button>
      </div>
    );
  }

  return (
    <div className="app">
      <header>
        <span>🍱 Time To Meal</span>
        <span className="who">{me ? me.name : ''}</span>
        <button className="link" onClick={onLogout}>logout</button>
      </header>

      {error && <div className="err">{error}</div>}

      <div className="grid">
        {items.map((it) => (
          <div className="card" key={it.id}>
            <div className="emoji">🍽️</div>
            <div className="name">{it.name}</div>
            <div className="price">{rupees(it.price_paise)}</div>
            <div className="stock">{it.stock_qty} left</div>
            <button onClick={() => addToCart(it.id)}>Add +</button>
            {cart[it.id] > 0 && (
              <button className="mini" onClick={() => removeFromCart(it.id)}>− remove</button>
            )}
          </div>
        ))}
      </div>

      {cartCount > 0 && (
        <div className="cartbar">
          <span>{cartCount} item(s) · {rupees(cartTotalPaise)}</span>
          <button onClick={payNow}>Pay by UPI →</button>
        </div>
      )}

      {paying && (
        <div className="overlay">
          <div className="modal">
            <h3>Order #{paying.orderId} · token #{paying.tokenNo}</h3>
            <p>Complete the payment in the UPI window</p>
            <button onClick={openCashfree}>Open UPI payment</button>
            <button className="link" onClick={() => setPaying(null)}>Cancel</button>
          </div>
        </div>
      )}
    </div>
  );
}

export default function App() {
  const [user, setUser] = useState(getToken() ? 'checking' : null);
  const [returnPaid, setReturnPaid] = useState(null); // {orderId, tokenNo} from Cashfree redirect

  // Boot: validate the saved token, and handle the ?paid=N return_url that
  // Cashfree redirects to after a completed payment.
  useEffect(() => {
    const paidId = new URLSearchParams(window.location.search).get('paid');
    (async () => {
      if (!getToken()) { setUser(null); return; }
      try {
        const { user: me } = await api.me();
        setUser(me);
        if (paidId) {
          try {
            const { order } = await api.getOrder(paidId);
            if (order.payment_status === 'PAID') {
              setReturnPaid({ orderId: Number(paidId), tokenNo: order.token_no });
            }
          } catch { /* order not found — just show the app */ }
          // clean the URL so refresh doesn't re-trigger it
          window.history.replaceState({}, '', '/orders');
        }
      } catch {
        clearToken();
        setUser(null);
      }
    })();
  }, []);

  if (returnPaid) {
    return (
      <div className="paid">
        <h1>✅ Payment successful!</h1>
        <p>Show this token at the counter</p>
        <div className="token">#{returnPaid.tokenNo}</div>
        <button onClick={() => setReturnPaid(null)}>Back to menu</button>
        <button className="link" onClick={() => { clearToken(); setUser(null); }}>Logout</button>
      </div>
    );
  }
  if (!user) return <LoginScreen onLoggedIn={setUser} />;
  if (user === 'checking') return <div className="auth">loading…</div>;
  return <MenuScreen onLogout={() => { clearToken(); setUser(null); }} />;
}
