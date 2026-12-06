---
name: bp-build
description: Autonomously implement an approved BookPasal ticket slice by slice with strict TDD and mobile browser verification, asking no questions unless there is a real blocker. Use when the user says "bp-build" or "build it" after bp-start approval.
---
# bp-build

Autonomous phase. Everything was settled in bp-start. Ask no questions except for the five real blockers below, and don't wait for confirmation between slices. Sonnet is fine for this phase.

## Batch rule: at most 4 slices per session
Long contexts drift and hallucinate, so one session builds **at most 4 slices**, then stops. The next `/bp-build` in a fresh context (after `/clear`) resumes from progress.md.
- Count the slices that are not `done`. Take the first 4 of them (or fewer if fewer remain). That is this session's batch.
- After the last slice of the batch is committed and recorded, run the **batch gate** (below), then:
  - slices remain: set `status: building`, add a line `Batch <n> done: slices <a>-<b>. Next: slice <c>.` to progress.md, and tell the user: "Batch done (slices a-b). Run `/clear`, then `/bp-build` to continue with slice c." Stop. Don't start a fifth slice, even if context seems fine.
  - none remain: finish as in "When all slices are done".

## Preconditions
1. Find the ticket folder in `bookpasal-tracker/specs/` whose progress.md says `status: approved`. If there is none, stop and tell the user to run `/bp-start`. If progress.md says `status: building`, you are resuming: continue from the first slice that is not done.
2. For each repo the slices touch: check that `git -C <repo> status --porcelain` is empty (if not, stop and ask; this is uncommitted work belonging to someone else), then run `git -C <repo> fetch origin`, then `git -C <repo> switch -c bp-<n>-<slug> origin/<base>` (base is `dev` for backend, `develop` for frontend). If the branch already exists, switch to it instead.
3. Baseline: **only if progress.md has no `## Baseline` section yet** (a resumed batch must not redo it). Run test, typecheck and build in each touched repo (commands below). Skip a separate `lint` and `format:check` run: `npm test` already runs both in each repo (see "What the gates already cover"). Record each command and its result in progress.md under `## Baseline`. Pre-existing failures are not yours to fix. Set `status: building`.

### Commands
| Repo | Test | Lint | Typecheck | Build |
|---|---|---|---|---|
| bookpasal_backend | `npm --prefix bookpasal_backend test` | `npm --prefix bookpasal_backend run lint` | n/a (plain JS) | n/a |
| bookpasal_frontend | `npm --prefix bookpasal_frontend test` | `npm --prefix bookpasal_frontend run lint` | `(cd bookpasal_frontend && npx tsc --noEmit)` | `npm --prefix bookpasal_frontend run build` |

### What the gates already cover (don't run these twice)
- `npm test` in **both** repos includes `tests/pipeline.test.*` (backend: `npm run lint` + `format:check`) and the frontend also `tests/lint.test.ts` (full ESLint, ~35s). So a green `npm test` means lint (errors) and prettier are already green. Never run `npm run lint` or `format:check` as a separate step.
- The husky **pre-commit** hook runs `lint-staged` (prettier --write + eslint --fix on the staged files) on every commit. Never run prettier or eslint by hand before committing; just commit and, if the hook rewrote files or failed, look at its output.
- The husky **pre-push** hook runs `npm test` again. That is bp-finish's concern, not this phase's (no pushing here).
- Measured costs (this machine): BE test ~70s, FE test ~50s, `tsc --noEmit` ~15s, FE `build` ~65s.

Backend tests need the local Postgres test DB (`bookpasal_test`). If they fail on connection, run `npm --prefix bookpasal_backend run db:up` and `npm --prefix bookpasal_backend run db:test:reset`. Never point tests at a non-`_test` database. Use a single test file while iterating: `npm --prefix <repo> test -- <path>`.

## Loop: for each slice in order
1. **Re-read** spec.md, the slice file and progress.md. Never rely on conversation memory. Mark the slice `in-progress`.
2. **TDD** (follow the `tdd` skill; the seams are the ones in spec.md "Test seams", already agreed, so don't ask): for each behaviour, write ONE failing test through the public interface, run it, and check it fails *for the right reason*. Write the minimum code to pass, run it again, then refactor while green. Move to the next behaviour. Never write all the tests first, and never write production code without a failing test.
3. Run the slice's tests until they pass. While iterating run **only the single test file** (`npm --prefix <repo> test -- <path>`), never the whole suite. Then run the neighbouring test files for code you changed (e.g. the component's other tests) in one command.
4. **Browser check** (UI slices), always at **480x1050 with real seed data**:
   - Start the backend (`npm --prefix bookpasal_backend run dev`) and the frontend (`npm --prefix bookpasal_frontend run dev`) as **background** Bash commands (`run_in_background`), seeding first if the slice needs data. Wait until each answers on its port before continuing. **Keep the servers running across the batch's UI slices** (dev servers hot-reload); stop them once at the end of the batch, not per slice. Slices with no UI change skip this step entirely.
   - Public pages: `node .claude/scripts/mobile-shot.mjs <url> bookpasal-tracker/specs/BP-<n>-<slug>/evidence/slice-NN-<what>.png`. It prints the page viewport, which must read `480x1050`.
   - Logged-in flows (cart, checkout, orders, sell, profile) and multi-step clicks: use the `claude-in-chrome` skill with the window resized to 480x1050, or pass a session cookie with `BP_COOKIE=name=value`.
   - **Look at every screenshot** with the Read tool. All 5 BottomNav items (Home, Wishlist, Sell, Orders, Profile) must be visible, the data must be real, and nothing may be a spinner, skeleton or empty mock. If any of that fails, fix it and capture again.
   - If no browser path works, write that plainly in progress.md and fall back to API-level checks plus manual steps for the user. Never claim a browser check you did not do.
5. **Per-slice check (fast)**, in every touched repo: the slice's test files (step 3) and, for the frontend, `npx tsc --noEmit` (~15s). That is all. The full suite, and the build, run once in the batch gate, not per slice.
6. **Commit** in each touched repo (the pre-commit hook formats and lints the staged files, so don't do it yourself): `git -C <repo> add <files>` (name the files; never `-A`, never `.env` or agent files), then `git -C <repo> commit -m "BP-<n> slice <k>: <behaviour>"` with the Co-Authored-By trailer. Never push in this phase.
7. **Record** in progress.md: slice status, the exact commands and results (one-line summaries such as `npm test -> 48 passed`), evidence paths and deviations. Log every decision you made alone in decisions.md (what, why, alternatives).

Continue straight to the next slice of the batch.

## Batch gate (once, after the batch's last slice is committed)
In EVERY touched repo run, once each: `npm test` (full suite, which includes lint errors and prettier), then frontend `npx tsc --noEmit` and `npm run build` (build only if the batch touched frontend files other than tests). Everything must pass apart from the recorded baseline. If something fails, fix it test-first and add a commit `BP-<n> slice <k>: fix <what>` for the slice that caused it. Record the commands and one-line results in progress.md under `## Batch <n> gate`. Then stop the background servers.
The user is told which slices are covered by the gate. The final batch's gate is the ticket's full verification; bp-finish re-runs it after review fixes.

## Anti-failure rules
- Never claim success without running the command and reading its output.
- Don't run the same failing command more than twice without changing something. If you are going in circles, re-read spec.md and the slice.
- After a long session or a compaction, re-read the three state files and resume from progress.md.
- Don't spawn subagents, don't re-read files you just wrote, and don't re-run a command whose result you already have unless you changed something it depends on.

## Real blockers: the ONLY reasons to stop and ask
1. An irreversible or destructive action (dropping or overwriting data, force push, anything non-local).
2. A missing credential, API key or third-party account.
3. The spec contradicts the real code in a way that changes user-visible behaviour.
4. A test or build still fails after 3 genuinely different fixes.
5. Two consecutive quota/429/overloaded errors: stop at once, no retry loop.

When blocked: write the question in questions.md (one question, your recommended answer, the consequence of each option), mark the slice `blocked`, and ask with `AskUserQuestion`. If later slices don't depend on the blocked one, continue with them.

## When all slices are done (the last batch)
After the batch gate, set progress.md to `status: built, awaiting bp-finish` and tell the user: "Built. Run `/clear`, then `/bp-finish`." Don't push and don't open PRs.
