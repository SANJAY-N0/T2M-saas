import React, { useEffect, useMemo, useState } from 'react';
import { motion, AnimatePresence } from 'motion/react';
import {
  LogOut, Plus, Minus, ShoppingBag, Receipt, UtensilsCrossed, Home as HomeIcon,
  QrCode, Clock, BadgeCheck, ChefHat, X, Wallet, Coffee, Eye, EyeOff,
  Search as SearchIcon, ChevronRight, ArrowRight, User as UserIcon, Leaf, Flame,
  RotateCcw, MapPin, Clock3,
} from 'lucide-react';
import { api, setToken, clearToken, getToken } from './api.js';
import OwnerApp from './OwnerApp.jsx';

const rupees = (paise) => `₹${(paise / 100).toFixed(2)}`;

const CAT_EMOJI = {
  'Sandwiches': '🥪', 'South Indian': '🥘', 'Beverages': '☕',
  'Main Course': '🍛', 'Snacks': '🍟', 'Desserts': '🍮',
};

// ─── Splash ─────────────────────────────────────────────────────────────────
function Splash() {
  return (
    <motion.div initial={{ opacity: 0, scale: 0.95 }} animate={{ opacity: 1, scale: 1 }}
      exit={{ opacity: 0, scale: 1.05 }} transition={{ duration: 0.4, ease: 'easeInOut' }} className="splash">
      <div className="splash-logo"><Coffee size={40} /></div>
      <div className="splash-text">
        <h1>TimeTo<span>Meal</span></h1>
        <p>Canteen Smart Portal</p>
      </div>
    </motion.div>
  );
}

// ─── Login / Register ───────────────────────────────────────────────────────
function LoginScreen({ onLoggedIn }) {
  const [mode, setMode] = useState('login');
  const [form, setForm] = useState({ name: '', email: '', phone: '', password: '' });
  const [error, setError] = useState('');
  const [busy, setBusy] = useState(false);
  const [showPw, setShowPw] = useState(false);
  const set = (k) => (e) => setForm({ ...form, [k]: e.target.value });

  async function submit(e) {
    e.preventDefault();
    setError(''); setBusy(true);
    try {
      const data = mode === 'login'
        ? await api.login({ email: form.email, password: form.password })
        : await api.register(form);
      setToken(data.token);
      onLoggedIn(data.user);
    } catch (err) { setError(err.message); } finally { setBusy(false); }
  }

  return (
    <motion.div initial={{ opacity: 0, y: 15 }} animate={{ opacity: 1, y: 0 }} exit={{ opacity: 0, y: -15 }}
      transition={{ duration: 0.4, ease: 'easeOut' }} className="auth">
      <div className="auth-brand">
        <div className="auth-logo"><Coffee size={32} /></div>
        <div>
          <div className="brand-name">TimeTo<span>Meal</span></div>
          <div className="brand-tag">Canteen Smart Portal</div>
        </div>
      </div>
      <form onSubmit={submit} className="auth-card">
        <div className="form-label">{mode === 'login' ? 'Student login' : 'Student registration'}</div>
        {mode === 'register' && (
          <>
            <div className="field"><label>Full Name</label>
              <input placeholder="e.g. Sanjay Kumar" value={form.name} onChange={set('name')} /></div>
            <div className="field"><label>Phone Number</label>
              <input placeholder="10-digit mobile number" value={form.phone} onChange={set('phone')} /></div>
          </>
        )}
        <div className="field"><label>Email</label>
          <input placeholder="you@college.edu" type="email" value={form.email} onChange={set('email')} /></div>
        <div className="field"><label>Password</label>
          <div className="pw-wrap">
            <input placeholder={mode === 'login' ? 'Your password' : 'Minimum 8 characters'}
              type={showPw ? 'text' : 'password'} value={form.password} onChange={set('password')} />
            <button type="button" className="pw-toggle" onClick={() => setShowPw(!showPw)}>
              {showPw ? <EyeOff size={16} /> : <Eye size={16} />}
            </button>
          </div></div>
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

// ─── Token success ──────────────────────────────────────────────────────────
function PaidScreen({ tokenNo, orderId, onBack, onLogout }) {
  return (
    <motion.div initial={{ opacity: 0 }} animate={{ opacity: 1 }} className="paid">
      <div className="paid-badge"><BadgeCheck size={40} strokeWidth={2.2} /><span>Payment successful</span></div>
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

// ─── Swipe-to-pay slider (old app signature UX) ─────────────────────────────
function PaySlider({ label, onConfirm, busy }) {
  const [done, setDone] = useState(false);
  useEffect(() => {
    if (!done) return;
    const t = setTimeout(() => { onConfirm(); setDone(false); }, 900);
    return () => clearTimeout(t);
  }, [done]);

  return (
    <button type="button" disabled={busy}
      className={`pay-slider ${done ? 'pay-slider-done' : ''}`}
      onClick={() => !done && setDone(true)}>
      <motion.span className="pay-slider-knob" animate={{ x: done ? 210 : 0 }} transition={{ type: 'spring', stiffness: 300, damping: 25 }}>
        <ArrowRight size={20} />
      </motion.span>
      <span className="pay-slider-label">{done ? 'Processing…' : label}</span>
    </button>
  );
}

// ─── Meal card (2-col grid, old app style) ──────────────────────────────────
function MealCard({ item, qty, onAdd, onRemove }) {
  return (
    <div className="meal-card">
      <div className="mc-img">
        {item.image_url ? <img src={item.image_url} alt={item.name} /> : <span>{CAT_EMOJI[item.category] || '🍽️'}</span>}
        {item.is_veg && <span className="veg-dot" title="Veg"><Leaf size={9} /></span>}
      </div>
      <div className="mc-name">{item.name}</div>
      <div className="mc-foot">
        <span className="mc-price">{rupees(item.price_paise)}</span>
        {qty ? (
          <div className="stepper">
            <button onClick={() => onRemove(item.id)}><Minus size={13} /></button>
            <span>{qty}</span>
            <button onClick={() => onAdd(item.id)}><Plus size={13} /></button>
          </div>
        ) : (
          <button className="mc-add" onClick={() => onAdd(item.id)}><Plus size={14} /></button>
        )}
      </div>
    </div>
  );
}

// ─── Tabs ───────────────────────────────────────────────────────────────────
function HomeTab({ items, cart, add, remove, goSearch, canteenName }) {
  const categories = useMemo(
    () => [...new Set(items.map((i) => i.category).filter(Boolean))], [items]);
  const [cat, setCat] = useState('All');
  const shown = items.filter((i) => cat === 'All' || i.category === cat);

  return (
    <div className="tab-body">
      <motion.div className="banner" initial={{ opacity: 0, y: 10 }} animate={{ opacity: 1, y: 0 }}>
        <div>
          <div className="banner-tag"><Flame size={12} /> Fresh & Hot</div>
          <div className="banner-title">Skip the queue.<br />Pay by UPI.</div>
          <div className="banner-sub"><MapPin size={12} /> {canteenName} · <Clock3 size={12} /> 8:00 AM – 8:00 PM</div>
        </div>
        <div className="banner-emoji">🍛</div>
      </motion.div>

      <div className="chips">
        {['All', ...categories].map((c) => (
          <button key={c} className={`chip ${cat === c ? 'chip-on' : ''}`} onClick={() => setCat(c)}>{c}</button>
        ))}
      </div>

      <div className="section-title">Menu <button className="link" onClick={goSearch}>search <ChevronRight size={13} /></button></div>
      <div className="meal-grid">
        {shown.map((it) => (
          <MealCard key={it.id} item={it} qty={cart[it.id]} onAdd={add} onRemove={remove} />
        ))}
      </div>
    </div>
  );
}

function SearchTab({ items, cart, add, remove }) {
  const [q, setQ] = useState('');
  const shown = items.filter((i) => i.name.toLowerCase().includes(q.toLowerCase())
    || (i.category || '').toLowerCase().includes(q.toLowerCase()));
  return (
    <div className="tab-body">
      <div className="search-box">
        <SearchIcon size={17} />
        <input autoFocus placeholder="Search dosa, chai, sandwich…" value={q} onChange={(e) => setQ(e.target.value)} />
      </div>
      <div className="search-list">
        {shown.map((it) => (
          <div className="search-row" key={it.id}>
            <div className="sr-img">{CAT_EMOJI[it.category] || '🍽️'}<span className="sr-cat">{it.category}</span></div>
            <div className="sr-body">
              <div className="sr-name">{it.name} {it.is_veg && <Leaf size={10} className="veg-ic" />}</div>
              <div className="sr-price">{rupees(it.price_paise)} · {it.stock_qty} left</div>
            </div>
            {cart[it.id] ? (
              <div className="stepper">
                <button onClick={() => remove(it.id)}><Minus size={13} /></button>
                <span>{cart[it.id]}</span>
                <button onClick={() => add(it.id)}><Plus size={13} /></button>
              </div>
            ) : (
              <button className="addbtn" onClick={() => add(it.id)}><Plus size={14} /> Add</button>
            )}
          </div>
        ))}
        {q && shown.length === 0 && <div className="empty"><SearchIcon size={36} /><p>Nothing found</p><span>Try "dosa" or "chai"</span></div>}
      </div>
    </div>
  );
}

function CartTab({ items, cart, add, remove, user, onPaid, setError }) {
  const lines = items.filter((i) => cart[i.id]);
  const total = lines.reduce((s, i) => s + i.price_paise * cart[i.id], 0);
  const [busy, setBusy] = useState(false);
  const [paying, setPaying] = useState(null);

  async function proceed() {
    setBusy(true); setError('');
    try {
      const list = lines.map((i) => ({ menuItemId: i.id, qty: cart[i.id] }));
      const { order } = await api.createOrder(list);
      const pay = await api.createPayment(order.id);
      setPaying({ orderId: order.id, sessionId: pay.paymentSessionId, tokenNo: order.token_no, total });
    } catch (err) { setError(err.message); } finally { setBusy(false); }
  }

  function openCashfree() {
    if (!window.Cashfree) { setError('Cashfree SDK not loaded'); return; }
    const cashfree = window.Cashfree({ mode: 'sandbox' });
    cashfree.checkout({ paymentSessionId: paying.sessionId, redirectTarget: '_modal' })
      .then(async () => {
        for (let i = 0; i < 6; i++) {
          const s = await api.paymentStatus(paying.orderId);
          if (s.paymentStatus === 'PAID') { onPaid({ orderId: paying.orderId, tokenNo: paying.tokenNo }); return; }
          await new Promise((r) => setTimeout(r, 1500));
        }
        setError('Payment still pending — check My Orders in a minute.');
        setPaying(null);
      })
      .catch(() => { setError('Payment window closed or failed.'); setPaying(null); });
  }

  return (
    <div className="tab-body cart-tab">
      <div className="section-title big">Your Basket</div>
      {lines.length === 0 ? (
        <div className="empty"><ShoppingBag size={40} /><p>Cart is empty</p><span>Add something tasty from the menu.</span></div>
      ) : (
        <>
          <div className="cart-lines">
            {lines.map((i) => (
              <div className="cart-line" key={i.id}>
                <div className="cl-img">{CAT_EMOJI[i.category] || '🍽️'}</div>
                <div className="cl-body">
                  <div className="cl-name">{i.name}</div>
                  <div className="cl-price">{rupees(i.price_paise)} × {cart[i.id]}</div>
                </div>
                <div className="stepper">
                  <button onClick={() => remove(i.id)}><Minus size={13} /></button>
                  <span>{cart[i.id]}</span>
                  <button onClick={() => add(i.id)}><Plus size={13} /></button>
                </div>
              </div>
            ))}
          </div>

          <div className="bill">
            <div className="form-label">Bill details</div>
            <div className="bill-row"><span>Item total</span><b>{rupees(total)}</b></div>
            <div className="bill-row"><span>Service fee</span><b>₹0.00</b></div>
            <div className="bill-row total"><span>To Pay</span><b>{rupees(total)}</b></div>
          </div>

          <div className="pay-note">
            <Wallet size={14} /> Pay directly by UPI — no wallet needed
          </div>
          <PaySlider label="Swipe or Tap to Proceed" onConfirm={proceed} busy={busy} />
        </>
      )}

      {paying && (
        <div className="overlay">
          <motion.div className="modal" initial={{ y: 50, opacity: 0 }} animate={{ y: 0, opacity: 1 }}>
            <div className="modal-head">
              <span>Order #{paying.orderId} · Token #{paying.tokenNo}</span>
              <button className="iconbtn dark" onClick={() => setPaying(null)}><X size={18} /></button>
            </div>
            <p className="muted">Complete the payment in the secure UPI window</p>
            <div className="modal-amt">{rupees(paying.total)}</div>
            <button className="wide" onClick={openCashfree}><Wallet size={16} /> Open UPI payment</button>
          </motion.div>
        </div>
      )}
    </div>
  );
}

function OrdersTab({ cart, add, goToTab }) {
  const [orders, setOrders] = useState(null);
  const [openId, setOpenId] = useState(null);
  const [detail, setDetail] = useState(null);
  useEffect(() => { api.myOrders().then((d) => setOrders(d.orders)).catch(() => setOrders([])); }, []);

  const statusStyle = { PAID: 's-paid', PLACED: 's-wait', COMPLETED: 's-done', CANCELLED: 's-cancel' };
  const payLabel = { PAID: 'Paid', PENDING: 'Payment pending', FAILED: 'Failed', REFUNDED: 'Refunded' };

  async function toggle(id) {
    if (openId === id) { setOpenId(null); setDetail(null); return; }
    setOpenId(id); setDetail(null);
    try { setDetail(await api.getOrder(id)); } catch { setDetail(null); }
  }

  async function reorder(o) {
    try {
      const { items } = await api.getOrder(o.id);
      for (const it of items) add(it.menu_item_id, it.qty);
      goToTab('cart');
    } catch { /* ignore */ }
  }

  return (
    <div className="tab-body orders">
      <div className="section-title big">My Orders</div>
      {!orders && <div className="muted center">loading…</div>}
      {orders && orders.length === 0 && (
        <div className="empty"><Receipt size={40} /><p>No orders yet</p><span>Your token numbers appear here.</span></div>
      )}
      {orders && orders.map((o) => (
        <motion.div className="order-card" key={o.id} initial={{ opacity: 0, y: 10 }} animate={{ opacity: 1, y: 0 }}>
          <div className="oc-top" onClick={() => toggle(o.id)}>
            <div className={`token-chip ${o.payment_status === 'PAID' ? 'chip-on' : ''}`}>#{o.token_no}</div>
            <div style={{ flex: 1 }}>
              <div className="oc-amt">{rupees(o.total_paise)}</div>
              <div className="oc-date"><Clock size={12} /> {new Date(o.placed_at).toLocaleString()}</div>
            </div>
            <ChevronRight size={18} className={openId === o.id ? 'rot' : ''} />
          </div>
          {openId === o.id && detail && (
            <div className="oc-detail">
              {detail.items.map((it, idx) => (
                <div className="od-line" key={idx}><span>{it.qty} × {it.name}</span><b>{rupees(it.qty * it.price_paise_snapshot)}</b></div>
              ))}
              {o.payment_status === 'PAID' && (
                <button className="link" onClick={() => reorder(o)}><RotateCcw size={13} /> Reorder — add to cart</button>
              )}
            </div>
          )}
          <div className="oc-bottom">
            <span className={`pill ${statusStyle[o.status] || 's-wait'}`}>{o.status}</span>
            <span className={`pill ${o.payment_status === 'PAID' ? 's-paid' : 's-wait'}`}>{payLabel[o.payment_status]}</span>
          </div>
        </motion.div>
      ))}
    </div>
  );
}

function ProfileTab({ user, onLogout }) {
  return (
    <div className="tab-body profile">
      <div className="profile-hero">
        <div className="avatar">{(user?.name || 'S')[0].toUpperCase()}</div>
        <div className="profile-name">{user?.name}</div>
        <div className="profile-email">{user?.email}</div>
        <span className="pill s-paid">{user?.role}</span>
      </div>
      <div className="settings-card">
        <div className="form-label">App</div>
        <div className="set-row"><UtensilsCrossed size={16} /> TimeToMeal v0.1 (Day 4 build)</div>
        <div className="set-row"><Coffee size={16} /> Canteen Smart Portal</div>
      </div>
      <button className="wide danger" onClick={onLogout}><LogOut size={16} /> Logout</button>
    </div>
  );
}

// ─── App root ───────────────────────────────────────────────────────────────
const TABS = [
  { id: 'home', label: 'Home', icon: HomeIcon },
  { id: 'search', label: 'Search', icon: SearchIcon },
  { id: 'cart', label: 'Cart', icon: ShoppingBag },
  { id: 'orders', label: 'Orders', icon: Receipt },
  { id: 'profile', label: 'Profile', icon: UserIcon },
];

export default function App() {
  const [stage, setStage] = useState('splash');
  const [user, setUser] = useState(null);
  const [tab, setTab] = useState('home');
  const [items, setItems] = useState([]);
  const [cart, setCart] = useState({});
  const [error, setError] = useState('');
  const [returnPaid, setReturnPaid] = useState(null);

  useEffect(() => {
    const t = setTimeout(() => {
      const paidId = new URLSearchParams(window.location.search).get('paid');
      (async () => {
        if (!getToken()) { setStage('login'); return; }
        try {
          const { user: me } = await api.me();
          setUser(me);
          try { const d = await api.menu(1); setItems(d.items); } catch {}
          if (paidId) {
            try {
              const { order } = await api.getOrder(paidId);
              if (order.payment_status === 'PAID') setReturnPaid({ orderId: Number(paidId), tokenNo: order.token_no });
            } catch {}
            window.history.replaceState({}, '', '/orders');
          }
          setStage('app');
        } catch { clearToken(); setStage('login'); }
      })();
    }, 1600);
    return () => clearTimeout(t);
  }, []);

  const add = (id, qty = 1) => setCart((c) => ({ ...c, [id]: (c[id] || 0) + qty }));
  const remove = (id) => setCart((c) => {
    const q = (c[id] || 0) - 1; const n = { ...c };
    if (q <= 0) delete n[id]; else n[id] = q;
    return n;
  });
  const cartCount = Object.values(cart).reduce((a, b) => a + b, 0);
  const logout = () => { clearToken(); setUser(null); setCart({}); setTab('home'); setStage('login'); };

  return (
    <AnimatePresence mode="wait">
      {stage === 'splash' && <Splash key="splash" />}
      {stage === 'login' && <LoginScreen key="login" onLoggedIn={async (u) => { setUser(u); try { const d = await api.menu(1); setItems(d.items); } catch {} setStage('app'); }} />}
      {stage === 'app' && (
        <motion.div key="app" initial={{ opacity: 0 }} animate={{ opacity: 1 }}>
          {user?.role === 'owner' ? (
            <OwnerApp user={user} onLogout={logout} />
          ) : user?.role === 'admin' ? (
            <div className="auth"><div className="auth-logo">🛠️</div><p className="muted">Admin dashboard arrives on Day 10.</p>
              <button className="link" onClick={logout}>Logout</button></div>
          ) : (
          <div className="shell">
          {returnPaid ? (
            <PaidScreen tokenNo={returnPaid.tokenNo} orderId={returnPaid.orderId}
              onBack={() => setReturnPaid(null)} onLogout={logout} />
          ) : (
            <>
              <header className="topbar">
                {tab !== 'home' ? (
                  <button className="backbtn" onClick={() => setTab('home')}>
                    <div className="brand"><span className="brand-logo"><Coffee size={17} /></span> TimeTo<em>Meal</em></div>
                  </button>
                ) : (
                  <div className="brand"><span className="brand-logo"><Coffee size={17} /></span> TimeTo<em>Meal</em></div>
                )}
                <div className="top-right">
                  <span className="who">{user?.name}</span>
                </div>
              </header>

              {error && <div className="err">{error}</div>}

              <div style={{ display: tab === 'home' ? 'block' : 'none' }}>
                <HomeTab items={items} cart={cart} add={add} remove={remove} goSearch={() => setTab('search')} canteenName="Main Canteen" />
              </div>
              <div style={{ display: tab === 'search' ? 'block' : 'none' }}>
                <SearchTab items={items} cart={cart} add={add} remove={remove} />
              </div>
              <div style={{ display: tab === 'cart' ? 'block' : 'none' }}>
                <CartTab items={items} cart={cart} add={add} remove={remove} user={user}
                  onPaid={({ orderId, tokenNo }) => { setReturnPaid({ orderId, tokenNo }); setCart({}); }}
                  setError={setError} />
              </div>
              <div style={{ display: tab === 'orders' ? 'block' : 'none' }}>
                <OrdersTab cart={cart} add={add} goToTab={setTab} />
              </div>
              <div style={{ display: tab === 'profile' ? 'block' : 'none' }}>
                <ProfileTab user={user} onLogout={logout} />
              </div>

              <nav className="bottomnav">
                {TABS.map((t) => (
                  <button key={t.id} className={`navbtn ${tab === t.id ? 'active' : ''}`} onClick={() => setTab(t.id)}>
                    <span className="nav-ic"><t.icon size={19} />
                      {t.id === 'cart' && cartCount > 0 && <span className="cart-badge">{cartCount}</span>}
                    </span>
                    {t.label}
                  </button>
                ))}
              </nav>
            </>
          )}
          </div>
          )}
        </motion.div>
      )}
    </AnimatePresence>
  );
}
