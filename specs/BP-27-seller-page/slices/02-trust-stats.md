# Slice 02: Trust stats tiles

## Goal and behaviour
The seller page shows four tiles: Books sold, Customers, Wishlist saves, Active listings. The numbers come from `stats` on `GET /api/users/:id/public`. Covers spec B3, B4, B5 and the B7 tiles. Rules: decisions D4, D5, D7, A3.

## Layers
BE model + service · FE page/tiles · tests both sides. No new route.

## Files
**bookpasal_backend**
- `src/models/userModal.js`: `getPublicSellerStats(sellerId)` returning `{ books_sold, customers, wishlist_saves, active_listings }` as Numbers. Reuse the `getUserStats` active-listings queries; don't change `getUserStats`' output.
  - books_sold: `order_items` JOIN `orders` (`orders.status = 'delivered'`, `orders.deleted_at IS NULL`, `orders.seller_id = :id`): count of `item_type = 'individual'` rows + for `item_type = 'collection'` rows, count `books` where `books.collection_id = order_items.collection_id AND books.is_sold = true`.
  - customers: `COUNT(DISTINCT orders.buyer_id)` over the same delivered orders.
  - wishlist_saves: `wishlists` (`deleted_at IS NULL`) where (`item_type='book'` AND item_id IN unsold, not-deleted books of seller) OR (`item_type='collection'` AND item_id IN available, not-deleted collections of seller).
- `src/services/userService.js`: `getPublicProfile` returns `{ user, stats: await userModel.getPublicSellerStats(id) }`.
- `tests/integration/sellerPublicProfile.test.js`: add a `describe("stats")` block with its own fixtures (seller, 2 buyers, order_group + orders + order_items, a 3-book collection, wishlists). Clean up in `afterAll` in FK-safe order: order_items → orders → order_groups → wishlists → books → collections → users.

**bookpasal_frontend**
- `types/users.ts`: `SellerStats { books_sold; customers; wishlist_saves; active_listings: number }`.
- `app/seller/[id]/page.tsx` (or `_components/SellerStats.tsx`): 2×2 tile grid, styled like `StatTile` in `app/profile/_components/ProfileHeader.tsx` (copy the look; don't import from the profile folder unless it is already exported).
- `tests/components/SellerPage.test.tsx`: tile tests.

## First failing test
`it("counts only delivered orders in books_sold and customers")`: seller S, buyer B1 has one delivered order with 1 individual item; buyer B2 has one pending order with 1 individual item → expect `stats.books_sold === 1`, `stats.customers === 1`. Fails because `stats` is empty.

## Further behaviours to TDD, in order
1. A delivered collection order item whose collection has 3 linked sold books adds 3 to books_sold.
2. The same buyer with two delivered orders counts as 1 customer.
3. Cancelled and dispatched orders add nothing.
4. wishlist_saves counts active saves on an unsold book and an available collection; ignores a save on a sold book, a soft-deleted save, and a save on another seller's book.
5. active_listings equals unsold books + available collections (soft-deleted excluded).
6. A seller with nothing → all four are 0 (numbers, not strings).
7. FE: renders the four labelled tiles with the mocked numbers.

## Commands
- BE: `npx vitest run tests/integration/sellerPublicProfile.test.js`; `npm test`, `npm run lint`, `npm run format:check`.
- FE: `npx vitest run tests/components/SellerPage.test.tsx`; `npx tsc --noEmit`; `npm test`, `npm run lint`, `npm run format:check`.

## Browser check (480×1050, no login)
1. Seeds have no orders. Using a local, uncommitted script in the scratchpad (never committed), create on the **dev** DB one delivered order for Amit's book from another seed user. Log the script path in progress.md.
2. `mobile-shot.mjs http://localhost:3000/seller/<amit-id> evidence/02-stats.png` (wait 4–6 s).
3. Visible: four tiles with real non-zero numbers (Books sold ≥ 1, Active listings > 0), all 5 BottomNav items.

## Done criteria
Tests pass, typecheck passes, screenshot inspected, commit `BP-27 slice 2: seller trust stats`.

## Risks
- pg returns `count` as a string: cast with `Number()`.
- `order_items.seller_id` exists too; filter on `orders.seller_id` for consistency with `getUserStats`.
- Inserting orders needs an `order_groups` row first (FK RESTRICT). Required columns: subtotal, total_amount, fulfillment_type; orders need subtotal and total_amount; order_items need unit_price, platform_fee_amount, seller_payout_amount, book_title.
