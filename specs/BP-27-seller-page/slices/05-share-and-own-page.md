# Slice 05: Share button and own-page "Edit profile"

## Goal and behaviour
The seller page has a Share button (Web Share API, or a clipboard copy with a "Link copied" toast as fallback). When the logged-in user views their own page, an "Edit profile" link to `/profile` appears. Covers spec B11, B12. Decisions D11, D12.

## Layers
FE only.

## Files
**bookpasal_frontend**
- `app/seller/[id]/page.tsx` (or `_components/SellerActions.tsx`): Share button (lucide `Share2`), handler: `if (navigator.share) await navigator.share({ title: "<name> on BookPasal", url: window.location.href })` (swallow `AbortError`); else `navigator.clipboard.writeText(url)` then `toast.success("Link copied")` from `sonner` (already a dependency; check where `<Toaster>` is mounted in `app/layout.tsx` or providers).
- Own-page check: `useSession()` from `next-auth/react`; show `Link href="/profile"` "Edit profile" when `session?.user?.dbUserId === id` (confirm the field name in `types/next-auth.d.ts`).
- `tests/components/SellerPage.test.tsx` (or `SellerActions.test.tsx`).

## First failing test
`it("uses navigator.share when available")`: stub `navigator.share = vi.fn().mockResolvedValue(undefined)`, render, click "Share" → called once with `expect.objectContaining({ url: expect.stringContaining("/seller/") })`. Fails: no button.

## Further behaviours to TDD, in order
1. No `navigator.share` → `navigator.clipboard.writeText` called with the URL and `toast.success("Link copied")` (mock `sonner`).
2. Session user id equals the page id → "Edit profile" link with `href="/profile"`.
3. Another user or a guest → no "Edit profile".

## Commands
- FE: `npx vitest run tests/components/SellerPage.test.tsx`; `npx tsc --noEmit`; `npm test`, `npm run lint`, `npm run format:check`, `npm run build`.

## Browser check (480×1050)
1. Guest: `/seller/<amit-id>` → `evidence/05-share-guest.png`: Share button visible, no "Edit profile".
2. If a local login is achievable in this environment, log in as Amit → `evidence/05-own-page.png` showing "Edit profile". If not, record that plainly in progress.md and rely on the RTL test.

## Done criteria
Tests pass, typecheck passes, screenshots inspected, commit `BP-27 slice 5: share seller page and own-page edit link`.

## Risks
- `navigator.clipboard` needs a secure context; localhost is fine. Guard against it being undefined (old WebViews): then show the URL in the toast.
