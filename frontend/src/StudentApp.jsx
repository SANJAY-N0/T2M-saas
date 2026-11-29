import React, { useEffect, useMemo, useRef, useState } from 'react';
import { AnimatePresence, motion } from 'motion/react';
import {
  AlertCircle, ArrowLeft, ArrowRight, Bell, Bookmark, Check, CheckCircle,
  ChevronRight, Clock, Coffee, CreditCard, CupSoda, FileText, Flame, Heart,
  HelpCircle, History, Home, Info, LayoutGrid, Leaf, Lock, LogOut, MapPin,
  MessageSquare, Minus, Plus, Printer, QrCode, Receipt, Search, Settings,
  ShoppingCart, Sparkles, Star, SunMedium, Trash2, Utensils, User, X,
} from 'lucide-react';
import { api } from './api.js';

/* ─── helpers / design tokens (ported from TTM v3) ───────────────────────── */
const money = (p) => `₹${(p / 100).toFixed(p % 100 ? 2 : 0)}`;
const IMG = {
  drink: 'https://images.unsplash.com/photo-1544145945-f90425340c7e?w=500&auto=format&fit=crop&q=60',
  snack: 'https://images.unsplash.com/photo-1561758033-d89a9ad46330?w=500&auto=format&fit=crop&q=60',
  meal: 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=500&auto=format&fit=crop&q=60',
};
const foodImage = (it) => {
  if (it.image_url) return it.image_url;
  const n = (it.name || '').toLowerCase();
  if (/milk|shake|juice|coffee|chai|tea|cold/.test(n)) return IMG.drink;
  if (/sandwich|burger|fries|samosa|pizza|nugget|wing|puri|chaat/.test(n)) return IMG.snack;
  return IMG.meal;
};
const CATS = [
  { id: 'all', label: 'All', Icon: LayoutGrid, color: 'text-emerald-600' },
  { id: 'Breakfast', label: 'Breakfast', Icon: Coffee, color: 'text-amber-500' },
  { id: 'Lunch', label: 'Lunch', Icon: SunMedium, color: 'text-amber-500' },
  { id: 'Snacks', label: 'Snacks', Icon: Utensils, color: 'text-amber-500' },
  { id: 'Milkshakes', label: 'Milkshakes', Icon: CupSoda, color: 'text-pink-500' },
];
const NOTIF_KEY = 'hb_notifications';
const ratingKey = 'hb_order_ratings';
const readJSON = (k, fallback) => { try { return JSON.parse(localStorage.getItem(k)) ?? fallback; } catch { return fallback; } };

const pillStatus = (s) => {
  const k = (s || '').toUpperCase();
  if (['COMPLETED', 'READY', 'PAID'].includes(k)) return 'bg-emerald-50 text-emerald-700 border-emerald-200';
  if (k === 'CANCELLED') return 'bg-slate-100 text-slate-900 border-slate-300';
  return 'bg-amber-50 text-amber-700 border-amber-200';
};

/* ─── notification bell ──────────────────────────────────────────────────── */
function NotificationBell({ notifications, onToggle }) {
  const unread = notifications.filter((n) => !n.read).length;
  return (
    <button onClick={onToggle} className="relative p-2 active:scale-95 transition-all">
      <Bell className="w-5 h-5 text-slate-600" />
      {unread > 0 && (
        <span className="absolute -top-0.5 -right-0.5 min-w-[18px] h-[18px] px-1 bg-emerald-600 text-white text-[9px] font-black rounded-full border-2 border-white flex items-center justify-center animate-bounce">
          {unread > 9 ? '9+' : unread}
        </span>
      )}
    </button>
  );
}

/* ─── swipe to pay (v3) ──────────────────────────────────────────────────── */
function SwipeToPayControl({ amount, disabled, onSuccess }) {
  const ref = useRef(null);
  const dragging = useRef(false);
  const moved = useRef(false);
  const [v, setV] = useState(0);
  const [done, setDone] = useState(false);

  const finish = () => { setV(100); setDone(true); setTimeout(onSuccess, 320); };
  const move = (clientX) => {
    const el = ref.current; if (!el) return;
    const r = el.getBoundingClientRect();
    const pct = Math.max(0, Math.min(100, ((clientX - r.left - 38) / (r.width - 76)) * 100));
    if (Math.abs(pct - v) > 3) moved.current = true;
    setV(pct);
  };
  const up = () => {
    if (!dragging.current) return;
    dragging.current = false;
    if (v >= 88 || !moved.current) finish(); else setV(0);
  };

  return (
    <div>
      <div ref={ref}
        onPointerDown={(e) => { if (disabled || done) return; dragging.current = true; moved.current = false; e.currentTarget.setPointerCapture(e.pointerId); move(e.clientX); }}
        onPointerMove={(e) => { if (dragging.current) move(e.clientX); }}
        onPointerUp={up}
        onPointerCancel={() => { dragging.current = false; setV(0); }}
        className={`h-16 rounded-2xl border relative overflow-hidden select-none touch-none transition-colors ${
          done ? 'bg-emerald-600 border-emerald-500' : 'bg-gradient-to-r from-emerald-600 via-emerald-600 to-teal-700 border-emerald-500/40 shadow-lg shadow-emerald-600/20'
        } ${disabled ? 'opacity-50' : 'cursor-pointer'}`}>
        <div className="absolute inset-y-0 left-0 bg-emerald-500/40 transition-all duration-75" style={{ width: `${v}%` }} />
        <div className="absolute inset-0 flex items-center justify-center gap-2 text-white text-[11px] font-black uppercase tracking-wider pointer-events-none">
          {done ? <><Sparkles className="w-4 h-4 animate-spin" /> Swipe Confirmed!</>
            : v > 20 ? <><Sparkles className="w-4 h-4" /> Initiating Cashfree...</>
              : <><Lock className="w-4 h-4" /> Swipe to Pay {money(amount)}</>}
        </div>
        <div className="absolute left-1.5 top-1.5 bottom-1.5 w-14 bg-white text-emerald-700 rounded-xl shadow-md flex items-center justify-center transition-transform"
          style={{ transform: `translateX(${(v / 100) * ((ref.current?.offsetWidth || 300) - 68)}px)` }}>
          {done ? <Check className="w-5 h-5 stroke-[3]" /> : <ArrowRight className="w-5 h-5 stroke-[3]" />}
        </div>
      </div>
      <div className="flex justify-between px-1 pt-2 text-[10px] text-slate-400 font-black uppercase tracking-wider leading-snug">
        <span>Official Cashfree Gateway</span><span>256-bit Encrypted</span>
      </div>
    </div>
  );
}

/* ─── small shared pieces ────────────────────────────────────────────────── */
function TopBar({ title, onBack, right }) {
  return (
    <div className="flex items-center gap-3 px-4 pt-4 pb-3 shrink-0">
      <button onClick={onBack} className="w-10 h-10 bg-white border border-slate-100 rounded-2xl flex items-center justify-center shadow-sm active:scale-95">
        <ArrowLeft className="w-5 h-5 text-slate-700" />
      </button>
      <div className="flex-1 min-w-0"><h2 className="text-lg font-black text-slate-900 tracking-tight">{title}</h2></div>
      {right}
    </div>
  );
}
function SectionLabel({ children }) {
  return <h3 className="text-sm font-black text-slate-900 tracking-tight">{children}</h3>;
}
function VegBadge({ veg }) {
  return veg
    ? <span className="bg-emerald-600 text-white font-extrabold text-[8px] px-2 py-0.5 rounded-full uppercase tracking-wider flex items-center gap-0.5"><Leaf className="w-2.5 h-2.5" /> VEG</span>
    : <span className="bg-rose-600 text-white font-extrabold text-[8px] px-2 py-0.5 rounded-full uppercase tracking-wider flex items-center gap-0.5"><Flame className="w-2.5 h-2.5" /> NON-VEG</span>;
}

/* ─── meal detail bottom sheet ───────────────────────────────────────────── */
function MealSheet({ item, qty, onClose, setQty }) {
  return (
    <motion.div initial={{ opacity: 0 }} animate={{ opacity: 1 }} exit={{ opacity: 0 }}
      className="fixed inset-0 bg-slate-950/60 backdrop-blur-sm z-[70] flex items-end justify-center"
      onClick={onClose}>
      <motion.div initial={{ y: 60 }} animate={{ y: 0 }} exit={{ y: 60 }}
        onClick={(e) => e.stopPropagation()}
        className="w-full max-w-lg max-h-[92vh] flex flex-col bg-white rounded-t-[2.5rem] overflow-hidden shadow-2xl">
        <div className="h-52 shrink-0 relative bg-slate-100">
          <img src={foodImage(item)} alt={item.name} className="w-full h-full object-cover" />
          <button onClick={onClose} className="absolute top-4 right-5 w-10 h-10 bg-black/45 backdrop-blur-md text-white rounded-full flex items-center justify-center active:scale-95">
            <X className="w-5 h-5" />
          </button>
          <div className="absolute bottom-4 left-5 bg-white/95 backdrop-blur-md px-3 py-1.5 rounded-xl text-[10px] font-black text-slate-950 shadow-sm flex items-center gap-1.5">
            <Star className="w-4 h-4 fill-yellow-400 stroke-yellow-400" /> 4.9 (180+ reviews)
          </div>
        </div>
        <div className="p-5 space-y-4 overflow-y-auto smooth-scroll">
          <div className="flex items-start justify-between gap-3">
            <div>
              <div className="flex items-center gap-2"><h3 className="text-xl font-black text-slate-900 tracking-tight">{item.name}</h3><VegBadge veg={item.is_veg} /></div>
              <p className="text-2xl font-black text-emerald-600 mt-1">{money(item.price_paise)}</p>
            </div>
            <span className="text-xs font-black text-slate-500 bg-slate-100 px-3 py-1.5 rounded-full">{item.category || 'Menu'}</span>
          </div>
          <p className="text-[11px] font-semibold text-slate-500 leading-relaxed">{item.description || 'Freshly prepared and served hot at the canteen counter.'}</p>
          <div className="grid grid-cols-2 gap-3 bg-slate-50 p-4 rounded-2xl border border-slate-100">
            <div className="flex items-center gap-2"><Clock className="w-4 h-4 text-emerald-600" /><div><p className="text-[9px] font-black uppercase text-slate-400 tracking-wider">Prep time</p><p className="text-xs font-black text-slate-800">15 mins</p></div></div>
            <div className="flex items-center gap-2"><Flame className="w-4 h-4 text-amber-500" /><div><p className="text-[9px] font-black uppercase text-slate-400 tracking-wider">Available</p><p className="text-xs font-black text-slate-800">{item.stock_qty} left</p></div></div>
          </div>
          <div className="flex items-center gap-3">
            <div className="bg-slate-100 rounded-2xl border border-slate-200/50 p-1.5 flex items-center gap-2">
              <button onClick={() => setQty(item.id, Math.max(0, (qty || 0) - 1))} className="w-10 h-10 bg-white rounded-xl font-black active:scale-90">−</button>
              <span className="text-sm font-black min-w-[20px] text-center">{qty || 0}</span>
              <button onClick={() => setQty(item.id, Math.min(item.stock_qty || 99, (qty || 0) + 1))} className="w-10 h-10 bg-white rounded-xl font-black active:scale-90">+</button>
            </div>
            <button onClick={onClose} className="flex-1 bg-emerald-600 text-white font-black py-4 rounded-2xl uppercase tracking-[0.16em] text-[10px] shadow-xl shadow-emerald-200/50 active:scale-[0.98]">
              Add to cart
            </button>
          </div>
        </div>
      </motion.div>
    </motion.div>
  );
}

/* ─── home ───────────────────────────────────────────────────────────────── */
function HomeTab({ user, items, cart, add, remove, setQty, diet, setDiet, category, setCategory, openSearch, openMeal, notifications, setNotifications, goSettings }) {
  const [notifOpen, setNotifOpen] = useState(false);
  const categories = useMemo(() => [...new Set(items.map((i) => i.category).filter(Boolean))], [items]);
  const shown = items.filter((i) =>
    (category === 'all' || i.category === category)
    && (diet === 'all' || (diet === 'veg' ? i.is_veg : !i.is_veg)));

  const markAll = () => setNotifications((ns) => ns.map((n) => ({ ...n, read: true })));

  return (
    <div className="pb-40">
      <header className="sticky top-0 bg-white/90 backdrop-blur-xl border-b border-slate-100 px-5 py-3 flex justify-between items-center z-40">
        <div className="min-w-0 pr-2">
          <p className="text-xs text-slate-400 font-bold">Hello, Welcome! 👋</p>
          <h1 className="text-base font-black text-slate-900 truncate">{user?.name || 'Student'}</h1>
        </div>
        <div className="flex items-center gap-2 shrink-0">
          <a href="https://forms.gle/rW8oeSayeFh1tP5RA" target="_blank" rel="noreferrer" className="w-10 h-10 bg-white rounded-full shadow-sm flex items-center justify-center border border-slate-100"><AlertCircle className="w-5 h-5 text-slate-600" /></a>
          <div className="relative">
            <NotificationBell notifications={notifications} onToggle={() => setNotifOpen(!notifOpen)} />
            {notifOpen && (
              <div className="absolute right-0 mt-3 w-80 max-w-[85vw] bg-white rounded-[2rem] shadow-2xl border border-gray-100 z-50 p-4">
                <div className="flex items-center justify-between mb-2">
                  <h4 className="text-sm font-black">Notifications</h4>
                  <button onClick={markAll} className="text-[10px] font-black text-emerald-600 uppercase">Mark all read</button>
                </div>
                {notifications.length === 0 ? <p className="text-xs text-slate-400 py-4 text-center">No notifications yet</p> : notifications.slice(0, 8).map((n) => (
                  <button key={n.id} onClick={() => { setNotifications((ns) => ns.map((x) => x.id === n.id ? { ...x, read: true } : x)); setNotifOpen(false); }}
                    className={`w-full text-left p-3 rounded-2xl border mb-2 ${n.read ? 'opacity-75 border-transparent' : 'bg-emerald-50/40 border-emerald-100 shadow-sm'}`}>
                    <p className="text-xs font-black text-slate-800">{n.title}</p>
                    <p className="text-[10px] text-slate-500 mt-0.5">{n.body}</p>
                  </button>
                ))}
              </div>
            )}
          </div>
          <button onClick={goSettings} className="w-10 h-10 rounded-full bg-emerald-100 text-emerald-600 flex items-center justify-center font-black text-sm">{(user?.name || 'S')[0].toUpperCase()}</button>
        </div>
      </header>

      <div className="px-5">
        <div onClick={openSearch}
          className="relative flex items-center bg-white rounded-full border border-slate-100 shadow-sm px-4 py-2.5 transition-all focus-within:ring-2 focus-within:ring-emerald-500 cursor-pointer mt-4">
          <Search className="w-5 h-5 text-slate-400 shrink-0 mr-2.5" />
          <span className="flex-1 text-xs font-semibold text-slate-400">Search pizza, sandwich, meals...</span>
          <div className="w-px h-5 bg-slate-200 mx-1.5" />
          <div className="flex items-center gap-1 bg-slate-100 p-0.5 rounded-full shrink-0" onClick={(e) => e.stopPropagation()}>
            {[['veg', '🌱 VEG', 'bg-emerald-600 text-white'], ['non-veg', '🍗 NON-VEG', 'bg-rose-600 text-white']].map(([id, label, active]) => (
              <button key={id} onClick={() => setDiet(diet === id ? 'all' : id)}
                className={`px-2.5 py-1 rounded-full font-black text-[9px] uppercase transition-all ${diet === id ? active + ' shadow-sm' : 'text-slate-600'}`}>{label}</button>
            ))}
          </div>
        </div>
      </div>

      <div className="px-5 mt-5">
        <div className="flex items-center justify-between"><SectionLabel>Categories</SectionLabel>
          <button onClick={openSearch} className="text-xs font-black text-emerald-600 flex items-center gap-0.5">View all <ChevronRight className="w-3.5 h-3.5 stroke-[3]" /></button>
        </div>
      </div>
      <div className="flex gap-2.5 overflow-x-auto px-5 pb-1 pt-3 smooth-scroll">
        {CATS.map(({ id, label, Icon, color }) => (
          <button key={id} onClick={() => setCategory(id)}
            className={`px-4 py-2 rounded-2xl text-xs font-black flex items-center gap-2 whitespace-nowrap transition-all shadow-sm ${
              category === id ? 'bg-emerald-50 border-2 border-emerald-500 text-emerald-700' : 'bg-white text-slate-700 border border-slate-100'}`}>
            <Icon className={`w-4 h-4 ${color}`} /><span>{label}</span>
          </button>
        ))}
      </div>

      <div className="px-5 mt-4">
        <div className="bg-gradient-to-r from-emerald-600 to-emerald-500 rounded-3xl p-4 text-white relative overflow-hidden shadow-md shadow-emerald-500/15">
          <div className="relative z-10 max-w-[70%]">
            <span className="bg-[#FEF08A] text-slate-900 font-black text-[8px] px-2.5 py-0.5 rounded-full uppercase tracking-wider inline-flex items-center gap-1 shadow-sm">☕ CAMPUS CAFE</span>
            <h3 className="text-base font-black tracking-tight mt-1.5 leading-tight text-white">Preorder Meals, Bypass Queue</h3>
            <p className="text-[10px] text-emerald-100/90 font-medium mt-1 leading-snug">Instant digital reservation for Hostel blocks.</p>
            <button onClick={openSearch} className="bg-white text-emerald-800 text-[10px] font-black px-3.5 py-1.5 rounded-full shadow-sm mt-2.5 inline-flex items-center gap-1.5 active:scale-95">
              Preorder Now <span className="w-4 h-4 rounded-full bg-emerald-100 flex items-center justify-center"><ArrowRight className="w-2.5 h-2.5 stroke-[3]" /></span>
            </button>
          </div>
          <div className="absolute -right-1 bottom-0 w-24 h-24 opacity-20 flex items-center justify-center"><Utensils className="w-full h-full text-white" /></div>
        </div>
      </div>

      <div className="px-5 mt-6 flex items-center justify-between">
        <h3 className="text-base font-black text-slate-900 tracking-tight flex items-center gap-2">Today's Selection <span className="w-1.5 h-1.5 rounded-full bg-emerald-500" /></h3>
        <span className="text-[10px] font-black text-slate-700 bg-white border border-slate-100 px-2.5 py-1.5 rounded-full shadow-sm">{shown.length} items available</span>
      </div>
      <p className="px-5 text-[10px] font-bold text-slate-400 mt-1">Available fresh at Hostel & Campus canteens</p>

      <div className="grid grid-cols-2 gap-3 px-5 mt-3">
        {shown.map((it) => {
          const q = cart[it.id] || 0;
          return (
            <div key={it.id} onClick={() => openMeal(it)}
              className="bg-white border border-slate-100 rounded-[1.75rem] p-3 shadow-sm hover:shadow-md transition-all cursor-pointer relative flex flex-col justify-between group">
              <div>
                <div className="w-full h-32 rounded-[1.25rem] overflow-hidden bg-slate-100 relative">
                  <img src={foodImage(it)} alt={it.name} className="w-full h-full object-cover group-hover:scale-105 transition-transform duration-500" />
                  <div className="absolute top-2 left-2 z-10"><VegBadge veg={it.is_veg} /></div>
                  <div className="absolute bottom-2 left-2 bg-white/95 backdrop-blur-md text-slate-800 text-[8px] font-extrabold px-2 py-0.5 rounded-full shadow-sm border border-slate-200/50">🧁 {(it.category || 'menu').toLowerCase()}</div>
                </div>
                <h4 className="text-xs font-black text-slate-900 mt-2.5 truncate leading-snug">{it.name}</h4>
                <p className="text-[10px] font-extrabold text-slate-500 truncate flex items-center gap-1 mt-1.5 leading-snug"><span className="text-rose-500">📍</span> {it.id % 2 ? 'Hostel Block A Canteen' : 'Hostel Block B Mess'}</p>
                <div className="flex items-center gap-1.5 mt-2 text-[9px] font-extrabold leading-snug">
                  <span className="text-emerald-700 bg-emerald-50 px-2 py-0.5 rounded-full flex items-center gap-1"><span className="w-1.5 h-1.5 rounded-full bg-emerald-500 animate-pulse" />Active</span>
                  {it.stock_qty > 0
                    ? <span className="text-amber-800 bg-amber-50 px-2 py-0.5 rounded-full">🔥 {it.stock_qty} left</span>
                    : <span className="text-red-700 bg-red-50 px-2 py-0.5 rounded-full">Out of Stock</span>}
                </div>
              </div>
              <div className="mt-3 pt-2 border-t border-slate-100 flex items-center justify-between" onClick={(e) => e.stopPropagation()}>
                <span className="text-sm font-black text-emerald-600">{money(it.price_paise)}</span>
                {q > 0 ? (
                  <div className="bg-emerald-50 border border-emerald-200 rounded-full px-2 py-0.5 flex items-center gap-1.5">
                    <button onClick={() => remove(it.id)} className="w-5 h-5 rounded-full text-emerald-800 font-black active:scale-90">−</button>
                    <span className="text-xs font-black text-emerald-900 min-w-[14px] text-center">{q}</span>
                    <button onClick={() => add(it.id)} className="w-5 h-5 bg-emerald-600 text-white rounded-full font-black active:scale-90">+</button>
                  </div>
                ) : (
                  <button onClick={() => add(it.id)} className="w-8 h-8 rounded-full bg-emerald-600 text-white flex items-center justify-center font-black shadow-md shadow-emerald-600/25 active:scale-90"><Plus className="w-4 h-4 stroke-[3]" /></button>
                )}
              </div>
            </div>
          );
        })}
        {shown.length === 0 && <div className="col-span-2 py-16 text-center text-slate-400"><Search className="w-10 h-10 mx-auto opacity-40" /><p className="text-sm font-bold mt-2">Nothing found</p><p className="text-xs">Try another filter</p></div>}
      </div>
    </div>
  );
}

/* ─── search ─────────────────────────────────────────────────────────────── */
function SearchScreen({ items, cart, add, remove, onClose, openMeal }) {
  const [q, setQ] = useState('');
  const [diet, setDiet] = useState('all');
  const [sort, setSort] = useState('recommended');
  const popular = ['Pizza 🍕', 'Sandwich 🥪', 'Cold Coffee ☕', 'Veg Thali 🍱', 'Burger 🍔', 'Dosa 🥞', 'Fries 🍟'];
  const shown = items
    .filter((i) => !q || i.name.toLowerCase().includes(q.toLowerCase()) || i.description?.toLowerCase().includes(q.toLowerCase()))
    .filter((i) => diet === 'all' || (diet === 'veg' ? i.is_veg : !i.is_veg))
    .sort((a, b) => sort === 'low' ? a.price_paise - b.price_paise : sort === 'high' ? b.price_paise - a.price_paise : a.id - b.id);

  return (
    <div className="min-h-screen pb-32">
      <TopBar title="Search" onBack={onClose} />
      <div className="px-4">
        <div className="flex items-center bg-white rounded-full border border-slate-100 shadow-sm px-4 py-2.5 focus-within:ring-2 focus-within:ring-emerald-500">
          <Search className="w-5 h-5 text-slate-400 mr-2.5" />
          <input autoFocus value={q} onChange={(e) => setQ(e.target.value)} placeholder="Search pizza, sandwich, meals..." className="flex-1 bg-transparent outline-none text-xs font-semibold min-w-0" />
          {q && <button onClick={() => setQ('')} className="text-slate-400"><X className="w-4 h-4" /></button>}
        </div>
        <div className="flex gap-2 overflow-x-auto mt-3 pb-1 smooth-scroll">
          {[['all', 'All Food Items'], ['veg', '🌱 VEG'], ['non-veg', '🍗 NON-VEG']].map(([id, label]) => (
            <button key={id} onClick={() => setDiet(id)} className={`px-3.5 py-2 rounded-full text-[10px] font-extrabold whitespace-nowrap border transition-all ${diet === id ? 'bg-emerald-600 text-white border-emerald-600' : 'bg-white border-slate-200 text-slate-600'}`}>{label}</button>
          ))}
        </div>
        <div className="flex gap-2 overflow-x-auto mt-2 pb-1 smooth-scroll">
          {[['recommended', 'Recommended'], ['low', 'Price: Low to High'], ['high', 'Price: High to Low']].map(([id, label]) => (
            <button key={id} onClick={() => setSort(id)} className={`px-3 py-1.5 rounded-full text-[10px] font-extrabold whitespace-nowrap ${sort === id ? 'bg-emerald-50 text-emerald-700 border border-emerald-500' : 'bg-slate-100 text-slate-500'}`}>{label}</button>
          ))}
        </div>
        {!q && <>
          <p className="text-[10px] font-black uppercase tracking-widest text-slate-400 mt-5">Popular Searches</p>
          <div className="flex flex-wrap gap-2 mt-2">
            {popular.map((p) => <button key={p} onClick={() => setQ(p.replace(/\s\S+$/, ''))} className="px-3.5 py-1.5 rounded-full bg-white border border-slate-200 text-[10px] font-extrabold hover:border-emerald-500">{p}</button>)}
          </div>
        </>}
        <div className="flex items-center justify-between mt-5">
          <p className="text-[10px] font-black uppercase tracking-widest text-slate-400">{q ? 'Search Results' : 'All Food Items'}</p>
          <span className="text-[10px] font-black text-slate-500">{shown.length} items available</span>
        </div>
        {(q || diet !== 'all') && <button onClick={() => { setQ(''); setDiet('all'); }} className="text-[10px] font-black text-emerald-600 mt-1">Clear Search</button>}
        <div className="flex flex-col gap-3 mt-3">
          {shown.map((it) => {
            const qty = cart[it.id] || 0;
            return (
              <div key={it.id} onClick={() => openMeal(it)} className="flex items-center gap-3 bg-white border border-slate-100 rounded-3xl p-3 shadow-sm cursor-pointer">
                <img src={foodImage(it)} alt={it.name} className="w-16 h-16 rounded-2xl object-cover shrink-0" />
                <div className="flex-1 min-w-0">
                  <p className="text-sm font-black text-slate-900 truncate flex items-center gap-1.5">{it.name} {it.is_veg ? <Leaf className="w-3 h-3 text-emerald-600" /> : <Flame className="w-3 h-3 text-rose-600" />}</p>
                  <p className="text-[10px] text-slate-500 truncate mt-0.5">{it.description}</p>
                  <p className="text-[10px] font-black text-emerald-600 mt-1">{it.category} · {money(it.price_paise)}</p>
                </div>
                <div onClick={(e) => e.stopPropagation()}>
                  {qty ? <div className="bg-emerald-50 border border-emerald-200 rounded-full px-2 py-0.5 flex items-center gap-1.5">
                    <button onClick={() => remove(it.id)} className="w-5 h-5 rounded-full text-emerald-800 font-black">−</button>
                    <span className="text-xs font-black min-w-[14px] text-center">{qty}</span>
                    <button onClick={() => add(it.id)} className="w-5 h-5 bg-emerald-600 text-white rounded-full font-black">+</button>
                  </div> : <button onClick={() => add(it.id)} className="w-8 h-8 rounded-full bg-emerald-600 text-white flex items-center justify-center font-black shadow-md"><Plus className="w-4 h-4 stroke-[3]" /></button>}
                </div>
              </div>
            );
          })}
          {shown.length === 0 && <div className="py-16 text-center text-slate-400"><Search className="w-10 h-10 mx-auto opacity-40" /><p className="text-sm font-bold mt-2">No matching items found</p></div>}
        </div>
      </div>
    </div>
  );
}

/* ─── cart / checkout ────────────────────────────────────────────────────── */
function CartTab({ items, cart, add, remove, clear, user, payment, setPayment, payInfo, setPayInfo, setError, openOrders }) {
  const lines = items.filter((i) => cart[i.id]);
  const total = lines.reduce((s, i) => s + i.price_paise * cart[i.id], 0);
  const count = lines.reduce((s, i) => s + cart[i.id], 0);

  async function proceed() {
    setPayment('creating'); setError('');
    try {
      const list = lines.map((i) => ({ menuItemId: i.id, qty: cart[i.id] }));
      const { order } = await api.createOrder(list);
      const pay = await api.createPayment(order.id);
      setPayInfo({ orderId: order.id, sessionId: pay.paymentSessionId, tokenNo: order.token_no, total });
      setPayment('processing');
    } catch (e) { setError(e.message); setPayment('failed'); }
  }
  function openCashfree() {
    if (!window.Cashfree) { setError('Cashfree SDK not loaded'); setPayment('failed'); return; }
    const cashfree = window.Cashfree({ mode: 'sandbox' });
    cashfree.checkout({ paymentSessionId: payInfo.sessionId, redirectTarget: '_modal' })
      .then(async () => {
        for (let i = 0; i < 6; i++) {
          const s = await api.paymentStatus(payInfo.orderId);
          if (s.paymentStatus === 'PAID') { setPayment('success'); clear(); return; }
          await new Promise((r) => setTimeout(r, 1500));
        }
        setPayment('pending');
      })
      .catch(() => setPayment('failed'));
  }

  if (payment === 'creating' || payment === 'processing') {
    return (
      <div className="h-full flex flex-col items-center justify-center gap-4 px-6 text-center">
        <div className="w-16 h-16 bg-emerald-50 rounded-full flex items-center justify-center"><Sparkles className="w-8 h-8 text-emerald-600 animate-spin" /></div>
        <h3 className="text-lg font-black">Setting up your payment…</h3>
        <p className="text-xs text-slate-500">Creating order and opening secure Cashfree checkout. Please wait.</p>
        <button onClick={() => { setPayment('idle'); setPayInfo(null); }} className="text-xs font-black text-slate-500 underline">Cancel</button>
      </div>
    );
  }
  if (payment === 'success') {
    return (
      <div className="h-full flex flex-col items-center justify-center gap-5 px-6 text-center pb-20">
        <div className="w-20 h-20 bg-emerald-600 rounded-full flex items-center justify-center shadow-xl shadow-emerald-200/50"><Check className="w-10 h-10 text-white stroke-[4]" /></div>
        <div><h3 className="text-2xl font-black text-slate-900">Payment Successful!</h3><p className="text-xs text-slate-500 mt-1">Your meal is reserved. Show this token at the counter.</p></div>
        <div className="w-full max-w-xs bg-emerald-50 border border-emerald-100 rounded-2xl p-5">
          <p className="text-[10px] font-black uppercase tracking-widest text-emerald-700">Your token number</p>
          <p className="text-4xl font-black font-mono text-emerald-700 mt-1">#{payInfo?.tokenNo}</p>
          <p className="text-[10px] text-slate-500 mt-2">Order #{payInfo?.orderId} · {money(payInfo?.total || 0)} paid</p>
        </div>
        <div className="grid grid-cols-2 gap-3 w-full max-w-xs">
          <button onClick={openOrders} className="bg-emerald-600 text-white font-black py-3.5 rounded-2xl text-xs uppercase tracking-wider active:scale-[0.98]">View Order Details</button>
          <button onClick={() => { setPayment('idle'); setPayInfo(null); }} className="bg-slate-900 text-white font-black py-3.5 rounded-2xl text-xs uppercase tracking-wider active:scale-[0.98]">Back to Dashboard</button>
        </div>
      </div>
    );
  }
  if (payment === 'failed' || payment === 'pending') {
    return (
      <div className="h-full flex flex-col items-center justify-center gap-4 px-6 text-center pb-20">
        <div className={`w-20 h-20 rounded-full flex items-center justify-center ${payment === 'pending' ? 'bg-amber-100' : 'bg-rose-100'}`}>
          {payment === 'pending' ? <Clock className="w-10 h-10 text-amber-600" /> : <X className="w-10 h-10 text-rose-600" />}
        </div>
        <h3 className="text-xl font-black">{payment === 'pending' ? 'Payment pending' : 'Payment failed'}</h3>
        <p className="text-xs text-slate-500 max-w-xs">{payment === 'pending' ? 'We are verifying your payment. Check My Orders in a minute.' : 'The payment could not be completed. No amount was charged.'}</p>
        <div className="grid grid-cols-2 gap-3 w-full max-w-xs">
          <button onClick={proceed} className="bg-emerald-600 text-white font-black py-3.5 rounded-2xl text-xs uppercase">Retry</button>
          <button onClick={() => { setPayment('idle'); setPayInfo(null); }} className="bg-slate-900 text-white font-black py-3.5 rounded-2xl text-xs uppercase">Back to Dashboard</button>
        </div>
        {payInfo && <button onClick={openCashfree} className="text-xs font-black text-emerald-600 underline">Open payment window again</button>}
      </div>
    );
  }

  return (
    <div className="h-full flex flex-col min-h-0">
      <div className="px-4 pt-4 pb-4 shrink-0 flex items-center justify-between border-b border-slate-100">
        <div className="space-y-1"><h2 className="text-xl font-black text-slate-900 tracking-tight">Checkout Summary</h2><p className="text-[10px] font-black uppercase tracking-widest text-slate-400">{count} {count === 1 ? 'ITEM' : 'ITEMS'}</p></div>
        {count > 0 && <button onClick={clear} className="flex items-center gap-1 text-[10px] font-black text-rose-600 bg-rose-50 px-3 py-2 rounded-full uppercase"><Trash2 className="w-3.5 h-3.5" /> Clear</button>}
      </div>
      <div className="flex-1 overflow-y-auto px-4 pb-40 smooth-scroll">
        <div className="bg-white border border-slate-100 rounded-3xl p-4 shadow-sm">
          <div className="flex items-center gap-3">
            <div className="w-12 h-12 rounded-2xl bg-emerald-100 text-emerald-700 flex items-center justify-center font-black">{user?.name?.[0] || 'S'}</div>
            <div className="min-w-0"><p className="text-sm font-black truncate">{user?.name}</p><p className="text-[10px] text-slate-500 truncate">{user?.email}</p></div>
            <span className="ml-auto text-[9px] font-black uppercase text-emerald-700 bg-emerald-50 px-2 py-1 rounded-full">Student</span>
          </div>
          <div className="mt-3 pt-3 border-t border-slate-100 flex items-center gap-2 text-[10px] font-bold text-slate-500"><MapPin className="w-4 h-4 text-rose-500" /> TimeToMeal Main Canteen · Hostel Block A</div>
        </div>
        {lines.length === 0 ? (
          <div className="py-20 text-center"><ShoppingCart className="w-12 h-12 mx-auto text-slate-300" /><p className="text-sm font-black text-slate-700 mt-3">Your cart is empty</p><p className="text-xs text-slate-400 mt-1">Add items from the Home tab to get started.</p></div>
        ) : (
          <div className="mt-4 flex flex-col gap-3">
            {lines.map((i) => (
              <div key={i.id} className="flex items-center gap-3 bg-white border border-slate-100 rounded-2xl p-3 shadow-sm">
                <img src={foodImage(i)} alt={i.name} className="w-14 h-14 rounded-xl object-cover shrink-0" />
                <div className="flex-1 min-w-0 space-y-1 leading-snug">
                  <p className="text-xs font-black truncate">{i.name}</p>
                  <p className="text-[11px] text-slate-500">{money(i.price_paise)} each</p>
                  <p className="text-[11px] font-black text-emerald-600">{money(i.price_paise * cart[i.id])}</p>
                </div>
                <div className="flex items-center gap-1 bg-slate-100 rounded-xl p-1">
                  <button onClick={() => remove(i.id)} className="w-7 h-7 bg-white rounded-lg font-black active:scale-90">−</button>
                  <span className="text-xs font-black w-4 text-center">{cart[i.id]}</span>
                  <button onClick={() => add(i.id)} className="w-7 h-7 bg-white rounded-lg font-black active:scale-90">+</button>
                </div>
              </div>
            ))}
          </div>
        )}
      </div>
      <div className="fixed bottom-[5.4rem] left-1/2 -translate-x-1/2 w-[calc(100%-1.5rem)] max-w-xl bg-white/95 backdrop-blur-xl border border-slate-200/80 rounded-3xl p-3.5 shadow-2xl z-50 space-y-3">
        <div className="flex justify-between items-center px-1">
          <div className="space-y-0.5"><p className="text-[10px] font-black uppercase tracking-wider text-slate-400">Total Payable</p><p className="text-xl font-black text-emerald-600 leading-tight">{money(total)}</p></div>
          <div className="text-right space-y-0.5"><p className="text-[10px] font-black uppercase tracking-wider text-slate-400">Gateway</p><p className="text-xs font-black text-slate-800">Cashfree PG</p></div>
        </div>
        <SwipeToPayControl amount={total} disabled={count === 0} onSuccess={proceed} />
      </div>
    </div>
  );
}

/* ─── orders + sub pages ─────────────────────────────────────────────────── */
function OrdersTab({ openDetail, openReceipt, openCancel, openRate, refreshKey }) {
  const [orders, setOrders] = useState(null);
  useEffect(() => { api.myOrders().then((d) => setOrders(d.orders)).catch(() => setOrders([])); }, [refreshKey]);
  const CANCELLED = readJSON('hb_local_cancels', []);

  return (
    <div className="h-full flex flex-col min-h-0">
      <div className="px-4 pt-5 pb-3 shrink-0"><h2 className="text-xl font-black text-slate-900 tracking-tight">Active Orders</h2><p className="text-[10px] font-black uppercase tracking-widest text-slate-400">Track your meals</p></div>
      <div className="flex-1 overflow-y-auto px-4 pb-40 space-y-4 smooth-scroll">
        {!orders && <p className="text-center text-xs text-slate-400 py-12">Loading orders…</p>}
        {orders?.length === 0 && <div className="py-20 text-center"><Receipt className="w-12 h-12 mx-auto text-slate-300" /><p className="text-sm font-black mt-3">No orders yet</p><p className="text-xs text-slate-400 mt-1">Preorder from Home — your tokens appear here.</p></div>}
        {orders?.map((o) => {
          const status = CANCELLED.includes(o.id) ? 'CANCELLED' : o.status;
          const done = ['COMPLETED', 'READY'].includes(status);
          return (
            <div key={o.id} className="bg-white border border-slate-200 rounded-3xl p-4 shadow-sm space-y-4">
              <div className="flex justify-between items-start">
                <div><p className="text-[10px] text-gray-400 font-black uppercase tracking-wider">Token Number</p><p className="text-xl font-black text-slate-900">#{o.token_no}</p></div>
                <div className="text-right"><p className="text-[10px] text-gray-400 font-black uppercase tracking-wider">Total Price</p><p className="text-xl font-black">{money(o.total_paise)}</p></div>
              </div>
              <div className="flex justify-between items-center py-2 border-t border-slate-100">
                <span className="flex items-center gap-1.5 text-xs text-slate-500 font-bold"><Clock className="w-4 h-4 text-slate-400" />{new Date(o.placed_at).toLocaleString()}</span>
                <span className={`px-2.5 py-1 text-[10px] font-black uppercase tracking-wider rounded-full border ${pillStatus(status)}`}>{done ? 'Completed' : status === 'CANCELLED' ? 'Cancelled' : 'Pending Pickup'}</span>
              </div>
              <div className="grid grid-cols-2 gap-3.5 pt-1">
                <button onClick={() => openRate(o)} className="bg-white border border-amber-400 text-amber-600 font-extrabold py-3 rounded-2xl text-xs uppercase tracking-wider flex items-center justify-center gap-1.5 shadow-sm"><Star className="w-3.5 h-3.5 fill-amber-400 animate-pulse" /> Rate Order</button>
                <button onClick={() => openDetail(o)} className="bg-emerald-600 text-white font-extrabold py-3 rounded-2xl text-xs uppercase tracking-wider shadow-sm active:scale-[0.98] flex items-center justify-center gap-1.5"><Utensils className="w-3.5 h-3.5" /> View Details</button>
              </div>
              <div className="flex gap-2">
                <button onClick={() => openReceipt(o)} className="flex-1 text-[10px] font-black text-slate-500 underline">View Receipt</button>
                {!done && status !== 'CANCELLED' && <button onClick={() => openCancel(o)} className="flex-1 text-[10px] font-black text-rose-600 underline">Cancel Order</button>}
              </div>
            </div>
          );
        })}
      </div>
    </div>
  );
}

function OrderDetail({ order, onBack, onReceipt, onCancel, onRate }) {
  const [detail, setDetail] = useState(null);
  useEffect(() => { if (order) api.getOrder(order.id).then(setDetail).catch(() => setDetail({ items: [] })); }, [order]);
  if (!order) return null;
  const CANCELLED = readJSON('hb_local_cancels', []);
  const status = CANCELLED.includes(order.id) ? 'CANCELLED' : order.status;
  const steps = ['PLACED', 'ACCEPTED', 'PREPARING', 'READY', 'COMPLETED'];
  const idx = steps.indexOf(status);

  return (
    <div className="min-h-screen pb-24">
      <TopBar title={`Order #${order.id}`} onBack={onBack} />
      <div className="px-4 space-y-4">
        <div className="bg-white rounded-[2rem] border border-gray-100 p-4 shadow-sm">
          <div className="flex items-center justify-between">
            <div><p className="text-[10px] font-black uppercase tracking-widest text-emerald-600 bg-emerald-50 px-2.5 py-1 rounded-full">Token #{order.token_no}</p><p className="text-xl font-black mt-2">Track your order</p></div>
            <span className={`px-3 py-1.5 rounded-full border text-[10px] font-black uppercase ${pillStatus(status)}`}>{status}</span>
          </div>
          <div className="flex items-center justify-between mt-5 relative">
            <div className="absolute left-[10%] right-[10%] top-4 h-1 bg-gray-100 rounded-full" />
            <div className="absolute left-[10%] top-4 h-1 bg-emerald-500 rounded-full transition-all duration-700" style={{ width: `${Math.max(0, Math.min(100, (idx / 4) * 80))}%` }} />
            {['Placed', 'Preparing', 'Ready'].map((label, i) => (
              <div key={label} className="relative z-10 flex flex-col items-center gap-1.5 w-1/3">
                <div className={`w-10 h-10 rounded-2xl flex items-center justify-center transition-all ${i <= Math.min(idx, 2) ? 'bg-emerald-600 text-white ring-4 ring-emerald-100 scale-105 shadow-lg' : 'bg-gray-100 text-gray-400'}`}>
                  {i === 0 ? <Receipt className="w-5 h-5" /> : i === 1 ? <Utensils className="w-5 h-5" /> : <Bell className="w-5 h-5" />}
                </div>
                <p className="text-[9px] font-black uppercase text-slate-600">{label}</p>
              </div>
            ))}
          </div>
          {status === 'READY' && <div className="mt-5 p-4 bg-emerald-500 text-white rounded-2xl flex items-center justify-between shadow-lg animate-pulse"><span className="text-sm font-black">Your Meal is Ready for Pickup!</span><span className="bg-white text-emerald-700 text-[10px] font-black px-3 py-1.5 rounded-xl">Counter #1</span></div>}
        </div>

        <div className="bg-white rounded-[1.75rem] border border-slate-100 p-4 shadow-sm">
          <p className="text-[10px] font-black uppercase tracking-widest text-slate-400 mb-2">Order information</p>
          <div className="grid grid-cols-2 gap-3 text-xs">
            <div><p className="text-slate-400 text-[10px]">Date & time</p><p className="font-black">{new Date(order.placed_at).toLocaleString()}</p></div>
            <div><p className="text-slate-400 text-[10px]">Canteen</p><p className="font-black">TimeToMeal Main</p></div>
            <div><p className="text-slate-400 text-[10px]">Order type</p><p className="font-black">Online · Paid in full</p></div>
            <div><p className="text-slate-400 text-[10px]">Amount</p><p className="font-black text-emerald-600">{money(order.total_paise)}</p></div>
          </div>
        </div>
        <div className="bg-white rounded-[1.75rem] border border-slate-100 p-4 shadow-sm">
          <p className="text-[10px] font-black uppercase tracking-widest text-slate-400 mb-2">Ordered items</p>
          {detail?.items?.map((it, i) => (
            <div key={i} className="flex items-center gap-3 py-2 border-b border-slate-100 last:border-0">
              <img src={foodImage({ name: it.name })} className="w-10 h-10 rounded-xl object-cover" alt="" />
              <div className="flex-1"><p className="text-xs font-black">{it.name}</p><p className="text-[10px] text-slate-500">Qty {it.qty} × {money(it.price_paise_snapshot)}</p></div>
              <p className="text-xs font-black">{money(it.qty * it.price_paise_snapshot)}</p>
            </div>
          ))}
        </div>
        <div className="grid grid-cols-2 gap-3">
          <button onClick={onReceipt} className="bg-white border border-slate-200 text-slate-700 font-black py-3.5 rounded-2xl text-xs uppercase flex items-center justify-center gap-2"><Printer className="w-4 h-4" /> View Receipt</button>
          <button onClick={onRate} className="bg-white border border-amber-400 text-amber-600 font-black py-3.5 rounded-2xl text-xs uppercase flex items-center justify-center gap-2"><Star className="w-4 h-4 fill-amber-400" /> Rate Order</button>
        </div>
        {!['COMPLETED', 'CANCELLED'].includes(status) && <button onClick={onCancel} className="w-full bg-rose-50 text-rose-600 font-black py-3.5 rounded-2xl text-xs uppercase">Cancel Order</button>}
      </div>
    </div>
  );
}

function ReceiptPage({ order, items, onBack }) {
  const CANCELLED = readJSON('hb_local_cancels', []);
  const cancelled = CANCELLED.includes(order.id);
  return (
    <div className="min-h-screen pb-24">
      <TopBar title="Receipt" onBack={onBack} />
      <div className="px-4">
        <div className="print-area bg-white border border-slate-200 rounded-[2rem] p-5 shadow-sm font-mono">
          <div className="text-center border-b-2 border-dashed border-slate-300 pb-4">
            <p className="text-sm font-black tracking-widest">TIMETOMEAL MAIN CANTEEN</p>
            <p className="text-[10px] text-slate-500 mt-1">Hostel Block A · Digital Receipt</p>
          </div>
          <div className="text-center py-5">
            <p className="text-[9px] text-slate-400 uppercase tracking-widest">Token Code</p>
            <p className="text-4xl font-black text-emerald-600">#{order.token_no}</p>
          </div>
          <div className="border-t border-dashed border-slate-300 pt-3 space-y-2 text-[11px]">
            <div className="flex justify-between"><span className="text-slate-500">Order</span><span>#{order.id}</span></div>
            <div className="flex justify-between"><span className="text-slate-500">Date</span><span>{new Date(order.placed_at).toLocaleString()}</span></div>
            <div className="flex justify-between"><span className="text-slate-500">Status</span><span>{cancelled ? 'CANCELLED' : order.status}</span></div>
          </div>
          <div className="border-t border-dashed border-slate-300 mt-3 pt-3 space-y-2 text-[11px]">
            {items?.map((it, i) => <div key={i} className="flex justify-between"><span>{it.qty} × {it.name}</span><span>{money(it.qty * it.price_paise_snapshot)}</span></div>)}
          </div>
          <div className="border-t-2 border-dashed border-slate-300 mt-3 pt-3 flex justify-between text-sm font-black"><span>Due at counter</span><span className="text-emerald-600">{cancelled ? 'REFUNDED' : money(order.total_paise)}</span></div>
          <div className="text-center border-t border-dashed border-slate-300 mt-4 pt-4 text-[10px] font-black tracking-wider">SHOW TOKEN AT COUNTER TO PICK UP</div>
        </div>
        <button onClick={() => window.print()} className="print-hidden mt-4 w-full bg-emerald-600 text-white font-black py-4 rounded-2xl text-xs uppercase tracking-widest flex items-center justify-center gap-2"><Printer className="w-4 h-4" /> Print Receipt</button>
      </div>
    </div>
  );
}

function CancelPage({ order, onBack, onDone }) {
  const reasons = ['Ordered by mistake', 'Changed my mind', 'Long waiting time', 'Payment issue', 'Other'];
  const [reason, setReason] = useState(reasons[0]);
  const [comment, setComment] = useState('');
  const [sent, setSent] = useState(false);
  if (sent) return (
    <div className="min-h-screen flex flex-col items-center justify-center gap-4 px-6 text-center">
      <div className="w-20 h-20 bg-emerald-600 rounded-full flex items-center justify-center"><CheckCircle className="w-10 h-10 text-white" /></div>
      <h3 className="text-xl font-black">Order cancelled</h3>
      <p className="text-xs text-slate-500">Refund status: <b className="text-emerald-600">Processed (3-5 Days)</b></p>
      <p className="text-sm font-black font-mono">REF-{String(order.id).padStart(6, '0')}</p>
      <button onClick={onDone} className="mt-3 bg-slate-900 text-white font-black px-8 py-3.5 rounded-2xl text-xs uppercase">Done</button>
    </div>
  );
  return (
    <div className="min-h-screen pb-24">
      <TopBar title="Cancel Order" onBack={onBack} />
      <div className="px-4 space-y-4">
        <div className="bg-amber-50 border border-amber-100 rounded-2xl p-4"><p className="text-xs font-black text-amber-800">Refund Guarantee</p><p className="text-[11px] text-amber-700 mt-1">Full refund to your original payment method within 3-5 working days.</p></div>
        <div className="bg-white rounded-2xl border border-slate-100 p-4 shadow-sm">
          <p className="text-[10px] font-black uppercase tracking-widest text-slate-400 mb-2">Order summary</p>
          <p className="text-sm font-black">#{order.token_no} · {money(order.total_paise)}</p>
        </div>
        <div className="bg-white rounded-[1.75rem] border border-slate-100 p-4 shadow-sm">
          <p className="text-[10px] font-black uppercase tracking-widest text-slate-400 mb-2">Reason for cancellation</p>
          {reasons.map((r) => (
            <button key={r} onClick={() => setReason(r)} className={`w-full flex items-center gap-3 p-3 rounded-2xl border mb-2 text-left text-xs font-bold ${reason === r ? 'bg-emerald-50 border-emerald-500 shadow-sm' : 'border-slate-100'}`}>
              <span className={`w-4 h-4 rounded-full border-2 ${reason === r ? 'border-emerald-600 bg-emerald-600' : 'border-slate-300'}`} />{r}
            </button>
          ))}
          <textarea value={comment} onChange={(e) => setComment(e.target.value)} placeholder="Additional comments (optional)" rows={3} className="w-full mt-2 border border-slate-200 rounded-2xl p-3 text-xs outline-none focus:border-emerald-500 resize-none" />
        </div>
        <button onClick={() => {
          const c = readJSON('hb_local_cancels', []); localStorage.setItem('hb_local_cancels', JSON.stringify([...c, order.id])); setSent(true);
        }} className="w-full bg-rose-600 text-white font-black py-4 rounded-2xl text-xs uppercase tracking-widest">Submit Cancellation</button>
      </div>
    </div>
  );
}

function RatePage({ order, onBack, onDone }) {
  const [stars, setStars] = useState(5);
  const [comment, setComment] = useState('');
  const [thanks, setThanks] = useState(false);
  if (thanks) return <div className="min-h-screen flex flex-col items-center justify-center gap-4"><div className="w-20 h-20 bg-amber-100 rounded-full flex items-center justify-center"><Star className="w-10 h-10 fill-amber-400 text-amber-400" /></div><h3 className="text-xl font-black">Thank You!</h3><p className="text-xs text-slate-500">Your feedback helps the canteen improve.</p><button onClick={onDone} className="bg-slate-900 text-white font-black px-8 py-3 rounded-2xl text-xs uppercase">Done</button></div>;
  return (
    <div className="min-h-screen pb-24">
      <TopBar title="Rate Order" onBack={onBack} />
      <div className="px-4 space-y-5">
        <div className="bg-white rounded-[1.75rem] border border-slate-100 p-5 shadow-sm text-center">
          <p className="text-sm font-black">How was your meal?</p>
          <p className="text-xs text-slate-500 mt-1">Order #{order.token_no}</p>
          <div className="flex justify-center gap-2 mt-5">
            {[1, 2, 3, 4, 5].map((s) => <button key={s} onClick={() => setStars(s)} className="active:scale-90"><Star className={`w-9 h-9 ${s <= stars ? 'fill-amber-400 stroke-amber-400' : 'text-slate-200'}`} /></button>)}
          </div>
          <textarea value={comment} onChange={(e) => setComment(e.target.value)} placeholder="Tell us more (optional)" rows={4} className="w-full mt-5 border border-slate-200 rounded-2xl p-3 text-xs outline-none focus:border-emerald-500 resize-none" />
          <button onClick={() => { const r = readJSON(ratingKey, {}); r[order.id] = { stars, comment }; localStorage.setItem(ratingKey, JSON.stringify(r)); setThanks(true); }} className="w-full bg-emerald-600 text-white font-black py-4 rounded-2xl text-xs uppercase tracking-widest mt-4">Submit Rating</button>
        </div>
      </div>
    </div>
  );
}

/* ─── profile (for the spotlight nav's user icon) ────────────────────────── */
function ProfileTab({ user, vegOnly, setVegOnly, goOrders, openSettings, onLogout }) {
  return (
    <div className="min-h-screen pb-36">
      <header className="sticky top-0 bg-white/90 backdrop-blur-xl border-b border-slate-100 px-5 py-4 z-40">
        <h1 className="text-lg font-black text-slate-900 tracking-tight">Profile</h1>
        <p className="text-[10px] font-black uppercase tracking-widest text-slate-400">Your account</p>
      </header>
      <div className="px-4 pt-4 space-y-4">
        <div className="bg-white border border-slate-100 rounded-[1.75rem] p-5 shadow-sm flex items-center gap-4">
          <div className="w-16 h-16 rounded-full bg-emerald-100 text-emerald-600 flex items-center justify-center font-black text-2xl shrink-0">{(user?.name || 'S')[0].toUpperCase()}</div>
          <div className="min-w-0"><p className="text-base font-black truncate">{user?.name}</p><p className="text-[11px] text-slate-500 truncate">{user?.email}</p><span className="inline-block mt-1.5 text-[9px] font-black uppercase text-emerald-700 bg-emerald-50 px-2 py-0.5 rounded-full">Registered student</span></div>
        </div>
        <div className="bg-white border border-slate-100 rounded-[1.5rem] shadow-sm overflow-hidden divide-y divide-slate-100">
          <button onClick={() => setVegOnly(!vegOnly)} className="w-full flex items-center gap-3 p-4 text-left">
            <span className="p-2.5 rounded-2xl bg-slate-100"><Leaf className="w-5 h-5 text-emerald-600" /></span>
            <span className="flex-1 text-sm font-bold">Veg Mode</span>
            <span className={`w-12 h-6 rounded-full relative transition-colors ${vegOnly ? 'bg-emerald-600' : 'bg-slate-300'}`}><span className={`absolute top-0.5 w-5 h-5 bg-white rounded-full shadow transition-all ${vegOnly ? 'left-6' : 'left-0.5'}`} /></span>
          </button>
          <button onClick={goOrders} className="w-full flex items-center gap-3 p-4 text-left">
            <span className="p-2.5 rounded-2xl bg-slate-100"><Receipt className="w-5 h-5" /></span>
            <span className="flex-1 text-sm font-bold">My Orders</span><ChevronRight className="w-4 h-4 text-slate-300" />
          </button>
          <button onClick={openSettings} className="w-full flex items-center gap-3 p-4 text-left">
            <span className="p-2.5 rounded-2xl bg-slate-100"><Settings className="w-5 h-5" /></span>
            <span className="flex-1 text-sm font-bold">Settings</span><ChevronRight className="w-4 h-4 text-slate-300" />
          </button>
        </div>
        <button onClick={onLogout} className="w-full bg-rose-50 text-rose-600 font-black py-4 rounded-2xl text-xs uppercase tracking-widest flex items-center justify-center gap-2"><LogOut className="w-4 h-4" /> End Security Session</button>
      </div>
    </div>
  );
}

/* ─── settings (v3 full-screen style) ────────────────────────────────────── */
function SettingsPage({ user, vegOnly, setVegOnly, goOrders, onLogout, onClose }) {
  const [sub, setSub] = useState(null);
  const [ratings, setRatings] = useState(true);
  const [theme, setTheme] = useState('light');
  const [toast, setToast] = useState('');

  const toggleTheme = () => {
    const next = theme === 'light' ? 'dark' : 'light';
    setTheme(next); document.documentElement.classList.toggle('dark', next === 'dark'); setToast(`Appearance: ${next}`);
  };
  const showToast = (msg) => { setToast(msg); setTimeout(() => setToast(''), 1800); };

  const Row = ({ icon, label, value, onClick, danger }) => (
    <button onClick={onClick || (() => showToast(`${label} — coming soon`))} className={`w-full flex items-center gap-3 p-4 hover:bg-slate-50 text-left ${danger ? 'text-rose-600' : ''}`}>
      <span className={`p-2.5 rounded-2xl bg-slate-100 ${danger ? 'text-rose-600' : 'group-hover:bg-emerald-50'}`}>{icon}</span>
      <span className="flex-1 text-sm font-bold">{label}</span>
      {value && <span className="text-[10px] font-black text-slate-400">{value}</span>}
      <ChevronRight className="w-4 h-4 text-slate-300" />
    </button>
  );
  const Group = ({ title, children }) => (
    <div className="mt-5">
      <div className="flex items-center gap-2 mb-2"><span className="w-1 h-4 bg-rose-500 rounded-full" /><h3 className="text-sm font-black">{title}</h3></div>
      <div className="bg-white dark:bg-slate-900 rounded-[1.5rem] border border-gray-100 dark:border-slate-800 divide-y divide-gray-100 dark:divide-slate-800 shadow-sm overflow-hidden">{children}</div>
    </div>
  );

  if (sub) {
    const content = {
      payment_methods: { title: 'Payment methods', body: 'Pay securely with UPI via Cashfree. No wallet needed — each order is paid in full.' },
      addresses: { title: 'Address book', body: 'Pickup point: TimeToMeal Main Canteen, Hostel Block A. More pickup points coming soon.' },
      collections: { title: 'Your collections', body: 'Saved and favourite meals will appear here.' },
      help: { title: 'Help & Support', body: 'Need help with an order? Report an issue: forms.gle/rW8oeSayeFh1tP5RA' },
      feedback: { title: 'Send Feedback', body: 'Tell us what you loved and what we can improve. Your feedback goes straight to the canteen team.' },
      privacy: { title: 'Privacy Policy', body: 'We store only the information needed to take and deliver your order. Payment data is handled by Cashfree and never stored on this device.' },
      terms: { title: 'Terms & Conditions', body: 'Meals are prepared after payment. Cancellations are allowed while the order is pending. Refunds are processed in 3-5 working days.' },
      about: { title: 'About Canteen App', body: 'TimeToMeal v0.3 — Canteen Smart Portal. Preorder meals, bypass the queue.' },
      edit_profile: { title: 'Edit Profile', body: `Name: ${user?.name || 'Student'}\nEmail: ${user?.email || '—'}\n\nProfile editing will be available in the next release.` },
      change_password: { title: 'Change Password', body: 'Password change will be available in the next release.' },
    }[sub] || { title: sub, body: '' };
    return (
      <div className="fixed inset-0 z-[65] bg-slate-100 dark:bg-slate-950 flex flex-col overflow-y-auto">
        <header className="sticky top-0 bg-slate-100/90 backdrop-blur-md px-4 py-3.5 flex items-center gap-3 border-b border-gray-200/50 z-20">
          <button onClick={() => setSub(null)} className="p-2 active:scale-95"><ArrowLeft className="w-6 h-6" /></button>
          <h2 className="text-base font-black flex-1">{content.title}</h2>
        </header>
        <div className="flex-1 max-w-xl w-full mx-auto px-4 py-4 pb-24">
          <div className="bg-white dark:bg-slate-900 p-5 rounded-[2rem] border border-slate-200/80 shadow-sm whitespace-pre-line text-sm font-semibold text-slate-600 dark:text-slate-300">{content.body}</div>
        </div>
        <footer className="bg-white dark:bg-slate-900 px-6 py-3.5 border-t shrink-0 flex justify-end">
          <button onClick={() => setSub(null)} className="px-5 py-2.5 bg-slate-900 dark:bg-emerald-600 text-white font-black rounded-2xl text-[10px] uppercase tracking-widest">Done</button>
        </footer>
        {toast && <div className="fixed top-4 left-1/2 -translate-x-1/2 bg-slate-900 text-white px-5 py-3 rounded-2xl shadow-2xl text-xs font-black z-50">{toast}</div>}
      </div>
    );
  }

  return (
    <div className="fixed inset-0 z-[65] bg-slate-100 dark:bg-slate-950 flex flex-col overflow-y-auto">
      <header className="sticky top-0 bg-slate-100/90 backdrop-blur-md px-4 py-3.5 flex items-center justify-between border-b border-gray-200/50 z-20">
        <button onClick={onClose} className="p-2 active:scale-95"><ArrowLeft className="w-6 h-6" /></button>
        <h2 className="text-base font-black">Settings</h2><span className="w-9" />
      </header>
      <div className="flex-1 max-w-xl w-full mx-auto px-4 py-3 pb-24">
        <div className="bg-white dark:bg-slate-900 rounded-[1.75rem] border border-gray-100 p-4 flex items-center gap-3 shadow-sm">
          <div className="w-16 h-16 rounded-full bg-emerald-100 text-emerald-600 flex items-center justify-center font-black text-2xl">{(user?.name || 'S')[0].toUpperCase()}</div>
          <div className="min-w-0 flex-1"><p className="text-sm font-black truncate">{user?.name}</p><p className="text-[10px] text-slate-500 truncate">{user?.email}</p><span className="text-[9px] font-black uppercase text-emerald-700 bg-emerald-50 px-2 py-0.5 rounded-full">Registered student</span></div>
        </div>
        <div className="mt-4 bg-white dark:bg-slate-900 rounded-2xl border border-gray-100 p-4 flex items-center gap-3 shadow-sm"><Sparkles className="w-5 h-5 text-emerald-600" /><span className="text-xs font-bold flex-1">App update available</span><span className="text-[10px] font-black text-emerald-600">UPDATE</span></div>

        <Group title="Your preferences">
          <button onClick={() => setVegOnly(!vegOnly)} className="w-full flex items-center gap-3 p-4 hover:bg-slate-50 text-left">
            <span className="p-2.5 rounded-2xl bg-slate-100"><Leaf className="w-5 h-5" /></span>
            <span className="flex-1 text-sm font-bold">Veg Mode</span>
            <span className={`w-12 h-6 rounded-full transition-colors relative ${vegOnly ? 'bg-emerald-600' : 'bg-slate-300'}`}><span className={`absolute top-0.5 w-5 h-5 bg-white rounded-full shadow-md transition-all ${vegOnly ? 'left-6' : 'left-0.5'}`} /></span>
          </button>
          <button onClick={() => setRatings(!ratings)} className="w-full flex items-center gap-3 p-4 hover:bg-slate-50 text-left">
            <span className="p-2.5 rounded-2xl bg-slate-100"><Star className="w-5 h-5" /></span>
            <span className="flex-1 text-sm font-bold">Show personalised ratings</span>
            <span className={`w-12 h-6 rounded-full transition-colors relative ${ratings ? 'bg-emerald-600' : 'bg-slate-300'}`}><span className={`absolute top-0.5 w-5 h-5 bg-white rounded-full shadow-md transition-all ${ratings ? 'left-6' : 'left-0.5'}`} /></span>
          </button>
          <Row icon={<SunMedium className="w-5 h-5" />} label="Appearance" value={theme} onClick={toggleTheme} />
          <Row icon={<CreditCard className="w-5 h-5" />} label="Payment methods" value="UPI · Cashfree" onClick={() => setSub('payment_methods')} />
          <Row icon={<Lock className="w-5 h-5" />} label="Change password" onClick={() => setSub('change_password')} />
        </Group>
        <Group title="Food delivery">
          <Row icon={<Receipt className="w-5 h-5" />} label="Your orders" onClick={goOrders} />
          <Row icon={<MapPin className="w-5 h-5" />} label="Address book" onClick={() => setSub('addresses')} />
          <Row icon={<Bookmark className="w-5 h-5" />} label="Your collections" onClick={() => setSub('collections')} />
          <Row icon={<History className="w-5 h-5" />} label="Order History" onClick={goOrders} />
        </Group>
        <Group title="More">
          <Row icon={<Info className="w-5 h-5" />} label="About Canteen App" onClick={() => setSub('about')} />
          <Row icon={<HelpCircle className="w-5 h-5" />} label="Help & Support" onClick={() => setSub('help')} />
          <Row icon={<MessageSquare className="w-5 h-5" />} label="Send Feedback" onClick={() => setSub('feedback')} />
          <Row icon={<Star className="w-5 h-5" />} label="Rate the App" value="5.0 ★" onClick={() => showToast('Thanks for rating!')} />
          <Row icon={<FileText className="w-5 h-5" />} label="Privacy Policy" onClick={() => setSub('privacy')} />
          <Row icon={<FileText className="w-5 h-5" />} label="Terms & Conditions" onClick={() => setSub('terms')} />
          <Row icon={<LogOut className="w-5 h-5" />} label="End Security Session" danger onClick={onLogout} />
        </Group>
      </div>
      <footer className="bg-white dark:bg-slate-900 px-6 py-3.5 border-t flex justify-between items-center shrink-0">
        <span className="text-[9px] font-black uppercase tracking-widest text-slate-400">Flutter Material 3 · Canteen v3</span>
        <button onClick={onClose} className="px-5 py-2.5 bg-slate-900 dark:bg-emerald-600 text-white font-black rounded-2xl text-[10px] uppercase tracking-widest">Done</button>
      </footer>
      {toast && <div className="fixed top-4 left-1/2 -translate-x-1/2 bg-slate-900 text-white px-5 py-3 rounded-2xl shadow-2xl text-xs font-black z-50">{toast}</div>}
    </div>
  );
}

/* ─── root ───────────────────────────────────────────────────────────────── */
/* dark spotlight pill: home · orders · +cart · profile · settings */
const NAV = [
  { id: 'home', Icon: Home },
  { id: 'orders', Icon: Bookmark },
  { id: 'cart', Icon: Plus, center: true },
  { id: 'profile', Icon: User },
  { id: 'settings', Icon: Settings },
];

export default function StudentApp({ user, items, cart, setCart, vegOnly, setVegOnly, onLogout, error, setError, returnPaid, onPaidDismiss }) {
  const [tab, setTab] = useState('home');
  const [diet, setDiet] = useState('all');
  const [category, setCategory] = useState('all');
  const [detailItem, setDetailItem] = useState(null);
  const [sub, setSub] = useState(null); // { type: 'detail'|'receipt'|'cancel'|'rate', order }
  const [payment, setPayment] = useState('idle');
  const [payInfo, setPayInfo] = useState(null);
  const [refreshKey, setRefreshKey] = useState(0);
  const [notifications, setNotifications] = useState(() => readJSON(NOTIF_KEY, []));
  const [settingsOpen, setSettingsOpen] = useState(false);
  const [paidShown, setPaidShown] = useState(false);

  useEffect(() => { localStorage.setItem(NOTIF_KEY, JSON.stringify(notifications)); }, [notifications]);
  useEffect(() => {
    if (returnPaid && !paidShown) {
      setPayInfo(returnPaid); setPayment('success'); setPaidShown(true); onPaidDismiss();
    }
  }, [returnPaid, paidShown, onPaidDismiss]);

  const count = Object.values(cart).reduce((a, b) => a + b, 0);
  const total = items.reduce((s, i) => s + (cart[i.id] || 0) * i.price_paise, 0);
  const add = (id) => setCart((c) => ({ ...c, [id]: (c[id] || 0) + 1 }));
  const remove = (id) => setCart((c) => { const n = { ...c }; const q = (n[id] || 0) - 1; if (q <= 0) delete n[id]; else n[id] = q; return n; });
  const setQty = (id, q) => setCart((c) => { const n = { ...c }; if (q <= 0) delete n[id]; else n[id] = q; return n; });
  const clear = () => setCart({});
  const goOrders = () => { setTab('orders'); setSettingsOpen(false); setPayment('idle'); setRefreshKey((k) => k + 1); };

  const openOrder = async (o) => { try { const d = await api.getOrder(o.id); setSub({ type: 'detail', order: d.order, items: d.items }); } catch { setSub({ type: 'detail', order: o, items: [] }); } };

  return (
    <div className="bg-[#F8FAF9] text-slate-900 font-sans transition-colors min-h-screen max-w-xl mx-auto w-full">
      {error && <div className="mx-4 mt-3 bg-rose-50 border border-rose-100 text-rose-700 text-xs font-bold px-4 py-3 rounded-2xl z-50 relative">{error}<button onClick={() => setError('')} className="float-right"><X className="w-4 h-4" /></button></div>}

      {sub ? (
        <>
          {sub.type === 'detail' && <OrderDetail order={sub.order} onBack={() => setSub(null)} onReceipt={() => setSub({ type: 'receipt', ...sub })} onCancel={() => setSub({ type: 'cancel', ...sub })} onRate={() => setSub({ type: 'rate', ...sub })} />}
          {sub.type === 'receipt' && <ReceiptPage order={sub.order} items={sub.items} onBack={() => setSub(null)} />}
          {sub.type === 'cancel' && <CancelPage order={sub.order} onBack={() => setSub(null)} onDone={() => { setSub(null); setRefreshKey((k) => k + 1); }} />}
          {sub.type === 'rate' && <RatePage order={sub.order} onBack={() => setSub(null)} onDone={() => setSub(null)} />}
        </>
      ) : tab === 'home' ? (
        <HomeTab user={user} items={items} cart={cart} add={add} remove={remove} setQty={setQty}
          diet={diet} setDiet={setDiet} category={category} setCategory={setCategory}
          openSearch={() => setTab('search')} openMeal={(it) => setDetailItem(it)}
          notifications={notifications} setNotifications={setNotifications} goSettings={() => setSettingsOpen(true)} />
      ) : tab === 'search' ? (
        <SearchScreen items={items} cart={cart} add={add} remove={remove} onClose={() => setTab('home')} openMeal={(it) => setDetailItem(it)} />
      ) : tab === 'orders' ? (
        <OrdersTab openDetail={openOrder} openReceipt={(o) => setSub({ type: 'receipt', order: o, items: [] })}
          openCancel={(o) => setSub({ type: 'cancel', order: o })} openRate={(o) => setSub({ type: 'rate', order: o })} refreshKey={refreshKey} />
      ) : tab === 'profile' ? (
        <ProfileTab user={user} vegOnly={vegOnly} setVegOnly={setVegOnly} goOrders={goOrders}
          openSettings={() => setSettingsOpen(true)} onLogout={onLogout} />
      ) : (
        <CartTab items={items} cart={cart} add={add} remove={remove} clear={clear} user={user}
          payment={payment} setPayment={setPayment} payInfo={payInfo} setPayInfo={setPayInfo}
          setError={setError} openOrders={goOrders} />
      )}

      {count > 0 && tab === 'home' && !sub && (
        <div className="fixed bottom-[5.6rem] left-1/2 -translate-x-1/2 w-[calc(100%-2rem)] max-w-xl bg-slate-900 text-white rounded-3xl p-3 shadow-2xl z-40 flex items-center justify-between border border-slate-800">
          <div className="w-10 h-10 rounded-2xl bg-amber-500/20 border border-amber-500/40 text-amber-400 font-black flex items-center justify-center text-xs">{count}</div>
          <div className="px-3 flex-1"><p className="text-[10px] font-black text-slate-400 uppercase tracking-widest">{count} Items Added</p><p className="text-sm font-black">{money(total)}</p></div>
          <button onClick={() => setTab('cart')} className="bg-amber-500 text-white font-black px-6 py-3 rounded-2xl text-[11px] uppercase tracking-wider flex items-center gap-2 shadow-lg shadow-amber-500/20 active:scale-95">Confirm Order <ArrowRight className="w-4 h-4" /></button>
        </div>
      )}

      {!settingsOpen && !sub && (
        <nav className="fixed bottom-3 left-1/2 -translate-x-1/2 w-[92%] max-w-[400px] bg-[#1c1c1e]/95 backdrop-blur-xl border border-white/10 rounded-[1.35rem] px-2 py-2 shadow-2xl shadow-black/30 flex items-center justify-around z-[60]">
          {NAV.map(({ id, Icon, center }) => {
            const active = tab === id || (id === 'settings' && settingsOpen);
            return (
              <button key={id} onClick={() => { if (id === 'settings') setSettingsOpen(true); else setTab(id); }}
                aria-label={id}
                className={`relative flex items-center justify-center transition-all ${center ? 'w-12 h-12 rounded-full bg-white/10 border border-white/15 text-emerald-400 shadow-lg -mt-1' : 'w-12 h-11 rounded-2xl'}`}>
                {center && <span className="absolute -top-2 h-0.5 w-5 rounded-full bg-emerald-400" />}
                <Icon className={`w-5 h-5 ${active || center ? 'text-white' : 'text-slate-400'}`} strokeWidth={center ? 2.4 : 1.9} />
                {id === 'cart' && count > 0 && <span className="absolute -top-0.5 right-0.5 bg-emerald-500 text-white text-[9px] font-black min-w-[16px] h-4 rounded-full border-2 border-[#1c1c1e] flex items-center justify-center px-0.5">{count}</span>}
                {active && !center && <span className="absolute bottom-0 h-1 w-1 rounded-full bg-emerald-400" />}
              </button>
            );
          })}
        </nav>
      )}

      <AnimatePresence>{detailItem && <MealSheet item={detailItem} qty={cart[detailItem.id] || 0} onClose={() => setDetailItem(null)} setQty={setQty} />}</AnimatePresence>
      {settingsOpen && <SettingsPage user={user} vegOnly={vegOnly} setVegOnly={setVegOnly} goOrders={goOrders} onLogout={onLogout} onClose={() => setSettingsOpen(false)} />}
    </div>
  );
}
