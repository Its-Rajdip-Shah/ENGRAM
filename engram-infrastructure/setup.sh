#!/bin/bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
source ./common.sh

[[ "$(uname -s)" == Darwin ]] || fail "Run setup.sh on macOS."
proxy_expected=$(sed -n 's/^mcpproxy=//p' versions.lock)
ngrok_expected=$(sed -n 's/^ngrok=//p' versions.lock)
plugin_expected=$(sed -n 's/^obsidian_local_rest_api=//p' versions.lock)
problems=0

report_version() {
  local name=$1 expected=$2 output installed
  shift 2
  if ! command -v "$name" >/dev/null 2>&1; then
    printf '%s is missing. See the installation links in README.md.\n' "$name"
    problems=1
    return
  fi
  if ! output=$("$name" "$@" 2>/dev/null); then
    printf 'Could not read the %s version.\n' "$name"
    problems=1
    return
  fi
  printf '%s (reference %s)\n' "$output" "$expected"
  if [[ "$output" =~ [0-9]+[.][0-9]+[.][0-9]+ ]]; then
    installed=${BASH_REMATCH[0]}
  else
    installed=
  fi
  if [[ "$installed" != "$expected" ]]; then
    problems=1
  fi
}

report_version mcpproxy "$proxy_expected" --version
report_version ngrok "$ngrok_expected" version
printf 'Check Obsidian and Local REST API with MCP %s in Obsidian Settings.\n' "$plugin_expected"
exit "$problems"
