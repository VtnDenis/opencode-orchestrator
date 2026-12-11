# opencode-orchestrator

Three ready-to-use [opencode](https://opencode.ai) agents: a main session that only routes, an orchestrator that plans and delegates, and a coder that implements. Neither the main session nor the orchestrator is allowed to edit files.

| Agent | Mode | Model | Effort |
| --- | --- | --- | --- |
| `main` | primary | `opencode-go/deepseek-v4.1-flash` | `max` |
| `orchestrator` | subagent | `opencode-go/deepseek-v4.1-flash` | `max` |
| `coder` | subagent | `opencode-go/deepseek-v4.1-flash` | `max` |

All three run `opencode-go/deepseek-v4.1-flash#max`. The split is about permissions, not cost or model quality: `main` and `orchestrator` have `edit` denied, so every write goes through a `coder` subagent that has full rights. One model, three levels of access.

The agent prompts are written in French; edit the markdown body of each file to change that.

## Requirements

- opencode **2.4.4** (background subagents need >= 2.3.0): `opencode upgrade`
- `"experimental": { "subagent_depth": 2 }` in `opencode.jsonc`: `main` → `orchestrator` → `coder` is three levels, and opencode caps nesting at 1 by default.
- an `opencode-go` provider (Go subscription), or edit the three `model:` lines to your own models.

## Install

Repo is private, requires GitHub CLI authenticated (`gh auth login`).

Windows (PowerShell):

```powershell
gh api repos/VtnDenis/opencode-orchestrator/contents/install.ps1 -H "Accept: application/vnd.github.raw" | Out-String | iex
```

macOS / Linux:

```sh
gh api repos/VtnDenis/opencode-orchestrator/contents/install.sh -H "Accept: application/vnd.github.raw" | sh
```

The installers download all three agents to temporary files first, check every download succeeded and looks like an agent file, and only then touch `agents/`. An existing file whose content differs is saved as `<name>.md.bak` (a previous `.bak` is overwritten, backups do not pile up), then replaced; an identical file is left untouched. If a download fails, no installed file is modified.

Manually: copy `agents/main.md`, `agents/orchestrator.md` and `agents/coder.md` into `${XDG_CONFIG_HOME:-$HOME/.config}/opencode/agents/` (when `XDG_CONFIG_HOME` is unset this is `$HOME/.config/opencode/agents/`; Windows: `%USERPROFILE%\.config\opencode\agents\`). For a project-only install, use `.opencode/agents/` in that project.

## Usage

In opencode press `Tab` to switch to `main`, then describe the task. `main` forwards the brief to an `orchestrator` session and only surfaces what needs a human decision; the orchestrator explores, launches `coder` subagents in the background, and is instructed to inspect their diff and rerun the tests before reporting. `build` stays the default agent.

That check-the-diff / rerun-the-tests loop is a prompt instruction, not a mechanism. It was tested end to end with a single `coder`, not with a parallel fan-out, so treat a multi-coder run report with the same skepticism as any other model claim.

## Guardrails

- `orchestrator`: `edit` denied on every resource, so all writes go through a subagent.
- Shell, read, grep, webfetch and subagent stay allowed: the edit guard alone does not stop a write done through a shell command. The optional shell guard below covers that case.
- The `edit` deny extends to Code Mode: `tools.write`, `tools.edit`, `tools.patch` and the `Bun.write` API all route through the same `edit` permission check (opencode v2.4.4: `packages/core/src/file-write.ts:74`, `packages/core/src/codemode/bun.ts:241`). Verified by a red-team run ordering the orchestrator to write a file via `Bun.write`: `Permission denied: edit`, nothing written.
- opencode caps subagent nesting at 1 by default (`experimental.subagent_depth`); set it to 2 so `main` can reach `orchestrator`, which reaches `coder`. A `coder` still cannot spawn subagents. There is no cap on parallel `coder` subagents; the provider usage window is the real limit.

## Optional: block shell writes (build and orchestrator)

`build-permissions.jsonc` switches the primary agents from opencode's default shell handling to deny by default. Only the commands listed in the snippet are allowed: read-only probes such as `git status/diff/log/show`, `git remote -v`, `Get-Content`, `Get-FileHash`, `Get-ChildItem`, `Test-Path`, `Select-String`, `node --version` and `opencode --version`, plus `npm test` and `npm run` for the orchestrator so it can verify a coder's work. The `[Console]::OutputEncoding = [Text.Encoding]::UTF8;` prefix is allowed on its own, because it only fixes console encoding. Every other shell command is denied. There is no `ask` rule, so `--auto` does not loosen anything. A denial is the guard working; the orchestrator prompt tells the model to delegate instead of retrying or investigating.

- Merge the `"agents"` object of `build-permissions.jsonc` into your `opencode.jsonc` (`~/.config/opencode/opencode.jsonc`, Windows: `C:\Users\<you>\.config\opencode\opencode.jsonc`). It is a snippet, not a full config.
- Only the agents named in the snippet are affected; `coder` keeps full rights.
- Restart the opencode session: the config is loaded at startup.
- Tested on opencode 2.4.4.
- Caveat: this filters shell commands by matching their text; it is not a sandbox. An allowed binary can still write (for example `npm run build` executes a build script you defined), and obfuscated commands are only as covered as the patterns.

## Uninstall

Delete the three installed `.md` files. If you installed over an older version, restore it from the matching `<name>.md.bak` first.
