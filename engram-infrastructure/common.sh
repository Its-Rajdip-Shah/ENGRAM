#!/bin/bash

fail() {
  printf '%s\n' "$*" >&2
  exit 1
}

private_directory() {
  local parent target cursor
  parent=$(cd -- "$(dirname -- "$1")" && pwd -P) || fail "Create the parent directory first."
  target="$parent/$(basename -- "$1")"
  cursor=$parent
  while :; do
    [[ ! -e "$cursor/.git" && ! -L "$cursor/.git" ]] ||
      fail "Choose a private directory outside Git."
    [[ "$cursor" != / ]] || break
    cursor=$(dirname -- "$cursor")
  done

  umask 077
  mkdir -m 700 -- "$target" || fail "Destination must be a new directory."
  cd -- "$target"
}

copy_private() {
  [[ -f "$1" && ! -L "$1" ]] || fail "Expected a regular file for $2."
  cp -- "$1" "$2"
  chmod 600 -- "$2"
}

inventory=(mcp_config.json ngrok.yml ngrok.plist obsidian-plugin.json)
