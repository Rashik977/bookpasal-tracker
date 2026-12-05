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

# Checks only report; never abort. (PS 5.1 turns native stderr into errors under "Stop".)
$ErrorActionPreference = "Continue"
Write-Host "`n== Checks =="
if (Get-Command claude -ErrorAction SilentlyContinue) { Write-Host "  [ok]   claude CLI found" } else { Write-Host "  [todo] install Claude Code: https://claude.com/claude-code" }
$gitBash = @("$env:ProgramFiles\Git\bin\bash.exe", "${env:ProgramFiles(x86)}\Git\bin\bash.exe", "$env:LOCALAPPDATA\Programs\Git\bin\bash.exe") | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1
if ($gitBash) { Write-Host "  [ok]   Git Bash found: $gitBash (Claude Code runs commands through it)" } else { Write-Host "  [todo] install Git for Windows (Git Bash): https://git-scm.com/download/win" }
$browser = @("$env:ProgramFiles\Google\Chrome\Application\chrome.exe", "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe", "$env:LOCALAPPDATA\Google\Chrome\Application\chrome.exe", "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe", "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe") | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1
if ($env:BP_CHROME -or $browser) { Write-Host "  [ok]   browser for screenshots: $(if ($env:BP_CHROME) { $env:BP_CHROME } else { $browser })" } else { Write-Host "  [todo] install Chrome or Edge, or set BP_CHROME to a Chromium-based browser" }
try { $nodeMajor = [int](node -p "process.versions.node.split('.')[0]") } catch { $nodeMajor = 0 }
if ($nodeMajor -ge 22) { Write-Host "  [ok]   node $nodeMajor (>=22 needed by mobile-shot.mjs)" } else { Write-Host "  [todo] Node >= 22 needed (have: $nodeMajor)" }
$ghOk = $false
try { gh project list --owner Rashik977 2>&1 | Out-Null; $ghOk = ($LASTEXITCODE -eq 0) } catch {}
if ($ghOk) { Write-Host "  [ok]   gh logged in with project scope" } else { Write-Host "  [todo] run: gh auth login   then: gh auth refresh -s project" }
if ((Get-Command docker -ErrorAction SilentlyContinue) -or (Get-Command psql -ErrorAction SilentlyContinue)) { Write-Host "  [ok]   docker or psql found" } else { Write-Host "  [todo] need Docker Desktop (npm run db:up) or local PostgreSQL for bookpasal_test" }

Write-Host "`nSkills installed:"
Get-ChildItem ".claude/skills" -Directory | ForEach-Object { Write-Host "  /$($_.Name)" }
Write-Host "`nDone. Start a NEW session from this folder:  claude   then type  /bp-start"
