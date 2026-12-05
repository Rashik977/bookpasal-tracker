# BP-44 decisions

## Interview (bp-start, 2026-12-05)
- D1 Area stored only on `users.pickup_area`, read via the seller join (no copy on books/collections). See ADR 0001.
- D2 Distance = haversine × 1.3, rounded.
- D3 Area list = backend constant + public `GET /api/areas`.
- D4 ~40 areas grouped by city (spec Appendix A).
- D5 Buyer reference point: profile area for logged-in users, localStorage guest area for guests.
- D6 Pre-launch, so no legacy data and no backfill. Seeds updated.
- D7 Area picker replaces City. The backend derives city/district.
- D8 Card format "📍 Baneshwor · 4 km" / "Nearby" / "<1 km".
- D9 Checkout self-pickup shows area + km. Warning over 8 km, never blocking.
- D10 Guest first-visit prompt, can be skipped.
- D11 Required onboarding sheet (phone + area) for every logged-in user, can't be dismissed.
- D12 Listing additionally requires a street address, entered inline on the sell page.
- D13 Distance filter (3/5/10 km) + nearest sort in FilterModal, for both `/api/books/search` and `/api/education/books`.
- D15 A distance filter alone is a valid search.

## Autonomy (bp-start)
- D14 The cart snapshots `sellerArea` for display. Checkout re-reads the live area (chosen by bp-start, not asked: a low-impact technical detail).

## Build-time decisions
(bp-build appends here)
