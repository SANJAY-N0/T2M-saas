import React, { useEffect, useState } from 'react';
import { motion, AnimatePresence } from 'motion/react';
import {
  LogOut, Plus, Minus, ShoppingBag, Receipt, UtensilsCrossed,
  QrCode, Clock, BadgeCheck, ChefHat, X, Wallet, Coffee, Eye, EyeOff,
} from 'lucide-react';
import { api, setToken, clearToken, getToken } from './api.js';

const rupees = (paise) => `₹${(paise / 100).toFixed(2)}`;

// ─── Splash (old app: emerald logo box + CANTEEN SMART PORTAL) ──────────────
function Splash() {
  return (
    <motion.div
      initial={{ opacity: 0, scale: 0.95 }}
      animate={{ opacity: 1, scale: 1 }}
      exit={{ opacity: 0, scale: 1.05 }}
      transition={{ duration: 0.4, ease: 'easeInOut' }}
      className="splash"
    >
      <div className="splash-logo">
        <Coffee size={40} />
      </div>
      <div className="splash-text">
        <h1>TimeTo<span>Meal</span></h1>
        <p>Canteen Smart Portal</p>
      </div>
    </motion.div>
  );
}

// ─── Login / Register (old app: rounded-[2.5rem] card, emerald brand box) ───
function LoginScreen({ onLoggedIn }) {
  const [mode, setMode] = useState('login');
  const [form, setForm] = useState({ name: '', email: '', phone: '', password: '' });
  const [error, setError] = useState('');
  const [busy, setBusy] = useState(false);
  const [showPw, setShowPw] = useState(false);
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
    <motion.div
      initial={{ opacity: 0, y: 15 }}
      animate={{ opacity: 1, y: 0 }}
      exit={{ opacity: 0, y: -15 }}
      transition={{ duration: 0.4, ease: 'easeOut' }}
      className="auth"
    >
      <div className="auth-brand">
        <div className="auth-logo"><Coffee size={32} /></div>
        <div>
          <div className="brand-name">TimeTo<span>Meal</span></div>
          <div className="brand-tag">Campus Food Ordering</div>
        </div>
      </div>

      <form onSubmit={submit} className="auth-card">
        <div className="form-label">{mode === 'login' ? 'Student login' : 'Student registration'}</div>
        {mode === 'register' && (
          <>
            <div className="field">
              <label>Full Name</label>
              <input placeholder="e.g. Sanjay Kumar" value={form.name} onChange={set('name')} />
            </div>
            <div className="field">
              <label>Phone Number</label>
              <input placeholder="10-digit mobile number" value={form.phone} onChange={set('phone')} />
            </div>
          </>
        )}
        <div className="field">
          <label>Email</label>
          <input placeholder="you@college.edu" type="email" value={form.email} onChange={set('email')} />
        </div>
        <div className="field">
          <label>Password</label>
          <div className="pw-wrap">
            <input placeholder={mode === 'login' ? 'Your password' : 'Minimum 8 characters'}
              type={showPw ? 'text' : 'password'} value={form.password} onChange={set('password')} />
            <button type="button" className="pw-toggle" onClick={() => setShowPw(!showPw)}>
              {showPw ? <EyeOff size={16} /> : <Eye size={16} />}
            </button>
          </div>
        </div>
        {error && <div className="err">{error}</div>}
        <button disabled={busy} className="wide">
          {busy ? 'Please wait…' : mode === 'login' ? 'Login' : 'Create account'}
        </button>
      </form>
      <button className="link" onClick={() => { setMode(mode === 'login' ? 'register' : 'login'); setError(''); }}>
        {mode === 'login' ? 'New student? Create an account' : 'Already registered? Login here'}
      </button>
    </motion.div>
  );
}

// ─── Success / Token screen ─────────────────────────────────────────────────
function PaidScreen({ tokenNo, orderId, onBack, onLogout }) {
  return (
    <motion.div initial={{ opacity: 0 }} animate={{ opacity: 1 }} className="paid">
      <div className="paid-badge">
        <BadgeCheck size={40} strokeWidth={2.2} />
        <span>Payment successful</span>
      </div>
      <p className="paid-hint">Show this token at the counter</p>
      <div className="token">
        <div className="token-no">#{tokenNo}</div>
        <div className="token-meta">order #{orderId}</div>
      </div>
      <div className="paid-steps">
        <span><ChefHat size={16} /> Owner accepts & prepares your food</span>
        <span><QrCode size={16} /> Show the token number, collect your meal</span>
      </div>
      <button className="wide" onClick={onBack}>Order more food</button>
      <button className="link" onClick={onLogout}>Logout</button>
    </motion.div>
  );
}

// ─── My Orders ──────────────────────────────────────────────────────────────
function OrdersScreen() {
  const [orders, setOrders] = useState(null);
  useEffect(() => { api.myOrders().then((d) => setOrders(d.orders)).catch(() => setOrders([])); }, []);

  const statusStyle = { PAID: 's-paid', PLACED: 's-wait', COMPLETED: 's-done', CANCELLED: 's-cancel' };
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
        <motion.div className="order-card" key={o.id}
          initial={{ opacity: 0, y: 10 }} animate={{ opacity: 1, y: 0 }}>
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
        </motion.div>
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
        <div className="brand"><span className="brand-logo"><Coffee size={18} /></span> TimeTo<em>Meal</em></div>
        <div className="top-right">
          <span className="who">{user?.name}</span>
          <button className="iconbtn" onClick={onLogout} title="Logout"><LogOut size={17} /></button>
        </div>
      </header>

      {error && <div className="err">{error}</div>}

      <div className="section-title">Today's Menu · Main Canteen</div>
      <div className="menu-list">
        {items.map((it) => (
          <motion.div className="menu-item" key={it.id}
            initial={{ opacity: 0, y: 8 }} animate={{ opacity: 1, y: 0 }}>
            <div className="mi-img"><Coffee size={24} /></div>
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
              <button className="addbtn" onClick={() => add(it.id)}><Plus size={15} /> Add</button>
            )}
          </motion.div>
        ))}
      </div>

      {cartCount > 0 && (
        <motion.div className="cartbar" initial={{ y: 60 }} animate={{ y: 0 }}>
          <div className="cb-left">
            <ShoppingBag size={20} />
            <div>
              <div className="cb-count">{cartCount} item{cartCount > 1 ? 's' : ''}</div>
              <div className="cb-total">{rupees(cartTotal)}</div>
            </div>
          </div>
          <button onClick={payNow}><Wallet size={16} /> Pay by UPI</button>
        </motion.div>
      )}

      {paying && (
        <div className="overlay">
          <motion.div className="modal" initial={{ y: 50, opacity: 0 }} animate={{ y: 0, opacity: 1 }}>
            <div className="modal-head">
              <span>Order #{paying.orderId} · Token #{paying.tokenNo}</span>
              <button className="iconbtn dark" onClick={() => setPaying(null)}><X size={18} /></button>
            </div>
            <p className="muted">Complete the payment in the secure UPI window</p>
            <div className="modal-amt">{rupees(cartTotal)}</div>
            <button className="wide" onClick={openCashfree}><Wallet size={16} /> Open UPI payment</button>
          </motion.div>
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
  const [stage, setStage] = useState('splash'); // splash → boot → app/login
  const [user, setUser] = useState(null);
  const [returnPaid, setReturnPaid] = useState(null);
  const [tab, setTab] = useState('menu');

  // Splash: 1.6s like the old app, then validate session
  useEffect(() => {
    const t = setTimeout(() => {
      const paidId = new URLSearchParams(window.location.search).get('paid');
      (async () => {
        if (!getToken()) { setStage('login'); return; }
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
          setStage('app');
        } catch { clearToken(); setStage('login'); }
      })();
    }, 1600);
    return () => clearTimeout(t);
  }, []);

  return (
    <AnimatePresence mode="wait">
      {stage === 'splash' && <Splash key="splash" />}
      {stage === 'login' && <LoginScreen key="login" onLoggedIn={(u) => { setUser(u); setStage('app'); }} />}
      {stage === 'app' && (
        <motion.div key="app" initial={{ opacity: 0 }} animate={{ opacity: 1 }} className="shell">
          {returnPaid ? (
            <PaidScreen tokenNo={returnPaid.tokenNo} orderId={returnPaid.orderId}
              onBack={() => setReturnPaid(null)}
              onLogout={() => { clearToken(); setUser(null); setStage('login'); }} />
          ) : (
            <>
              <div style={{ display: tab === 'menu' ? 'block' : 'none' }}>
                <MenuScreen user={user}
                  onLogout={() => { clearToken(); setUser(null); setStage('login'); }}
                  goOrders={() => setTab('orders')} />
              </div>
              <div style={{ display: tab === 'orders' ? 'block' : 'none' }}>
                <header className="topbar">
                  <div className="brand"><span className="brand-logo"><Coffee size={18} /></span> My <em>Orders</em></div>
                </header>
                <OrdersScreen />
                <nav className="bottomnav">
                  <button className="navbtn" onClick={() => setTab('menu')}><UtensilsCrossed size={20} /> Menu</button>
                  <button className="navbtn active"><Receipt size={20} /> Orders</button>
                </nav>
              </div>
            </>
          )}
        </motion.div>
      )}
    </AnimatePresence>
  );
}
