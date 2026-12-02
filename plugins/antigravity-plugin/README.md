# Cortex AppSec — Google Antigravity Plugin

Antigravity build of the Cortex AppSec plugin (Antigravity App, Antigravity CLI,
IDE extensions, and Antigravity IDE).

## Layout

| Path | Purpose |
|------|---------|
| `plugin.json` | Plugin manifest (`https://antigravity.google/schemas/v1/plugin.json`) |
| `mcp_config.json` | Cortex AppSec MCP server (remote HTTP) with user-prompted `variables` |
| `hooks.json` | `PreToolUse` / `PostToolUse` hooks (Antigravity schema: named hook group → events) |
| `scripts/scan.sh` | Hook entrypoint that runs `cortexcli code ai-hook --agent antigravity` |
| `assets/logo.png` | `logo` |

## What it does

- **MCP server** `cortex-appsec` (exposed by Antigravity as `cortex-appsec_cortex-appsec`):
  `get_security_context_plan` and `enrich_packages`.
- **PreToolUse** on file writes and edits: scans the new file content for secrets
  and SCA issues (`--framework combined`). On findings the hook **blocks the
  write**: it returns `{"decision": "deny", "reason": "<findings>"}`, and Antigravity
  passes the reason to the agent, which tells you and rewrites the file safely.
  Clean files return `{"decision": "allow"}`; scanner errors never block.
- **PostToolUse** on the same tools: runs the IaC scan (`--framework iac`) on the
  written file. Antigravity's only PostToolUse output is `{}`, so IaC findings are
  **not** shown to the user or the agent.

The matcher covers both the tool names the Antigravity CLI actually sends
(`write_file`, `edit_file`) and the names in Antigravity's hook docs
(`write_to_file`, `replace_file_content`, `multi_replace_file_content`).

## Antigravity-specific notes

- Hook commands run with the plugin root as their working directory, so
  `hooks.json` uses `./scripts/scan.sh` (not `${PLUGIN_ROOT}`).
- Hooks must exit 0 and print a JSON object. A non-zero exit is logged and ignored,
  so the edit always goes ahead.
- `cortexcli` reads the hook event from the input's `hookEventName` (sent by the
  Antigravity CLI); `scan.sh` also passes it in `CORTEX_ANTIGRAVITY_HOOK_EVENT` as a
  fallback.
- Why `deny`: in testing, the Antigravity CLI dropped the reason of an `allow`
  decision and showed no approval prompt for `ask` / `force_ask` from a plugin
  hook, but it honored `deny` and passed its reason to the agent.

## Credentials

The MCP server declares three `variables`. When you enable the plugin, Antigravity
opens a setup dialog for them (a CLI install leaves the plugin disabled until they
are filled in):

| Variable | Description |
|----------|-------------|
| `CORTEX_API_BASE_URL` | e.g. `https://api-<tenant>.xdr.us.paloaltonetworks.com` |
| `CORTEX_API_KEY` | Cortex API key secret |
| `CORTEX_API_KEY_ID` | Cortex API key ID |

The hooks read the same three names from the environment of the process that
launched Antigravity, so export them too:

```bash
export CORTEX_API_BASE_URL="your-cortex-base-url"
export CORTEX_API_KEY="your-cortex-api-key"
export CORTEX_API_KEY_ID="your-cortex-key-id"
```

The hooks also need `cortexcli` on `PATH`.

## Install

From the Antigravity CLI:

```bash
agy plugin validate ./plugins/antigravity-plugin
agy plugin install ./plugins/antigravity-plugin
agy plugin list
```

Then turn the plugin on in `/plugin` (**Installed** tab, `Space`) or in the App under
**Customizations > Installed**, and fill in the credentials.

Or install it manually by copying the `antigravity-plugin` folder to:

- `~/.gemini/config/plugins/` (all workspaces), or
- `.agents/plugins/` at the root of a workspace (that workspace only).
