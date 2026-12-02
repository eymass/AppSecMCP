# Cortex AppSec for Cursor

Brings Palo Alto Networks Cortex AppSec into Cursor:

- **MCP tools**: `get_security_context_plan` (your organization's secure-coding rules) and
  `enrich_packages` (malicious and typosquatted package detection).
- **Edit-scan hooks**: every file the agent writes is scanned by `cortexcli` for secrets and
  vulnerable dependencies before it's written, and for IaC misconfigurations after. When
  the scan finds something, Cursor stops and shows you the finding first.

## Requirements

- Cursor
- `cortexcli` on your `PATH`
- A Cortex API key with AppSec permissions (**Settings → Configurations → API Keys**)
- `bash` for the hook commands (macOS and Linux; on Windows use Git Bash or WSL)

## 1. Set your credentials

The MCP server and the hooks both read these from the environment. Add them to
`~/.zshrc` or `~/.bashrc`:

```bash
export CORTEX_API_BASE_URL="https://api-<tenant>.xdr.us.paloaltonetworks.com"
export CORTEX_API_KEY="<api-key>"
export CORTEX_KEY_ID="<api-key-id>"
```

Start Cursor from that terminal with `cursor .`. Apps opened from the Dock or Start menu
don't inherit shell variables.

## 2. Install from a local clone

```bash
git clone https://github.com/PaloAltoNetworks/AppSecMCP.git
mkdir -p ~/.cursor
```

**MCP server.** Add the `cortex-appsec` entry from [`mcp.json`](mcp.json) to
`~/.cursor/mcp.json` (all projects) or `.cursor/mcp.json` (one project). If you don't have
that file yet, copy it:

```bash
cp AppSecMCP/plugins/cursor-plugin/mcp.json ~/.cursor/mcp.json
```

**Hooks.** Copy [`hooks/hooks.json`](hooks/hooks.json) to `~/.cursor/hooks.json` (all
projects) or `.cursor/hooks.json` (one project). If you already have a hooks file, merge
its `preToolUse` and `postToolUse` entries into yours.

```bash
cp AppSecMCP/plugins/cursor-plugin/hooks/hooks.json ~/.cursor/hooks.json
```

Restart Cursor.

## 3. Verify

- **Settings → MCP**: `cortex-appsec` is enabled and lists its tools.
- Ask the agent to create a file containing a fake API token. Cursor should stop and show
  the finding. Tell the agent to write it anyway and the retry goes through.

## Uninstall

Remove the `cortex-appsec` entry from `mcp.json` and the two hook entries from
`hooks.json`, then restart Cursor.

## Troubleshooting

| Symptom | Check |
|---|---|
| MCP server doesn't connect | Cursor was started from a terminal where the three variables are set. |
| No scan on edits | `cortexcli` is on `PATH` and `cortexcli code ai-hook --help` lists `cursor`. |
| A write is held back | The scan found an issue. Fix it, or ask the agent to proceed once. |
