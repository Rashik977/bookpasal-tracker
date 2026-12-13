# BP-27 handoff: public seller page

PRs (not merged): BE https://github.com/prashantmgk/bookpasal_backend/pull/21 (dev), FE https://github.com/prashantmgk/bookpasal_frontend/pull/20 (develop).

## Built
`GET /api/users/:id/public` (profile + stats), `exclude_locked` flag on the seller books endpoint, and FE `/seller/[id]` with header, 4 stat tiles, Books/Collections tabs, "Sold by" cards on book and collection pages, Share and own-page Edit profile.

## Slices
1 header (BE+FE), 2 stats (BE+FE), 3 catalog tabs (BE+FE), 4 Sold-by card (FE), 5 share/edit (FE): all done, each test-first.
Review fixes: catalog error + Retry state, clipboard failure toast.

## Manual test (480x1050)
1. Open a book page, tap Sold by card: seller page opens, 5 bottom nav items visible.
2. Header shows name, @username, area, join date; 4 tiles with numbers.
3. Books tab hides books of locked collections; Collections tab shows the bundle. Load more works at >10.
4. Unknown id /seller/<random-uuid>: "Seller not found" + Go back home.
5. Share: native sheet (mobile) or "Link copied" toast. Logged in as the seller: Edit profile opens /profile (only RTL-tested).
6. Stop the BE and open a seller page tab: "Couldn't load books" + Retry.

## Risks
- Lint/prettier never ran here (binaries missing); the 2 baseline test failures are this. Run `npm install && npm test` in both repos; reviewers flagged some lines possibly over 80 cols.
- PR screenshots are broken links until tracker evidence is pushed to Rashik977/bookpasal-tracker main (declined for now).
- Dev DB got one delivered order from a scratch seed script for the stats screenshot.
- Wishlist-saves query runs 7 sequential queries unauthenticated per view, no caching; consider Promise.all/index if hot.
- books_sold: collection with unlinked books is imprecise; same collection in two delivered orders double-counts (accepted).
- One seed book cover is a dead URL (pre-existing).
