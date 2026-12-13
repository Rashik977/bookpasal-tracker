# Slice 04: "Sold by" card on book and collection pages

## Goal and behaviour
Book and collection detail pages show a tappable "Sold by" card (avatar or initials, name, area, "View shop ›") linking to `/seller/<seller_id>`, and "More from this Seller" gets a "See all" link to the same page. Covers spec B10. Decision D10.

## Layers
FE only (the BE already returns `seller_id`, `seller_name`, `seller_username`, `seller_profile_image`, `seller_area` on `GET /api/books/:id` and `GET /api/collections/:id`; verify `seller_id` is in the collection payload, since `collections.*` includes it).

## Files
**bookpasal_frontend**
- `components/common/SellerCard.tsx` (new): props `{ sellerId, name?, username?, imageUrl?, sellerArea? }`; a `next/link` to `/seller/${sellerId}`; uses `SellerAreaLabel` for the area; ≥44px tall; truncates long names.
- `app/book/[id]/page.tsx`: render `<SellerCard>` below the CTA buttons (before the Description section); add a "See all" `Link` in the "More from this Seller" heading row.
- `app/collection/[id]/page.tsx`: replace the plain `Seller: {seller_username}` text (line ~96) with the card (or link it), and add "See all" on its "More from this Seller" section if present.
- `types/books.ts` / `types/collections.ts`: add `seller_name` / `seller_profile_image` to the detail types if missing.
- `tests/components/SellerCard.test.tsx` (new).

## First failing test
`tests/components/SellerCard.test.tsx` → `it("links to the seller page")`: render `<SellerCard sellerId="abc" name="Amit Sharma" />` → `getByRole("link")` has `href="/seller/abc"` and the text "Amit Sharma". Fails: component missing.

## Further behaviours to TDD, in order
1. No image → shows initials "AS"; with an image → an `img` with that src.
2. No name → falls back to `@username`, then "BookPasal seller".
3. Area is shown when given (mock `fetchAreas` as in `SellerAreaLabel.test.tsx`).
4. Pages: wiring is checked in the browser (page components are large; don't unit-test them unless it's cheap).

## Commands
- FE: `npx vitest run tests/components/SellerCard.test.tsx`; `npx tsc --noEmit`; `npm test`, `npm run lint`, `npm run format:check`.

## Browser check (480×1050, no login)
1. `/book/33333333-3333-4333-8333-333333333301` (Mockingbird, seller Amit) → `evidence/04-book-sold-by.png`: the "Sold by" card with Amit's name and area is visible (scroll offset may be needed; a full-page shot or a scrolled puppeteer shot is fine).
2. `/collection/22222222-2222-4222-8222-222222222201` → `evidence/04-collection-sold-by.png`.
3. Click through (puppeteer step) to land on `/seller/<amit-id>`; record the URL in progress.md.

## Done criteria
Tests pass, typecheck passes, screenshots inspected, commit `BP-27 slice 4: sold-by card links to seller page`.

## Risks
- The book page's existing "Ships from: Pokhara" is hard-coded; don't touch it (out of scope).
- Keep page diffs minimal: insert the card, don't restructure.
