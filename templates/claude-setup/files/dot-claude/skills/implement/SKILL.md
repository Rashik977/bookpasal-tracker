---
name: implement
description: Implement a small piece of work (a chore or quick fix) outside the full bp-start/bp-build flow, test-first. For real tickets use bp-start → bp-build → bp-finish instead.
disable-model-invocation: true
---
# implement

1. If the user gives a ticket reference, fetch it (`gh issue view <n> --repo Rashik977/bookpasal-tracker`) and state its title. If it's ambiguous, ask.
2. Branch from the up-to-date base in each touched repo (`dev` backend, `develop` frontend) as `bp-<n>-<slug>`, or `chore-<slug>` with no ticket.
3. Follow the `tdd` skill: one failing test, minimal code, repeat. Run single test files often and typecheck regularly.
4. Finish by running the full test, lint, typecheck and build in each touched repo (commands in `bp-build`), plus a 480x1050 browser check for UI changes.
5. Commit with `git -C <repo>`, then run `/bp-review`. Create PRs the same way as `bp-finish` steps 3–5 (never merge).
