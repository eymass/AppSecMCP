# Cortex AppSec — Codex Plugin

Codex build of the Cortex AppSec plugin (Codex CLI, IDE extension, and the
ChatGPT desktop app).

## Layout

| Path | Purpose |
|------|---------|
| `.codex-plugin/plugin.json` | Plugin manifest read by Codex (compatibility format, requires `interface`) |
| `hooks/hooks.json` | `PreToolUse` / `PostToolUse` hooks (Codex schema) |
| `scripts/scan.sh` | Hook entrypoint that runs `cortexcli code ai-hook --agent codex` |
| `.mcp.json` | Cortex AppSec MCP server definition |
| `assets/icon.png` | `composerIcon` / `logo` |

`skills/` can be added here when needed (declare `"skills": "./skills/"` in the manifest).

## Codex-specific notes

- Hook event keys are **PascalCase** (`PreToolUse`, `PostToolUse`), the same as Claude,
  but Codex edits files with `apply_patch`, so the matcher is `apply_patch|Edit|Write`.
  The hook receives the patch in `tool_input.command`, not `file_path`/`content`.
- Hook commands get `${PLUGIN_ROOT}` (Codex also sets `CLAUDE_PLUGIN_ROOT`).
- Plugin hooks are **not trusted by default**: after installing, open `/hooks` in the
  CLI (or **Settings → Hooks** in the desktop app) and trust them. Plugins with hooks
  can't go in the public OpenAI plugin directory, only in a marketplace or a manual install.
- Codex has no `userConfig` prompt like Claude's. Credentials come from environment
  variables: headers use `env_http_headers` (header → env var name).

## Required environment variables

| Variable | Description |
|----------|-------------|
| `CORTEX_API_BASE_URL` | e.g. `https://api-<tenant>.xdr.us.paloaltonetworks.com` |
| `CORTEX_API_KEY` | Cortex API key secret |
| `CORTEX_KEY_ID` | Cortex API key ID |

## Install

```bash
codex plugin marketplace add PaloAltoNetworks/AppSecMCP
```

Then open `/plugins`, install `cortex-appsec`, and trust its hooks in `/hooks`.

### Fallback: configure the MCP server directly

If the plugin's MCP server doesn't connect (for example, if `${CORTEX_API_BASE_URL}`
isn't expanded in the URL), add it to `~/.codex/config.toml` instead:

```toml
[mcp_servers.cortex-appsec]
url = "https://api-<tenant>.xdr.us.paloaltonetworks.com/public_api/appsec/v1/stream/mcp"
env_http_headers = { "Authorization" = "CORTEX_API_KEY", "x-xdr-auth-id" = "CORTEX_KEY_ID" }
```
