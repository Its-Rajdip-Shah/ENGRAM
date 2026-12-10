#!/bin/bash
set -euo pipefail
source "$(dirname -- "$0")/common.sh"

[[ $# -eq 2 ]] || fail "Usage: ./restore.sh BACKUP_DIR NEW_RECOVERY_DIR"
backup=$(cd -- "$1" && pwd -P) || fail "Cannot open backup directory."
for item in "${inventory[@]}" SHA256SUMS; do
  [[ -f "$backup/$item" && ! -L "$backup/$item" ]] || fail "Missing backup file: $item."
done

private_directory "$2"
for item in "${inventory[@]}"; do
  copy_private "$backup/$item" "$item"
done
shasum -a 256 "${inventory[@]}" | cmp -s "$backup/SHA256SUMS" - ||
  fail "Recovery files failed the integrity check. Do not apply them."
printf 'Verified recovery files in %s. Follow README.md to apply them.\n' "$PWD"
