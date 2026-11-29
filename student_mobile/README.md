# TimeToMeal — Student Mobile App (Flutter)

Student client for the existing TimeToMeal platform. It consumes the same
Express/Postgres/Socket.io backend as the PWA in `../frontend`.

See `../docs/ARCHITECTURE.md` (one level above `canteen-saas`) for the full
architecture, API contract, and roadmap.

## Current status: Phase 1 — Foundation ✅

Implemented:
- Folder architecture (`core`, `features`, `shared`) with inward dependencies
- Design tokens, light/dark themes, reusable design-system widgets
- `go_router` with 5-tab `StatefulShellRoute` and auth guard
- Dio client + auth/error interceptors, typed `AppException` mapping
- Secure token storage + non-sensitive preferences abstraction
- Socket.io client wrapper (backend rooms are still a gap)
- Riverpod infrastructure providers and auth state controller
- 21 unit/widget tests; `flutter analyze` clean

Not implemented yet: all business features (login form, menu, cart, ordering,
tracking, receipt, etc.). Placeholder screens are explicit about this.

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
