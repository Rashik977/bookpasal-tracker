# Slice 09: "Within X km" filter (general search + academic browse)

## Goal / behaviour
B21, B23, B24 (chips part). The FilterModal Distance chips (Any / 3 / 5 / 10 km) limit results to sellers within X approx-km of the buyer's area, in both general mode (`/api/books/search`) and academic mode (`/api/education/books`, books and collections).

## Files
### bookpasal_backend
- NEW `src/utils/areaDistance.js`: `approxKm(a, b)` (haversine × 1.3, the same formula as the frontend `lib/areas.ts`) and `areasWithinKm(nearSlug, maxKm): string[]`.
- MODIFY `src/validators/bookCollectionvalidator.js` `searchQuery`: `near: Joi.string().valid(...AREA_SLUGS)`, `maxKm: Joi.number().integer().min(1).max(50)`, and `maxKm` requires `near` (`.with("maxKm", "near")`).
- MODIFY the education query validation (find the equivalent schema or the inline parsing used by `educationController.getAcademicBooks`) with the same params.
- MODIFY `src/controllers/bookController.js` `search` → pass `near`, `maxKm`. MODIFY `src/services/bookService.js` `search`: treat `near+maxKm` as a valid filter (so the "query required" 400 doesn't fire), and pass the slug list to the models.
- MODIFY `src/models/bookModal.js` `searchBooks` and `src/models/collectionModal.js` `searchCollections`: optional `areaSlugs` → `.whereIn("users.pickup_area", areaSlugs)`. Convert the long positional args to an options object only if it's unavoidable, and log that in decisions.md.
- MODIFY `src/controllers/educationController.js`, `src/services/educationService.js`, `src/models/educationModal.js` (`getAcademicBooks`, `getAcademicCollections`): same `areaSlugs` filter.
- NEW `tests/unit/areaDistance.test.js`, `tests/integration/distanceFilter.test.js`

### bookpasal_frontend
- MODIFY `components/FilterModal.tsx`: `FilterValues.maxKm?: 3 | 5 | 10`. Add a "Distance" section with chips (Any default). With no `useMyArea()` it's disabled, with the text "Set your area to filter by distance" and a button that calls `openGuestAreaPrompt()` (from slice 07). Show it in both modes.
- MODIFY `server/services/book.service.ts` + `server/queries/fetchBooks.ts` (`useSearchBooksAndCollections`): send `near` (the buyer area) + `maxKm`, include them in the query key, and count them as an active filter.
- MODIFY `server/services/education.service.ts` + `server/queries/fetchEducation.ts` (`useFetchAcademicBooks`): same.
- MODIFY `app/page.tsx` (`isSearchActive` includes maxKm), `app/education/page.tsx`, `app/education/components/CurriculumBrowseView.tsx`: pass the buyer area and filter values through.
- NEW `tests/components/FilterModalDistance.test.tsx`

## First failing test
`bookpasal_backend/tests/integration/distanceFilter.test.js`, test `GET /api/books/search?near=patan&maxKm=5 returns only sellers within 5 km`: expect 200. Every `data.books[i].seller_area` and `data.collections[i].seller_area` must be in `areasWithinKm("patan", 5)`. At least one Amit (baneshwor) item is present and no Priya (budhanilkantha) item is.

## Further behaviours
1. Unit: `areasWithinKm("patan", 5)` includes `baneshwor` and `patan` and excludes `budhanilkantha`, and the `approxKm` values match the frontend test numbers.
2. `maxKm` without `near` → 400. `near=pokhara` → 400. `maxKm=0` → 400.
3. Sellers with a null area are excluded when `maxKm` is set.
4. `GET /api/education/books?near=patan&maxKm=5` filters academic books (and collections, if that endpoint returns them) the same way.
5. FE: the Distance chips are disabled with the "Set your area" hint when there's no buyer area. Selecting "5 km" and Apply calls `onApply` with `maxKm: 5`.
6. FE: the search service includes `near` and `maxKm` in the request params (assert on the mocked api-client call).

## Commands
Backend (in `bookpasal_backend`): slice test `npx vitest run <file>` · full `npm test` · lint `npm run lint` · format `npm run format:check`
Frontend (in `bookpasal_frontend`): slice test `npx vitest run <file>` · full `npm test` · lint `npm run lint` · typecheck `npx tsc --noEmit` · build `npm run build`
(Untouched repo in a slice: skip its commands.) Pre-existing lint failures = baseline, log in progress.md, do not fix.

## Browser check (480×1050, login as raj)
1. `/` → filter → Distance "5 km" → Apply: the results show only Baneshwor/Patan-area sellers (no Budhanilkantha). Screenshots `evidence/slice-09-filter-modal.png`, `evidence/slice-09-results.png`.
2. Academic mode → filter → 5 km: the same behaviour. Screenshot `evidence/slice-09-academic-results.png`.

## Done
Gates green, and the backend and frontend distance numbers agree (the same Appendix A coordinates).

## Risks
The search service's "query required" guard. Pagination must still work with the filter, and the whereIn is applied before limit/offset.
