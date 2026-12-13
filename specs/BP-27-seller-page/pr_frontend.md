## Summary
Adds a public seller page at `/seller/[id]` showing the seller's profile, trust stats and listings, reachable from book and collection pages, with share and own-page edit actions.

## Slices & Changes
- **Slice 01 - Profile header**: avatar, name, @username, area and join date, with skeleton, not-found and retry states.
- **Slice 02 - Trust stats**: four tiles (books sold, customers, wishlist saves, active listings).
- **Slice 03 - Catalog tabs**: Books and Collections tabs, 2-column grid, Load more. Books in locked collections are hidden. Failed requests show "Couldn't load ..." with Retry.
- **Slice 04 - Sold by card**: seller card on book and collection pages linking to the seller page.
- **Slice 05 - Share and edit**: Share button (Web Share, clipboard fallback with toast) and an "Edit profile" link on the seller's own page.

## Mobile Screenshots
| Screen / Feature | Viewport | Screenshot |
| :--- | :--- | :--- |
| Profile header | Mobile (480x1050) | ![Header](https://raw.githubusercontent.com/Rashik977/bookpasal-tracker/main/specs/BP-27-seller-page/evidence/01-seller-header.png) |
| Seller not found | Mobile (480x1050) | ![Not found](https://raw.githubusercontent.com/Rashik977/bookpasal-tracker/main/specs/BP-27-seller-page/evidence/01-not-found.png) |
| Trust stats | Mobile (480x1050) | ![Stats](https://raw.githubusercontent.com/Rashik977/bookpasal-tracker/main/specs/BP-27-seller-page/evidence/02-stats.png) |
| Books tab | Mobile (480x1050) | ![Books](https://raw.githubusercontent.com/Rashik977/bookpasal-tracker/main/specs/BP-27-seller-page/evidence/03-books-tab.png) |
| Collections tab | Mobile (480x1050) | ![Collections](https://raw.githubusercontent.com/Rashik977/bookpasal-tracker/main/specs/BP-27-seller-page/evidence/03-collections-tab.png) |
| Sold by on book page | Mobile (480x1050) | ![Book](https://raw.githubusercontent.com/Rashik977/bookpasal-tracker/main/specs/BP-27-seller-page/evidence/04-book-sold-by.png) |
| Sold by on collection page | Mobile (480x1050) | ![Collection](https://raw.githubusercontent.com/Rashik977/bookpasal-tracker/main/specs/BP-27-seller-page/evidence/04-collection-sold-by.png) |
| Share (guest) | Mobile (480x1050) | ![Share](https://raw.githubusercontent.com/Rashik977/bookpasal-tracker/main/specs/BP-27-seller-page/evidence/05-share-guest.png) |

Note: the images load only once the tracker evidence is pushed to `Rashik977/bookpasal-tracker` main; until then they show as broken links. Own-page "Edit profile" was covered by a component test only (no local login).

## Verification
- Tests: `npm test` -> 72 passed, 2 failed (baseline: ESLint and `format:check` cases, binaries not installed here)
- Typecheck: `npx tsc --noEmit` -> PASS
- Build: `npm run build` -> PASS
- Lint/prettier of the new files could not be run locally; please run `npm install && npm test`.

## How to Test
1. Run the FE against the backend PR (same ticket) and open a book page at 480px width.
2. Tap the "Sold by" card. Expect the seller page with header, four tiles and the Books tab.
3. Switch to Collections; locked-collection books appear only there.
4. Tap Share: native sheet or a "Link copied" toast. Logged in as the seller, "Edit profile" opens /profile.

## Decisions & Trade-offs
- Rating, bio and disputes are out of scope (no data). URL uses users.id.
- `SellerAvatar` uses a plain img because Google avatar hosts are not in next/image remotePatterns.
- The old "Seller: username" text on the collection page is replaced by the card.
- No OG preview card (that is BP-37).

Refs Rashik977/bookpasal-tracker#27

🤖 Generated with [Claude Code](https://claude.com/claude-code)
