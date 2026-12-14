#!/usr/bin/env bash
# Prints the folder of the humanizer skill on this machine, or nothing if it
# isn't here. humanizer-inject.sh and humanizer-check.sh both call this.
#
# Account sync has stored the skill two ways: as a bare skill under
# skills/synced, and (since it was uploaded as a plugin) under plugins/synced.
# A new upload of the plugin lands in its own folder, humanizer~gN, and the
# older folder stays on disk, listed under staleDirs in the bucket's
# manifest.json. A glob could pick the stale copy, so read the generation
# from the manifest. A null generation means the plain folder name.
set -u

for manifest in "$HOME"/.claude/plugins/synced/*/manifest.json; do
  [ -f "$manifest" ] || continue
  gen=$(jq -r '.plugins[]? | select(.name == "humanizer") | .generation // 0' "$manifest" 2>/dev/null | head -n1)
  [ -n "$gen" ] || continue
  dir="$(dirname "$manifest")/humanizer"
  [ "$gen" = 0 ] || dir="${dir}~g${gen}"
  if [ -f "$dir/skills/humanizer/SKILL.md" ]; then
    echo "$dir/skills/humanizer"
    exit 0
  fi
done

old=$(ls -d "$HOME"/.claude/skills/synced/*/humanizer 2>/dev/null | head -n1)
if [ -n "$old" ] && [ -f "$old/SKILL.md" ]; then
  echo "$old"
fi
exit 0
