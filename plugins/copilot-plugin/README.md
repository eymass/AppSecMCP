# Cortex AppSec — GitHub Copilot Plugin

GitHub Copilot build of the Cortex AppSec plugin, in the
[Agent Plugins 1.0](https://docs.github.com/en/copilot/reference/copilot-cli-reference/cli-plugin-reference#agent-plugins-10-manifest-fields)
format. Targets Copilot CLI first. The GitHub Copilot app and VS Code (Copilot
session target) use the same hook harness.

> **Status: the hooks do not scan yet.** Copilot's docs list the file tools
> (`create`, `edit`) but don't document the fields of `toolArgs` for them, so
> `cortexcli` can't read the file path or content from the hook input. Each
> edit currently shows a short "scan skipped" status line and goes ahead.
> Scanning will work once `cortexcli` learns the `toolArgs` schema.

## Layout

| Path | Purpose |
|------|---------|
| `plugin.json` | Agent Plugins 1.0 manifest (`$schema` + metadata only; the schema is closed) |
| `com.github.copilot/hooks/hooks.json` | `preToolUse` / `postToolUse` command hooks (Copilot hook schema, `version: 1`) |

No `mcp.json` is shipped: for Agent Plugins, Copilot CLI passes remote MCP
`url` and `headers` through literally, with no environment-variable expansion,
and both the URL and the API key depend on your tenant. Configure the MCP server
yourself (see below). No icon is shipped: the Agent Plugins 1.0 manifest has no
icon field.

## Hooks

| Event | Matcher | Command |
|-------|---------|---------|
| `preToolUse` | `create\|edit` | `cortexcli code ai-hook --agent copilot --framework combined` (secrets + SCA) |
| `postToolUse` | `create\|edit` | `cortexcli code ai-hook --agent copilot --framework iac` |

- Both `bash` (macOS/Linux) and `powershell` (Windows) commands are set. They call
  `cortexcli` directly. No wrapper script is needed.
- `CORTEX_COPILOT_HOOK_EVENT` is set in each hook's `env` because Copilot's
  camelCase hook input has no event-name field.
- Findings never block the edit. Before the write, they are shown in the timeline.
  After the write, they are also returned to the model through `additionalContext`.
- A non-zero exit from a `preToolUse` command hook denies the edit, so the commands
  end with `|| true` / `; exit 0`. A missing or failing `cortexcli` never blocks edits.
- Timeout is 60 seconds. Copilot lets the edit through when a hook times out.

## Required environment variables

`cortexcli` reads these from the environment. Export them before you start
Copilot:

| Variable | Description |
|----------|-------------|
| `CORTEX_API_BASE_URL` | e.g. `https://api-<tenant>.xdr.us.paloaltonetworks.com` |
| `CORTEX_API_KEY` | Cortex API key secret |
| `CORTEX_API_KEY_ID` | Cortex API key ID (note: **not** `CORTEX_KEY_ID`, which the other plugins use) |

`cortexcli` must be on `PATH`.

## Install — Copilot CLI

```bash
copilot plugin marketplace add PaloAltoNetworks/AppSecMCP
copilot plugin install cortex-appsec@cortex-appsec-marketplace
```

Or install the plugin folder straight from the repository, without the marketplace:

```bash
copilot plugin install PaloAltoNetworks/AppSecMCP:plugins/copilot-plugin
```

Check that it loaded with `copilot plugin list`.

If the session sandbox is on, hooks run inside it. If `cortexcli` fails only
when the sandbox is on, see
[Troubleshooting sandboxed hooks](https://docs.github.com/en/copilot/how-tos/copilot-cli/customize-copilot/use-hooks#troubleshooting-sandboxed-hooks).

### MCP server (Copilot CLI)

```bash
copilot mcp add --transport http \
  --header "Authorization: <your-cortex-api-key>" \
  --header "x-xdr-auth-id: <your-cortex-key-id>" \
  cortex-appsec <your-cortex-api-base-url>/public_api/appsec/v1/stream/mcp
```

This writes the values to `~/.copilot/mcp-config.json`. To keep the credentials
out of that file, edit the headers to use environment-variable references
(VS Code's migration guide states the Copilot user `mcp-config.json` supports
`${VAR}` references; expansion in `url` is not documented, so keep the URL literal):

```json
{
  "mcpServers": {
    "cortex-appsec": {
      "type": "http",
      "url": "https://api-<tenant>.xdr.us.paloaltonetworks.com/public_api/appsec/v1/stream/mcp",
      "headers": {
        "Authorization": "${CORTEX_API_KEY}",
        "x-xdr-auth-id": "${CORTEX_API_KEY_ID}"
      },
      "tools": ["*"]
    }
  }
}
```

## Install — VS Code

Select **Copilot** as the session target. In a Copilot session:

```
/plugin marketplace add PaloAltoNetworks/AppSecMCP
/plugin install cortex-appsec@cortex-appsec-marketplace
```

To test a local clone, register the folder with the experimental
`chat.pluginLocations` setting:

```json
{
  "chat.pluginLocations": {
    "/path/to/AppSecMCP/plugins/copilot-plugin": true
  }
}
```

VS Code hooks are in preview. Export the environment variables before you start
VS Code, so that the hooks inherit them.

## Surface differences

- **Copilot cloud agent**: by default its sandbox has no installed plugins (only
  `.github/hooks/*.json` from the repository), it ignores `powershell`, and its
  firewall blocks hosts outside GitHub unless an admin allows them. This plugin
  is not tested there.
- **VS Code**: progress lines are documented for Copilot CLI. VS Code may not
  show them.
