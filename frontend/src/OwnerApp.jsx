import React, { useEffect, useMemo, useState } from 'react';
import { motion, AnimatePresence } from 'motion/react';
import {
  Coffee, ChefHat, ListOrdered, X, Plus, Minus, Clock, Phone, Leaf, Flame,
  BadgeCheck, UtensilsCrossed, Pencil, IndianRupee, Package,
} from 'lucide-react';
import { api, setToken, clearToken } from './api.js';

const rupees = (p) => `₹${(p / 100).toFixed(2)}`;

// api.js has no owner endpoints — extend locally (kept here to not touch the student helper)
async function ownerCall(path, { method = 'GET', body } = {}) {
  const token = localStorage.getItem('ttm_token');
  const res = await fetch(path, {
    method,
    headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${token}` },
    body: body ? JSON.stringify(body) : undefined,
  });
  const data = await res.json().catch(() => ({}));
  if (!res.ok) throw new Error(data.error || `HTTP ${res.status}`);
  return data;
}
const ownerApi = {
  menu: () => ownerCall('/api/owner/menu'),
  addItem: (b) => ownerCall('/api/owner/menu', { method: 'POST', body: b }),
  updateItem: (id, b) => ownerCall(`/api/owner/menu/${id}`, { method: 'PUT', body: b }),
  queue: () => ownerCall('/api/owner/orders'),
  setStatus: (id, status) => ownerCall(`/api/owner/orders/${id}/status`, { method: 'PATCH', body: { status } }),
};

// ─── Status pill colors ─────────────────────────────────────────────────────
const pillClass = { PAID: 's-paid', PENDING: 's-wait', FAILED: 's-cancel', REFUNDED: 's-wait' };
const statusClass = { ACCEPTED: 's-done', PREPARING: 's-wait', READY: 's-paid', COMPLETED: 's-done', CANCELLED: 's-cancel' };

// ─── Queue tab ──────────────────────────────────────────────────────────────
function QueueTab() {
  const [orders, setOrders] = useState(null);
  const [error, setError] = useState('');
  const [busyId, setBusyId] = useState(null);

  const load = () => ownerApi.queue().then((d) => setOrders(d.orders)).catch((e) => setError(e.message));
  useEffect(() => { load(); const t = setInterval(load, 8000); return () => clearInterval(t); }, []);

  async function advance(o, status) {
    setBusyId(o.id); setError('');
    try { await ownerApi.setStatus(o.id, status); await load(); }
    catch (e) { setError(e.message); } finally { setBusyId(null); }
  }

  const pending = (orders || []).filter((o) => !['COMPLETED', 'CANCELLED', 'REFUNDED'].includes(o.status));
  const done = (orders || []).filter((o) => ['COMPLETED', 'CANCELLED', 'REFUNDED'].includes(o.status));

  return (
    <div className="tab-body owner-queue">
      <div className="section-title big">Live Order Queue</div>
      {error && <div className="err">{error}</div>}
      {!orders && <div className="muted center">loading…</div>}
      {orders && orders.length === 0 && (
        <div className="empty"><ListOrdered size={40} /><p>No orders today</p><span>New paid orders appear here instantly.</span></div>
      )}

      {pending.map((o) => (
        <motion.div className="queue-card" key={o.id} layout initial={{ opacity: 0, y: 10 }} animate={{ opacity: 1, y: 0 }}>
          <div className="qc-top">
            <div className={`token-chip ${o.payment_status === 'PAID' ? 'chip-on' : ''}`}>#{o.token_no}</div>
            <div style={{ flex: 1 }}>
              <div className="qc-student">{o.student_name}</div>
              <div className="qc-time"><Clock size={11} /> {new Date(o.placed_at).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}
                · <Phone size={11} /> {o.student_phone}</div>
            </div>
            <div className="qc-amt">{rupees(o.total_paise)}</div>
          </div>
          <div className="qc-items">{o.items.join(' · ')}</div>
          <div className="oc-bottom">
            <span className={`pill ${statusClass[o.status] || 's-wait'}`}>{o.status}</span>
            <span className={`pill ${pillClass[o.payment_status]}`}>{o.payment_status}</span>
          </div>
          <div className="qc-actions">
            {o.next.map((n) => (
              <button key={n} disabled={busyId === o.id}
                className={n === 'CANCELLED' ? 'danger' : ''}
                onClick={() => advance(o, n)}>
                {busyId === o.id ? '…' : n === 'CANCELLED' ? 'Cancel order' : `Mark ${n.toLowerCase()}`}
              </button>
            ))}
            {o.next.length === 0 && <span className="muted">no further action</span>}
          </div>
        </motion.div>
      ))}

      {done.length > 0 && (
        <>
          <div className="section-title">Completed / cancelled today</div>
          {done.map((o) => (
            <div className="queue-card done" key={o.id}>
              <div className="qc-top">
                <div className="token-chip">#{o.token_no}</div>
                <div style={{ flex: 1 }}>
                  <div className="qc-student">{o.student_name}</div>
                  <div className="qc-items">{o.items.join(' · ')}</div>
                </div>
                <div className="qc-amt">{rupees(o.total_paise)}</div>
              </div>
              <div className="oc-bottom">
                <span className={`pill ${statusClass[o.status] || 's-wait'}`}>{o.status}</span>
              </div>
            </div>
          ))}
        </>
      )}
    </div>
  );
}

// ─── Menu management tab ────────────────────────────────────────────────────
function ItemSheet({ initial, onClose, onSave }) {
  const [form, setForm] = useState({
    name: initial?.name || '',
    priceRupees: initial ? (initial.price_paise / 100).toString() : '',
    stock_qty: initial?.stock_qty ?? 50,
    category: initial?.category || 'Main Course',
    is_veg: initial?.is_veg ?? true,
  });
  const [error, setError] = useState('');
  const set = (k) => (e) => setForm({ ...form, [k]: e.target.value });

  function save() {
    const pricePaise = Math.round(parseFloat(form.priceRupees) * 100);
    if (!form.name.trim() || form.name.trim().length < 2) { setError('name required (min 2 chars)'); return; }
    if (!Number.isInteger(pricePaise) || pricePaise <= 0) { setError('enter a valid price (e.g. 40 or 40.50)'); return; }
    if (!Number.isInteger(Number(form.stock_qty)) || Number(form.stock_qty) < 0) { setError('stock must be 0 or more'); return; }
    onSave({
      ...form,
      name: form.name.trim(),
      price_paise: pricePaise,
      stock_qty: Number(form.stock_qty),
      category: form.category.trim() || 'Main Course',
    }, initial?.id);
  }

  return (
    <div className="overlay">
      <motion.div className="modal" initial={{ y: 50, opacity: 0 }} animate={{ y: 0, opacity: 1 }}>
        <div className="modal-head">
          <span>{initial ? 'Edit item' : 'New menu item'}</span>
          <button className="iconbtn dark" onClick={onClose}><X size={18} /></button>
        </div>
        <div className="field"><label>Item name</label>
          <input value={form.name} onChange={set('name')} placeholder="e.g. Paneer Dosa" /></div>
        <div className="two-col">
          <div className="field"><label>Price (₹)</label>
            <input value={form.priceRupees} onChange={set('priceRupees')} placeholder="40" inputMode="decimal" /></div>
          <div className="field"><label>Stock</label>
            <input value={form.stock_qty} onChange={set('stock_qty')} inputMode="numeric" /></div>
        </div>
        <div className="field"><label>Category</label>
          <input value={form.category} onChange={set('category')} placeholder="Main Course / Beverages / Snacks" /></div>
        <label className="toggle-row">
          <input type="checkbox" checked={form.is_veg} onChange={(e) => setForm({ ...form, is_veg: e.target.checked })} style={{ width: 'auto' }} />
          <Leaf size={14} className="veg-ic" /> This item is vegetarian
        </label>
        {error && <div className="err">{error}</div>}
        <button className="wide" onClick={save}>{initial ? 'Save changes' : 'Add to menu'}</button>
      </motion.div>
    </div>
  );
}

function MenuTab() {
  const [items, setItems] = useState(null);
  const [sheet, setSheet] = useState(null); // null | {} (new) | item (edit)
  const [error, setError] = useState('');

  const load = () => ownerApi.menu().then((d) => setItems(d.items)).catch((e) => setError(e.message));
  useEffect(() => { load(); }, []);

  async function save(body, id) {
    setError('');
    try {
      if (id) await ownerApi.updateItem(id, body);
      else await ownerApi.addItem(body);
      setSheet(null); await load();
    } catch (e) { setError(e.message); }
  }

  async function toggleAvailable(item) {
    setError('');
    try { await ownerApi.updateItem(item.id, { is_available: !item.is_available }); await load(); }
    catch (e) { setError(e.message); }
  }

  return (
    <div className="tab-body owner-menu">
      <div className="section-title big" style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
        Menu Management
        <button onClick={() => setSheet({})}><Plus size={15} /> New</button>
      </div>
      {error && <div className="err">{error}</div>}
      {!items && <div className="muted center">loading…</div>}
      {items && items.map((it) => (
        <div className={`menu-row ${!it.is_available ? 'row-off' : ''}`} key={it.id}>
          <div className="cl-img">{it.is_veg ? <Leaf size={16} className="veg-ic" /> : <Flame size={16} style={{ color: '#b91c1c' }} />}</div>
          <div className="cl-body" onClick={() => setSheet(it)}>
            <div className="cl-name">{it.name}</div>
            <div className="cl-price">{rupees(it.price_paise)} · <Package size={11} /> {it.stock_qty} · {it.category}</div>
          </div>
          <div className="mr-actions">
            <button className="iconbtn" onClick={() => setSheet(it)} title="Edit"><Pencil size={15} /></button>
            <button className={`avail-toggle ${it.is_available ? 'on' : ''}`} onClick={() => toggleAvailable(it)}>
              {it.is_available ? 'Available' : 'Hidden'}
            </button>
          </div>
        </div>
      ))}
      <AnimatePresence>
        {sheet && <ItemSheet initial={sheet.id ? sheet : null} onClose={() => setSheet(null)} onSave={save} />}
      </AnimatePresence>
    </div>
  );
}

// ─── Owner app root ─────────────────────────────────────────────────────────
export default function OwnerApp({ user, onLogout }) {
  const [tab, setTab] = useState('queue');
  return (
    <div className="shell">
      <header className="topbar">
        <div className="brand"><span className="brand-logo"><Coffee size={17} /></span> Owner<em>Console</em></div>
        <div className="top-right">
          <span className="who">{user?.name}</span>
          <button className="iconbtn" onClick={onLogout} title="Logout"><X size={17} /></button>
        </div>
      </header>

      <div style={{ display: tab === 'queue' ? 'block' : 'none' }}><QueueTab /></div>
      <div style={{ display: tab === 'menu' ? 'block' : 'none' }}><MenuTab /></div>

      <nav className="bottomnav">
        <button className={`navbtn ${tab === 'queue' ? 'active' : ''}`} onClick={() => setTab('queue')}>
          <span className="nav-ic"><ChefHat size={19} /></span> Queue
        </button>
        <button className={`navbtn ${tab === 'menu' ? 'active' : ''}`} onClick={() => setTab('menu')}>
          <span className="nav-ic"><UtensilsCrossed size={19} /></span> Menu
        </button>
      </nav>
    </div>
  );
}
