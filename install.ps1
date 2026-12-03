# installe les agents opencode orchestrator + coder dans ~/.config/opencode/agents
$ErrorActionPreference = "Stop"
$base = "https://raw.githubusercontent.com/VtnDenis/opencode-orchestrator/main"
$dir = Join-Path $env:USERPROFILE ".config\opencode\agents"
New-Item -ItemType Directory -Force -Path $dir | Out-Null
foreach ($f in @("orchestrator", "coder")) {
  Invoke-WebRequest "$base/agents/$f.md" -OutFile (Join-Path $dir "$f.me")
}
Write-Host "Installe dans $dir"
Write-Host "Dans opencode : Tab pour passer sur 'orchestrator'."
