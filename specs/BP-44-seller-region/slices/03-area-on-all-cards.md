# Slice 03: Real area + distance on every BookCard

## Goal / behaviour
B5 (all list endpoints), B8. Remove the hard-coded locations and make every card show the seller's real area and distance.

## Files
### bookpasal_backend: add `users.pickup_area as seller_area` to each listing select
- `src/models/bookModal.js`: `getBooksBySeller`, `getBooksByCollection`, `searchBooks`, `getFeaturedBooks` (where they lack the users join, add `.join("users", "books.seller_id", "users.id")` the same way as `searchBooks`)
- `src/models/collectionModal.js`: `searchCollections` (~170) and the query at ~247, plus `getCollectionsBySeller` (add the join if needed)
- `src/services/bookService.js`: `getSellerMoreListings` (~434, ~471) and `getRelatedBooks` (~547)
- `src/services/collectionService.js`: queries at ~475, ~511, ~590
- `src/models/educationModal.js`: `getAcademicBooks`, `getAcademicCollections`, `getRelatedAcademicBooks`
- `src/models/wishlistModal.js` `getWishlistWithDetails`: `book_sellers.pickup_area as book_seller_area`, `collection_sellers.pickup_area as collection_seller_area` (follow that model's mapping to the item shape)
- NEW tests in `tests/integration/sellerArea.test.js`

### bookpasal_frontend
- MODIFY `types/index.ts` (`HomeBookItem` and the other list item types), `types/education.ts`, and the wishlist types: add `seller_area`.
- MODIFY `features/listbooks/components/BookCard.tsx`: replace the `location` prop (default "Patan") with `sellerArea?: string | null`, rendered via `<SellerAreaLabel>` below the price. With no area, render no line.
- MODIFY every `<BookCard` caller to pass `sellerArea={item.seller_area}` and drop `location=`: `app/page.tsx`, `app/book/[id]/page.tsx`, `app/collection/[id]/page.tsx`, `app/education/page.tsx`, `app/education/components/CurriculumBrowseView.tsx`, `app/wishlist/page.tsx`.
- NEW `tests/components/BookCard.test.tsx`

## First failing test
`bookpasal_backend/tests/integration/sellerArea.test.js`, test `GET /api/books/search returns seller_area on every book and collection`: call `/api/books/search?q=` with a query that matches seeded items (or use a seeded category), expect every `data.books[i].seller_area` to be a known slug or null, and at least one to equal `"baneshwor"`.

## Further behaviours
1. `GET /api/books/home` items include `seller_area`.
2. `/api/books/:id/related` and `/api/books/:id/seller-more` include it.
3. `/api/collections/:id/related` and the collection books list include it.
4. Education books and collections endpoints include it.
5. `GET /api/wishlists` (as raj after adding an Amit book) includes the seller area.
6. FE: `BookCard` with `sellerArea="baneshwor"` and a buyer in Patan shows "Baneshwor · 3 km". With no `sellerArea` there's no MapPin line.
7. FE: `grep -rn 'location=' app features` returns no BookCard hits (manual check, recorded in progress.md).

## Commands
Backend (in `bookpasal_backend`): slice test `npx vitest run <file>` · full `npm test` · lint `npm run lint` · format `npm run format:check`
Frontend (in `bookpasal_frontend`): slice test `npx vitest run <file>` · full `npm test` · lint `npm run lint` · typecheck `npx tsc --noEmit` · build `npm run build`
(Untouched repo in a slice: skip its commands.) Pre-existing lint failures = baseline, log in progress.md, do not fix.

## Browser check (480×1050)
1. Guest at `/`: the cards show real area names (no km, since the guest has no area yet), and names differ per seller (Baneshwor / Budhanilkantha / Bhaktapur Durbar Square truncated cleanly).
2. Logged in as raj: cards show "· N km".
3. Screenshots: `evidence/slice-03-home-guest.png`, `evidence/slice-03-home-raj.png`, `evidence/slice-03-wishlist.png`.

## Done
All listed endpoints are covered by tests, and no hard-coded locations remain. Gates green.

## Risks
Many queries: add the column with care and don't change ordering or other selects. If a query has no users join, adding one must not drop rows (books always have a seller_id with an FK, so an inner join is safe).
