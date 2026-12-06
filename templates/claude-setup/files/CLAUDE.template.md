@AGENTS.md

# Claude Code specifics

- Always launch `claude` from this workspace folder (the one holding `bookpasal_backend`, `bookpasal_frontend` and `bookpasal-tracker`), not from inside a repo, so all three repos, `.claude/skills` and these rules load.
- Phases run in separate contexts: `/bp-start` (Opus) → `/clear` → `/bp-build` (Sonnet is fine; builds at most 4 slices, then `/clear` and run `/bp-build` again until it says "Built") → `/clear` → `/bp-finish`. State lives in the spec folder, not in the chat.
- Ask the user questions with the `AskUserQuestion` tool: recommended option first, each with a one-line consequence.
- Run dev servers with Bash `run_in_background`, never with `&`, and stop them when done.
- Windows: Claude Code runs Bash through Git Bash, so use forward slashes and the same commands as on Linux/macOS. Use `node` scripts or bash, never PowerShell-only syntax, in skills.
- Fresh-context review = the `bp-reviewer` subagent (`.claude/agents/bp-reviewer.md`), run in parallel per repo and per axis.
- To inspect a screenshot, open the PNG with the Read tool and actually look at it.
- Don't spawn subagents for routine work. Only bp-start (optional Explore), bp-finish and bp-review use them.
