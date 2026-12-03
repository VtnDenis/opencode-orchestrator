# installs the opencode orchestrator + coder agents into ~/.config/opencode/agents
$ErrorActionPreference = "Stop"
$base = "https://raw.githubusercontent.com/VtnDenis/opencode-orchestrator/main"
$dir = Join-Path $env:USERPROFILE ".config\opencode\agents"
New-Item -ItemType Directory -Force -Path $dir | Out-Null
foreach ($f in @("orchestrator", "coder")) {
  Invoke-WebRequest "$base/agents/$f.md" -OutFile (Join-Path $dir "$f.md")
}
Write-Host "Installed in $dir"
Write-Host "In opencode: Tab to switch to the orchestrator agent."
