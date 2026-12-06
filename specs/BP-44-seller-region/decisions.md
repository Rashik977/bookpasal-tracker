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
- S01: Areas constant has 38 areas, coordinates copied from Appendix A (no changes).
- S01: `/api/areas` handler is inline in `src/routes/areaRoutes.js` (no controller), list pre-sorted once at module load.
- S01: Seed users' `default_district` set to "Bagmati" (matches D7); priya moved to Budhanilkantha as spec says.
- S01: Observed, NOT fixed (out of scope): book detail page hard-codes "Ships from Pokhara" (two places). It now contradicts the area label. Suggest a follow-up.
- S04: AreaSelect gets a default id `pickup-area` so the label is associated; it keeps API order of areas/cities.
- S04: Profile edit no longer sends default_city/default_district (backend derives them from pickup_area). Legacy `ALLOWED_CITIES`/`DEFAULT_DISTRICT` constants stay (checkout still uses them).
- S05: Reused existing `components/ui/modal.tsx` (no-op onClose, no Escape handler exists in it, so nothing to ignore). Mounted after BottomNav in layout; panel has pb-24 so it clears the nav.
- S05: Sheet state is derived (null = untouched) instead of syncing via useEffect; the lint rule react-hooks/set-state-in-effect flagged the effect version.
- S05: requiredProfile test re-seeds before each test since a successful order marks the book sold.
- S05: Guest-area localStorage key `bookpasal_guest_area` is exported from RequiredProfileSheet as GUEST_AREA_KEY (slice 07 should reuse it).
- S06: New `SellProfileGate` wrapper (app/sell/components) used by sell/page, sell/general, sell/academic: street-only gap -> inline form, phone/area gap -> old banner (the required sheet normally handles those).
- S06: `isProfileComplete` keeps its name, redefined as phone && pickup_area && default_address_line1 (doc comment added). It also drives ProfileHeader/MyListingsTab banners.
- S07: Used `useSyncExternalStore` over localStorage (+ custom event) instead of a React context; smaller. Server snapshot for "prompt seen" is true so no modal during SSR/hydration. `openGuestAreaPrompt()` is a window event consumed by the mounted GuestAreaPrompt (for slice 09).
- S07: Choosing an area also sets PROMPT_SEEN. GUEST_AREA_KEY moved from RequiredProfileSheet to lib/guestArea.ts.
- S08: Extracted `PickupLocationCard` (contact preview card + far warning). The existing info banner above it stays in the page.
- S08: `distanceKm()` added to lib/areas.ts; `formatDistance` reuses it. Checkout calls book/collection by-id hooks with an empty id for the non-applicable type (hooks are `enabled: !!id`).
- S09: Models take a trailing optional `geo = {}` ({ areaSlugs }) param on searchBooks/searchCollections instead of converting positional args to an options object (no call sites changed). Slice 10 extends `geo` with `nearSlug` for ordering.
- S09: Education had no query validator; added `src/validators/educationValidator.js` listing every param the controller reads (validateQuery strips unknown keys). minPrice/maxPrice, which the FE sends but the backend never read, are now stripped (no behaviour change).
- S09: Distance filter is WHERE users.pickup_area IN (slugs within X km), so pagination (limit/offset) and the count query both respect it.
- S09: FilterModal gets the buyer area from `useMyArea()` itself; pages pass `near` only when maxKm is set. A stored maxKm is ignored if the buyer area disappears.
- S10: `distanceOrderSql` uses `CASE users.pickup_area WHEN ? THEN ?::numeric ... ELSE 9999 END` with every slug/km bound (no interpolation). Nearest order is the first ORDER BY; existing order (created_at desc) is the tie-breaker. Book search only gets created_at as tie-breaker in nearest mode so the default order is unchanged.
- S10: `sort` + `near` alone is a valid search (extends D15). Checkbox ui got an optional `disabled` prop for the toggle.
- S10: No extra seed seller needed: seed already has sellers in baneshwor, bhaktapur-durbar-square and budhanilkantha.

## Follow-up 1 (2026-12-06, after review by the developer) — supersedes D10, D11, D12, B12, B13, B16
- F1: Incomplete profile (phone + area + address) = guest. `useAuthGuard().guard` opens the sign-in modal for guests and a new `CompleteProfileModal` ("Complete profile" -> `/profile?complete=1`, "Not now") for logged-in users with an incomplete profile. It covers add to cart, buy now, wishlist, questions, and sell actions.
- F2: Sell pages (`app/sell/layout.tsx` -> `SellAccessGate`) don't open at all for an incomplete profile; the modal shows, "Not now" goes home.
- F3: Removed: guest area prompt + localStorage guest area, global RequiredProfileSheet, inline pickup street field (`PickupStreetAddressForm`), `SellProfileGate`, `IncompleteProfileBanner`, `hasRequiredProfile`.
- F4: Guests see no distance (`useMyArea` = profile area only); the area name still shows. FilterModal's Distance section is hidden without an area.
- F5: Profile form requires phone, address line 1 and area. `/profile?complete=1` opens in edit mode.
- F6: `(protected)` layout opens the sign-in modal and redirects guests; Orders in BottomNav now has `requireAuth`.
- F7: Backend: one guard `assertProfileComplete` (phone + area + address) for listing AND ordering; `assertRequiredProfile` / `PROFILE_REQUIRED` removed; message reworded.
- F8: Card label bug: `line-clamp-1` on a `flex` element (display -webkit-box) wrapped "Baneshwor · 15 km". Now `min-w-0` + `truncate` span, icon `shrink-0`.
- Evidence: evidence/followup-guest-home.png (guest, no popup, area only).
- BE npm test -> 15 files, 66 passed; lint clean. FE vitest -> 21 files, 53 passed; tsc clean; build ok; lint 0 errors/37 warnings (baseline).
- Not browser-verified yet: complete-profile modal, sell gate, orders guest redirect (need a logged-in session with an incomplete profile).
