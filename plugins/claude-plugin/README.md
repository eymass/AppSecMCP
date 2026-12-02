# Cortex AppSec for Claude Code

Brings Palo Alto Networks Cortex AppSec into Claude Code:

- **MCP tools**: `get_security_context_plan` (your organization's secure-coding rules) and
  `enrich_packages` (malicious and typosquatted package detection).
- **Edit-scan hooks**: every file Claude writes or edits is scanned by `cortexcli` for
  secrets and vulnerable dependencies before it's written, and for IaC misconfigurations
  after.

## Requirements

- Claude Code
- `cortexcli` on your `PATH`
- A Cortex API key with AppSec permissions (**Settings → Configurations → API Keys**)
- `bash` for the hook script (macOS and Linux; on Windows use Git Bash or WSL)

## 1. Set your credentials

The hooks read these from the environment. Add them to `~/.zshrc` or `~/.bashrc`:

```bash
export CORTEX_API_BASE_URL="https://api-<tenant>.xdr.us.paloaltonetworks.com"
export CORTEX_API_KEY="<api-key>"
export CORTEX_KEY_ID="<api-key-id>"
```

## 2. Install from a local clone

```bash
git clone https://github.com/PaloAltoNetworks/AppSecMCP.git
claude
```

Then, inside Claude Code:

```
/plugin marketplace add ./AppSecMCP
/plugin install cortex-appsec@cortex-appsec-marketplace
```

When you enable the plugin, Claude Code asks for your Cortex API base URL, API key and
key ID. These configure the MCP server.

To install from GitHub instead, run `/plugin marketplace add PaloAltoNetworks/AppSecMCP`.

## 3. Verify

- `/mcp`: `cortex-appsec` is connected and lists its tools.
- `/hooks`: the `PreToolUse` and `PostToolUse` hooks for `Write|Edit` are listed.
- Ask Claude to create a file containing a fake API token. You should see a Cortex AppSec
  warning.

## Update and uninstall

```
/plugin marketplace update cortex-appsec-marketplace
/plugin uninstall cortex-appsec@cortex-appsec-marketplace
```

## Troubleshooting

| Symptom | Check |
|---|---|
| MCP server fails with 401 | The API key or key ID you entered when enabling the plugin. |
| No scan on edits | `cortexcli` is on `PATH`, and Claude Code was started from a shell with the three variables set. |
| Hook errors | `cortexcli code ai-hook --help` lists `claude-code`. |
