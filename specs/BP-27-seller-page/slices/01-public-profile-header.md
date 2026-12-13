# Slice 01: Public seller profile header (tracer bullet)

## Goal and behaviour
A guest opens `/seller/<id>` and sees the seller's avatar or initials, name, @username, area and "Joined <Month YYYY>". Unknown, deleted or inactive ids show "Seller not found". Covers spec B1, B2, B7 (header part only, no tiles), B8.

## Layers
BE route + controller + service + model · FE endpoint + service + query hook + type + page · tests both sides.

## Files
**bookpasal_backend**
- `src/routes/userRoutes.js`: add `router.get("/:id/public", userController.getPublicProfile)` (public, no auth) after `/me`.
- `src/controllers/userController.js`: `getPublicProfile` (400 if `!isValidUUID(id)`, else call service, `responseHandler.success(res, 200, SUCCESS_MESSAGES.USER_FETCHED, data)`); export it.
- `src/services/userService.js`: `getPublicProfile(id)` → throws `AppError(ERROR_MESSAGES.USER_NOT_FOUND, 404)` when missing; returns `{ user, stats: {} }` (stats filled in slice 02; return `{}` or omit for now).
- `src/models/userModal.js`: `getPublicById(id)`: `where({ id, is_active: true }).whereNull("deleted_at")`, select ONLY id, full_name, username, profile_image_url, pickup_area, created_at.
- `tests/integration/sellerPublicProfile.test.js` (new).

**bookpasal_frontend**
- `server/endpoints/endpoints.ts`: `users.publicProfile: "/api/users/:id/public"`.
- `types/users.ts`: `PublicSellerProfile { user: {id; full_name|null; username|null; profile_image_url|null; pickup_area?|null; created_at}; stats?: SellerStats }`.
- `server/services/user.service.ts`: `fetchPublicSellerProfile(id)` using `buildUrl` + `parseResponse` (no auth header; match `fetchBooksByUserId` style).
- `server/queries/queryKeys.ts`: `users.publicProfile: (id) => ["users", "public", id] as const`.
- `server/queries/fetchUser.ts`: `useFetchPublicSellerProfile(id)` (`enabled: !!id`, `retry` false on 404 is fine).
- `app/seller/[id]/page.tsx` (new, "use client"): header, loading skeleton, not-found and error states. May extract `app/seller/[id]/_components/SellerHeader.tsx`.
- `tests/components/SellerPage.test.tsx` (new).

## First failing test
`tests/integration/sellerPublicProfile.test.js` → `it("GET /api/users/:id/public returns only public fields")`: insert an active user with email, phone, address and pickup_area `baneshwor`; `GET /api/users/<id>/public` → expect 200, `body.data.user` equals `{id, full_name, username, profile_image_url, pickup_area, created_at}` and has no `email`, `phone`, `default_address_line1`, `google_id`, `qr_image_url`, `is_verified`. Fails with 404 (route missing).

## Further behaviours to TDD, in order
1. BE: unknown UUID → 404 with message "User not found".
2. BE: soft-deleted user (`deleted_at` set) → 404; `is_active = false` → 404.
3. BE: `GET /api/users/not-a-uuid/public` → 400.
4. BE: `/api/users/me` still needs auth (no regression from route ordering): no token → 401.
5. FE: renders name, `@username`, area name (mock `fetchAreas`), and "Joined" with month+year for a mocked profile.
6. FE: no username → no "@" line; no full_name → shows username; neither → "BookPasal seller".
7. FE: service rejects with 404 → "Seller not found" text and a link to "/".
8. FE: loading shows a skeleton (role/testid), not the name.

## Commands
- BE (from `bookpasal_backend`): `npx vitest run tests/integration/sellerPublicProfile.test.js`; full: `npm test`, `npm run lint`, `npm run format:check`.
- FE (from `bookpasal_frontend`): `npx vitest run tests/components/SellerPage.test.tsx`; `npx tsc --noEmit`; full: `npm test`, `npm run lint`, `npm run format:check`, `npm run build`.

## Browser check (480×1050, seed data, no login)
1. Start BE dev (seeded dev DB) and FE dev with `run_in_background`.
2. `node .claude/scripts/mobile-shot.mjs http://localhost:3000/seller/11111111-1111-4111-8111-111111111101 bookpasal-tracker/specs/BP-27-seller-page/evidence/01-seller-header.png` (Amit, a seed seller; wait 4–6 s).
3. Visible: Amit's name, @username, "Baneshwor", "Joined …", BottomNav with all 5 items.
4. Same for `/seller/00000000-0000-4000-8000-000000000000` → `evidence/01-not-found.png` showing "Seller not found".

## Done criteria
All tests above pass; FE typecheck passes; both screenshots saved and inspected; one commit per repo: `BP-27 slice 1: public seller profile header`.

## Risks
- `userRoutes` has `PUT/DELETE /:id`; GET `/:id/public` doesn't clash, but make sure `/me` stays first.
- The `en-NP` locale may format differently in Node test env; assert on the year and a month name regex, not an exact string.
- Seed UUID for Amit is `...101` per `sellerArea.test.js`; check against `seeds/dev/01_seed_initial_data.js` before the screenshot.
