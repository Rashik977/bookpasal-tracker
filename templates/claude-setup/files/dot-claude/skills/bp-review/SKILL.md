---
name: bp-review
description: Two-axis review (Standards and Spec) of a BookPasal branch against its base, run in parallel fresh-context subagents and reported side by side. Use when the user says "bp-review", "review this branch" or "review since X". bp-finish runs the same review automatically.
argument-hint: "[repo] [fixed-point, default origin/dev or origin/develop]"
---
# bp-review

A standalone review you can run any time (mid-build, on a teammate's branch, before bp-finish). It reports only and changes no code unless the user asks.

1. **Pin the target.** Repo is `bookpasal_backend` (base `origin/dev`) or `bookpasal_frontend` (base `origin/develop`), or both if not given. Fixed point = the argument or the base. Check `git -C <repo> rev-parse <fixed-point>` works and that `git -C <repo> diff <fixed-point>...HEAD --stat` is non-empty. Fail here, not inside the subagents.
2. **Find the spec.** Look for a ticket number in the branch name (`bp-<n>-...`) or the commit messages, then `bookpasal-tracker/specs/BP-<n>-*/`. Without one, skip the Spec axis and say "no spec available".
3. **Spawn `bp-reviewer` subagents in parallel (one message)**: per repo, one with `axis: standards` and one with `axis: spec`. Pass repo, base/fixed point and spec folder only.
4. **Report** under `## Standards` and `## Spec`, lightly cleaned and NOT merged or re-ranked. A change can pass one axis and fail the other, and keeping them apart stops one from masking the other. End with one line: findings per axis and the worst finding within each axis.

If the user then asks for fixes: write a failing test that reproduces each bug first, then fix (AGENTS.md).
