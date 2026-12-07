#!/usr/bin/env bash
# Refresh the static clock fallback embedded in assets/terminal-set.svg.
# GitHub renders the SVG through <img>, where scripts cannot run, so this
# script is run on a schedule to keep the displayed timestamp current.
set -euo pipefail

repo_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
svg="$repo_root/assets/terminal-set.svg"

stamp=$(LC_ALL=C date '+%d %b %H:%M')

count=$(grep -o 'id="clock"' "$svg" | wc -l | tr -d ' ') || count=0
if [ "$count" -ne 1 ]; then
  echo "expected exactly one clock element in $svg, found $count" >&2
  exit 1
fi

tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
sed -E "s#(<text id=\"clock\"[^>]*>)[^<]*(</text>)#\\1$stamp\\2#" "$svg" > "$tmp"
cat -- "$tmp" > "$svg"

printf 'Updated graphic clock to %s\n' "$stamp"
