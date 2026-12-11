# installs the opencode main + orchestrator + coder agents into ~/.config/opencode/agents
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
$tmp = @{}
try {
  # download all three files first: a failed download leaves installed agents untouched
  foreach ($f in @("main", "orchestrator", "coder")) {
    $tmp[$f] = Join-Path ([IO.Path]::GetTempPath()) ("opencode-agent-$f-" + [guid]::NewGuid().ToString("N") + ".md")
    # stdout is redirected to the file as raw bytes, so the UTF-8 body is written untouched
    $p = Start-Process gh -ArgumentList "api $repo/agents/$f.md -H ""Accept: application/vnd.github.raw""" -RedirectStandardOutput $tmp[$f] -NoNewWindow -Wait -PassThru
    if ($p.ExitCode -ne 0) { throw "Download failed for agents/$f.md (gh exited $($p.ExitCode)); nothing was installed, check gh auth status" }
    $bytes = [IO.File]::ReadAllBytes($tmp[$f])
    if ($bytes.Length -lt 3 -or $bytes[0] -ne 45 -or $bytes[1] -ne 45 -or $bytes[2] -ne 45) {
      throw "Invalid download for agents/$f.md (empty or missing frontmatter); nothing was installed"
    }
  }
  New-Item -ItemType Directory -Force -Path $dir | Out-Null
  foreach ($f in @("main", "orchestrator", "coder")) {
    $target = Join-Path $dir "$f.md"
    if (Test-Path $target) {
      if ((Get-FileHash $target).Hash -eq (Get-FileHash $tmp[$f]).Hash) { continue }
      Copy-Item $target "$target.bak" -Force
    }
    Copy-Item $tmp[$f] $target -Force
    Write-Host "Installed $target"
  }
} finally {
  foreach ($f in @("main", "orchestrator", "coder")) {
    if ($tmp[$f] -and (Test-Path $tmp[$f])) { Remove-Item $tmp[$f] -Force }
  }
}
Write-Host "Installed in $dir"
Write-Host "In opencode: main is the primary agent, orchestrator runs as its subagent."
