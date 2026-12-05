# Slice 02: Approx distance on book + collection detail (logged-in buyer)

## Goal / behaviour
B9, B10, B11 (logged-in part), B7 (km), B5 (collection detail). A logged-in buyer with an area sees "📍 Baneshwor · 3 km" on the book and collection detail pages.

## Files
### bookpasal_backend
- MODIFY `src/models/userModal.js`: add `pickup_area` to the select list (so `/api/users/me` returns it).
- MODIFY `src/models/collectionModal.js` collection-with-seller query (~line 20): `"users.pickup_area as seller_area"`.
- NEW `tests/integration/sellerArea.test.js`

### bookpasal_frontend
- MODIFY `types/users.ts` `UserProfile`: `pickup_area?: string | null`
- MODIFY `types/collections.ts` / `types/index.ts` collection detail type: `seller_area`
- MODIFY `lib/areas.ts`: `ROAD_FACTOR = 1.3`, `approxKm(a: Area, b: Area)` (haversine × factor), `formatDistance(areas, fromSlug, toSlug): string | null`
- NEW `hooks/useMyArea.ts`: logged in → `useFetchCurrentUser().data?.pickup_area`, guest → null for now (slice 07 adds localStorage).
- MODIFY `components/common/SellerAreaLabel.tsx`: appends " · {formatDistance}" when non-null.
- MODIFY `app/collection/[id]/page.tsx`: render the label near the seller info.
- NEW `tests/lib/areas.test.ts`; extend `tests/components/SellerAreaLabel.test.tsx`

## First failing test
`bookpasal_frontend/tests/lib/areas.test.ts`, test `approxKm Patan → Baneshwor is about 3 km and Patan → Budhanilkantha is over 8 km`: assert `approxKm(patan, baneshwor)` is between 2 and 5, and `approxKm(patan, budhanilkantha) > 8`.

## Further behaviours
1. `formatDistance`: same slug → "Nearby"; under 1 km → "<1 km" (use two fixture areas about 500 m apart); otherwise "3 km"; unknown or null slug → null.
2. BE: `GET /api/users/me` returns `pickup_area`.
3. BE: `GET /api/collections/:id` returns `seller_area`.
4. BE (B6): update Amit's `pickup_area` directly in the test DB → `GET /api/books/:id` reflects the new area (restore it after).
5. FE: `SellerAreaLabel` with the session user in Patan and the seller in Baneshwor shows "Baneshwor · 3 km". With no user area it shows the name only.

## Commands
Backend (in `bookpasal_backend`): slice test `npx vitest run <file>` · full `npm test` · lint `npm run lint` · format `npm run format:check`
Frontend (in `bookpasal_frontend`): slice test `npx vitest run <file>` · full `npm test` · lint `npm run lint` · typecheck `npx tsc --noEmit` · build `npm run build`
(Untouched repo in a slice: skip its commands.) Pre-existing lint failures = baseline, log in progress.md, do not fix.

## Browser check (480×1050, login as raj@bookpasal.test via dev Credentials login)
1. Logged in as raj (Patan), open an Amit book: "📍 Baneshwor · 3 km".
2. Open a Priya collection: "📍 Budhanilkantha · 14 km".
3. Screenshots: `evidence/slice-02-book-distance.png`, `evidence/slice-02-collection-distance.png`.

## Done
As in slice 01. Distance numbers match the unit tests.

## Risks
The session may not be available to the screenshot script: use claude-in-chrome or `BP_COOKIE` (see the header of `.claude/scripts/mobile-shot.mjs`).
