# 15-Day Build Tracker

Day 1  ✅ Scaffold + 7-table schema + 3-role JWT auth
Day 2  ✅ DB live (Neon), seed data, verify login for all 3 roles
Day 3  ✅ Cashfree order payment + webhook signature verification (sandbox)
Day 4  ☐ Wallet debit txn + double-spend protection + tests
Day 5  ☐ Canteen/menu CRUD (owner) + student browse/cart
Day 6  ☐ Place-order API (one transaction) + state machine endpoints
Day 7  ☐ Milestone 2: end-to-end order on sandbox money
Day 8  ☐ Socket.io owner queue + student tracking page
Day 9  ☐ Token + QR + scan-to-verify, stock auto-hide/daily reset
Day 10 ☐ Admin dashboard + refunds (wallet credit)
Day 11 ☐ Full test pass: double-tap, stock=0, late webhook, network drop
Day 12 ☐ Load test (k6/autocannon 500 orders/10min) + fix bottlenecks
Day 13 ☐ Rate limiting, idempotency key, validation, PWA
Day 14 ☐ Deploy free tier + warm-up cron + seed real data
Day 15 ☐ Pilot: 1 canteen + 20 students (buffer day)

## Non-negotiable rules
- Money in PAISE (integers) only
- Wallet debit + order = ONE DB transaction (SELECT ... FOR UPDATE)
- Never trust Cashfree redirect alone — verify webhook signature
- No new features after Day 10 (feature freeze)

## Progress notes (2026-11-29)
- Day 4 ✅ (repurposed: Cashfree checkout UI, no wallet per locked decision)
- Day 5 ✅ (owner console) + Day 5b ✅ (design port) + Port A1 ✅ (reference catalog)
- Port A2 ✅ — TTM v3 student UI, spotlight nav, all screens listed in BUILD-LOG
- Day 6 ☐ — transaction hardening (SELECT ... FOR UPDATE), real QR/token, cancel API,
  Socket.io live tracking (UI shells now exist; backend wiring pending)
