# BookPasal on Claude Code: setup and workflow

This replaces the Antigravity setup (`templates/agent-setup/`, `PRASHANT_AGENT_PROMPT.md`). The workflow is the same (`bp-start` → `bp-build` → `bp-finish`, vertical slices, strict TDD, mobile evidence, the agent opens the PRs and never merges), with the skills adapted to Claude Code. Rashik and Prashant run the **identical** setup from `templates/claude-setup/`.

---

## 0. Quickest path: let Claude Code set it up (Rashik, Windows 11)

1. Install the prerequisites in the table in section 1 (Git for Windows, Node ≥ 22, gh, Claude Code, Chrome or Edge, Docker Desktop).
2. Open **Windows Terminal** in your workspace folder (the one holding `bookpasal_backend`, `bookpasal_frontend` and `bookpasal-tracker`) and run `claude`.
3. Paste this prompt:

```text
Set up this workspace with the shared BookPasal Claude Code setup. This is a one-time setup task: do not start any ticket.

1. Run: git -C bookpasal-tracker pull
2. Read bookpasal-tracker/docs/CLAUDE_CODE_SETUP.md in full.
3. Run the installer with bash (Git Bash): bash bookpasal-tracker/templates/claude-setup/install.sh
   If bash is unavailable, use: powershell -ExecutionPolicy Bypass -File bookpasal-tracker/templates/claude-setup/install.ps1
4. Check that the [todo] lines in the installer output are fixed. If gh lacks the project scope, tell me to run: ! gh auth refresh -s project
5. Verify:
   - bash bookpasal-tracker/scripts/my-tickets.sh prints my tickets
   - node .claude/scripts/mobile-shot.mjs https://example.com <scratch-folder>/shot.png 2000 prints "page viewport 480x1050". Open the PNG and confirm it is 480 wide
   - CLAUDE.md, AGENTS.md, .claude/skills/bp-start/SKILL.md and .claude/agents/bp-reviewer.md exist
6. Do NOT create or edit .claude/settings.json yourself. Show me .claude/settings.proposed.json with a 3-line summary, and I will rename it if I agree.
7. Report a short pass/fail table for each step, then tell me to restart claude so the skills load.
```

4. Review `.claude/settings.proposed.json`, then run `mv .claude/settings.proposed.json .claude/settings.json` (this works in PowerShell and Git Bash).
5. Quit Claude Code (`/exit`), start `claude` again in the same folder, type `/`, and check that `/bp-start` is listed.

Or skip the agent and run the commands in section 1 yourself. The result is the same.

---

## 1. One-time setup (about 5 minutes)

### Prerequisites
| Tool | Check | Install |
|---|---|---|
| Claude Code | `claude --version` | https://claude.com/claude-code (log in with `claude`, then `/login`) |
| Git Bash (Windows only) | `bash --version` | Git for Windows. Claude Code and `my-tickets.sh` use it |
| Node ≥ 22 | `node -v` | needed by the screenshot script (built-in WebSocket) |
| GitHub CLI with project scope | `gh project list --owner Rashik977` | `gh auth login`, then `gh auth refresh -s project` |
| Chrome / Chromium / Edge | — | any of them. If it's in an unusual place, set `BP_CHROME` to its path |
| Docker or local PostgreSQL | `docker ps` | for the `bookpasal_test` database (`npm run db:up` in the backend) |

### Install
Open a terminal **in the workspace folder** (the one that contains `bookpasal_backend`, `bookpasal_frontend` and `bookpasal-tracker`):

**Git Bash / macOS / Linux**
```bash
git -C bookpasal-tracker pull
bash bookpasal-tracker/templates/claude-setup/install.sh
```

**PowerShell**
```powershell
git -C bookpasal-tracker pull
powershell -ExecutionPolicy Bypass -File bookpasal-tracker/templates/claude-setup/install.ps1
```

The installer:
- copies `CLAUDE.md`, `AGENTS.md`, `.claude/skills`, `.claude/agents`, `.claude/scripts` and `docs/agents` + `docs/pull_request_template.md` into the workspace root
- backs up anything it would overwrite to `.claude-setup-backup-<time>/`
- never touches an existing `.claude/settings.json`
- prints checks for claude, node, gh scope and postgres

Your old `.agents/` folder (Antigravity) is left alone. Once you've switched you can delete it, or keep it as a fallback.

### Enable the permission rules (recommended)
Read `.claude/settings.proposed.json`. If you agree, rename it:
```bash
mv .claude/settings.proposed.json .claude/settings.json   # same command in Git Bash and PowerShell
```
It lets routine commands run without a prompt (git status/diff/add/commit, npm test/lint/build, `gh issue view`, `gh pr view`, the ticket and screenshot scripts). It **asks** before any push or `gh pr create`, and **blocks** reading `.env` files, force pushes, pushes to main/dev/develop, and `gh pr merge`. Claude doesn't write this file itself, on purpose: you decide what it may do.

### First run
```bash
claude          # ALWAYS start from the workspace folder, never inside a repo
```
Type `/` and you should see `/bp-start`, `/bp-build`, `/bp-finish`, `/bp-review` and more. Skills load when a session starts, so restart `claude` after installing or updating.

---

## 2. Daily workflow

| Step | Type | Model | What happens |
|---|---|---|---|
| 1 | `/model opus`, then `/bp-start` (or `/bp-start 42`) | Opus | Top 5 tickets → you pick → it explores both repos → interviews you (tap-to-answer questions, recommended answer first) → spec.md + slices → you approve |
| 2 | `/clear`, `/model sonnet`, then `/bp-build` | Sonnet | Autonomous TDD slice by slice, 480x1050 screenshots, one commit per slice. **Stops after 4 slices**: `/clear` and run `/bp-build` again until it says "Built". Fast per-slice checks, full gate once per batch. Asks only on the 5 real blockers |
| 3 | `/clear`, then `/bp-finish` | either | 4 parallel fresh-context reviewers (per repo × standards/spec) → fixes test-first → asks once to push tracker evidence → pushes branches → opens PRs → checks the PRs → handoff.md |
| 4 | — | you | Review and merge the PRs on GitHub, manual test from handoff.md, move the board card |

Why `/clear` between phases: all state lives in `bookpasal-tracker/specs/BP-<n>-<slug>/` (spec, slices, progress.md), so a fresh context is cheaper and stays sharper. If a session gets interrupted, just run `/bp-build` again: it resumes from progress.md.

### Other skills
| Skill | Use |
|---|---|
| `/bp-review` | Review any branch at any time (two axes, report only) |
| `/implement` | Small chore or fix outside the full flow, still TDD + PR |
| `/diagnosing-bugs` | Hard bug: build a feedback loop first, then fix |
| `/tdd` | TDD rules (the build uses it automatically) |
| `/grill-me`, `/grill-with-docs` | Stress-test an idea by interview (`-with-docs` also updates GLOSSARY/ADRs) |
| built-in `/code-review`, `/security-review` | Claude Code's own reviewers. Fine for a second opinion |

### Claude Code basics
- `Shift+Tab` cycles permission modes (normal / accept edits / plan). `Esc` interrupts, `Esc Esc` rewinds.
- `/compact` shrinks a long session, `/clear` starts fresh, `/model` and `/effort` switch model and thinking depth.
- `! <command>` runs a shell command yourself (e.g. `! gh auth refresh -s project`).
- You can also type plainly: "start the next ticket", "build it", "finish it".

### Mobile screenshots
`node .claude/scripts/mobile-shot.mjs <url> <out.png> [wait_ms]` gives a true **480x1050** mobile viewport and prints the page viewport so you can verify it. Old `chrome --headless --window-size=480,1050` screenshots were laid out at **500px** and cropped (headless Chrome's minimum width), which clipped the right edge of the BottomNav. Pages behind login use the `claude-in-chrome` skill, or set `BP_COOKIE=name=value`.

---

## Windows 11 notes
- **Git for Windows is required.** Claude Code on Windows runs every Bash command through Git Bash, so all skills use the same bash commands on every OS. If Claude Code can't find Git Bash, set `CLAUDE_CODE_GIT_BASH_PATH` to `C:\Program Files\Git\bin\bash.exe`.
- **Line endings:** the tracker has a `.gitattributes` that keeps `.sh`, `.mjs`, `.md` and `.json` files as LF, so `bash script.sh` doesn't fail with `$'\r': command not found`. Files that arrive with or after the `.gitattributes` commit (including the installer and `my-tickets.sh`) are checked out as LF automatically. If you still hit that error on some script, strip the CRs from it with `sed -i 's/\r$//' <script>.sh` in Git Bash.
- **Screenshots:** `mobile-shot.mjs` finds Chrome or Edge in their standard install folders. Otherwise set `BP_CHROME`, e.g. `setx BP_CHROME "C:\Path\To\chrome.exe"`, then open a new terminal.
- **Ticket list:** `my-tickets.sh` works in Git Bash. `my-tickets.ps1` still works as a fallback.
- **Docker Desktop** must be running before `npm run db:up` (backend tests need the `bookpasal_test` Postgres).
- Use **Windows Terminal**, not the old `cmd` window, for proper colours and key handling (`Shift+Tab`, `Esc Esc`).

## 3. Changing the setup (keep both machines identical)
The template in this repo is the single source of truth. After editing a skill, `CLAUDE.md` or `AGENTS.md` in your workspace:
```bash
bash bookpasal-tracker/scripts/sync-claude-setup.sh     # workspace → template
git -C bookpasal-tracker add templates/claude-setup docs/CLAUDE_CODE_SETUP.md
git -C bookpasal-tracker commit -m "Claude setup: <what changed>"
git -C bookpasal-tracker push origin main
```
The other developer then runs the **Install** commands again (`git pull` + `install.sh`) and restarts `claude`.

In the template, the files are stored as `files/dot-claude/` and `files/*.template.md` on purpose. If they were named `.claude/` and `CLAUDE.md`, Claude Code would load them a second time from inside the tracker and show duplicate skills and rules. The installer restores the real names.

## What changed from the Antigravity version
- Skills live in `.claude/skills/` (Claude Code's location). `code-review` was renamed to `bp-review` to avoid clashing with the built-in `/code-review`.
- `bp-finish` reviews through a custom read-only subagent (`.claude/agents/bp-reviewer.md`) in parallel, and no longer uses `gh pr create --attach`, which doesn't exist.
- `bp-start` uses the bash ticket script and tap-to-answer questions, and writes the agreed **test seams** into spec.md so `bp-build` never has to stop and ask.
- `tdd`, `grill-me`, `grill-with-docs` and `implement` no longer point to skills that aren't installed. `tdd` now says never mock the DB.
- `ask-matt`, `setup-matt-pocock-skills`, `to-spec` and `to-tickets` moved to `.claude/skills-archive/` (bp-start covers them).
- AGENTS.md works for whoever runs the session (Rashik or Prashant). The Gemini-specific wording is gone.
