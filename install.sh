#!/usr/bin/env sh
# installs the opencode orchestrator + coder agents into ~/.config/opencode/agents
set -eu
repo="repos/VtnDenis/opencode-orchestrator/contents"
command -v gh >/dev/null 2>&1 || { printf 'GitHub CLI (gh) is required. Install it from https://cli.github.com then run: gh auth login\n' >&2; exit 1; }
gh auth status >/dev/null 2>&1 || { printf 'Not authenticated with GitHub. Run: gh auth login\n' >&2; exit 1; }
dir="${XDG_CONFIG_HOME:-$HOME/.config}/opencode/agents"
mkdir -p "$dir"
for f in orchestrator coder; do
  gh api "$repo/agents/$f.md" -H "Accept: application/vnd.github.raw" > "$dir/$f.md"
done
printf 'Installed in %s\n' "$dir"
printf "In opencode: Tab to switch to the orchestrator agent.\n"
