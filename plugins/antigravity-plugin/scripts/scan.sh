#!/usr/bin/env bash
# Cortex AppSec shift-left scanning hook for Google Antigravity.
#
# Antigravity runs plugin hook commands with the plugin root as cwd, passes the
# event JSON on stdin, and reads a JSON object from stdout. A non-zero exit is
# logged and ignored (the edit goes ahead).
#
# Usage: scan.sh <framework> <event>
#   <framework>  cortexcli scan framework: "combined" (secrets + SCA) or "iac".
#   <event>      Antigravity hook event: "PreToolUse" or "PostToolUse".
#                Antigravity's stdin has no event name, so cortexcli reads it
#                from CORTEX_ANTIGRAVITY_HOOK_EVENT.

set -euo pipefail

FRAMEWORK="${1:-combined}"
EVENT="${2:-PreToolUse}"

CORTEX_HIDE_UPDATE_NOTICE=1 CORTEX_ANTIGRAVITY_HOOK_EVENT="${EVENT}" cortexcli \
  --api-base-url "${CORTEX_API_BASE_URL:-}" \
  --api-key "${CORTEX_API_KEY:-}" \
  --api-key-id "${CORTEX_KEY_ID:-}" \
  code ai-hook \
  --agent antigravity \
  --framework "${FRAMEWORK}"
