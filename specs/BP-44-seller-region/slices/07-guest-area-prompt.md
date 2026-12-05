# Slice 07: Guest first-visit area prompt (localStorage)

## Goal / behaviour
B11 (guest part), B12, and the guest prefill in B13. Frontend only.

## Files (bookpasal_frontend)
- NEW `lib/guestArea.ts`: `GUEST_AREA_KEY = "bookpasal_guest_area"`, `PROMPT_SEEN_KEY = "bookpasal_area_prompt_seen"`, and SSR-safe get/set helpers.
- MODIFY `hooks/useMyArea.ts`: with no session, return the guest area. Expose `setGuestArea` and re-render subscribers (a small React context in `context/GuestAreaContext.tsx`, provided in `context/Providers.tsx`, or a `useSyncExternalStore` over localStorage, whichever is smaller).
- NEW `components/GuestAreaPrompt.tsx`: uses `components/ui/modal.tsx` with the title "Where are you?" and the sub-text "We'll show how far each book is. Only you see this." plus `AreaSelect`, "Show distances" (primary) and "Skip for now" (sets PROMPT_SEEN). It opens only for guests when neither key is set, or when opened explicitly (an `openGuestAreaPrompt()` from the context, used in slice 09).
- MODIFY `app/layout.tsx`: mount `<GuestAreaPrompt />`.
- MODIFY `components/RequiredProfileSheet.tsx`: prefill the area from the guest area.
- NEW `tests/components/GuestAreaPrompt.test.tsx`

## First failing test
`tests/components/GuestAreaPrompt.test.tsx`, test `shows on first visit for a guest and saves the chosen area`: `useSession` mocked as unauthenticated and localStorage empty → "Where are you?" is visible. Select "patan" and click "Show distances" → `localStorage.getItem("bookpasal_guest_area") === "patan"` and the dialog is gone.

## Further behaviours
1. "Skip for now" sets PROMPT_SEEN, and on remount the prompt is not shown.
2. With a guest area already set it's not shown. For a logged-in user it's never shown.
3. `useMyArea` returns the guest area for a guest, and `SellerAreaLabel` then shows km.
4. `RequiredProfileSheet` pre-selects the guest area.

## Commands
Backend (in `bookpasal_backend`): slice test `npx vitest run <file>` · full `npm test` · lint `npm run lint` · format `npm run format:check`
Frontend (in `bookpasal_frontend`): slice test `npx vitest run <file>` · full `npm test` · lint `npm run lint` · typecheck `npx tsc --noEmit` · build `npm run build`
(Untouched repo in a slice: skip its commands.) Pre-existing lint failures = baseline, log in progress.md, do not fix.

## Browser check (480×1050, guest, fresh profile/localStorage)
1. Open `/`: the prompt shows. Screenshot `evidence/slice-07-guest-prompt.png`.
2. Pick Patan: the cards now show km. Screenshot `evidence/slice-07-guest-km.png` (the script starts a fresh browser, so a second capture may need claude-in-chrome or a localStorage pre-set via the script, which you may extend in the tracker repo only).

## Done
Gates green.

## Risks
The guest prompt and the PWA install / push banners could stack: make sure only the prompt is interactive on top, and note it in decisions.md if the banners need delaying.
