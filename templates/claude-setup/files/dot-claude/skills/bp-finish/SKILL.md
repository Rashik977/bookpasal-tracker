---
name: bp-finish
description: Finish a built BookPasal ticket. Runs a fresh-context review with subagents, fixes real issues test-first, pushes the ticket branches, opens the PRs (never merges) and writes the handoff. Use when the user says "bp-finish" after bp-build.
---
# bp-finish

Find the ticket folder whose progress.md says `status: built, awaiting bp-finish`. If there is none, stop and say which status you found.

## 1. Independent review (fresh context)
For each touched repo, run `git -C <repo> fetch origin` and confirm the diff against `origin/<base>` is non-empty. Then spawn **`bp-reviewer` subagents in parallel, in one message**: one per repo per axis (`standards`, `spec`). Give each one only the repo, the axis and the spec folder path, never your own build notes. That keeps it unbiased.

Triage what comes back:
- Check each finding against the code yourself. Drop false positives and record them with a one-line reason.
- Fix real `blocker` and `should-fix` findings with TDD: a failing test that reproduces the bug first, then the fix. Skip nits unless they are trivial. Don't gold-plate.
- Re-run test, lint, typecheck and build in every touched repo (the commands are in bp-build). Commit the fixes as `BP-<n> review: <what>`.
- Record in progress.md: the findings, what you fixed, what you dropped and why.

## 2. Screenshots for the PR
GitHub can't upload images from `gh`, so the PR embeds raw links to the tracker repo:
`https://raw.githubusercontent.com/Rashik977/bookpasal-tracker/main/specs/BP-<n>-<slug>/evidence/<file>.png`
Those links only work once the evidence is pushed. Commit the spec folder in `bookpasal-tracker` (`git -C bookpasal-tracker add specs/BP-<n>-<slug> && git -C bookpasal-tracker commit ...`), then ask once with `AskUserQuestion`: "Push tracker evidence to Rashik977/bookpasal-tracker main so PR screenshots render?" (Recommended: yes. If no, the PR images show as broken links until someone pushes.) Push only on yes: `git -C bookpasal-tracker push origin main`.

## 3. Pull Requests: you MUST create them
The developers hate opening PRs by hand. For each touched repo:
1. `git -C <repo> push -u origin bp-<n>-<slug>`. Name the remote and the branch; never a bare `git push`, never force.
2. Write the body to `bookpasal-tracker/specs/BP-<n>-<slug>/pr_<backend|frontend>.md`, strictly following `docs/pull_request_template.md`: Summary, Slices & Changes, Mobile Screenshots (raw tracker URLs, 480x1050, backend-only PRs drop the section), Verification (one-line results, no terminal dumps), How to Test, Decisions & Trade-offs, and the last line `Refs Rashik977/bookpasal-tracker#<n>` (never "Closes"). End the body with the Claude Code attribution line. Professional tone, no emojis apart from the attribution.
3. Create the PR:
   - backend: `(cd bookpasal_backend && gh pr create --base dev --head bp-<n>-<slug> --title "[BP-<n>] <ticket title>" --body-file ../bookpasal-tracker/specs/BP-<n>-<slug>/pr_backend.md)`
   - frontend: same with `bookpasal_frontend`, `--base develop` and `pr_frontend.md`
4. **Integrity check**: `(cd <repo> && gh pr view <url> --json commits,additions,deletions,baseRefName)`. The base must be dev/develop and every slice and review commit must be there with non-zero additions. If not, stop, investigate and report. Never call a PR ready when it isn't.
5. Never merge. Rashik or Prashant reviews and merges.

## 4. Handoff
Write `specs/BP-<n>-<slug>/handoff.md`: what was built, per-slice results, a manual test checklist (concrete steps and expected results at 480x1050), the decisions the agent made, risks and anything suspicious, and the PR links. Commit it in `bookpasal-tracker` (push only if the user said yes in step 2). Set progress.md to `status: in review`.

Reply with a short summary and the PR links.
