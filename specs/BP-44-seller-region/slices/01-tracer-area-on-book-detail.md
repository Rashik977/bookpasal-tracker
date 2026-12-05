# Slice 01: Tracer. Seller area on the book detail page

## Goal / behaviour
B1, B5 (book detail only), B7 (name only, no km). The smallest end-to-end path: area constant → `GET /api/areas` → `users.pickup_area` (seeded) → `seller_area` on `GET /api/books/:id` → the book detail page shows "📍 Baneshwor".

## Layers
Migration, seed, backend constant + route, model select, frontend query + label component + page.

## Files
### bookpasal_backend
- NEW `migrations/<timestamp>_add_pickup_area_to_users.js`: `pickup_area varchar(50) null` + index; down drops it.
- NEW `src/constants/areas.js`: `AREAS` array (Appendix A of spec.md), `AREA_SLUGS`, `getArea(slug)`.
- NEW `src/routes/areaRoutes.js` (inline handler or a tiny `src/controllers/areaController.js`, following the existing controller+responseHandler pattern) and mount it in `src/app.js` at `/api/areas`. Set `Cache-Control: public, max-age=86400`.
- MODIFY `src/constants/successMessages.js`: `AREAS_FETCHED`.
- MODIFY `src/models/bookModal.js` `getBookWithDetails`: add `"users.pickup_area as seller_area"`.
- MODIFY `seeds/dev/01_seed_initial_data.js`: pickup_area per user (spec "Data model changes"); priya → Budhanilkantha.
- NEW `tests/integration/areas.test.js`

### bookpasal_frontend
- MODIFY `server/endpoints/endpoints.ts`: `areas: { list: "/api/areas" }`
- MODIFY `server/queries/queryKeys.ts`: `areas.list()`
- NEW `types/areas.ts` (`Area`), export from `types/index.ts`
- NEW `server/queries/fetchAreas.ts`: `useFetchAreas()` with `staleTime: Infinity`
- NEW `lib/areas.ts`: `findArea(areas, slug)` (`approxKm`/`formatDistance` come in slice 02)
- NEW `components/common/SellerAreaLabel.tsx`: props `{ sellerArea?: string | null; className?: string }`. Renders MapPin + name, or nothing if unknown or loading.
- MODIFY book detail data type (`types/index.ts` book detail type): `seller_area?: string | null`
- MODIFY `app/book/[id]/page.tsx`: render `<SellerAreaLabel sellerArea={book.seller_area} />` near the seller info.
- NEW `tests/components/SellerAreaLabel.test.tsx`

## First failing test
`bookpasal_backend/tests/integration/areas.test.js`, test `GET /api/areas returns every area with slug, name, city, lat, lng`: expect status 200, `body.data.length === AREAS.length`, and the item with slug `baneshwor` equals `{ slug: "baneshwor", name: "Baneshwor", city: "Kathmandu", lat: expect.any(Number), lng: expect.any(Number) }`.

## Further behaviours (TDD in order)
1. `GET /api/areas` is sorted by city then name, and sets a Cache-Control max-age.
2. `GET /api/books/:id` for an Amit book returns `seller_area: "baneshwor"` (seeded).
3. FE: `SellerAreaLabel` with areas mocked (vi.mock `@/lib/api-client`) and `sellerArea="baneshwor"` shows the text "Baneshwor".
4. FE: `SellerAreaLabel` with an unknown slug or `null` renders nothing.

## Commands
Backend (in `bookpasal_backend`): slice test `npx vitest run <file>` · full `npm test` · lint `npm run lint` · format `npm run format:check`
Frontend (in `bookpasal_frontend`): slice test `npx vitest run <file>` · full `npm test` · lint `npm run lint` · typecheck `npx tsc --noEmit` · build `npm run build`
(Untouched repo in a slice: skip its commands.) Pre-existing lint failures = baseline, log in progress.md, do not fix.
Also run `npx knex migrate:latest` + `migrate:rollback` + `migrate:latest` against the local dev DB to prove that down works, and re-seed dev.

## Browser check (480×1050, no login)
1. Backend seeded and running, frontend `npm run dev` running.
2. Open `http://localhost:3000`, tap any Amit book (or open `/book/<id>` of an Amit book).
3. "📍 Baneshwor" is visible near the seller info, and all 5 BottomNav items are visible.
4. `node .claude/scripts/mobile-shot.mjs http://localhost:3000/book/<id> bookpasal-tracker/specs/BP-44-seller-region/evidence/slice-01-book-area.png`

## Done
Tests green in both repos, full suites/lint/typecheck/build pass, migration up/down works, screenshot saved.

## Risks
The seed may be used by other integration tests: keep the user IDs and other fields unchanged, and only add pickup_area and change priya's city/address.
