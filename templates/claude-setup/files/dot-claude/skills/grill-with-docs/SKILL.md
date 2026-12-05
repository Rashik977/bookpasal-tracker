---
name: grill-with-docs
description: The grill-me interview, which also records domain terms and hard-to-reverse decisions in bookpasal-tracker/docs (GLOSSARY.md and ADRs) as it goes. Use when the user says "grill with docs"; bp-start uses this approach.
disable-model-invocation: true
---
# grill-with-docs

Run the `grill-me` interview (read `.claude/skills/grill-me/SKILL.md`), and also maintain the domain docs while you go (see `docs/agents/domain.md`):

- Read `bookpasal-tracker/docs/GLOSSARY.md` and `bookpasal-tracker/docs/adr/` first, and use their vocabulary in your questions.
- **New or sharpened term** (e.g. "Collection", "Academic book", "Listing condition"): add or edit its GLOSSARY.md entry right away. One-line definition, plus any rule that goes with it (NPR, +977 phone formats, conditions, roles).
- **Hard-to-reverse decision** (data model, auth, payments, third-party service, URL structure): write `bookpasal-tracker/docs/adr/NNNN-<slug>.md` with Context / Decision / Consequences / Alternatives considered, numbered after the highest existing ADR.
- **Contradicts an existing ADR**: say so at once and ask whether to supersede it. Never override it silently.
- At the end, list which docs you created or changed.
