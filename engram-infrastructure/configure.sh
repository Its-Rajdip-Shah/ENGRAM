#!/bin/bash
set -euo pipefail
source "$(dirname -- "$0")/common.sh"

[[ $# -eq 1 ]] || fail "Usage: ./configure.sh NEW_LOCAL_DIRECTORY"
templates=$(cd -- "$(dirname -- "$0")/config" && pwd -P)
private_directory "$1"
copy_private "$templates/obsidian-upstream.json.example" obsidian-upstream.json
copy_private "$templates/ngrok.LaunchAgent.plist.example" local.engram.ngrok.plist
printf 'Templates staged in %s. Follow README.md to fill and apply them locally.\n' "$PWD"
