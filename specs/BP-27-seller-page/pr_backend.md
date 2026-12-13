## Summary
Adds the backend for the public seller page: a no-login endpoint returning a seller's public profile and trust stats, and an opt-in filter that hides books inside locked collections from a seller's book list.

## Slices & Changes
- **Slice 01 - Public seller profile**: `GET /api/users/:id/public` returns only id, full_name, username, profile_image_url, pickup_area and created_at. Returns 404 `USER_NOT_FOUND` for unknown, soft-deleted or inactive users and 400 `INVALID_USER_ID` for a non-UUID id.
- **Slice 02 - Trust stats**: the same endpoint returns `stats` (books sold, customers, wishlist saves, active listings). Books sold and customers count delivered orders only.
- **Slice 03 - Catalog filter**: `GET /api/books/seller/:sellerId?exclude_locked=true` hides books in locked collections. Default behaviour is unchanged.

## Verification
- Tests: `npm test` -> 80 passed, 2 failed (baseline: `lint` and `format:check` cases, eslint/prettier not installed in this environment)
- New integration tests: `sellerPublicProfile.test.js` and `sellerBooksExcludeLocked.test.js`, each written red first
- Lint/prettier of the new files could not be run locally; please run `npm install && npm test`.

## How to Test
1. Start the backend with seed data.
2. `curl http://localhost:<port>/api/users/<seller-uuid>/public` without a token. Expect `{ user, stats }` with only the six public fields.
3. Request an unknown UUID (expect 404) and `/api/users/abc/public` (expect 400).
4. `GET /api/books/seller/<id>?exclude_locked=true` omits books in locked collections; without the flag they remain.

## Decisions & Trade-offs
- Books sold counts books: a collection order item adds the number of books linked to that collection. Unlinked books are an accepted imprecision.
- `exclude_locked` is opt-in because Profile > My Listings uses the same endpoint.
- No bio, rating or dispute metrics (no data source); no migration.

Refs Rashik977/bookpasal-tracker#27

🤖 Generated with [Claude Code](https://claude.com/claude-code)
