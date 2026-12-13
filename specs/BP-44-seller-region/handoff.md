# BP-44 handoff: seller region (retroactive)

Written after the fact from the merged PR history and progress.md/decisions.md. A bp-finish review (4 bp-reviewer runs, 2026-12-06) is recorded in progress.md; no PR body files were kept here.

PRs (merged 2026-12-13): BE https://github.com/prashantmgk/bookpasal_backend/pull/20 into dev (+1146/-46), FE https://github.com/prashantmgk/bookpasal_frontend/pull/19 into develop (+1488/-206).

## Built
Seller area (`users.pickup_area`, ~38 areas grouped by city, public `GET /api/areas`) shown on book/collection detail and every BookCard with approximate distance (haversine x 1.3). Profile area picker that derives city/district. Required phone and area sheet, seller street-address guard before listing, guest first-visit area prompt, cart/checkout distance with a far-pickup warning (over 8 km, never blocking), "within X km" filter and nearest-first sort for search and academic browse.

## Slices
1 area on book detail, 2 distance on detail pages, 3 area and km on cards, 4 profile area picker, 5 required profile gate, 6 street-address guard, 7 guest prompt (FE), 8 cart/checkout distance (FE), 9 distance filter, 10 nearest sort: all done per progress.md.

## Changes after the slices (from merged history, not in progress.md)
- BE: "review fixes" (education page/limit stay lenient, shared area district constant) and a follow-up making one profile-complete guard (phone, area, address) for listing and ordering.
- FE: review fixes (sheet error, phone prefill, z-index, distance filter guard, pickup distance label, profile form) and follow-ups: an incomplete profile now acts like a guest (guest prompt and street field dropped), distance on its own line under the area on cards, smaller label, and a fix for the global `p` rule forcing 14px.
- Note: slice 6/7 behaviour in progress.md (guest prompt, inline street field) was reversed by these follow-ups. The spec and slice files describe the original design.

## Manual test checklist (480x1050)
1. Guest: book and collection cards show the area; without a profile area no km is shown.
2. Logged in with a profile area: cards show area plus distance on a separate line; detail pages show "Area · N km".
3. User with no phone or area gets the required sheet that cannot be dismissed; after saving, km appear.
4. Profile: the area picker is grouped by city and saves; city/district follow it.
5. Sell: a listing needs phone, area and street address.
6. Cart/checkout: pickup area plus km; over 8 km shows a warning, Place Order stays enabled.
7. Filter modal: within 3/5/10 km and nearest-first work on search and academic browse, and a distance filter alone is a valid search.

## Decisions
See decisions.md (D1-D15, S01-S10).

## Risks and open items
- Detail pages hard-code "Ships from Pokhara" in two places, contradicting the area label (observed in slice 1, not fixed; suggest a follow-up ticket).
- A Next dev "1 Issue" badge appeared after add-to-cart then /cart (dev only, not investigated).
- Dev login bypass links one user to "mock-google-id"; switch users by nulling `google_id` of the previous one in the local dev DB.
- Overlaps BP-27 (`seller_area`, seller books endpoint): `bp-27-seller-page` was cut after this merged, so it already contains the merged BP-44 code (checked 2026-12-13, no rebase needed).
