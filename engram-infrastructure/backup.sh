#!/bin/bash
set -euo pipefail
source "$(dirname -- "$0")/common.sh"

[[ $# -eq 5 ]] ||
  fail "Usage: ./backup.sh NEW_BACKUP_DIR /ABS/PROXY_JSON /ABS/NGROK_YAML /ABS/LAUNCHAGENT /ABS/OBSIDIAN_PLUGIN_DATA_JSON"
destination=$1
shift
for path in "$@"; do
  [[ "$path" = /* && -f "$path" && ! -L "$path" ]] ||
    fail "All four inputs must be absolute paths to existing regular files."
done

private_directory "$destination"
for item in "${inventory[@]}"; do
  copy_private "$1" "$item"
  shift
done
shasum -a 256 "${inventory[@]}" > SHA256SUMS
printf 'Backup written to %s. Store it on encrypted storage.\n' "$PWD"
