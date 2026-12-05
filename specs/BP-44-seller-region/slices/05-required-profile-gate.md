# Slice 05: Required phone + area for every logged-in user

## Goal / behaviour
B13, B14. A required sheet (it can't be dismissed) appears on every page for logged-in users who are missing a phone number or area, and the backend refuses orders from such users.

## Files
### bookpasal_backend
- MODIFY `src/utils/profileGuard.js`: add `assertRequiredProfile(user)` (phone + pickup_area) → `AppError(ERROR_MESSAGES.PROFILE_REQUIRED, 422)`.
- MODIFY `src/constants/errorMessages.js`: `PROFILE_REQUIRED: "Please add your phone number and area to your profile before ordering."`
- MODIFY `src/services/orderService.js` `createOrderGroup`: load the buyer (phone, pickup_area) and assert before any insert.
- NEW `tests/integration/requiredProfile.test.js`

### bookpasal_frontend
- MODIFY `server/services/user.helpers.ts`: add `hasRequiredProfile(user)` (phone && pickup_area).
- NEW `components/RequiredProfileSheet.tsx`: uses `components/ui/modal.tsx` with a no-op `onClose` (so the backdrop does nothing), no close button, and Escape ignored. Fields: phone (`inputMode="numeric"`, regex `^9\d{9}$`) and `AreaSelect`. Save → the existing update-profile mutation (`server/mutations/updateProfile.ts`) → invalidate `queryKeys.users.profile()`. A "Log out" text button calls `signOut`. The z-index must sit above BottomNav and the PWA/push banners.
- MODIFY `app/layout.tsx` (inside `<Providers>`): mount `<RequiredProfileSheet />`. It renders only when a session exists, the user query has loaded, and `!hasRequiredProfile`.
- MODIFY `constants/regex.ts`: `NEPAL_MOBILE_REGEX = /^9\d{9}$/`.
- NEW `tests/components/RequiredProfileSheet.test.tsx`

## First failing test
`bookpasal_backend/tests/integration/requiredProfile.test.js`, test `POST /api/orders is rejected with 422 when the buyer has no pickup_area`: set raj's `pickup_area` to null in the test DB, POST a valid self_pickup order for an Amit book, expect 422 with `message` containing "area", and the `order_groups` count unchanged. Restore it in afterEach.

## Further behaviours
1. Buyer with no phone → 422.
2. Buyer with phone + area → the order is created (existing happy path still 201).
3. FE: the sheet renders when the session user lacks `pickup_area`, and doesn't render when complete or when there's no session.
4. FE: clicking the backdrop or pressing Escape leaves the sheet open, and there's no close button.
5. FE: phone "12345" shows a validation error and Save isn't called. A valid phone + area calls the mutation with `{ phone, pickup_area }`.

## Commands
Backend (in `bookpasal_backend`): slice test `npx vitest run <file>` · full `npm test` · lint `npm run lint` · format `npm run format:check`
Frontend (in `bookpasal_frontend`): slice test `npx vitest run <file>` · full `npm test` · lint `npm run lint` · typecheck `npx tsc --noEmit` · build `npm run build`
(Untouched repo in a slice: skip its commands.) Pre-existing lint failures = baseline, log in progress.md, do not fix.

## Browser check (480×1050)
1. In the local dev DB set raj's `pickup_area = NULL` (`psql` on the local DB only), and log in as raj.
2. `/`: the sheet is visible above BottomNav. Tap the backdrop and it stays.
3. Screenshot `evidence/slice-05-required-sheet.png`. Fill in Patan and save, the sheet disappears, then screenshot `evidence/slice-05-after-save.png`.

## Done
Gates green. The existing order tests still pass (the seeded buyers have phone + area).

## Risks
The sheet must not flash for complete users while the user query loads, so render only after `isSuccess`.
