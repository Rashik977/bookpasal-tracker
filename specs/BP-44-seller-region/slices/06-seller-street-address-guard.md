# Slice 06: Listing requires phone + area + street, with an inline street field on sell pages

## Goal / behaviour
B15, B16. Sellers need a street address (revealed after a pickup order) before listing, and enter it inline on the sell page instead of being sent to the profile.

## Files
### bookpasal_backend
- MODIFY `src/utils/profileGuard.js` `assertProfileComplete`: phone + pickup_area + default_address_line1 (drop the `default_city` check, since it's derived).
- MODIFY `src/constants/errorMessages.js` `INCOMPLETE_PROFILE`: mention the phone, area and pickup street address.
- NEW `tests/integration/listingGuard.test.js`

### bookpasal_frontend
- MODIFY `server/services/user.helpers.ts` `isProfileComplete` → phone && pickup_area && default_address_line1 (rename it to `canList` only if that's trivial. Otherwise keep the name and add a doc comment).
- NEW `app/sell/components/PickupStreetAddressForm.tsx`: a single input (min 5, max 255) + Save → the update-profile mutation with `{ default_address_line1 }`. Explainer: "Shared with the buyer only after they place a pickup order."
- MODIFY `app/sell/general/page.tsx`, `app/sell/academic/page.tsx`, `app/sell/page.tsx`: when the user has the required profile but no street, render `PickupStreetAddressForm` in place of `IncompleteProfileBanner`.
- MODIFY `components/common/IncompleteProfileBanner.tsx` copy if it's still used (profile header).
- NEW `tests/components/PickupStreetAddressForm.test.tsx`

## First failing test
`bookpasal_backend/tests/integration/listingGuard.test.js`, test `POST /api/books returns 422 when seller has phone and area but no street address`: null Amit's `default_address_line1`, POST a valid book → 422. Restore it after.

## Further behaviours
1. A seller with no `pickup_area` → 422 on `POST /api/books` and `POST /api/collections`.
2. Phone + area + street → 201 (the existing createAcademicBook test stays green).
3. FE: the form validates the minimum length and calls the mutation with `default_address_line1`.
4. FE: `/sell/general` with a user missing a street renders the form, and the submit button is disabled until it's saved.

## Commands
Backend (in `bookpasal_backend`): slice test `npx vitest run <file>` · full `npm test` · lint `npm run lint` · format `npm run format:check`
Frontend (in `bookpasal_frontend`): slice test `npx vitest run <file>` · full `npm test` · lint `npm run lint` · typecheck `npx tsc --noEmit` · build `npm run build`
(Untouched repo in a slice: skip its commands.) Pre-existing lint failures = baseline, log in progress.md, do not fix.

## Browser check (480×1050, login as amit)
1. Null Amit's `default_address_line1` in the local dev DB, then open `/sell/general`: the inline street field is visible and submit is disabled. Screenshot `evidence/slice-06-sell-street.png`.
2. Save "Baneshwor-10, near Everest Bank": the field disappears and the form is usable. Screenshot `evidence/slice-06-sell-ready.png`.

## Done
Gates green.

## Risks
`IncompleteProfileBanner` callers: in practice the required sheet (slice 05) covers a missing phone or area, so the sell page only needs the street case.
