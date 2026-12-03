#!/usr/bin/env sh
# installs the opencode orchestrator + coder agents into ~/.config/opencode/agents
set -eu
base="https://raw.githubusercontent.com/VtnDenis/opencode-orchestrator/main"
dir="${XDG_CONFIG_HOME:-$HOME/.config}/opencode/agents"
mkdir -p "$dir"
for f in orchestrator coder; do
  curl -fsSL "$base/agents/$f.md" -o "$dir/$f.md"
done
printf 'Installed in %s\n' "$dir"
printf "In opencode: Tab to switch to the orchestrator agent.\n"
