# opencode-orchestrator

Two ready-to-use [opencode](https://opencode.ai) agents: an orchestrator that plans and delegates, and a coder that implements. The orchestrator is not allowed to edit files.

| Agent | Mode | Model | Effort |
| --- | --- | --- | --- |
| `orchestrator` | primary | `opencode-go/kimi-k3.1-pro` | `max` |
| `coder` | subagent | `opencode-go/deepseek-v4.1-flash` | `max` |

Why this split: the orchestrator makes few calls but decides everything, so it gets the strongest reasoning/agentic model (Kimi K3.1 Pro, Artificial Analysis index 47). Coders run far more often, so they get the cheapest model per request, which at `max` effort even beats Kimi on FrontierCode-AA 2.0 (28.2% vs 25.5%).

The agent prompts are written in French; edit the markdown body of each file to change that.

## Requirements

- opencode **2.4.4** (background subagents need >= 2.3.0): `opencode upgrade`
- an `opencode-go` provider (Go subscription), or edit the two `model:` lines to your own models.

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

Manually: copy `agents/orchestrator.md` and `agents/coder.md` into `~/.config/opencode/agents/` (Windows: `%USERPROFILE%\.config\opencode\agents\`). For a project-only install, use `.opencode/agents/` in that project.

## Usage

In opencode press `Tab` to switch to `orchestrator`, then describe the task. It explores, launches one or more `coder` subagents in the background, checks their diff and reruns the tests before reporting. `build` stays the default agent.

## Guardrails

- `orchestrator`: `edit` denied on every resource, so all writes go through a subagent.
- Shell, read, grep, webfetch and subagent stay allowed: the guard does not stop a write done through a shell command. Add a `shell: deny` rule to the frontmatter for a strictly read-only orchestrator.
- opencode caps subagent nesting at 1 by default (`experimental.subagent_depth`), so a `coder` cannot spawn other subagents. There is no cap on parallel `coder` subagents; the provider usage window is the real limit.

## Optional: block shell writes (build agent)

`build-permissions.jsonc` adds a guard for the default `build` agent. Read-only shell work stays allowed (`git status/diff/log/show`, `Get-Content`, `Get-ChildItem`, `Select-String`, ...), `Set-Content`, `Add-Content`, `Clear-Content`, `Out-File`, `New-Item`, `Remove-Item`, redirections, `tee`, `sed -i` and `gh api -X PUT/POST/PATCH/DELETE` are denied, and everything else asks you.

- Merge the `"agents"` object of `build-permissions.jsonc` into your `opencode.jsonc` (`~/.config/opencode/opencode.jsonc`, Windows: `C:\Users\<you>\.config\opencode\opencode.jsonc`). It is a snippet, not a full config.
- Only the `build` agent is affected; `coder` keeps full rights.
- Restart the opencode session: the config is loaded at startup.
- Caveat: with `--auto` an `ask` rule is auto-approved, only `deny` is a hard guarantee, and patterns match the raw command text.

## Uninstall

Delete the two installed `.md` files.
