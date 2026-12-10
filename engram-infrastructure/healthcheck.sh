#!/bin/bash
set -euo pipefail
source "$(dirname -- "$0")/common.sh"

[[ $# -eq 0 ]] || fail "Usage: ./healthcheck.sh"
# Discard response bodies to keep local service details out of terminal output.
obsidian=$(curl -sS --max-time 5 -o /dev/null -w '%{http_code}' \
  -H 'Accept: application/json, text/event-stream' \
  http://127.0.0.1:27123/mcp/) || fail "Could not reach Obsidian on 127.0.0.1:27123."
case "$obsidian" in
  401|403) printf 'Obsidian answered and requires authentication (HTTP %s).\n' "$obsidian" ;;
  *) fail "Unexpected HTTP $obsidian from the unauthenticated Obsidian MCP route." ;;
esac

command -v mcpproxy >/dev/null || fail "mcpproxy is missing from PATH."
mcpproxy status >/dev/null || fail "MCPProxy status failed."
printf 'MCPProxy status command succeeded. Check Obsidian in the upstream list.\n'
mcpproxy upstream list
printf 'To verify the tunnel and OAuth path, call obsidian:vault_list with path "" from ENGRAM in ChatGPT.\n'
