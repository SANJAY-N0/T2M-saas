# BUILD-LOG — canteen-saas (TTM v2)

Every update to this project gets an entry here: what was built, why, and how to test it.
Tracked alongside `BUILD-TRACKER.md` (the 15-day plan).

---

## [2026-11-16] Day 1b — Foundation Hardening (Phase 0)

### Task 1 — Boot safety 🔒
**Built:** Server now exits immediately at startup if `DATABASE_URL` or `JWT_SECRET` is missing, with a clear fix message. Removed the silent `'dev-only-change-me'` fallback and the wildcard (`*`) CORS fallback.
**Purpose:** A missing JWT secret would let anyone forge login tokens; a missing DB URL would cause confusing runtime errors.
**Files:** `src/server.js`, `src/auth.js`
**Test:** `node src/server.js` with no `.env` → exits code 1 with `[boot] FATAL` message. With env set → boots normally.

### Task 2 — Atomic register, wallet removed 🗑️
**Built:** Register is now a single `INSERT` into `users` (atomic by nature). Removed the second `wallets` insert — per the no-wallet design decision (students pay per-order via Cashfree UPI).
**Purpose:** The old two-step insert could leave a half-created account if step 2 failed.
**Files:** `src/routes/auth.routes.js`
**Test:** `POST /api/auth/register` → 201 + token; `POST /api/auth/login` → token.

### Task 3 — Token uniqueness + payment-ready schema 🎫
**Built:** `orders` table gained `order_day DATE` (day key for daily token reset), `payment_status`, `cashfree_order_id` (unique, for idempotency), plus a unique index `(canteen_id, order_day, token_no)`. Wallet tables (`wallets`, `wallet_txns`) removed; new `payments` table added (Cashfree audit record with raw webhook JSONB). `seed.sql` updated to match.
**Purpose:** Two students must never get the same token number on the same day at the same canteen — the DB now makes it impossible. Schema is ready for the Day-3 payment work.
**Files:** `db/schema.sql`, `db/seed.sql`, `src/db.js` (comment)
**Test:** `npm run db:init` on a live DB; inserting duplicate token same day → error 23505.

### Task 4 — Login rate limiting 🛡️
**Built:** `express-rate-limit` on `POST /api/auth/login` — max 10 attempts per 15 min per IP, standard rate-limit headers.
**Purpose:** Blocks brute-force password guessing.
**Files:** `src/routes/auth.routes.js`, `package.json`
**Test:** 11 rapid login attempts from one IP → 11th returns 429.

### Task 5 — Docs fixed 📝
**Built:** README rewritten (correct quick-start command, no-wallet description, current API list). Dead link to missing plan file removed.
**Purpose:** Docs must match reality.
**Files:** `README.md`, `BUILD-LOG.md` (this file)

---

## [2026-11-16] Day 2 — Database Live on Neon 🎉

### Task 1 — Node-based DB initializer
**Built:** `src/db-init.js` — runs schema.sql + seed.sql through `pg` (no `psql` CLI needed), verifies row counts at the end. `npm run db:init` updated.
**Purpose:** Works on any machine (and the Day-14 free-tier deploy) with just npm install.
**Files:** `src/db-init.js` (new), `package.json`
**Test:** `npm run db:init` → `✔ verified: 4 users, 1 canteen(s), 3 menu items`

### Task 2 — Neon Postgres connected
**Built:** `.env` wired to the user's Neon project (ap-southeast-1, pooler endpoint), `.gitignore` added (node_modules + .env never committed). Schema + seed applied to the live DB.
**Purpose:** Day-2 goal: a real database all 3 roles can log in against.
**Files:** `.env` (not committed), `.gitignore` (new)

### Task 3 — Two real bugs found & fixed by end-to-end testing
**Built:**
1. `db/schema.sql`: `payments` table referenced `orders` before `orders` was created (my Day-1b edit put it in the wrong spot) → moved below `order_items`. Also removed a leftover index on the deleted `wallet_txns` table.
2. `db/seed.sql`: the pass_hash was a **fake placeholder** — no password matched it! Generated a real bcrypt hash of `test1234` for all 4 seed users. Also fixed invalid `LIMIT 1 UNION ALL` syntax (parenthesized each SELECT).

**Purpose:** This is why Day 2 exists — broken seed data would have blocked everything downstream.
**Files:** `db/schema.sql`, `db/seed.sql`
**Test:** fresh `npm run db:init` succeeds; all logins below pass.

### Task 4 — End-to-end verification (live Neon DB)
**Proven by curl:**
- health: `{"ok":true}`
- admin@campus.test / test1234 → 200 + JWT ✅
- owner@campus.test / test1234 → 200 + JWT ✅
- stud1@campus.test / test1234 → 200 + JWT ✅
- wrong password → `invalid email or password` (no enumeration) ✅
- `GET /api/auth/me` with JWT → session restored ✅
- `POST /api/auth/register` → 201, user created in Neon ✅
- duplicate email → 409 `email already registered` ✅

---

## [2026-11-16] Day 3 — Cashfree UPI Payments (sandbox) 💳

### Built: full pay-per-order money flow (no-wallet design)
1. **`src/routes/order.routes.js` (new)** — minimal order creation: prices always read from the DB (never the client), stock/unavailable checks, daily token via `MAX+1` with unique-index race protection (retry on 23505), price snapshot into `order_items`. Day 6 upgrades this to the full one-transaction version.
2. **`src/routes/payment.routes.js` (new)** —
   - `POST /api/payments/create` {orderId} → creates Cashfree order (amount = order.total_paise / 100), stores `cashfree_order_id` on the order + a `payments` audit row, returns `payment_session_id` for the Checkout SDK.
   - `POST /api/payments/webhook` (public) → verifies `x-webhook-signature` = base64(HMAC-SHA256(timestamp+rawBody, clientSecret)) with timing-safe compare; **invalid signature = 401, never processed**. On `PAYMENT_SUCCESS_WEBHOOK` → order becomes PAID (idempotent — repeats don't re-process), emits `order:paid` to Socket.io room `canteen:<id>`. Every webhook body is stored raw in `payments.raw_webhook` for audit.
   - `GET /api/payments/status/:orderId` → student polls payment state.
3. **`src/server.js`** — raw-body capture (`req.rawBody`) added, required for signature checks; order + payment routes mounted; old 501 order stub removed.

### Config
- Sandbox keys in `.env` (never committed): `CASHFREE_APP_ID=TEST…`, sandbox API URL, `x-api-version: 2023-08-01`.

### Bugs hit & fixed during testing
1. `CASHFREE_API_URL` missing from `.env` → `Failed to parse URL from undefined` → added.
2. Wrong API version (2023-09-01 not in allowed list) → switched to `2023-08-01`.
3. (Day-2 leftover) sandbox keys replace the prod keys pasted in chat — prod keys should be rotated since they appeared in chat.

### Proof (live curl against sandbox)
```
✔ POST /api/orders            → order 1, token 1, ₹40.00 (4000 paise)
✔ POST /api/payments/create   → cfOrderId ttm-1-…, paymentSessionId session_…
✔ FORGED webhook signature    → HTTP 401, rejected
✔ VALID webhook signature     → HTTP 200, order → PAID
✔ GET /api/payments/status/1  → {"paymentStatus":"PAID"}
✔ duplicate webhook replay    → HTTP 200, no double-processing
```

**Milestone: the money path works end-to-end on sandbox.** Frontend Checkout SDK integration comes with the frontend rebuild (Day 4–5).

---

**Next up (Day 4):** frontend Checkout SDK wiring + full place-order transaction (stock deduction inside one DB transaction).

## Day 5b — Design port: AI Studio student UI (2026-11-16)
**Goal:** restyle student app to match the 10 AI Studio screenshots exactly.

### Files changed
- `frontend/src/styles.css` — full design-system rewrite: white/#f6f8f8 bg, emerald #059669 primary, rounded-2xl cards, floating pill bottom-nav (active = dark pill), red-bar section labels, dark floating confirm bar, owner console restyled to same DNA.
- `frontend/src/App.jsx` — rebuilt to 4 tabs (Home/Order/Cart/Settings):
  - Home: "Hello, welcome! 👋" greeting + avatar, search bar with VEG toggle, category chips, green CAMPUS CAFE banner ("Preorder Meals, Bypass Queue"), "Today's Selection •" + N-items-available chip, 2-col meal cards (emoji tile, VEG badge, category chip, 📍 location, Active/stock pills, price + green + button / stepper).
  - Dark floating "N ITEM ADDED / ₹ / CONFIRM ORDER →" bar when cart non-empty.
  - Order tab: TOKEN NUMBER / TOTAL PRICE stat cards + REORDER / VIEW DETAILS; full order-detail page (Order information / Ordered items / Payment information sections).
  - Cart: CLEAR chip, item rows with emoji tile + stepper, Total Amount card, green SWIPE OR TAP TO PROCEED (old-app signature UX kept).
  - Settings: profile mini-header; Your preferences (Veg Mode — actually filters the menu; personalised ratings toggle), Food delivery (Your orders / history), More (About/Help/Feedback/Policies + End Security Session → logout).
- Search tab removed (search now lives inside Home, per design).

### Decisions
- Food images: emoji tiles for now (name→emoji mapping + soft gradient backgrounds); `image_url` (Cloudinary) support stays fully wired — when set, real photos render automatically.

### Bugs hit & fixed
- `OwnerApp.jsx` used `<Flame>` without importing it (would crash Menu tab on any non-veg item) — import added.

### Verify
- esbuild compiles App.jsx + OwnerApp.jsx clean; Vite hot-reload no errors; frontend HTTP 200; menu API returns 4 items.

## Port A1 — Reference-site catalog + discovery (2026-11-16)
The user asked to fully base the app on https://dreamy-chimera-4e771c.netlify.app/ (the site the 10 screenshots came from). Scoped to ALL student features, Cashfree kept.

### Changes
- `db/schema.sql`: new `menu_items.description` column.
- `db/seed.sql`: full 15-item reference catalog (names, prices in paise, categories Breakfast/Lunch/Snacks/Milkshakes, veg flags, descriptions) — idempotent; old "Veg Sandwich" renamed to "Vegetable Sandwich"; image_url left NULL (emoji tiles now, Cloudinary later).
- `src/routes/menu.routes.js`, `src/routes/owner.routes.js`: description exposed/accepted in menu APIs.
- `frontend/src/App.jsx`: Categories row (☀️ Breakfast / 🍱 Lunch / 🍟 Snacks / 🥤 Milkshakes) on Home; meal card descriptions + hostel-location alternation; new full Search screen (auto-focus input, All/VEG/NON-VEG filters, Recommended/Price Low-High/Price High-Low sorting, Popular Searches chips, Clear Search, results with descriptions and add/stepper). Search opens by tapping the Home search bar.
- `frontend/src/styles.css`: styles for all new elements.

### Bugs hit & fixed
- `description` column initially missing at runtime because `db-init.js` is a manual npm script (`npm run db:init`), not auto-run on server start. Ran it explicitly; documented.

### Verify
- API: 17 menu items (15 reference + Chai + Samosa), all descriptions present; esbuild clean; browser screenshot of Home verified visually (categories, banner, cards, pill nav).

## Port A2 — TTM v3 student UI + spotlight nav (2026-11-29)
**Goal:** Replace the student/customer UI with the approved version-3 design from
`https://github.com/SANJAY-N0/TTM.git`, fix messy text spacing, and switch to the
dark spotlight pill navigation from the user's reference image.

### Files changed
- `frontend/index.html` — Tailwind CDN with v3 config (font scale, darkMode class,
  preflight off), Inter font, theme-color #e14b18, hidden scrollbars, print rules,
  global line-height + input reset (fixes browser default black input borders).
- `frontend/src/StudentApp.jsx` (new, ~900 lines) — full v3 student UI:
  - Home: sticky greeting header with report link + notification bell + profile,
    search bar with VEG/NON-VEG pills, Categories row, Campus Cafe banner,
    2-col food cards with Unsplash fallback photos, stock pills, steppers,
    dark floating cart bar with amber Confirm button.
  - Search screen: autofocus input, diet + sort chips, popular searches, results.
  - Meal detail bottom sheet: photo, rating, prep stats, quantity, Add to cart.
  - Checkout: student/canteen card, item rows, fixed swipe-to-pay panel,
    processing / success / failed / pending payment states.
  - Orders: active order cards, live status tracker, order details, thermal
    receipt with print, cancellation with reasons + REF number, star rating.
  - Settings: full-screen Flutter-style page with 10 sub-screens, switches,
    theme toggle, grouped rose-accent sections.
  - Profile tab for the nav's user icon.
  - Navigation: dark spotlight pill (home · orders · +cart · profile · settings)
    matching the user's image, center + highlighted with cart badge.
- `frontend/src/App.jsx` — student role now renders `StudentApp` (owner/admin unchanged).

### Fixes
- Text spacing: global line-height, `leading-snug`/`leading-relaxed` on stacked
  labels, item-row `space-y-1`, pay-panel raised above nav, footer labels no longer clipped.
- Grammar: "1 ITEMS" → "1 ITEM".
- Removed UA default input borders caused by Tailwind preflight being disabled.

### Verify
- `npm run build`: clean (2533 modules).
- Browser at 420px: Home, Search, Meal sheet, Checkout, Orders, Settings, new nav
  all render correctly (verified via screenshots).

### Honest notes
- Cancellation is client-side only (no backend cancel endpoint yet); Day 6 transaction
  hardening + cancel API still pending.
- Payment still uses Cashfree sandbox via existing real APIs; no mock data added.
