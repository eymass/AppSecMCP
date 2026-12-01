# Cortex AppSec for OpenAI Codex

Brings Palo Alto Networks Cortex AppSec into [Codex](https://developers.openai.com/codex)
(CLI, IDE extension, and ChatGPT desktop app) on macOS, Linux, and Windows:

- **MCP tools** — `get_security_context_plan` (your org's secure-coding rules) and
  `enrich_packages` (malicious / typosquatted package detection).
- **Edit-scan hooks** — every file Codex edits is scanned by `cortexcli` for secrets
  and vulnerable dependencies before it's written, and for IaC misconfigurations
  after. Findings are reported to you and the agent; edits are never blocked.

## Prerequisites

- Codex CLI: `npm install -g @openai/codex`, then `codex login`
- `cortexcli` on your `PATH`, in a version that supports Codex
  (`cortexcli code ai-hook --help` lists `codex`)
- A Cortex API key with AppSec permissions (**Settings → Configurations → API Keys**)

## 1. Set your credentials

Use the same three variables on every OS. Codex and `cortexcli` read them at runtime.

macOS / Linux (add to `~/.zshrc` or `~/.bashrc`):

```bash
export CORTEX_API_BASE_URL="https://api-<tenant>.xdr.us.paloaltonetworks.com"
export CORTEX_API_KEY="<api-key>"
export CORTEX_API_KEY_ID="<api-key-id>"
```

Windows (PowerShell; then open a new terminal):

```powershell
setx CORTEX_API_BASE_URL "https://api-<tenant>.xdr.us.paloaltonetworks.com"
setx CORTEX_API_KEY "<api-key>"
setx CORTEX_API_KEY_ID "<api-key-id>"
```

## 2. Install the plugin

**From GitHub (recommended):**

```
codex plugin marketplace add PaloAltoNetworks/AppSecMCP
codex plugin add cortex-appsec@cortex-appsec-marketplace
```

**From a local clone** (for development or offline setups):

```
git clone https://github.com/PaloAltoNetworks/AppSecMCP.git
codex plugin marketplace add ./AppSecMCP
codex plugin add cortex-appsec@cortex-appsec-marketplace
```

Check it with `codex plugin list`.

## 3. Add the MCP server

Codex doesn't expand environment variables in a plugin's MCP URL, so add the server to
your Codex config with your tenant URL spelled out. The key and key ID still come from
the environment.

`~/.codex/config.toml` (Windows: `%USERPROFILE%\.codex\config.toml`):

```toml
[mcp_servers.cortex-appsec]
url = "https://api-<tenant>.xdr.us.paloaltonetworks.com/public_api/appsec/v1/stream/mcp"
env_http_headers = { "Authorization" = "CORTEX_API_KEY", "x-xdr-auth-id" = "CORTEX_API_KEY_ID" }
```

## 4. Start Codex and trust the hooks

Start `codex` from a terminal where the variables from step 1 are set, then:

1. `/mcp` — `cortex-appsec` lists `get_security_context_plan` and `enrich_packages`.
2. `/hooks` — review and **trust** both `cortex-appsec` hooks. Codex skips untrusted hooks.

Try it: *"Add a YAML parsing library to this project"* (uses `enrich_packages`), or ask
Codex to create a file containing a fake API token to see an edit-scan warning.

## Update / uninstall

```
codex plugin marketplace upgrade cortex-appsec-marketplace   # pull the latest version
codex plugin remove cortex-appsec@cortex-appsec-marketplace  # uninstall
```

Restart Codex after updating, and re-trust the hooks in `/hooks` if they changed.

## Troubleshooting

| Symptom | Fix |
|---|---|
| `/mcp`: `cortex-appsec` failed, HTTP 401 | `CORTEX_API_KEY` / `CORTEX_API_KEY_ID` aren't set in the terminal Codex was started from, or the key is wrong. |
| `/mcp`: `relative URL without a base` | The URL in `config.toml` still has a placeholder or variable; spell out your tenant URL. |
| No scan on edits | Trust the hooks in `/hooks`; check `cortexcli` is on `PATH` and lists `codex` in `cortexcli code ai-hook --help`. Each run writes a log to `~/.cortexcli/logs/`. |
| A file was written without a scan | The agent wrote it with a shell command instead of a file edit; the hooks only see file edits. |

## Plugin layout

| Path | Purpose |
|---|---|
| `.codex-plugin/plugin.json` | Plugin manifest |
| `hooks/hooks.json` | `PreToolUse` / `PostToolUse` hooks that run `cortexcli code ai-hook --agent codex` |
| `assets/icon.png` | Plugin icon |
