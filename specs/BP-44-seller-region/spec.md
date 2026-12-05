# BP-44 Spec: Seller area + approximate distance

Status: approved · Repos: `bookpasal_backend` (base `dev`), `bookpasal_frontend` (base `develop`)
Branch in each repo: `bp-44-seller-region`
Docs: `docs/GLOSSARY.md` (Location section), `docs/adr/0001-seller-area-and-approx-distance.md`

## Goal
Every listing shows the seller's **area** (from a fixed list of Kathmandu Valley localities) and the **approximate distance** from the buyer, everywhere a listing appears (cards, book/collection detail, cart, checkout). That way a self-pickup buyer never finds out after ordering that the seller is 11 km away. The exact address stays hidden until an order is placed. Buyers can filter search by distance and sort by nearest. Every logged-in user must have a phone number and an area.

## User stories
- As a **buyer**, I see "📍 Baneshwor · 4 km" on every book and collection card, so I can judge whether pickup is practical.
- As a **buyer choosing self-pickup**, I see the seller's area and km at checkout, and a warning if it is far, before I commit.
- As a **buyer**, I can limit search results to within 3/5/10 km and sort them nearest first.
- As a **guest**, I'm asked once for my area so I see distances, and I can skip.
- As a **logged-in user**, I must give my phone number and area before using the app. It's one short sheet.
- As a **seller**, I set my area once in my profile, and all my listings show it. If I move, I change it once and every listing updates.
- As a **seller**, I must also give a street address before listing, because pickup buyers receive it after ordering.

## Decisions (from the interview)
| # | Decision |
|---|---|
| D1 | The area is stored only on the user (`users.pickup_area`) and read through the existing seller join. No copy on books or collections. |
| D2 | Distance = haversine × 1.3 road factor, rounded to whole km. |
| D3 | The area list is a backend constant served by `GET /api/areas`. The frontend fetches it once (`staleTime: Infinity`). |
| D4 | ~40 areas grouped by city (Appendix A). |
| D5 | The buyer reference point is the profile area for logged-in users, or a guest area in localStorage (`bookpasal_guest_area`). |
| D6 | Pre-launch: no legacy data. Seeds get areas. No backfill. |
| D7 | The Area picker replaces the City dropdown. The backend derives `default_city` (and `default_district = "Bagmati"`) from the area. |
| D8 | Card format: MapPin + "Baneshwor · 4 km". Same area shows "Nearby", under 1 km shows "<1 km", and with no buyer area only the name shows. |
| D9 | Checkout self-pickup shows "Baneshwor · ~11 km from you". Over **8 km** it shows a non-blocking warning. The exact address is still revealed only after the order. |
| D10 | Guests get a first-visit area prompt (bottom sheet, "Skip for now", shown once). |
| D11 | Logged-in users missing a phone number or area get a **required onboarding sheet** that can't be dismissed, on every page. The only way out is "Log out". |
| D12 | The onboarding sheet asks for phone + area only. Listing also requires `default_address_line1`, entered inline on the sell page. |
| D13 | Sort and filter are in scope: a "Distance" section in FilterModal (Any / 3 / 5 / 10 km chips + "Nearest first" toggle) applied via `/api/books/search` (general) **and** `/api/education/books` (academic mode). |
| D14 | The cart stores a `sellerArea` snapshot per item for display. Checkout re-reads the live area from the book/collection detail query before showing km and the warning. |
| D15 | A distance filter alone (near + maxKm) counts as a valid search; the existing "query required" 400 must not fire. |

## Behaviours (Given / When / Then)

### Areas API
- **B1** Given the server is running, when a client calls `GET /api/areas` (no auth), then it gets 200 with `data: [{ slug, name, city, lat, lng }]` for every area in Appendix A, sorted by city, then name.

### Storing an area
- **B2** Given a logged-in user, when they `PUT /api/users/:id` with `pickup_area: "jawalakhel"`, then it's saved, `default_city` becomes `"Lalitpur"` and `default_district` becomes `"Bagmati"`, and `GET /api/users/me` returns `pickup_area: "jawalakhel"`.
- **B3** Given an unknown slug (`"pokhara"`), when the user saves it, then the response is 400 with a validation message and nothing changes.
- **B4** Given a user sends both `pickup_area` and a contradicting `default_city`, then the city is derived from the area (the area wins).

### Showing the seller area
- **B5** Given seller Amit has `pickup_area = baneshwor`, when anyone fetches any listing endpoint (book detail, collection detail, search, home, related, seller-more, collection books, education lists, wishlist, seller listings), then each book/collection item includes `seller_area: "baneshwor"` (or `null` if the seller has none).
- **B6** Given Amit changes his area to `koteshwor`, when any of his listings is fetched again, then `seller_area` is `koteshwor` without any listing being updated.
- **B7** The book detail and collection detail pages show "📍 Baneshwor" near the seller info, and with a buyer area also " · 3 km".
- **B8** Every `BookCard` (home, search, related, seller-more, collection, education, wishlist) shows the real seller area and distance. The hard-coded "Patan"/"Kathmandu"/"Bhaktapur" props are removed. With no `seller_area`, the location line is hidden.

### Distance formatting (pure function)
- **B9** `formatDistance(from, to)`: the same slug gives "Nearby"; a computed distance under 1 km gives "<1 km"; otherwise `Math.round(km)` + " km"; if either slug is missing or unknown it returns `null`.
- **B10** `approxKm(a, b) = haversine(a, b) × 1.3`. Patan → Baneshwor is between 2 and 5. Patan → Budhanilkantha is above 8.

### Buyer area
- **B11** `useMyArea()` returns the logged-in user's `pickup_area`. For a guest it returns the localStorage `bookpasal_guest_area`, and otherwise `null`.
- **B12** Given a guest on their first visit, with no `bookpasal_guest_area` and no `bookpasal_area_prompt_seen`, then a bottom sheet asks "Where are you?" with the grouped area list. Choosing an area saves it and closes the sheet, and cards now show km. "Skip for now" sets `bookpasal_area_prompt_seen` and the sheet does not show again.

### Required profile (logged in)
- **B13** Given a logged-in user whose profile lacks `phone` or `pickup_area`, when any page loads, then a required sheet asks for phone (10 digits, must start with 9) and area. It has no close button, no backdrop dismiss and no Escape. "Save" calls the profile update, closes the sheet and refreshes the user query. "Log out" is available. A guest area in localStorage pre-fills the area.
- **B14** Given a buyer without phone or area, when they `POST /api/orders` (create order group), then 422 with the message "Please add your phone number and area to your profile before ordering." and no order is created.
- **B15** Given a seller with phone + area but no `default_address_line1`, when they create a book or collection, then 422 (the existing `INCOMPLETE_PROFILE` message, reworded to mention the street address). With phone + area + street, listing succeeds.
- **B16** Given a seller on `/sell/general` or `/sell/academic` without a street address, then instead of the old banner they see an inline "Pickup street address" field (min 5 chars) with "Save". After saving, the submit button is enabled. The text explains it's shared with buyers only after they order.
- **B17** The profile edit form shows a grouped **Area** select (optgroups per city) in place of City. The District select is removed and set on the backend. The read-only profile shows "Area: Jawalakhel, Lalitpur".

### Cart and checkout
- **B18** Adding to the cart (book detail, collection detail, wishlist) stores `sellerArea` on the item. The cart row shows "📍 Area · N km" under "by seller". Older items without `sellerArea` show nothing extra.
- **B19** At checkout with self-pickup, the "Pickup Location" row shows "Baneshwor · ~3 km from you" (live area from the item's book/collection query) instead of "Revealed after placing order", with the sub-text "Exact address shared after you order".
- **B20** Given the distance is more than 8 km, then a warning InfoBanner shows: "This seller is about 14 km away. Delivery may be easier." The order can still be placed.

### Search sort/filter
- **B21** `GET /api/books/search?near=patan&maxKm=5` returns only books and collections whose seller area is within 5 approx-km of Patan. Sellers with no area are excluded when `maxKm` is set.
- **B22** `GET /api/books/search?near=patan&sort=nearest` orders books (and collections) by approx distance ascending. Sellers with no area come last, and ties are broken by the existing order.
- **B23** `near` must be a known slug, `maxKm` an integer from 1 to 50, and `sort` one of `nearest`. Invalid values give 400. `maxKm` or `sort=nearest` without `near` gives 400.
- **B21a** The same `near` / `maxKm` / `sort` params work on `GET /api/education/books` (academic books + collections) with identical semantics.
- **B24** FilterModal shows a "Distance" section with chips Any / 3 km / 5 km / 10 km and a "Nearest first" toggle. With no buyer area, it's disabled and shows a "Set your area" link (guests: reopens the area prompt; logged-in users always have one). Applying it sends `near`, `maxKm` and `sort` through the existing search query, and the active-filter state counts it.

## Data model changes
One migration in `bookpasal_backend/migrations/`: `YYYYMMDDHHMMSS_add_pickup_area_to_users.js`
- `users.pickup_area varchar(50) NULL`, plus an index on `pickup_area` (used by search filter/sort).
- `down` drops the column.
- No changes to books or collections.
Seeds `seeds/dev/01_seed_initial_data.js`: amit → `baneshwor`, priya → `budhanilkantha` (also set city to Kathmandu, address "Budhanilkantha, Kathmandu"), raj → `patan`, neha → `bhaktapur-durbar-square`.

## API contracts
- `GET /api/areas` → `200 { success, message, data: Area[] }` with `Area = { slug, name, city, lat, lng }`. Public, with `Cache-Control: public, max-age=86400`.
- `PUT /api/users/:id`: accepts `pickup_area` (Joi `valid(...AREA_SLUGS)`). The service sets `default_city` and `default_district` from it.
- `GET /api/users/me`: adds `pickup_area`.
- All listing payloads add `seller_area: string | null`. Wishlist items use `book_seller_area` / `collection_seller_area`, following that model's prefix convention.
- `POST /api/orders` (create group): 422 if the buyer lacks phone or `pickup_area`.
- `POST /api/books`, `POST /api/collections` (+ other `assertProfileComplete` callers): require phone + `pickup_area` + `default_address_line1`.
- `GET /api/books/search` and `GET /api/education/books`: new optional query params `near` (area slug), `maxKm` (1–50, needs near), `sort=nearest` (needs near).

## UI behaviour (480×1050 mobile)
- Areas query loading: location lines render nothing, with no spinner or layout jump. On error: still nothing (the area is not critical).
- Card line: `MapPin` 12px + text `text-[11px] text-muted line-clamp-1`, below the price.
- Required sheet: bottom sheet, full width, above BottomNav (z-index higher than BottomNav and the PWA banner), touch targets ≥44px, numeric keyboard for phone (`inputMode="numeric"`).
- Guest prompt: same sheet component, dismissible.
- Grouped area select: native `<select>` with `<optgroup>` per city (works well on mobile, no new dependency).
- Checkout warning uses the existing `InfoBanner` variant `warning` (or `error` if no warning variant exists).
- Low bandwidth: the areas list is ~3 KB and fetched once per session. Distance is computed on the client, with no per-item requests.

## Permissions
- `GET /api/areas`: public. Search params: public.
- Only the user can set their own `pickup_area` (the existing `/users/:id` ownership check).
- The exact address and phone stay hidden until an order is placed (unchanged).

## Edge cases
- The seller has no area: no location line, excluded from `maxKm` filters, last in nearest sort.
- The viewer is the seller (own listing): still shows "Nearby".
- A slug was removed from the constant later: `findArea` and `formatDistance` return `null`, so no location line is shown (never the raw slug).
- A guest logs in and their profile already has an area: the profile wins and the localStorage guest area is ignored (and left alone).
- A multi-seller cart: self-pickup is already disabled (only one seller), so the checkout distance only applies to a single seller.
- Cart items added before this ticket: no `sellerArea`, so no line in the cart. Checkout still uses the live query.
- A phone with a "+977" prefix is accepted by the backend. The sheet asks for 10 digits starting with 9.

## Out of scope
- Areas outside Kathmandu Valley (Pokhara etc.).
- Real road routing, maps and GPS.
- A "Near you" home carousel and home-section sorting.
- Admin editing of areas.
- Changing delivery address/city logic at checkout beyond the default prefill.

## Test seams
- **Backend**: supertest against `src/app.js` with the real `bookpasal_test` DB, seeded via `knex.seed.run()` (pattern: `tests/integration/createAcademicBook.test.js`, JWT signed with `AUTH_SECRET`). New files go in `tests/integration/*.test.js`. Pure helpers (`src/utils/areaDistance.js`) get unit tests in `tests/unit/areaDistance.test.js`.
- **Frontend**: Vitest + React Testing Library in `tests/`. Pure helpers in `lib/areas.ts` → `tests/lib/areas.test.ts`. Components (`SellerAreaLabel`, `AreaSelect`, `RequiredProfileSheet`, `GuestAreaPrompt`, `BookCard`, FilterModal distance section, checkout pickup block) are rendered with a `QueryClientProvider` wrapper. Network is stubbed at `@/lib/api-client` (`vi.mock`), and `next-auth/react` `useSession` is mocked. There's no DB on the frontend.
- **Browser**: `node .claude/scripts/mobile-shot.mjs <url> <out.png>` at 480×1050 with backend seeded. Logged-in pages: dev Credentials login (`raj@bookpasal.test` buyer in Patan, `amit@bookpasal.test` seller in Baneshwor) via claude-in-chrome or `BP_COOKIE`.

## Manual test checklist
1. As a guest, open `/`: the area prompt appears. Pick "Patan" and the cards show "📍 Baneshwor · 3 km" etc.
2. Reload: no prompt. Clear localStorage and choose "Skip for now": cards show the name only, and FilterModal Distance is disabled with "Set your area".
3. Log in as a user with no phone or area (temporarily null them in the local DB): the required sheet appears on `/`, `/wishlist` and `/book/:id`, and can't be closed. Save and it disappears.
4. Profile edit: the Area select is grouped by city. Change to Koteshwor, and the seller's listings show Koteshwor at once.
5. As raj (Patan), open a Priya (Budhanilkantha) book, add it to the cart (the cart shows area + km), go to checkout, choose self-pickup: the ~14 km warning shows, and the order can still be placed.
6. Search with "Within 5 km" + "Nearest first": only nearby sellers, nearest first.
7. As a seller with no street address, `/sell/general` shows the inline street field. Save it and submit is enabled.
8. Everything at 480×1050 with all 5 BottomNav items visible.

## Autonomy contract
The build agent may decide alone (log each in decisions.md):
- Exact coordinates per area (±300 m), and adding or removing up to 5 areas from Appendix A if one is clearly missing or redundant.
- Component/file names beyond those listed, small copy tweaks, Tailwind classes, icon choice.
- How the backend threads `seller_area` into each query (select alias), and the CASE/whereIn SQL shape.
- Whether to extract a shared bottom-sheet component, if the codebase has none.
- Rewording `INCOMPLETE_PROFILE` and the new order-guard message.
- Test fixture shape.

The real blockers (stop and write questions.md): (1) a required behaviour here contradicts existing code in a way that would break another feature; (2) the test DB or migrations cannot run locally; (3) a new dependency seems required; (4) the same failure persists after 3 different fixes; (5) anything that would touch a non-local environment or real secrets.

## Appendix A: Areas (slug, name, city, lat, lng: approximate)
Kathmandu: baneshwor Baneshwor 27.6915 85.3420 · koteshwor Koteshwor 27.6789 85.3494 · sinamangal Sinamangal 27.6970 85.3550 · maitighar Maitighar 27.6940 85.3220 · putalisadak Putalisadak 27.7050 85.3220 · new-road New Road 27.7040 85.3100 · thamel Thamel 27.7154 85.3123 · naxal Naxal 27.7160 85.3270 · lazimpat Lazimpat 27.7230 85.3210 · maharajgunj Maharajgunj 27.7380 85.3330 · budhanilkantha Budhanilkantha 27.7650 85.3650 · tokha Tokha 27.7690 85.3240 · gongabu Gongabu 27.7350 85.3140 · balaju Balaju 27.7310 85.3000 · swayambhu Swayambhu 27.7149 85.2904 · kalanki Kalanki 27.6930 85.2810 · kirtipur Kirtipur 27.6787 85.2775 · gaushala Gaushala 27.7070 85.3440 · chabahil Chabahil 27.7170 85.3460 · boudha Boudha 27.7215 85.3620 · jorpati Jorpati 27.7240 85.3780 · kapan Kapan 27.7380 85.3600
Lalitpur: patan Patan 27.6730 85.3250 · pulchowk Pulchowk 27.6780 85.3170 · jawalakhel Jawalakhel 27.6720 85.3140 · kupondole Kupondole 27.6860 85.3170 · lagankhel Lagankhel 27.6670 85.3230 · ekantakuna Ekantakuna 27.6660 85.3070 · satdobato Satdobato 27.6590 85.3240 · gwarko Gwarko 27.6670 85.3330 · imadol Imadol 27.6620 85.3420 · bhaisepati Bhaisepati 27.6500 85.3010 · godawari Godawari 27.5960 85.3790
Bhaktapur: bhaktapur-durbar-square Bhaktapur Durbar Square 27.6720 85.4280 · suryabinayak Suryabinayak 27.6620 85.4300 · sallaghari Sallaghari 27.6730 85.4130 · thimi Thimi 27.6800 85.3870 · lokanthali Lokanthali 27.6740 85.3600
