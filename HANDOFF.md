# T2M v2 — Session Handoff (2026-11-16, before laptop shutdown)

## ✅ Everything is backed up
- Repo: `/home/sanjay/Desktop/sanjay/SAAS/T2M/canteen-saas` — its own git repo.
- Remote: `https://github.com/SANJAY-N0/T2M-saas.git`, branch `main`.
- Status at handoff: **clean working tree**, `main...origin/main` in sync, last commit `d38659d`.
- Full history of every build in `BUILD-LOG.md`; 15-day plan in `BUILD-TRACKER.md`.
- `.env` (Neon DB + Cashfree sandbox keys) is gitignored — never commit it.

## 🎯 Objective
Rebuild Time-To-Meal from scratch, matching the reference website
`https://dreamy-chimera-4e771c.netlify.app/` (same app as the 10 screenshots in
`/home/sanjay/Pictures/Screenshots/Screenshot from 2026-11-16 22-35-*.png`).
The OLD app at `/home/sanjay/Desktop/sanjay/CURRENT-WORKING/.../03.06.04` is
reference only — DO NOT MODIFY.

## 🔒 Locked decisions
- **No wallet.** Students pay per order directly via **Cashfree UPI sandbox** (full payment). Refunds later via Cashfree refund API.
- **All student features** from the reference site to be ported; staff/admin dashboards later.
- **Emoji tiles now** for food images; `menu_items.image_url` is already wired — paste a Cloudinary URL later and real photos render automatically.
- Money always in **paise (integers)**. Never trust the Cashfree redirect — verify via webhook signature / server-side status check.
- Communication contract: before each build 🔨 WHAT / 🎯 PURPOSE; after each build ✅ BUILD SUMMARY; append every summary to `BUILD-LOG.md`; commit + push after each step.

## 🏗️ Current state (Days 1–5 + design port + Port A1 all ✅)
- Backend Express :4000 (`src/server.js`), Neon Postgres, JWT 3 roles (student/owner/admin), Socket.io.
- Day 3 payments: `POST /api/payments/create`, signed webhook, `GET /api/payments/status/:orderId`.
- Day 5 owner console: menu CRUD, live queue (8s poll), status state machine, role guards; 7-test suite passed.
- Frontend React+Vite :3000, 4-pill nav (Home/Order/Cart/Settings), AI Studio design ported, 17-item catalog with descriptions, Categories row, full Search screen (diet filters + price sort + popular searches).
- Verified via browser screenshot + API curl. Known accounts (password `test1234`): `admin@campus.test`, `owner@campus.test`, `stud1@campus.test`.
- Servers are launched with `setsid nohup` (backend log `/tmp/opencode/be.log`, frontend log `/tmp/opencode/fe.log`). After reboot they must be restarted; **NEVER use `pkill -f "src/server.js"`** (self-kill) — use `fuser -k 4000/tcp`.
- Schema changes require `npm run db:init` manually (not auto on server start).

## ⚠️ Known gaps / honest notes
- User said the current result "is not well good" — needs discussion of what specifically to change; don't assume the design port is accepted.
- User cannot be shown screenshots by me unless they send them or the `browse` tool inspects their browser (available now: browser relay connected, tab tools via `tools.browse.*` in Code Mode).
- Reference-site features NOT yet ported (student scope): order tracking + token ticket + digital receipt + cancellation flow with reasons/refund status + notifications (Part A2); profile edit/change password + payment methods + address book + collections + help/feedback/privacy/terms + appearance light/dark (Part A3).
- Order statuses currently: PLACED → ACCEPTED → PREPARING → READY → COMPLETED (CANCELLED early only, 409 on illegal moves).
- `qr_code` is random hex; Day 6 should turn it into a real token/QR ticket and add the transaction hardening.

## 📋 Day 6 agenda TO DISCUSS (do not auto-build until user confirms)
1. **What exactly feels wrong?** Ask the user for specific screens/flows to fix (they will send screenshots or use `browse`).
2. **Transaction hardening:** wrap order creation + stock deduction in one DB transaction with `SELECT ... FOR UPDATE`, stop overselling under concurrency; daily token uniqueness already enforced by `uq_token_per_day`.
3. **QR/token ticket:** make `qr_code` a verifiable token shown on the order detail page; owner can scan/verify at pickup.
4. **Live tracking (Day 8 scope, may pull forward):** Socket.io `order:status` → student Order tab live updates + browser notifications when READY.
5. **Cancellation API:** student cancels only in early statuses, reason + comments, payment_status → REFUNDED, refund via Cashfree API later.
6. Decide whether to start A2/A3 feature port first or fix design issues first.

## 🚀 How to resume
Open this project again in OpenCode, say **"day 6"** (or "continue"), point me to `HANDOFF.md` if context is lost:
```
cd /home/sanjay/Desktop/sanjay/SAAS/T2M/canteen-saas
```
Check `git log -1`, `BUILD-LOG.md`, `BUILD-TRACKER.md`. Servers: `npm run dev` in `frontend/`, `node src/server.js` in root (after `npm run db:init` if schema changed).
