@AGENTS.md

# Claude Code specifics

- Always launch `claude` from this folder (`~/Projects/bookpasal`), not from inside a repo, so all three repos, `.claude/skills` and these rules load.
- Phases run in separate contexts: `/bp-start` (Opus) → `/clear` → `/bp-build` (Sonnet is fine) → `/clear` → `/bp-finish`. State lives in the spec folder, not in the chat.
- Ask the user questions with the `AskUserQuestion` tool: recommended option first, each with a one-line consequence.
- Run dev servers with Bash `run_in_background`, never with `&`, and stop them when done.
- Fresh-context review = the `bp-reviewer` subagent (`.claude/agents/bp-reviewer.md`), run in parallel per repo and per axis.
- To inspect a screenshot, open the PNG with the Read tool and actually look at it.
- Don't spawn subagents for routine work. Only bp-start (optional Explore), bp-finish and bp-review use them.
