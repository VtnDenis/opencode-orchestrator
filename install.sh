#!/usr/bin/env sh
# installs the opencode main + orchestrator + coder agents into ~/.config/opencode/agents
set -eu
repo="repos/VtnDenis/opencode-orchestrator/contents"
command -v gh >/dev/null 2>&1 || { printf 'GitHub CLI (gh) is required. Install it from https://cli.github.com then run: gh auth login\n' >&2; exit 1; }
gh auth status >/dev/null 2>&1 || { printf 'Not authenticated with GitHub. Run: gh auth login\n' >&2; exit 1; }
dir="${XDG_CONFIG_HOME:-$HOME/.config}/opencode/agents"
tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpdir"' EXIT
# download all three files first: a failed download leaves installed agents untouched
for f in main orchestrator coder; do
  if ! gh api "$repo/agents/$f.md" -H "Accept: application/vnd.github.raw" > "$tmpdir/$f.md"; then
    printf 'Download failed for agents/%s.md; nothing was installed, check gh auth status\n' "$f" >&2
    exit 1
  fi
  if [ ! -s "$tmpdir/$f.md" ] || [ "$(head -c 3 "$tmpdir/$f.md")" != "---" ]; then
    printf 'Invalid download for agents/%s.md (empty or missing frontmatter); nothing was installed\n' "$f" >&2
    exit 1
  fi
done
mkdir -p "$dir"
for f in main orchestrator coder; do
  target="$dir/$f.md"
  if [ -f "$target" ] && cmp -s "$tmpdir/$f.md" "$target"; then
    continue
  fi
  if [ -f "$target" ]; then
    cp "$target" "$target.bak"
  fi
  cp "$tmpdir/$f.md" "$target"
  printf 'Installed %s\n' "$target"
done
printf 'Installed in %s\n' "$dir"
printf "In opencode: main is the primary agent, orchestrator runs as its subagent.\n"
