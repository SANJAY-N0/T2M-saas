# TimeToMeal — Student Mobile App (Flutter)

Student client for the existing TimeToMeal platform. It consumes the same
Express/Postgres/Socket.io backend as the PWA in `../frontend`.

See `../docs/ARCHITECTURE.md` (one level above `canteen-saas`) for the full
architecture, API contract, and roadmap.

## Current status: Phase 7 — Production Hardening ✅

Implemented:
- Folder architecture (`core`, `features`, `shared`) with inward dependencies
- Design tokens, light/dark themes, reusable design-system widgets
- `go_router` with 5-tab `StatefulShellRoute`, auth guard, profile sub-routes
- Dio client + auth/error interceptors, typed `AppException` mapping
- Secure token storage + non-sensitive preferences abstraction
- Socket.io client wrapper (backend rooms are still a gap)
- Riverpod infrastructure providers and auth state controller
- Real login + registration against `/api/auth/*`, session restore via
  `/auth/me`, logout, profile view/edit, change password, theme settings
- Food discovery: Home dashboard, canteen selection, today's menu, local
  category filtering, food details, debounced search
- Cart with a strict one-canteen invariant, local persistence, conflict dialogs
- Server-authoritative cart validation before checkout, duplicate-submit guard
- Order creation via `POST /api/orders`, pickup token display, Cashfree payment
  launch + server-verified payment status
- Live order tracking via Socket.io `user:<id>` room with server-poll fallback
- Order history (Active / History), pickup token timeline, notifications inbox
  with unread badge and deep links
- Favorites (persistent), ratings for completed orders, reorder with
  availability/price-change reporting, digital receipt with sharing
- Live food availability via Socket.io `food:availability` events
- Offline banner on read-heavy screens, typed error/retry states throughout,
  `ReceiptExporter` interface for future PDF export, integration smoke test
- 66 unit/widget tests; `flutter analyze` clean

Backend additions on this branch (`src/routes/discovery.routes.js`):
`GET /api/canteens`, `/api/canteens/:id`, `/api/categories`, `/api/foods`,
`/api/foods/:id`, `POST /api/cart/validate`, `GET /api/orders/:id/status`,
`GET /api/notifications`, `PATCH /api/notifications/:id/read`, favorites CRUD,
`GET/POST /api/orders/:id/rating`, `GET /api/orders/:id/receipt`, plus
`notifications`, `favorites` and `ratings` tables and Socket.io student/canteen
rooms. Canteen open/closed and the ordering window are enforced from the server
clock (order creation is rejected outside hours). Run `npm run db:init` after
pulling the schema.

Honest placeholders: profile fields the backend does not expose yet render as
`—`; edit/password actions report the missing endpoint; cart/favorite actions
in food details are explicitly marked as later phases.

Deferred beyond this build: PDF/file receipt export, push notifications (FCM),
profile edit/change-password backend endpoints, certificate pinning, and
multi-college tenant selection. All are architecturally prepared for.

## Run locally

```bash
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:4000/api
```

Use your machine's LAN IP instead of `10.0.2.2` when running on a physical device.
Backend must be running on port 4000 (see `canteen-saas/README.md`).

## Verify

```bash
flutter analyze
flutter test
```

## Money rule

All prices/totals are integer **paise** end-to-end (matching the backend).
Never use `double` for money. Format only through `MoneyFormatter` / `PriceText`.

## Backend gaps required by later phases

`/api/canteens`, `/api/foods`, `/api/cart/validate`, `/api/favorites`,
`/api/notifications`, `/api/orders/:id/rating`, `/api/orders/:id/status`,
student rooms/events on Socket.io, and expanded `/students/me`.
These are marked `TODO(gap)` in `lib/core/network/api_endpoints.dart`.
