# BP-27: Public seller page (spec)

Status: approved (2026-12-13) · Decisions: see decisions.md (D1–D12, A1–A6)

## Goal
Anyone, logged in or not, can open `/seller/<id>` and see who a seller is (name, photo, area, join date), how trustworthy they are (books sold, customers, wishlist saves, active listings) and what they're selling (Books and Collections tabs). The page is reachable from every book and collection page and shareable as a link.

## User stories
- As a **buyer or guest** looking at a book, I tap the seller card to see who they are and what else they sell.
- As a **buyer**, I see delivered-sales numbers so I can judge whether to trust the seller.
- As a **seller**, I share my shop link on Facebook or Viber, and preview my own public page with a quick "Edit profile" link.

## Behaviours (Given / When / Then)
B1. Given an active user, when anyone calls `GET /api/users/:id/public`, then they get 200 with `user` = {id, full_name, username, profile_image_url, pickup_area, created_at} and no private fields (email, phone, address*, google_id, qr_image_url, is_verified).
B2. Given an unknown, soft-deleted or inactive user id, then 404 `User not found`. Given a non-UUID id, then 400.
B3. Given a seller with delivered orders, then `stats.books_sold` = individual items in delivered orders + books in collections sold in delivered orders; `stats.customers` = distinct buyers across delivered orders. Pending/confirmed/dispatched/cancelled orders count for nothing.
B4. `stats.wishlist_saves` = active wishlist rows on the seller's unsold, not-deleted books and available, not-deleted collections.
B5. `stats.active_listings` = unsold, not-deleted books + available, not-deleted collections (same as the existing profile tile).
B6. Given `GET /api/books/seller/:id?exclude_locked=true`, then books whose collection is locked are left out. Without the flag the response is unchanged.
B7. Given a guest opens `/seller/<id>`, then the header shows avatar (or initials), display name, `@username` (if set), area name, "Joined <Month YYYY>", and four stat tiles.
B8. Given the seller id doesn't exist, then the page shows a "Seller not found" state with a link home (no crash, no infinite spinner).
B9. Given the page has loaded, then the Books tab (default) shows a 2-column grid of the seller's purchasable books, 10 at a time with "Load more"; the Collections tab shows available collections the same way. An empty tab shows "No books listed yet" or "No collections listed yet".
B10. Given a book or collection detail page, then a "Sold by" card shows the seller's avatar, name and area, and links to `/seller/<seller_id>`. "More from this Seller" has a "See all" link to the same page.
B11. Given the Share button is tapped, then `navigator.share({title, url})` is called if available; otherwise the URL is copied to the clipboard and a "Link copied" toast appears.
B12. Given the logged-in user opens their own seller page, then an "Edit profile" link to `/profile` is shown. Others never see it.

## Data model changes
None. No migration. (Bio skipped: D3.)

## API contracts
### `GET /api/users/:id/public` (new, public, `optionalAuth` not needed)
Route in `src/routes/userRoutes.js`, after `/me`. Response via `responseHandler.success`:
```json
{ "success": true, "message": "User fetched successfully", "data": {
  "user": { "id": "uuid", "full_name": "Amit Sharma", "username": "amit",
            "profile_image_url": null, "pickup_area": "baneshwor",
            "created_at": "2026-02-15T…" },
  "stats": { "books_sold": 7, "customers": 3, "wishlist_saves": 12, "active_listings": 5 } } }
```
Errors: 400 `INVALID_USER_ID` (non-UUID); 404 `USER_NOT_FOUND` (missing, `deleted_at` set, or `is_active = false`). Stats are numbers (cast from pg count strings).

### `GET /api/books/seller/:sellerId` (changed)
New optional query `exclude_locked` (Joi boolean, default false) in `bookValidationSchemas.paginationQuery`. When true: `LEFT JOIN collections` and keep rows where `books.collection_id IS NULL OR collections.is_locked = false`. Default output is unchanged.

### `GET /api/collections/seller/:sellerId`
Unchanged; already returns available collections, paginated.

## UI behaviour (480px mobile)
- Route `app/seller/[id]/page.tsx` ("use client", like `app/book/[id]`). Public: not in `middleware.ts` matcher.
- Header: centered avatar (64px; initials fallback via `getAvatarInitials`-style helper), name, @username, area (resolved via the areas list, as `SellerAreaLabel` does; omit if null), "Joined Dec 2026" (`en-NP` month + year, same as ProfileHeader).
- Stats: 2×2 grid of tiles: Books sold, Customers, Wishlist saves, Active listings. Plain integers.
- Actions row: Share button; "Edit profile" (own page only).
- Tabs: Books | Collections. 2-column `BookCard` grid, "Load more" button (hidden when no next page; shows "Loading…" while fetching).
- Loading: skeleton for header + tiles (no full-screen spinner flash longer than needed). Error (network): "Couldn't load seller" + Retry. Not found: B8.
- Touch targets ≥ 44px. All 5 BottomNav items must stay visible at 480px.
- Prices as `Rs. <n>` (existing convention).

## Permissions
All read paths are public. Never return private fields (A1). The "Edit profile" link is a client-side comparison of `session.user.dbUserId === id`; it grants nothing.

## Edge cases
- Seller without a username: show only the name; without full_name: `getDisplayName` fallback (username, then "User"). Never show the email prefix on the public page (the public payload has no email), so fallback is full_name → username → "BookPasal seller".
- Seller with no area: omit the area line.
- Collection sold in a delivered order whose books were later unlinked: they count as whatever is still linked (accepted imprecision).
- Same buyer, many orders: counted once in customers.
- Buyer's own wishlist saves on the seller's items: counted (no exclusion).
- Deleted seller linked from an old book page: the card links to a 404 page state (B8).
- Very long names: truncate with ellipsis in the card; wrap in the header.

## Out of scope
Ratings and reviews (D1), bio (D3), disputes and refunds (D6), verification badge, last active, dispatch time (A2), OG/link previews (BP-37), linking from order detail and Q&A (D10), username-based URLs (D2), SSR/SEO metadata.

## Test seams
- **BE**: supertest against `src/app.js` with the real `bookpasal_test` DB (`tests/integration/*.test.js`, existing pattern in `sellerArea.test.js`). Each test inserts its own users/books/collections/orders/order_groups/order_items/wishlists with fixed UUIDs and deletes them in `afterAll` (seeds have no orders). New file: `tests/integration/sellerPublicProfile.test.js`; B6 in `tests/integration/sellerBooksExcludeLocked.test.js`.
- **FE**: Vitest + React Testing Library, mocking `@/server/services/*` functions (pattern in `tests/components/SellerAreaLabel.test.tsx`) and `next/navigation` / `next-auth/react` as needed. Render the page component `app/seller/[id]/page.tsx` (or `SellerPage` client component) inside a `QueryClientProvider`. New tests under `tests/components/`.
- **Browser**: `node .claude/scripts/mobile-shot.mjs <url> <out.png>` at 480×1050 against the local dev BE (seed data) + FE dev server.

## Manual test checklist
1. Log out. Open a seed book → tap the "Sold by" card → the seller page loads with name, area, join date, 4 tiles.
2. Books tab shows books; a book from the locked "Self-Help Bundle (Locked)" is NOT in Books; the bundle IS under Collections.
3. "Load more" appears only when the seller has more than 10 items.
4. Open `/seller/00000000-0000-4000-8000-000000000000` → "Seller not found".
5. Mark an order delivered (as seller in Orders) → Books sold and Customers go up; a pending order doesn't move them.
6. Wishlist one of the seller's books → Wishlist saves +1.
7. Share on a phone → native share sheet; on desktop → "Link copied".
8. Log in as that seller → own page shows "Edit profile" → goes to /profile. Log in as another user → no link.
9. Profile > My Listings still shows the books inside locked collections.

## Autonomy contract
The build agent may decide alone: component and file names inside the agreed folders; Tailwind styling consistent with ProfileHeader/BookCard; skeleton design; exact empty/error copy; whether to extract a shared `SellerAvatar`/`SellerCard` component; test fixture UUIDs; the SQL shape for the stats (subqueries vs joins) as long as the B3–B5 rules hold; adding a local, uncommitted dev-DB script to create delivered orders for the screenshot.
It must stop and record in questions.md only for the five real blockers in bp-build: (1) an irreversible or destructive action, (2) a missing credential or account, (3) the spec contradicting real code in a user-visible way (for example, if changing any existing endpoint's default output turns out to be needed), (4) a failure that survives 3 genuinely different fixes, (5) two consecutive quota errors.
