---
name: bp-start
description: Start the next BookPasal ticket. Shows the top 5 priority tickets, waits for the developer to pick one, explores both repos, interviews one question at a time, writes spec.md and vertical slices, and gets approval. Use when the user says "bp-start", "next ticket" or "start ticket".
argument-hint: "[issue# to skip the picker]"
---
# bp-start

Interactive phase. The ONLY phase where you ask the developer (Rashik or Prashant, whoever runs this session) questions. Do NOT write production code or create branches in the FE/BE repos.

Best run on Opus (`/model opus`). If the user is not on Opus, mention it once, then continue.

## 1. Select ticket (no pre-work)
If an issue number was passed as an argument (`/bp-start 42`), skip to step 2.
1. Run `bash bookpasal-tracker/scripts/my-tickets.sh` (it defaults to the logged-in `gh` user; pass a login to see someone else's tickets). If it fails with a scope error, tell the user to run `! gh auth refresh -s project` and stop.
2. Show a compact table of the **top 5** tickets by priority: issue #, title, priority, SP, status. State how many tickets are Blocked (count only).
3. Recommend the top one, then **stop and wait** for the user to pick. Before they pick, do NOT read issue details, create folders or explore code.

## 2. Initialize the spec workspace
1. `gh issue view <n> --repo Rashik977/bookpasal-tracker --comments`
2. Create `bookpasal-tracker/specs/BP-<n>-<slug>/` containing `ticket.md` (a copy of the issue), empty `progress.md`, `decisions.md`, `questions.md`, and an `evidence/` folder.

## 3. Explore before asking
Read the relevant code in BOTH `bookpasal_backend` and `bookpasal_frontend`: routes, controllers, services, migrations, pages, components, API client, auth and roles, existing tests. Read `bookpasal-tracker/docs/GLOSSARY.md` and `docs/adr/`.
For a wide search, you may spawn up to two `Explore` subagents in parallel (one per repo) and ask each for file paths and short excerpts only. Never ask a question the code or the ticket already answers.

## 4. Interview (grill-with-docs approach)
- Ask ONE question at a time with the `AskUserQuestion` tool. Put your recommended answer first with "(Recommended)" and give each option a one-line consequence, so the user can answer from a phone.
- Keep going until every branch of the decision tree is settled. Cover what applies: the visible behaviour for each role (buyer, seller, admin, guest), data model and migrations, API contracts and validation, permissions, loading/empty/error states, mobile behaviour (the 480px PWA), edge cases, Nepal context (NPR, +977 phones, addresses, low bandwidth), what is out of scope, how to test each behaviour, and any third-party account or credential needed (flag it now).
- "You decide" means record it as an Autonomy decision.
- When a new domain term or a hard-to-reverse decision comes up, update `bookpasal-tracker/docs/` (GLOSSARY.md or a new ADR) inline.

## 5. Write spec.md (no separate PRD, no GitHub issue)
Sections: Goal; User stories; Behaviours (Given/When/Then, each testable); Data model changes; API contracts; UI behaviour (loading/empty/error, 480px mobile); Permissions; Edge cases; Out of scope; **Test seams** (the public interfaces tests will hit per layer, e.g. supertest against the Express app, React Testing Library on the page component). Agreeing these now is what lets bp-build TDD without asking; Manual test checklist; Autonomy contract (decisions the build agent may take alone, plus the five real blockers in bp-build).

## 6. Slice into vertical slices (local files)
Write `slices/NN-<name>.md`. Rules:
- Each slice is a thin, demonstrable path through every layer it needs for ONE behaviour. Slice 01 is the tracer bullet: the smallest end-to-end path.
- Never slice horizontally (all models, all endpoints, all UI). A migration belongs to the first slice that needs it.
- Order the slices so each builds on the previous working one, and keep each one small enough to finish in one sitting.

Each slice file contains: goal and behaviour; the layers it touches; the EXACT files to create or modify in each repo (found by exploring, not guessed); the FIRST failing test (file path, test name, assertion); the further behaviours to TDD, in order; the test, lint, typecheck and build commands per repo; a Browser check (numbered steps at 480x1050 with seed data: URL, login needed or not, what must be visible); Done criteria; Risks.

Write `progress.md` as an index: the slices with status (pending/in-progress/done/blocked) and the line `status: awaiting approval`.

## 7. Approve
Show a compact table (slice #, behaviour, layers, size) and the Autonomy contract, then ask for approval with `AskUserQuestion`. When approved, set `status: approved` in progress.md and tell the user:

> Approved. Run `/clear`, then optionally `/model sonnet`, then `/bp-build`. Everything bp-build needs is in the spec folder.

Do not start building.
