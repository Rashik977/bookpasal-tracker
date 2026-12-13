# BP-27 decisions

## Interview (bp-start, 2026-12-06 → 2026-12-13)
- D1 Rating: leave out of BP-27. No rating or review system exists. Reviews get their own ticket (review table plus a post-delivery review UI). (Developer: option A)
- D2 URL: `/seller/[id]` (users.id UUID). It always exists and survives renames; usernames are nullable. (Developer)
- D3 Bio: skipped. No `bio` column, no migration in this ticket. (Developer)
- D4 "Books sold" and "Customers" count **delivered** orders only (`orders.status = 'delivered'`, not deleted). (Developer)
- D5 Books sold counts **books**: an individual order item adds 1; a collection order item adds the number of books linked to that collection (`books.collection_id = order_items.collection_id`, `is_sold = true`). (Developer)
- D6 Disputes and refunds: skipped entirely. No negative metric, no placeholder. (Developer)
- D7 Wishlist saves = active (`deleted_at IS NULL`) wishlist rows on the seller's **current** listings: unsold, not-deleted books plus available, not-deleted collections. (Developer)
- D8 Catalog: Books | Collections tabs, 2-column grid, "Load more" 10 at a time, reusing `GET /api/books/seller/:id` and `GET /api/collections/seller/:id`. (Developer)
- D9 Books tab hides books inside **locked** collections, using a new opt-in query flag `exclude_locked=true` on `GET /api/books/seller/:sellerId`. Default behaviour is unchanged because Profile > My Listings uses the same endpoint. (Developer, flag design = agent)
- D10 Entry points: a "Sold by" seller card (avatar, name, area, "View shop") on the book and collection detail pages, plus a "See all" link on "More from this Seller". Order detail and Q&A are not linked. (Developer)
- D11 Share button: Web Share API, falling back to clipboard copy plus a sonner toast. No OG/preview card (that's BP-37). (Developer)
- D12 Own page: the logged-in seller sees the same public view plus an "Edit profile" link to `/profile`. (Developer)

## Agent decisions (bp-start)
- A1 Public profile fields only: id, full_name, username, profile_image_url, pickup_area, created_at. Never email, phone, addresses, google_id, QR or verification flags.
- A2 `is_verified` is true for every Google sign-up, so it means nothing; no verification badge. "Last active" and dispatch time have no data source, so they're out of scope.
- A3 The extra trust indicator is "Active listings", reusing the existing `userModal.getUserStats` logic for active listings (books unsold + collections available).
- A4 One endpoint returns profile + stats: `GET /api/users/:id/public` → `{ user, stats }`.
- A5 404 `USER_NOT_FOUND` for an unknown id, a soft-deleted user (`deleted_at` set) or an inactive one (`is_active = false`); 400 `INVALID_USER_ID` for a non-UUID id.
- A6 A user with zero listings still gets a page (stats all 0, empty-state tabs).
