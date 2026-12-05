# Claude Code setup template

Shared BookPasal Claude Code setup for Rashik and Prashant. Full guide: [`docs/CLAUDE_CODE_SETUP.md`](../../docs/CLAUDE_CODE_SETUP.md).

From the workspace root:
```bash
git -C bookpasal-tracker pull
bash bookpasal-tracker/templates/claude-setup/install.sh        # or install.ps1 in PowerShell
claude                                                         # then /bp-start
```

`files/dot-claude/` → `.claude/` and `files/*.template.md` → `CLAUDE.md` / `AGENTS.md` when installed. They are renamed here so Claude Code doesn't load them twice from inside the tracker. Update this template from a workspace with `bash bookpasal-tracker/scripts/sync-claude-setup.sh`.
