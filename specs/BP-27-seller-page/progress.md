# BP-27 progress

status: built, awaiting bp-finish

Branches (to create in bp-build): `bp-27-seller-page` in bookpasal_backend (from `dev`) and bookpasal_frontend (from `develop`).

| # | Slice | Repos | Status |
|---|-------|-------|--------|
| 01 | Public seller profile header (tracer) | BE + FE | done |
| 02 | Trust stats tiles | BE + FE | done |
| 03 | Catalog tabs (Books / Collections, exclude locked) | BE + FE | done |
| 04 | "Sold by" card on book and collection pages | FE | done |
| 05 | Share button and own-page "Edit profile" | FE | done |

## Baseline (2026-12-13)
- `npm --prefix bookpasal_backend test` -> 64 passed, 2 failed (pipeline lint + format:check: `eslint`/`prettier` binaries not installed in bookpasal_backend/node_modules). Pre-existing, env.
- `npm --prefix bookpasal_frontend test` -> 51 passed, 2 failed (tests/lint.test.ts, pipeline format:check: `prettier` not installed in FE node_modules). Pre-existing, env.
- tsc/build baseline not run separately yet (run in batch gate).

## Slice 01 (done)
- BE `npx vitest run tests/integration/sellerPublicProfile.test.js` -> 6 passed (red first: 3 failed on missing route).
- FE `npx vitest run tests/components/SellerPage.test.tsx` -> 5 passed (red first: page missing); `npx tsc --noEmit` -> clean.
- Browser 480x1050: evidence/01-seller-header.png, evidence/01-not-found.png (inspected; 5 nav items visible, Profile label partly covered by a floating dev widget bottom-right, not part of this change).
- Servers: FE dev on :3000 was already running (user's, pid 8258, NOT mine, leave running). BE dev started by me (background task b8y2hvrs3).
- Commits: BE 187562f, FE fc46433.

## Slice 02 (done)
- BE sellerPublicProfile.test.js -> 13 passed (red first: 7 failed, stats empty). FE SellerPage.test.tsx -> 6 passed (red first); tsc clean.
- Browser: evidence/02-stats.png (1 sold, 1 customer, 0 saves, 15 active). Dev DB got one delivered order via local script /tmp/claude-1000/s/283324254450/scratchpad/seed-delivered.mjs (uncommitted; `node ... clean` removes it).
- Commits: BE/FE "BP-27 slice 2: seller trust stats".

## Slice 03 (done)
- BE sellerBooksExcludeLocked.test.js -> 3 passed (red first: locked book returned). FE SellerPage.test.tsx -> 10 passed (red first); BookCard.test.tsx green; tsc clean.
- Browser: evidence/03-books-tab.png, evidence/03-collections-tab.png (Collections click done with a scratchpad copy of mobile-shot adding a BP_CLICK step: /tmp/claude-1000/s/283324254450/scratchpad/shot-click.mjs). Locked "Self-Help Bundle" shows under Collections. One book cover (Science & Technology Class 10) is a dead seed image URL: pre-existing data, not this change.
- Deviation: SellerBook type lives in types/index.ts (not types/books.ts); added seller_area/is_liked there. BookCard uses `!w-full` (as education page does) to fill the 2-col grid.
- Commits: BE/FE "BP-27 slice 3: seller catalog tabs".

## Slice 04 (done)
- FE SellerCard.test.tsx 4 passed (red first: component missing); `npx vitest run tests/components` -> 55 passed; tsc clean.
- Browser: evidence/04-book-sold-by.png, 04-collection-sold-by.png, 04-clickthrough-seller.png (clicking the card on /book/3333...301 lands on /seller/1111...101).
- Deviation/decision: shared `components/common/SellerAvatar.tsx` uses a plain <img> (no-referrer) like the profile page, because Google avatar hosts aren't in next/image remotePatterns; slice-1 header switched to it. Removed the plain "Seller: username" text on the collection page header (card replaces it).
- Commit: FE 15b45b9 (BE untouched in this slice).

## Batch 1 gate (slices 1-4)
- `npm --prefix bookpasal_backend test` -> 80 passed, 2 failed (same baseline: lint + format:check, binaries missing).
- `npm --prefix bookpasal_frontend test` -> 65 passed, 2 failed (same baseline: ESLint test + format:check; eslint-config-prettier/prettier not installed).
- `(cd bookpasal_frontend && npx tsc --noEmit)` -> clean. `npm --prefix bookpasal_frontend run build` -> success (/seller/[id] listed).
- Could NOT run eslint/prettier here (packages missing); husky pre-commit also did not visibly format. Lint/format of the new files is unverified: run `npm install` + `npm test` on a machine with dev deps (bp-finish).
- BE dev server (mine) stopped. FE dev server on :3000 was pre-existing (user's), left running.

Batch 1 done: slices 1-4. Next: slice 5.

## Slice 05 (done)
- FE SellerActions.test.tsx 4 passed (red first: component missing); SellerPage.test.tsx 10 passed (added next-auth/react mock); tsc clean.
- Browser 480x1050: evidence/05-share-guest.png (Share visible, no Edit profile, 5 nav items, real data). Own-page "Edit profile" NOT browser-checked (no local login available); covered by RTL test only.
- Deviation: new component `app/seller/[id]/_components/SellerActions.tsx`. Share error other than AbortError shows toast.error; no clipboard API shows the URL in the toast (per slice risks).
- Commit: FE 0c2d3fa (BE untouched).

## Batch 2 gate (slice 5; BE untouched since batch 1 gate)
- `npm --prefix bookpasal_frontend test` -> 69 passed, 2 failed (same baseline: ESLint test + format:check, binaries missing).
- `(cd bookpasal_frontend && npx tsc --noEmit)` -> clean. `npm --prefix bookpasal_frontend run build` -> success.
- Lint/prettier of new files still unverified here (packages missing): run `npm install` + `npm test` in bp-finish.
- BE dev server I started was stopped; FE :3000 is the user's, left running.

## bp-finish review (2026-12-13)
4 bp-reviewer runs (BE/FE x standards/spec). No blockers.
Fixed (FE, test-first, commit 1bbdedb): catalog Books/Collections tabs showed "No books/collections" on request failure -> now "Couldn't load ..." + Retry; clipboard writeText rejection was unhandled and could not show feedback -> try/catch with error toast.
Dropped:
- "Joined" format: already identical to ProfileHeader (month long).
- stats tiles guard: BE always returns stats (slice 2); optional type is only for older payloads.
- BE 7 sequential stats queries / index suggestion: not a correctness issue, no perf evidence; left as is.
- BE collection books_sold double count / soft-deleted collection lock edge: spec-accepted imprecision, rare.
- Route order vs /me: no clash (different segment count), covered by test.
- Positional args, test-order dependence, skeleton for tiles, SellerAvatar empty name: nits, safe today.
- Prettier line length: prettier not installed here; unverifiable. Reviewers could not run it either.
Gate after fixes: FE `npm test` 72 passed, 2 failed (baseline lint/format:check, binaries missing); tsc clean; build OK. BE untouched since its batch gate.
