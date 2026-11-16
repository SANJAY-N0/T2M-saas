import React, { useEffect, useMemo, useState } from 'react';
import { motion, AnimatePresence } from 'motion/react';
import {
  BadgeCheck, ChefHat, X, Wallet, Coffee, Eye, EyeOff, Search as SearchIcon,
  ArrowRight, Leaf, Flame, MapPin, Clock, Receipt, RotateCcw, ShoppingBag,
  Home as HomeIcon, UtensilsCrossed, Settings as GearIcon, ChevronRight, Star,
  Monitor, CreditCard, Bookmark, History, Info, HelpCircle, MessageSquare,
  ShieldCheck, FileText, LogOut, Trash2, Sun,
} from 'lucide-react';
import { api, setToken, clearToken, getToken } from './api.js';
import OwnerApp from './OwnerApp.jsx';

const rupees = (paise) => `₹${(paise / 100).toFixed(2)}`;

/* emoji tiles now — image_url (Cloudinary) support stays wired for later */
const NAME_EMOJI = [
  [/dosa/i, '🥞'], [/idli/i, '🍲'], [/vada/i, '🍩'], [/sambar|sambhar/i, '🥘'],
  [/thali|meal|rice|curry/i, '🍛'], [/sandwich/i, '🥪'], [/samosa/i, '🥟'],
  [/pani.?puri|chaat/i, '🥟'], [/burger/i, '🍔'], [/pizza/i, '🍕'], [/pasta|noodle/i, '🍝'],
  [/coffee/i, '☕'], [/chai|tea/i, '🍵'], [/juice|lassi|shake/i, '🥤'],
  [/cake|pastry|dessert|sweet|gulab/i, '🍰'], [/egg/i, '🍳'], [/paneer/i, '🧈'],
  [/bread|toast/i, '🍞'], [/fries/i, '🍟'], [/biryani/i, '🍚'], [/soup/i, '🥣'],
  [/paratha|roti|naan/i, '🫓'], [/salad|fruit/i, '🥗'], [/milk/i, '🥛'],
];
const CAT_EMOJI = {
  'Sandwiches': '🥪', 'South Indian': '🥘', 'Beverages': '☕',
  'Main Course': '🍛', 'Snacks': '🍟', 'Desserts': '🍰',
};
const emojiFor = (item) => {
  for (const [re, e] of NAME_EMOJI) if (re.test(item.name)) return e;
  return CAT_EMOJI[item.category] || '🍽️';
};
const TILE_BG = ['#fdf0e7', '#eef7ee', '#fdf6e3', '#eef2fd', '#fbeff4', '#e9f7f6'];

function FoodTile({ item, className }) {
  return (
    <div className={className}
      style={{ background: item.image_url ? 'none' : TILE_BG[item.id % TILE_BG.length] }}>
      {item.image_url
        ? <img src={item.image_url} alt={item.name} />
        : <span role="img" aria-label={item.name}>{emojiFor(item)}</span>}
    </div>
  );
}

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
        <div className="auth-logo"><Coffee size={26} /></div>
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
        {error && <div className="err" style={{ margin: 0 }}>{error}</div>}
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
      <div className="paid-badge"><BadgeCheck size={20} /><span>Payment successful</span></div>
      <p className="paid-hint">Show this token at the counter</p>
      <div className="token">
        <div className="token-no">#{tokenNo}</div>
        <div className="token-meta">order #{orderId}</div>
      </div>
      <div className="paid-steps">
        <span><ChefHat size={16} className="veg-ic" /> Owner accepts & prepares your food</span>
        <span><Receipt size={16} className="veg-ic" /> Show the token number, collect your meal</span>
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

// ─── Meal card (AI Studio design) ───────────────────────────────────────────
function MealCard({ item, qty, onAdd, onRemove }) {
  const low = item.stock_qty > 0 && item.stock_qty <= 10;
  return (
    <div className="meal-card">
      <div className="mc-img" style={{ background: item.image_url ? 'none' : TILE_BG[item.id % TILE_BG.length] }}>
        {item.image_url
          ? <img src={item.image_url} alt={item.name} />
          : <span style={{ fontSize: 40 }} role="img" aria-label={item.name}>{emojiFor(item)}</span>}
        {item.is_veg && <span className="mc-veg"><Leaf size={9} /> VEG</span>}
        <span className="mc-cat">{item.category || 'Menu'}</span>
      </div>
      <div className="mc-name">{item.name}</div>
      {item.description && <div className="mc-desc">{item.description}</div>}
      <div className="mc-loc"><MapPin size={10} /> {item.id % 2 ? 'Hostel Block A Canteen' : 'Hostel Block B Mess'}</div>
      <div className="mc-pills">
        <span className="pill s-paid">● Active</span>
        {low ? <span className="pill s-wait"><Flame size={9} /> {item.stock_qty} left</span>
          : <span className="pill s-done">{item.stock_qty} left</span>}
      </div>
      <div className="mc-foot">
        <span className="mc-price">{rupees(item.price_paise)}</span>
        {qty ? (
          <div className="stepper">
            <button onClick={() => onRemove(item.id)}><MinusIcon /></button>
            <span>{qty}</span>
            <button onClick={() => onAdd(item.id)}><PlusIcon /></button>
          </div>
        ) : (
          <button className="mc-add" onClick={() => onAdd(item.id)}><PlusIcon /></button>
        )}
      </div>
    </div>
  );
}
const PlusIcon = () => <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="3" strokeLinecap="round"><path d="M12 5v14M5 12h14" /></svg>;
const MinusIcon = () => <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="3" strokeLinecap="round"><path d="M5 12h14" /></svg>;

// ─── Home tab (AI Studio design) ────────────────────────────────────────────
const CAT_META = {
  Breakfast: { emoji: '☀️', color: '#fef3c7' },
  Lunch: { emoji: '🍱', color: '#ffedd5' },
  Snacks: { emoji: '🍟', color: '#dcfce7' },
  Milkshakes: { emoji: '🥤', color: '#fce7f3' },
};

function HomeTab({ user, items, cart, add, remove, vegOnly, setVegOnly, goCart, canteenName, openSearch }) {
  const [q, setQ] = useState('');
  const [cat, setCat] = useState('All');
  const categories = useMemo(
    () => [...new Set(items.map((i) => i.category).filter(Boolean))], [items]);

  const shown = items.filter((i) =>
    (cat === 'All' || i.category === cat)
    && (!vegOnly || i.is_veg)
    && (!q || i.name.toLowerCase().includes(q.toLowerCase())));

  return (
    <div className="tab-body">
      <motion.div initial={{ opacity: 0, y: 8 }} animate={{ opacity: 1, y: 0 }}>
        <div className="hi-hello">Hello, welcome! 👋</div>
        <div className="hi-name">{user?.name || 'Student'}<span className="hi-avatar">{(user?.name || 'S')[0].toUpperCase()}</span></div>

        <div className="searchbar">
          <SearchIcon size={16} color="#8a939e" />
          <input readOnly placeholder="Search pizza, sandwich, meals..." onClick={openSearch} />
          <button className={`veg-toggle ${vegOnly ? 'on' : ''}`} onClick={() => setVegOnly(!vegOnly)}>
            <Leaf size={11} /> {vegOnly ? 'VEG' : 'ALL'}
          </button>
        </div>
      </motion.div>

      <div className="sec-head" style={{ marginTop: 16 }}>
        <div className="section-title">Categories</div>
        <button className="link" onClick={openSearch}>View all <ChevronRight size={13} /></button>
      </div>
      <div className="cat-row">
        {Object.entries(CAT_META).map(([name, meta]) => (
          <button key={name} className="cat-card" onClick={() => { setCat(name); document.getElementById('selection')?.scrollIntoView({ behavior: 'smooth' }); }}>
            <span className="cat-emoji" style={{ background: meta.color }}>{meta.emoji}</span>
            <span>{name}</span>
          </button>
        ))}
      </div>

      <div className="chips" style={{ padding: '14px 0 0' }}>
        {['All', ...categories].map((c) => (
          <button key={c} className={`chip ${cat === c ? 'chip-on' : ''}`} onClick={() => setCat(c)}>{c}</button>
        ))}
      </div>

      <motion.div className="banner" initial={{ opacity: 0, y: 10 }} animate={{ opacity: 1, y: 0 }}>
        <span className="banner-fork">🍴</span>
        <span className="banner-chip">🏪 CAMPUS CAFE</span>
        <div className="banner-title">Preorder Meals, Bypass Queue</div>
        <div className="banner-sub">Instant digital reservation for {canteenName}.</div>
        <button className="banner-btn" onClick={goCart}>
          {cartCount(cart) > 0 ? 'Go to Cart' : 'Preorder Now'} <ArrowRight size={14} />
        </button>
      </motion.div>

      <div className="sec-head" id="selection">
        <div className="section-title">Today's Selection <span className="dot" /></div>
        <span className="sec-count">{shown.length} items available</span>
      </div>
      <div className="sec-sub">Available fresh at {canteenName}</div>

      <div className="meal-grid">
        {shown.map((it) => (
          <MealCard key={it.id} item={it} qty={cart[it.id]} onAdd={add} onRemove={remove} />
        ))}
        {shown.length === 0 && (
          <div className="empty" style={{ gridColumn: '1 / -1' }}>
            <SearchIcon size={34} /><p>Nothing found</p><span>Try another search or category</span>
          </div>
        )}
      </div>
    </div>
  );
}

const cartCount = (cart) => Object.values(cart).reduce((a, b) => a + b, 0);
const cartTotal = (cart, items) => items.reduce((s, i) => s + (cart[i.id] || 0) * i.price_paise, 0);

// ─── Order tab: list + detail page ──────────────────────────────────────────
const statusPill = { PAID: 's-paid', PLACED: 's-wait', ACCEPTED: 's-wait', PREPARING: 's-wait', READY: 's-paid', COMPLETED: 's-done', CANCELLED: 's-cancel' };
const payLabel = { PAID: 'Paid in full', PENDING: 'Payment pending', FAILED: 'Failed', REFUNDED: 'Refunded' };

function OrdersTab({ add, goHome }) {
  const [orders, setOrders] = useState(null);
  const [openId, setOpenId] = useState(null);
  const [detail, setDetail] = useState(null);
  const [imgOf, setImgOf] = useState({}); // menuItemId → item (for emoji tiles)

  useEffect(() => {
    api.myOrders().then((d) => setOrders(d.orders)).catch(() => setOrders([]));
  }, []);

  async function openDetail(o) {
    setOpenId(o.id); setDetail(null);
    try {
      const d = await api.getOrder(o.id);
      setDetail(d);
      const names = await api.menu(1).catch(() => ({ items: [] }));
      const map = {};
      for (const it of names.items) map[it.id] = it;
      setImgOf(map);
    } catch { setDetail(null); }
  }

  async function reorder(o) {
    try {
      const { items } = await api.getOrder(o.id);
      for (const it of items) add(it.menu_item_id, it.qty);
      goHome();
    } catch { /* ignore */ }
  }

  // ── detail page ──
  if (openId) {
    const o = orders?.find((x) => x.id === openId);
    return (
      <motion.div className="detail-page" initial={{ opacity: 0, x: 20 }} animate={{ opacity: 1, x: 0 }}>
        <div className="detail-top">
          <button className="backbtn" onClick={() => setOpenId(null)}><ChevronRight size={18} style={{ transform: 'rotate(180deg)' }} /></button>
          <div>
            <div className="detail-title">Order #{openId}</div>
            <div className="detail-sub">Token #{o?.token_no}</div>
          </div>
        </div>

        <div className="redbar">Order information</div>
        <div className="info-card">
          <div className="info-row"><span>Order ID</span><b>#{openId}</b></div>
          <div className="info-row"><span>Token number</span><b className="green" style={{ color: 'var(--em-dark)' }}>#{o?.token_no}</b></div>
          <div className="info-row"><span>Placed at</span><b>{o ? new Date(o.placed_at).toLocaleString() : '—'}</b></div>
          <div className="info-row"><span>Order status</span><b>{o?.status}</b></div>
        </div>

        <div className="redbar">Ordered items</div>
        <div className="info-card">
          {!detail && <div className="muted center">loading…</div>}
          {detail && detail.items.map((it, idx) => (
            <div className="item-line" key={idx}>
              <FoodTile item={imgOf[it.menu_item_id] || { id: idx, name: it.name }} className="il-tile" />
              <div className="il-body">
                <div className="il-name">{it.name} {imgOf[it.menu_item_id]?.is_veg && <Leaf size={10} className="veg-ic" />}</div>
                <div className="il-qty">{it.qty} × {rupees(it.price_paise_snapshot)}</div>
              </div>
              <div className="il-amt">{rupees(it.qty * it.price_paise_snapshot)}</div>
            </div>
          ))}
        </div>

        <div className="redbar">Payment information</div>
        <div className="info-card">
          <div className="info-row"><span>Payment</span>
            <span className={`pill ${o?.payment_status === 'PAID' ? 's-paid' : 's-wait'}`}>{payLabel[o?.payment_status] || o?.payment_status}</span>
          </div>
          <div className="info-row"><span>Total amount</span><b style={{ fontSize: 16 }}>{o ? rupees(o.total_paise) : '—'}</b></div>
        </div>

        {o?.payment_status === 'PAID' && (
          <button className="wide" style={{ marginTop: 6 }} onClick={() => reorder(o)}>
            <RotateCcw size={15} /> Reorder — add to cart
          </button>
        )}
      </motion.div>
    );
  }

  // ── list ──
  return (
    <div className="tab-body">
      <div className="detail-top">
        <div>
          <div className="detail-title">My Orders</div>
          <div className="detail-sub">Your token numbers & history</div>
        </div>
      </div>
      {!orders && <div className="muted center">loading…</div>}
      {orders && orders.length === 0 && (
        <div className="empty"><Receipt size={40} /><p>No orders yet</p><span>Preorder from the Home tab — your tokens appear here.</span></div>
      )}
      {orders && orders.map((o) => (
        <motion.div className="order-card" key={o.id} initial={{ opacity: 0, y: 10 }} animate={{ opacity: 1, y: 0 }}>
          <div className="oc-stats">
            <div className="oc-stat">
              <div className="oc-stat-label">TOKEN NUMBER</div>
              <div className="oc-stat-val green">#{o.token_no}</div>
            </div>
            <div className="oc-stat">
              <div className="oc-stat-label">TOTAL PRICE</div>
              <div className="oc-stat-val">{rupees(o.total_paise)}</div>
            </div>
          </div>
          <div className="oc-status-row">
            <span className={`pill ${statusPill[o.status] || 's-wait'}`}>{o.status}</span>
            <span className={`pill ${o.payment_status === 'PAID' ? 's-paid' : 's-wait'}`}>{payLabel[o.payment_status]}</span>
          </div>
          <div className="oc-actions">
            <button onClick={() => reorder(o)}><RotateCcw size={13} /> REORDER</button>
            <button onClick={() => openDetail(o)}><Receipt size={13} /> VIEW DETAILS</button>
          </div>
        </motion.div>
      ))}
    </div>
  );
}

// ─── Cart tab (AI Studio design) ────────────────────────────────────────────
function CartTab({ items, cart, add, remove, clear, onPaid, setError }) {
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
    <div className="tab-body">
      <div className="cart-head">
        <div>
          <div className="detail-title">Cart</div>
          <div className="detail-sub">{cartCount(cart)} {cartCount(cart) === 1 ? 'Item' : 'Items'}</div>
        </div>
        {lines.length > 0 && (
          <button className="clear-chip" onClick={clear}><Trash2 size={12} /> CLEAR</button>
        )}
      </div>

      {lines.length === 0 ? (
        <div className="empty">
          <ShoppingBag size={44} /><p>Your cart is empty</p>
          <span>Add delicious items from the menu to get started.</span>
        </div>
      ) : (
        <>
          {lines.map((i) => (
            <div className="cart-line" key={i.id}>
              <FoodTile item={i} className="il-tile" />
              <div className="il-body">
                <div className="il-name">{i.name} {i.is_veg && <Leaf size={10} className="veg-ic" />}</div>
                <div className="cl-price">{rupees(i.price_paise)}</div>
                <div className="cl-total">Total: {rupees(i.price_paise * cart[i.id])}</div>
              </div>
              <div className="stepper">
                <button onClick={() => remove(i.id)}><MinusIcon /></button>
                <span>{cart[i.id]}</span>
                <button onClick={() => add(i.id)}><PlusIcon /></button>
              </div>
            </div>
          ))}

          <div className="total-card">
            <span>Total Amount</span><b>{rupees(total)}</b>
          </div>

          <div className="pay-note"><Wallet size={13} /> Pay directly by UPI — no wallet needed</div>
          <PaySlider label="SWIPE OR TAP TO PROCEED" onConfirm={proceed} busy={busy} />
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

// ─── Settings tab (AI Studio design) ────────────────────────────────────────
function SettingsTab({ user, vegOnly, setVegOnly, goOrders, onLogout }) {
  const [ratings, setRatings] = useState(true);
  const Row = ({ icon, label, right, onClick, className }) => (
    <button className={`set-row ${className || ''}`} onClick={onClick}>
      <span className="set-ic">{icon}</span>
      <span className="grow">{label}</span>
      {right || <ChevronRight size={16} className="chev" />}
    </button>
  );
  return (
    <div className="tab-body">
      <div className="profile-mini">
        <span className="hi-avatar">{(user?.name || 'S')[0].toUpperCase()}</span>
        <div>
          <div className="pm-name">{user?.name}</div>
          <div className="pm-mail">{user?.email}</div>
        </div>
      </div>

      <div className="redbar">Your preferences</div>
      <div className="settings-card">
        <button className="set-row" onClick={() => setVegOnly(!vegOnly)}>
          <span className="set-ic" style={{ color: vegOnly ? 'var(--em)' : 'var(--ink2)' }}><Leaf size={17} /></span>
          <span className="grow">Veg Mode</span>
          <span className="val">{vegOnly ? 'On' : 'Off'}</span>
          <span className={`switch ${vegOnly ? 'on' : ''}`} />
        </button>
        <button className="set-row" onClick={() => setRatings(!ratings)}>
          <span className="set-ic"><Star size={17} /></span>
          <span className="grow">Show personalised ratings</span>
          <span className={`switch ${ratings ? 'on' : ''}`} />
        </button>
        <Row icon={<Monitor size={17} />} label="Appearance" right={<><span className="val">Light</span><ChevronRight size={16} className="chev" /></>} />
        <Row icon={<CreditCard size={17} />} label="Payment methods" right={<span className="val">UPI · Cashfree</span>} />
      </div>

      <div className="redbar">Food delivery</div>
      <div className="settings-card">
        <Row icon={<Receipt size={17} />} label="Your orders" onClick={goOrders} />
        <Row icon={<History size={17} />} label="Order history" onClick={goOrders} />
        <Row icon={<Bookmark size={17} />} label="Your collections" />
      </div>

      <div className="redbar">More</div>
      <div className="settings-card">
        <Row icon={<Info size={17} />} label="About Canteen App" />
        <Row icon={<HelpCircle size={17} />} label="Help & Support" />
        <Row icon={<MessageSquare size={17} />} label="Send Feedback" />
        <Row icon={<FileText size={17} />} label="Privacy Policy" />
        <Row icon={<FileText size={17} />} label="Terms & Conditions" />
        <Row icon={<LogOut size={17} />} label="End Security Session"
          right={<span style={{ color: 'var(--red)', fontSize: 11.5, fontWeight: 800, letterSpacing: '.06em' }}>LOGOUT</span>}
          onClick={onLogout} className="logout" />
      </div>
      <div style={{ textAlign: 'center', padding: '16px 0 8px' }} className="muted">
        <Sun size={13} style={{ verticalAlign: '-2px' }} /> TimeToMeal v0.2 · Canteen Smart Portal
      </div>
    </div>
  );
}

// ─── Search screen (reference app) ──────────────────────────────────────────
function SearchScreen({ items, cart, add, remove, onClose }) {
  const [q, setQ] = useState('');
  const [diet, setDiet] = useState('all'); // all | veg | nonveg
  const [sort, setSort] = useState('recommended');
  const popular = ['Dosa', 'Thali', 'Sandwich', 'Chicken', 'Milkshake'];

  const shown = items
    .filter((i) => !q || i.name.toLowerCase().includes(q.toLowerCase()) || i.description?.toLowerCase().includes(q.toLowerCase()))
    .filter((i) => diet === 'all' || (diet === 'veg' ? i.is_veg : !i.is_veg))
    .sort((a, b) => sort === 'price-low' ? a.price_paise - b.price_paise
      : sort === 'price-high' ? b.price_paise - a.price_paise : a.id - b.id);

  return (
    <motion.div className="search-screen" initial={{ opacity: 0, x: 18 }} animate={{ opacity: 1, x: 0 }} exit={{ opacity: 0, x: 18 }}>
      <div className="detail-top">
        <button className="backbtn" onClick={onClose}><ChevronRight size={18} style={{ transform: 'rotate(180deg)' }} /></button>
        <div className="detail-title">Search</div>
      </div>

      <div className="searchbar">
        <SearchIcon size={16} color="#8a939e" />
        <input autoFocus placeholder="Search pizza, sandwich, meals..." value={q} onChange={(e) => setQ(e.target.value)} />
        {q && <button className="p-1 text-slate-400" onClick={() => setQ('')}><X size={15} /></button>}
      </div>

      <div className="chips" style={{ padding: '14px 0 0' }}>
        {[
          ['all', 'All Food Items', null],
          ['veg', 'VEG', <Leaf size={12} />],
          ['nonveg', 'NON-VEG', <Flame size={12} color="#e11d48" />],
        ].map(([id, label, icon]) => (
          <button key={id} className={`chip ${diet === id ? 'chip-on' : ''} ${id === 'nonveg' && diet === id ? 'chip-nonveg' : ''}`}
            onClick={() => setDiet(id)}>{icon} {label}</button>
        ))}
      </div>

      <div className="chips" style={{ padding: '9px 0 0' }}>
        {[['recommended', 'Recommended'], ['price-low', 'Price: Low to High'], ['price-high', 'Price: High to Low']].map(([id, label]) => (
          <button key={id} className={`sort-chip ${sort === id ? 'sort-on' : ''}`} onClick={() => setSort(id)}>{label}</button>
        ))}
      </div>

      {!q && (
        <>
          <div className="form-label" style={{ marginTop: 18 }}>Popular Searches</div>
          <div className="popular-row">
            {popular.map((p) => <button key={p} className="popular-chip" onClick={() => setQ(p)}>{p}</button>)}
          </div>
        </>
      )}

      <div className="sec-head" style={{ marginTop: 18 }}>
        <div className="form-label">{q ? 'Search Results' : 'All Food Items'}</div>
        <span className="sec-count">{shown.length} items available</span>
      </div>
      {(q || diet !== 'all') && <button className="link" style={{ marginBottom: 8 }} onClick={() => { setQ(''); setDiet('all'); }}>Clear Search</button>}

      <div className="search-results">
        {shown.map((it) => (
          <div className="search-result" key={it.id}>
            <FoodTile item={it} className="il-tile" />
            <div className="il-body">
              <div className="il-name">{it.name} {it.is_veg ? <Leaf size={10} className="veg-ic" /> : <Flame size={10} color="#e11d48" />}</div>
              <div className="sr-desc">{it.description}</div>
              <div className="il-qty">{it.category} · {rupees(it.price_paise)}</div>
            </div>
            {cart[it.id] ? (
              <div className="stepper">
                <button onClick={() => remove(it.id)}><MinusIcon /></button><span>{cart[it.id]}</span>
                <button onClick={() => add(it.id)}><PlusIcon /></button>
              </div>
            ) : <button className="mc-add" onClick={() => add(it.id)}><PlusIcon /></button>}
          </div>
        ))}
        {shown.length === 0 && <div className="empty"><SearchIcon size={34} /><p>No matching items found</p><span>Try another search or filter</span></div>}
      </div>
    </motion.div>
  );
}

// ─── App root ───────────────────────────────────────────────────────────────
const TABS = [
  { id: 'home', label: 'Home', icon: HomeIcon },
  { id: 'orders', label: 'Order', icon: UtensilsCrossed },
  { id: 'cart', label: 'Cart', icon: ShoppingBag },
  { id: 'settings', label: 'Settings', icon: GearIcon },
];

export default function App() {
  const [stage, setStage] = useState('splash');
  const [user, setUser] = useState(null);
  const [tab, setTab] = useState('home');
  const [items, setItems] = useState([]);
  const [cart, setCart] = useState({});
  const [vegOnly, setVegOnly] = useState(false);
  const [searchOpen, setSearchOpen] = useState(false);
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
            window.history.replaceState({}, '', '/');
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
  const cartItems = Object.values(cart).reduce((a, b) => a + b, 0);
  const cartAmount = cartTotal(cart, items);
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
                  <div style={{ display: tab === 'home' && !searchOpen ? 'block' : 'none' }}>
                    <HomeTab user={user} items={items} cart={cart} add={add} remove={remove}
                      vegOnly={vegOnly} setVegOnly={setVegOnly} goCart={() => setTab('cart')}
                      openSearch={() => setSearchOpen(true)} canteenName="Hostel & Campus canteens" />
                  </div>
                  {searchOpen && (
                    <SearchScreen items={items} cart={cart} add={add} remove={remove} onClose={() => setSearchOpen(false)} />
                  )}
                  <div style={{ display: tab === 'orders' && !searchOpen ? 'block' : 'none' }}>
                    <OrdersTab add={add} goHome={() => setTab('home')} />
                  </div>
                  <div style={{ display: tab === 'cart' && !searchOpen ? 'block' : 'none' }}>
                    <CartTab items={items} cart={cart} add={add} remove={remove} clear={() => setCart({})}
                      onPaid={({ orderId, tokenNo }) => { setReturnPaid({ orderId, tokenNo }); setCart({}); }}
                      setError={setError} />
                  </div>
                  <div style={{ display: tab === 'settings' && !searchOpen ? 'block' : 'none' }}>
                    <SettingsTab user={user} vegOnly={vegOnly} setVegOnly={setVegOnly}
                      goOrders={() => setTab('orders')} onLogout={logout} />
                  </div>

                  {cartItems > 0 && tab !== 'cart' && (
                    <motion.div className="confirm-bar" initial={{ y: 60, opacity: 0 }} animate={{ y: 0, opacity: 1 }}>
                      <div className="cb-count">{cartItems}</div>
                      <div className="cb-info">
                        <div className="cb-label">{cartItems === 1 ? '1 ITEM ADDED' : `${cartItems} ITEMS ADDED`}</div>
                        <div className="cb-amt">{rupees(cartAmount)}</div>
                      </div>
                      <button className="cb-btn" onClick={() => setTab('cart')}>
                        CONFIRM ORDER <ArrowRight size={14} />
                      </button>
                    </motion.div>
                  )}

                  <nav className="bottomnav">
                    {TABS.map((t) => (
                      <button key={t.id}
                        className={`navbtn ${tab === t.id ? `active ${t.id === 'cart' ? 'cart-active' : ''}` : ''}`}
                        onClick={() => setTab(t.id)}>
                        <span className={`nav-ic ${t.id === 'cart' ? 'cart-ic' : ''}`}>
                          <t.icon size={19} />
                          {t.id === 'cart' && cartItems > 0 && <span className="cart-badge">{cartItems}</span>}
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
