# Slice 10: "Nearest first" sort (general search + academic browse)

## Goal / behaviour
B22, B23 (sort), B24 (toggle).

## Files
### bookpasal_backend
- MODIFY `src/utils/areaDistance.js`: `distanceOrderSql(nearSlug)` → `{ sql, bindings }` for `CASE users.pickup_area WHEN ? THEN ? ... ELSE 9999 END` (parameterised, never string-concatenated).
- MODIFY the validators (search + education): `sort: Joi.string().valid("nearest")`, and `sort` requires `near`.
- MODIFY `bookService.search` / the models `searchBooks`, `searchCollections`: when `sort=nearest`, `orderByRaw(distanceOrderSql)` first, then the existing order as the tie-breaker.
- MODIFY the education service/model (`getAcademicBooks`, `getAcademicCollections`): same.
- MODIFY `tests/unit/areaDistance.test.js`; NEW `tests/integration/distanceSort.test.js`

### bookpasal_frontend
- MODIFY `components/FilterModal.tsx`: `FilterValues.sortNearest?: boolean`, with a "Nearest first" toggle (`components/ui/checkbox.tsx`) in the Distance section, disabled under the same condition as the chips.
- MODIFY the search + education services/queries: send `sort=nearest` (with `near`), add it to the query keys and the active-filter checks in `app/page.tsx` / the education pages.
- MODIFY `tests/components/FilterModalDistance.test.tsx`

## First failing test
`bookpasal_backend/tests/integration/distanceSort.test.js`, test `GET /api/books/search?near=patan&sort=nearest orders books by approx distance`: use a broad query (or a category) that returns sellers in several areas. Map `seller_area` → `approxKm(patan, area)` (null → Infinity) and assert the array is non-decreasing.

## Further behaviours
1. Collections in the same response are also non-decreasing.
2. `sort=nearest` without `near` → 400. `sort=price` → 400.
3. Combined `maxKm=10&sort=nearest` both apply.
4. Education `/api/education/books?near=patan&sort=nearest` is ordered.
5. Unit: `distanceOrderSql` returns bindings for every area and no interpolated user input.
6. FE: toggling "Nearest first" and Apply → `onApply` gets `sortNearest: true`, and the service sends `sort: "nearest"`.

## Commands
Backend (in `bookpasal_backend`): slice test `npx vitest run <file>` · full `npm test` · lint `npm run lint` · format `npm run format:check`
Frontend (in `bookpasal_frontend`): slice test `npx vitest run <file>` · full `npm test` · lint `npm run lint` · typecheck `npx tsc --noEmit` · build `npm run build`
(Untouched repo in a slice: skip its commands.) Pre-existing lint failures = baseline, log in progress.md, do not fix.

## Browser check (480×1050, login as raj)
1. `/` → filter → "Nearest first" (Any distance) → Apply: Patan/Baneshwor sellers come first and Budhanilkantha comes last (visible in the card km values ascending). Screenshot `evidence/slice-10-nearest.png`.
2. Academic mode, same check. Screenshot `evidence/slice-10-academic-nearest.png`.

## Done
Gates green. All spec behaviours are covered, and the manual checklist in spec.md is runnable.

## Risks
The ORDER BY CASE must be parameterised. The seed may not have enough sellers in distinct areas: if needed, add one more seed seller in a third area (log it in decisions.md). Keep the existing user IDs stable.
