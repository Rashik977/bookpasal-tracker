#!/usr/bin/env bash
# Install the BookPasal Claude Code setup into the workspace root.
# Run FROM the workspace root (the folder holding bookpasal_backend,
# bookpasal_frontend and bookpasal-tracker):
#   bash bookpasal-tracker/templates/claude-setup/install.sh
# Works in Git Bash (Windows), macOS and Linux. Safe to re-run: it backs up
# anything it would overwrite and never touches .claude/settings.json.
set -euo pipefail

SRC="bookpasal-tracker/templates/claude-setup"
for d in bookpasal_backend bookpasal_frontend bookpasal-tracker "$SRC"; do
  [ -d "$d" ] || { echo "ERROR: run this from the workspace root ($d not found here: $(pwd))" >&2; exit 1; }
done

stamp="$(date +%Y%m%d-%H%M%S)"
backup=".claude-setup-backup-$stamp"
for p in CLAUDE.md AGENTS.md .claude/skills .claude/agents .claude/scripts .claude/skills-archive; do
  if [ -e "$p" ]; then mkdir -p "$backup/$(dirname "$p")"; cp -r "$p" "$backup/$p"; fi
done
[ -d "$backup" ] && echo "Backed up existing files to $backup/"

mkdir -p .claude docs
rm -rf .claude/skills .claude/agents .claude/scripts .claude/skills-archive
F="$SRC/files"
cp "$F/CLAUDE.template.md" CLAUDE.md
cp "$F/AGENTS.template.md" AGENTS.md
cp -r "$F/dot-claude/skills" "$F/dot-claude/agents" "$F/dot-claude/scripts" "$F/dot-claude/skills-archive" .claude/
cp "$F/dot-claude/settings.proposed.json" .claude/
mkdir -p docs/agents
cp "$F"/docs/agents/*.md docs/agents/
cp "$F/docs/pull_request_template.md" docs/
echo "Installed CLAUDE.md, AGENTS.md, .claude/{skills,agents,scripts}, docs/agents, docs/pull_request_template.md"

if [ -f .claude/settings.json ]; then
  echo "NOTE: .claude/settings.json already exists. Left it alone; compare with .claude/settings.proposed.json."
else
  echo "NEXT: review .claude/settings.proposed.json, then rename it to .claude/settings.json to enable it."
fi

echo
echo "== Checks =="
ok() { echo "  [ok]   $1"; }; bad() { echo "  [todo] $1"; }
command -v claude >/dev/null 2>&1 && ok "claude CLI found" || bad "install Claude Code: https://claude.com/claude-code"
node_major="$(node -p 'process.versions.node.split(".")[0]' 2>/dev/null || echo 0)"
[ "$node_major" -ge 22 ] && ok "node $node_major (>=22 needed by mobile-shot.mjs)" || bad "Node >= 22 needed (have: $node_major)"
if gh project list --owner Rashik977 >/dev/null 2>&1; then ok "gh logged in with project scope"; else bad "run: gh auth login   then: gh auth refresh -s project"; fi
{ command -v psql >/dev/null 2>&1 || command -v docker >/dev/null 2>&1; } && ok "postgres client or docker found" || bad "need docker (npm run db:up) or local PostgreSQL for bookpasal_test"
echo
echo "Skills installed:"; ls .claude/skills | sed 's/^/  \//'
echo
echo "Done. Start a NEW session from this folder:  claude   then type  /bp-start"
