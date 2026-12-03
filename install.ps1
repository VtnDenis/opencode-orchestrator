# installs the opencode orchestrator + coder agents into ~/.config/opencode/agents
$ErrorActionPreference = "Stop"
if (-not (Get-Command gh -ErrorAction SilentlyContinue)) {
  throw "GitHub CLI (gh) is required. Install it from https://cli.github.com then run: gh auth login"
}
cmd /c "gh auth status >nul 2>&1"
if ($LASTEXITCODE -ne 0) {
  throw "Not authenticated with GitHub. Run: gh auth login"
}
$repo = "repos/VtnDenis/opencode-orchestrator/contents"
$dir = Join-Path $env:USERPROFILE ".config\opencode\agents"
New-Item -ItemType Directory -Force -Path $dir | Out-Null
foreach ($f in @("orchestrator", "coder")) {
  # stdout is redirected to the file as raw bytes, so the UTF-8 body is written untouched
  $p = Start-Process gh -ArgumentList "api $repo/agents/$f.md -H ""Accept: application/vnd.github.raw""" -RedirectStandardOutput (Join-Path $dir "$f.md") -NoNewWindow -Wait -PassThru
  if ($p.ExitCode -ne 0) { throw "Download failed for agents/$f.md (gh exited $($p.ExitCode)); check gh auth status" }
}
Write-Host "Installed in $dir"
Write-Host "In opencode: Tab to switch to the orchestrator agent."
