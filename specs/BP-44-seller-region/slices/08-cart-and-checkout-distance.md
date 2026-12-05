# Slice 08: Area + km in the cart and self-pickup checkout, with a far warning

## Goal / behaviour
B18, B19, B20. Frontend only (the data already exists from slices 01–03).

## Files (bookpasal_frontend)
- MODIFY `context/CartContext.tsx` `CartItem`: `sellerArea?: string | null`.
- MODIFY the add-to-cart / buy-now callers to pass `sellerArea`: `app/book/[id]/page.tsx` (~275 + buy now), `app/collection/[id]/page.tsx` (~171 + buy now), `app/wishlist/page.tsx` (~73, ~83).
- MODIFY `app/(protected)/cart/page.tsx`: under "by {sellerUsername}", render `<SellerAreaLabel sellerArea={item.sellerArea} />`.
- MODIFY `app/(protected)/checkout/page.tsx` self-pickup block (~447–500): fetch the live seller area for `items[0]` (existing book/collection detail query hook in `server/queries/fetchBooks.ts` / `fetchCollections.ts`). Replace "Revealed after placing order" with "{Area} · ~N km from you" and the sub-text "Exact address shared after you order". If km > 8, render `<InfoBanner variant="warning" message="This seller is about N km away. Delivery may be easier." />`.
- MODIFY `app/(protected)/checkout/constants.ts`: `FAR_PICKUP_KM = 8`.
- MODIFY `lib/areas.ts` if needed: export `distanceKm(areas, from, to): number | null` (rounded), reused by `formatDistance`.
- NEW `tests/components/CheckoutPickupDistance.test.tsx` (extract the pickup block into `app/(protected)/checkout/components/PickupLocationCard.tsx` so it can be tested in isolation, which is a minimal extraction), `tests/components/CartRow.test.tsx` only if the cart row is easy to render, otherwise cover it with the browser check.

## First failing test
`tests/components/CheckoutPickupDistance.test.tsx`, test `shows seller area with km and a warning when farther than 8 km`: render `PickupLocationCard` with `sellerArea="budhanilkantha"`, buyer area "patan" and areas mocked → the text "Budhanilkantha · ~14 km from you" and a warning containing "14 km away".

## Further behaviours
1. Baneshwor from Patan → "~3 km" and no warning.
2. Unknown or missing seller area → falls back to "Revealed after placing order" with no warning.
3. Adding to the cart from book detail stores `sellerArea` (test via the `CartContext` addItem → localStorage contents, or the book page add-to-cart if it's practical).

## Commands
Backend (in `bookpasal_backend`): slice test `npx vitest run <file>` · full `npm test` · lint `npm run lint` · format `npm run format:check`
Frontend (in `bookpasal_frontend`): slice test `npx vitest run <file>` · full `npm test` · lint `npm run lint` · typecheck `npx tsc --noEmit` · build `npm run build`
(Untouched repo in a slice: skip its commands.) Pre-existing lint failures = baseline, log in progress.md, do not fix.

## Browser check (480×1050, login as raj)
1. Add a Priya (Budhanilkantha) book to the cart and open `/cart`: "📍 Budhanilkantha · 14 km" under the seller. Screenshot `evidence/slice-08-cart.png`.
2. Checkout → Self-pickup: the area, ~14 km and the warning are visible, and Place order is still enabled. Screenshot `evidence/slice-08-checkout-far.png`.
3. Clear the cart, buy an Amit book, choose self-pickup: ~3 km with no warning. Screenshot `evidence/slice-08-checkout-near.png`. Don't place real orders unless needed, and only against the local DB.

## Done
Gates green.

## Risks
The checkout page is large: keep the extraction minimal and don't restyle other sections.
