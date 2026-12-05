---
name: tdd
description: Test-driven development. Use when the user wants to build features or fix bugs test-first, mentions "red-green-refactor", or wants integration tests.
---

# Test-Driven Development

TDD is the red → green loop. This skill is the reference that makes that loop produce tests worth keeping: what a good test is, where tests go, the anti-patterns, and the rules of the loop. Every section applies on every cycle: consult them before and during the loop, not after.

When exploring the codebase, read `GLOSSARY.md` (if it exists) so test names and interface vocabulary match the project's domain language, and respect ADRs in the area you're touching.

## What a good test is

Tests verify behavior through public interfaces, not implementation details. Code can change entirely; tests shouldn't. A good test reads like a specification: "user can checkout with valid cart" tells you exactly what capability exists, and it survives refactors because it doesn't care about internal structure.

See [tests.md](tests.md) for examples and [mocking.md](mocking.md) for mocking guidelines.

## Seams: where tests go

A **seam** is the public boundary you test at: the interface where you observe behavior without reaching inside. Tests live at seams, never against internals.

**Test only at pre-agreed seams.** In BookPasal the seams are agreed during `bp-start` and written in spec.md under "Test seams", so in `bp-build` you use them without asking. Outside that flow (e.g. `/implement`), propose the seams first: a one-line note per seam on what it catches and what it misses.

BookPasal's usual seams:
- **Backend**: HTTP through the Express app with supertest, against the real `bookpasal_test` Postgres (see `bookpasal_backend/tests/integration/`). Never mock the database.
- **Frontend**: React Testing Library on the page or feature component, through what the user sees and clicks (see `bookpasal_frontend/tests/components/`). Mock only the network boundary (the API client), never internal hooks or components.

Prefer the highest seam that gives a fast, deterministic signal. Fewer seams is better.

## Anti-patterns

- **Implementation-coupled**: mocks internal collaborators, tests private methods, or verifies through a side channel (querying the database instead of using the interface). The tell: the test breaks when you refactor but behavior hasn't changed.
- **Tautological**: the assertion recomputes the expected value the way the code does (`expect(add(a, b)).toBe(a + b)`, a snapshot derived by hand the same way, a constant asserted equal to itself), so it passes by construction and can never disagree with the code. Expected values must come from an independent source of truth: a known-good literal, a worked example, the spec.
- **Horizontal slicing**: writing all tests first, then all implementation. Bulk tests verify _imagined_ behavior: you test the _shape_ of things rather than user-facing behavior, the tests go insensitive to real changes, and you commit to test structure before understanding the implementation. Work in **vertical slices** instead: one test → one implementation → repeat, each test a **tracer bullet** that responds to what the last cycle taught you.

## Rules of the loop

- **Red before green.** Write the failing test first, then only enough code to pass it. Don't anticipate future tests or add speculative features.
- **One slice at a time.** One seam, one test, one minimal implementation per cycle.
- **Refactor only while green.** After a test passes, clean up the code you just wrote (names, duplication) and re-run the tests. Don't refactor unrelated code (AGENTS.md). Larger structural clean-ups belong to the review stage (`bp-review`).
- **Confirm red for the right reason.** A test that fails on an import error or a typo hasn't proven anything. Read the failure message before writing code.
