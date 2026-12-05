# Install the BookPasal Claude Code setup into the workspace root (PowerShell).
# Run FROM the workspace root (the folder holding bookpasal_backend,
# bookpasal_frontend and bookpasal-tracker):
#   powershell -ExecutionPolicy Bypass -File bookpasal-tracker/templates/claude-setup/install.ps1
# Safe to re-run: backs up anything it would overwrite and never touches .claude/settings.json.
$ErrorActionPreference = "Stop"

$Src = "bookpasal-tracker/templates/claude-setup"
foreach ($d in @("bookpasal_backend", "bookpasal_frontend", "bookpasal-tracker", $Src)) {
  if (-not (Test-Path $d -PathType Container)) { throw "Run this from the workspace root ($d not found in $(Get-Location))" }
}

$Backup = ".claude-setup-backup-" + (Get-Date -Format "yyyyMMdd-HHmmss")
foreach ($p in @("CLAUDE.md", "AGENTS.md", ".claude/skills", ".claude/agents", ".claude/scripts", ".claude/skills-archive")) {
  if (Test-Path $p) {
    $dest = Join-Path $Backup $p
    New-Item -ItemType Directory -Force -Path (Split-Path $dest) | Out-Null
    Copy-Item -Recurse -Force $p $dest
  }
}
if (Test-Path $Backup) { Write-Host "Backed up existing files to $Backup/" }

New-Item -ItemType Directory -Force -Path ".claude", "docs/agents" | Out-Null
foreach ($p in @(".claude/skills", ".claude/agents", ".claude/scripts", ".claude/skills-archive")) {
  if (Test-Path $p) { Remove-Item -Recurse -Force $p }
}
$F = "$Src/files"
Copy-Item -Force "$F/CLAUDE.template.md" "CLAUDE.md"
Copy-Item -Force "$F/AGENTS.template.md" "AGENTS.md"
foreach ($d in @("skills", "agents", "scripts", "skills-archive")) {
  Copy-Item -Recurse -Force "$F/dot-claude/$d" ".claude/$d"
}
Copy-Item -Force "$F/dot-claude/settings.proposed.json" ".claude/"
Copy-Item -Force "$F/docs/agents/*.md" "docs/agents/"
Copy-Item -Force "$F/docs/pull_request_template.md" "docs/"
Write-Host "Installed CLAUDE.md, AGENTS.md, .claude/{skills,agents,scripts}, docs/agents, docs/pull_request_template.md"

if (Test-Path ".claude/settings.json") {
  Write-Host "NOTE: .claude/settings.json already exists. Left it alone; compare with .claude/settings.proposed.json."
} else {
  Write-Host "NEXT: review .claude/settings.proposed.json, then rename it to .claude/settings.json to enable it."
}

Write-Host "`n== Checks =="
if (Get-Command claude -ErrorAction SilentlyContinue) { Write-Host "  [ok]   claude CLI found" } else { Write-Host "  [todo] install Claude Code: https://claude.com/claude-code" }
if (Get-Command bash -ErrorAction SilentlyContinue) { Write-Host "  [ok]   bash found (Git Bash; Claude Code and my-tickets.sh need it)" } else { Write-Host "  [todo] install Git for Windows (Git Bash)" }
try { $nodeMajor = [int](node -p "process.versions.node.split('.')[0]") } catch { $nodeMajor = 0 }
if ($nodeMajor -ge 22) { Write-Host "  [ok]   node $nodeMajor (>=22 needed by mobile-shot.mjs)" } else { Write-Host "  [todo] Node >= 22 needed (have: $nodeMajor)" }
gh project list --owner Rashik977 *> $null
if ($LASTEXITCODE -eq 0) { Write-Host "  [ok]   gh logged in with project scope" } else { Write-Host "  [todo] run: gh auth login   then: gh auth refresh -s project" }

Write-Host "`nSkills installed:"
Get-ChildItem ".claude/skills" -Directory | ForEach-Object { Write-Host "  /$($_.Name)" }
Write-Host "`nDone. Start a NEW session from this folder:  claude   then type  /bp-start"
