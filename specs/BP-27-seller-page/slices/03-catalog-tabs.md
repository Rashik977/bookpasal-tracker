# Slice 03: Catalog tabs (Books | Collections)

## Goal and behaviour
Below the stats, Books | Collections tabs each show a 2-column grid of the seller's listings, 10 at a time with "Load more". The Books tab hides books inside locked collections. Covers spec B6, B9. Decisions D8, D9.

## Layers
BE validator + controller + service + model (opt-in flag) · FE service + hooks + page · tests both sides.

## Files
**bookpasal_backend**
- `src/validators/bookCollectionvalidator.js`: in `bookValidationSchemas.paginationQuery` (line ~96) add `exclude_locked: Joi.boolean().default(false)`. `validateQuery` uses `stripUnknown`, so without this the flag is silently dropped.
- `src/controllers/bookController.js` `getBooksBySeller`: read `exclude_locked` from `req.query` and pass it on.
- `src/services/bookService.js` `getBooksBySeller`: pass the flag through (add it as a trailing param or options object; keep existing callers working).
- `src/models/bookModal.js` `getBooksBySeller`: when the flag is set, `leftJoin("collections", "books.collection_id", "collections.id")` and `where(q => q.whereNull("books.collection_id").orWhere("collections.is_locked", false))`. Qualify `seller_id`/`is_sold` as `books.` when joining (ambiguous-column risk: collections also has `seller_id`).
- `tests/integration/sellerBooksExcludeLocked.test.js` (new).

**bookpasal_frontend**
- `server/services/book.service.ts` `fetchBooksByUserId`: optional `opts?: { excludeLocked?: boolean }` adding `exclude_locked=true` to the query.
- `server/queries/fetchBooks.ts`: `useInfiniteSellerBooks(userId, limit, opts?)`, with the flag in the query key.
- `server/queries/fetchCollections.ts`: add `useInfiniteSellerCollections(userId, limit)` mirroring `useInfiniteSellerBooks`.
- `app/seller/[id]/page.tsx` (or `_components/SellerCatalog.tsx`): tabs, grid of `BookCard` (`features/listbooks/components/BookCard`; collections use `variant="bundle"`), "Load more", empty states, `sellerArea` passed through.
- `tests/components/SellerPage.test.tsx` (or `SellerCatalog.test.tsx`).

## First failing test
`tests/integration/sellerBooksExcludeLocked.test.js` → `it("exclude_locked=true omits books in locked collections")`: fixture seller with 1 loose book, 1 book in an unlocked collection, 1 book in a locked collection; `GET /api/books/seller/<id>?exclude_locked=true` → ids are exactly the loose + unlocked ones. Fails because the locked book is returned.

## Further behaviours to TDD, in order
1. Without the flag, all 3 books are returned (no regression for My Listings).
2. Pagination meta (`page`, `totalPages`, total) is still correct with the flag (count query must use the same join and filter).
3. FE: Books tab is default; it renders mocked book titles and calls the service with `excludeLocked: true`.
4. FE: tapping "Collections" shows the collection names.
5. FE: "Load more" is shown when `page < totalPages` and fetches page 2; hidden on the last page.
6. FE: empty tab → "No books listed yet" / "No collections listed yet".

## Commands
- BE: `npx vitest run tests/integration/sellerBooksExcludeLocked.test.js`; `npm test`, `npm run lint`, `npm run format:check`.
- FE: `npx vitest run tests/components/SellerPage.test.tsx`; `npx tsc --noEmit`; `npm test`, `npm run lint`, `npm run format:check`.

## Browser check (480×1050, no login)
1. `/seller/<amit-id>` → `evidence/03-books-tab.png`: book grid with covers and `Rs.` prices; no book from "Self-Help Bundle (Locked)".
2. Tap the Collections tab (mobile-shot can't click: use a `?tab=collections` URL param if implemented, otherwise a small puppeteer step in the scratchpad) → `evidence/03-collections-tab.png`: the locked bundle is visible.
3. All 5 BottomNav items visible; the grid isn't clipped at 480px.

## Done criteria
Tests pass, typecheck passes, screenshots inspected, commit `BP-27 slice 3: seller catalog tabs`.

## Risks
- `getPaginated` counts with the same filter callback; check the count query tolerates the join plus `select` (a count over selected columns can break; check how `getPaginated` builds the count).
- Check that `getBooksBySeller` filters `deleted_at` via `getPaginated` (it does: `books.deleted_at`).
