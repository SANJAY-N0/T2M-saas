import React, { useEffect, useState } from 'react';
import {
  LogOut, Plus, Minus, ShoppingBag, Receipt, UtensilsCrossed,
  QrCode, Clock, BadgeCheck, ChefHat, X, Wallet,
} from 'lucide-react';
import { api, setToken, clearToken, getToken } from './api.js';

const rupees = (paise) => `₹${(paise / 100).toFixed(2)}`;

// ─── Login / Register ───────────────────────────────────────────────────────
function LoginScreen({ onLoggedIn }) {
  const [mode, setMode] = useState('login');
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
      <div className="auth-hero">
        <div className="auth-logo">🍱</div>
        <h1>Time To Meal</h1>
        <p>Skip the queue. Pay by UPI. Grab your meal.</p>
      </div>
      <form onSubmit={submit} className="auth-card">
        {mode === 'register' && (
          <>
            <input placeholder="Full name" value={form.name} onChange={set('name')} />
            <input placeholder="Phone (10 digits)" value={form.phone} onChange={set('phone')} />
          </>
        )}
        <input placeholder="Email" type="email" value={form.email} onChange={set('email')} />
        <input placeholder="Password (min 8 chars)" type="password" value={form.password} onChange={set('password')} />
        {error && <div className="err">{error}</div>}
        <button disabled={busy}>{busy ? 'Please wait…' : mode === 'login' ? 'Login' : 'Create account'}</button>
      </form>
      <button className="link" onClick={() => { setMode(mode === 'login' ? 'register' : 'login'); setError(''); }}>
        {mode === 'login' ? 'New student? Create an account' : 'Have an account? Login'}
      </button>
    </div>
  );
}

// ─── Success / Token screen ─────────────────────────────────────────────────
function PaidScreen({ tokenNo, orderId, onBack, onLogout }) {
  return (
    <div className="paid">
      <div className="paid-badge">
        <BadgeCheck size={44} strokeWidth={2.2} />
        <span>Payment successful</span>
      </div>
      <p className="paid-hint">Show this token at the counter</p>
      <div className="token">
        <div className="token-no">#{tokenNo}</div>
        <div className="token-meta">order #{orderId}</div>
      </div>
      <div className="paid-steps">
        <span><ChefHat size={16} /> Owner accepts & prepares</span>
        <span><QrCode size={16} /> Show token, collect meal</span>
      </div>
      <button className="wide" onClick={onBack}>Order more food</button>
      <button className="link" onClick={onLogout}>Logout</button>
    </div>
  );
}

// ─── My Orders ──────────────────────────────────────────────────────────────
function OrdersScreen() {
  const [orders, setOrders] = useState(null);
  useEffect(() => { api.myOrders().then((d) => setOrders(d.orders)).catch(() => setOrders([])); }, []);

  const statusStyle = {
    PAID: 's-paid', PLACED: 's-wait', COMPLETED: 's-done', CANCELLED: 's-cancel',
  };
  const payLabel = { PAID: 'Paid', PENDING: 'Payment pending', FAILED: 'Failed', REFUNDED: 'Refunded' };

  return (
    <div className="orders">
      {!orders && <div className="muted center">loading…</div>}
      {orders && orders.length === 0 && (
        <div className="empty">
          <Receipt size={40} />
          <p>No orders yet</p>
          <span>Your token numbers will appear here.</span>
        </div>
      )}
      {orders && orders.map((o) => (
        <div className="order-card" key={o.id}>
          <div className="oc-top">
            <div className={`token-chip ${o.payment_status === 'PAID' ? 'chip-on' : ''}`}>#{o.token_no}</div>
            <div>
              <div className="oc-amt">{rupees(o.total_paise)}</div>
              <div className="oc-date"><Clock size={12} /> {new Date(o.placed_at).toLocaleString()}</div>
            </div>
          </div>
          <div className="oc-bottom">
            <span className={`pill ${statusStyle[o.status] || 's-wait'}`}>{o.status}</span>
            <span className={`pill ${o.payment_status === 'PAID' ? 's-paid' : 's-wait'}`}>{payLabel[o.payment_status]}</span>
          </div>
        </div>
      ))}
    </div>
  );
}

// ─── Menu + Cart ────────────────────────────────────────────────────────────
function MenuScreen({ user, onLogout, goOrders }) {
  const [items, setItems] = useState([]);
  const [cart, setCart] = useState({});
  const [error, setError] = useState('');
  const [paying, setPaying] = useState(null);
  const [paid, setPaid] = useState(null);

  useEffect(() => {
    api.me().catch(() => { clearToken(); location.href = '/'; });
    api.menu(1).then((d) => setItems(d.items)).catch((e) => setError(e.message));
  }, []);

  const cartCount = Object.values(cart).reduce((a, b) => a + b, 0);
  const cartTotal = items.reduce((sum, it) => sum + (cart[it.id] || 0) * it.price_paise, 0);
  const add = (id) => setCart({ ...cart, [id]: (cart[id] || 0) + 1 });
  const remove = (id) => {
    const next = { ...cart }; const q = (next[id] || 0) - 1;
    if (q <= 0) delete next[id]; else next[id] = q;
    setCart(next);
  };

  async function payNow() {
    setError('');
    try {
      const list = Object.entries(cart).map(([id, qty]) => ({ menuItemId: Number(id), qty }));
      const { order } = await api.createOrder(list);
      const pay = await api.createPayment(order.id);
      setPaying({ orderId: order.id, sessionId: pay.paymentSessionId, tokenNo: order.token_no });
    } catch (err) { setError(err.message); }
  }

  function openCashfree() {
    if (!window.Cashfree) { setError('Cashfree SDK not loaded'); return; }
    const cashfree = window.Cashfree({ mode: 'sandbox' });
    cashfree.checkout({ paymentSessionId: paying.sessionId, redirectTarget: '_modal' })
      .then(async () => {
        for (let i = 0; i < 6; i++) {
          const s = await api.paymentStatus(paying.orderId);
          if (s.paymentStatus === 'PAID') {
            setPaid({ orderId: paying.orderId, tokenNo: paying.tokenNo });
            setPaying(null); setCart({});
            return;
          }
          await new Promise((r) => setTimeout(r, 1500));
        }
        setError('Payment still pending — check My Orders in a minute.');
        setPaying(null);
      })
      .catch(() => { setError('Payment window closed or failed.'); setPaying(null); });
  }

  return (
    <div className="app">
      <header className="topbar">
        <div className="brand"><span className="brand-logo">🍱</span> Time To Meal</div>
        <div className="top-right">
          <span className="who">{user?.name}</span>
          <button className="iconbtn" onClick={onLogout} title="Logout"><LogOut size={18} /></button>
        </div>
      </header>

      {error && <div className="err">{error}</div>}

      <div className="section-title">Today's menu · Main Canteen</div>
      <div className="menu-list">
        {items.map((it) => (
          <div className="menu-item" key={it.id}>
            <div className="mi-img">🍽️</div>
            <div className="mi-body">
              <div className="mi-name">{it.name}</div>
              <div className="mi-row">
                <span className="mi-price">{rupees(it.price_paise)}</span>
                <span className="mi-stock">{it.stock_qty} left</span>
              </div>
            </div>
            {cart[it.id] ? (
              <div className="stepper">
                <button onClick={() => remove(it.id)}><Minus size={14} /></button>
                <span>{cart[it.id]}</span>
                <button onClick={() => add(it.id)}><Plus size={14} /></button>
              </div>
            ) : (
              <button className="addbtn" onClick={() => add(it.id)}><Plus size={16} /> Add</button>
            )}
          </div>
        ))}
      </div>

      {cartCount > 0 && (
        <div className="cartbar">
          <div className="cb-left">
            <ShoppingBag size={20} />
            <div>
              <div className="cb-count">{cartCount} item{cartCount > 1 ? 's' : ''}</div>
              <div className="cb-total">{rupees(cartTotal)}</div>
            </div>
          </div>
          <button onClick={payNow}><Wallet size={16} /> Pay by UPI</button>
        </div>
      )}

      {paying && (
        <div className="overlay">
          <div className="modal">
            <div className="modal-head">
              <span>Order #{paying.orderId} · Token #{paying.tokenNo}</span>
              <button className="iconbtn dark" onClick={() => setPaying(null)}><X size={18} /></button>
            </div>
            <p className="muted">Complete the payment in the secure UPI window</p>
            <div className="modal-amt">{rupees(cartTotal)}</div>
            <button className="wide" onClick={openCashfree}><Wallet size={16} /> Open UPI payment</button>
          </div>
        </div>
      )}

      <nav className="bottomnav">
        <button className="navbtn active"><UtensilsCrossed size={20} /> Menu</button>
        <button className="navbtn" onClick={goOrders}><Receipt size={20} /> My Orders</button>
      </nav>
    </div>
  );
}

// ─── App root ───────────────────────────────────────────────────────────────
export default function App() {
  const [user, setUser] = useState(getToken() ? 'checking' : null);
  const [returnPaid, setReturnPaid] = useState(null);
  const [tab, setTab] = useState('menu');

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
          } catch { /* ignore */ }
          window.history.replaceState({}, '', '/orders');
        }
      } catch { clearToken(); setUser(null); }
    })();
  }, []);

  if (returnPaid) {
    return <PaidScreen tokenNo={returnPaid.tokenNo} orderId={returnPaid.orderId}
      onBack={() => setReturnPaid(null)} onLogout={() => { clearToken(); setUser(null); }} />;
  }
  if (!user) return <LoginScreen onLoggedIn={setUser} />;
  if (user === 'checking') return <div className="auth"><div className="auth-logo">🍱</div>loading…</div>;

  return (
    <div className="shell">
      <div style={{ display: tab === 'menu' ? 'block' : 'none' }}>
        <MenuScreen user={user} onLogout={() => { clearToken(); setUser(null); }}
          goOrders={() => setTab('orders')} />
      </div>
      <div style={{ display: tab === 'orders' ? 'block' : 'none' }}>
        <header className="topbar">
          <div className="brand"><span className="brand-logo">🍱</span> My Orders</div>
        </header>
        <OrdersScreen />
        <nav className="bottomnav">
          <button className="navbtn" onClick={() => setTab('menu')}><UtensilsCrossed size={20} /> Menu</button>
          <button className="navbtn active"><Receipt size={20} /> My Orders</button>
        </nav>
      </div>
    </div>
  );
}
