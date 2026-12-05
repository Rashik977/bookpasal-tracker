#!/usr/bin/env bash
# Copy the workspace's live Claude Code setup INTO the shared template, so the
# other developer gets your skill/rule changes on their next pull + install.
# Run from the workspace root after editing skills, CLAUDE.md or AGENTS.md:
#   bash bookpasal-tracker/scripts/sync-claude-setup.sh
# Then commit in bookpasal-tracker. (The reverse direction is install.sh.)
# Template files use names Claude Code does not auto-load (dot-claude/,
# *.template.md) so the tracker does not show duplicate skills/rules.
set -euo pipefail

F="bookpasal-tracker/templates/claude-setup/files"
[ -d "$F" ] && [ -d .claude/skills ] || { echo "ERROR: run from the workspace root" >&2; exit 1; }

rm -rf "$F/dot-claude/skills" "$F/dot-claude/agents" "$F/dot-claude/scripts" "$F/dot-claude/skills-archive"
mkdir -p "$F/dot-claude" "$F/docs/agents"
cp CLAUDE.md "$F/CLAUDE.template.md"
cp AGENTS.md "$F/AGENTS.template.md"
cp -r .claude/skills .claude/agents .claude/scripts "$F/dot-claude/"
[ -d .claude/skills-archive ] && cp -r .claude/skills-archive "$F/dot-claude/"
# Prefer the active settings if this machine has enabled them.
if [ -f .claude/settings.json ]; then cp .claude/settings.json "$F/dot-claude/settings.proposed.json"
elif [ -f .claude/settings.proposed.json ]; then cp .claude/settings.proposed.json "$F/dot-claude/"; fi
cp docs/agents/*.md "$F/docs/agents/"
cp docs/pull_request_template.md "$F/docs/"

echo "Template updated. Review and commit:"
git -C bookpasal-tracker status --short templates/claude-setup
