#!/usr/bin/env bash
# Codex accepts only versioned model names, so this keeps the top-level
# `model` line in ~/.codex/config.toml on the newest Sol the CLI lists.
# Sol, because Astra uses up the Codex usage window about twice as fast per
# token. The belay review skills pass -m themselves when they want Astra.
# Prints nothing: stdout from a SessionStart hook lands in Claude's context.
set -u
cfg="${CODEX_CONFIG:-$HOME/.codex/config.toml}"
cache="${CODEX_MODELS_CACHE:-$HOME/.codex/models_cache.json}"
[ -f "$cfg" ] && [ -f "$cache" ] || exit 0

new=$(jq -r '[.models[].slug | select(test("^gpt-[0-9.]+-sol$"))] | sort_by(capture("^gpt-(?<v>[0-9.]+)-").v | split(".") | map(tonumber)) | last // empty' "$cache" 2>/dev/null) || exit 0
[ -n "$new" ] || exit 0

# Only the top-level key counts: stop looking at the first [table] header,
# so a `model` line inside a profile is never touched.
cur=$(awk '/^\[/{exit} /^model[ \t]*=/{gsub(/^model[ \t]*=[ \t]*"|"[ \t]*$/,""); print; exit}' "$cfg")
[ "$cur" = "$new" ] && exit 0

tmp=$(mktemp "${cfg}.XXXXXX") || exit 0
# Copy first so the new file starts with the config's mode. The config can
# hold keys, and chmod --reference is GNU only, so it fails on macOS.
cp -p "$cfg" "$tmp" || { rm -f "$tmp"; exit 0; }
awk -v new="$new" '
  !done && /^\[/            { print "model = \"" new "\""; done=1 }
  !done && /^model[ \t]*=/  { print "model = \"" new "\""; done=1; next }
  { print }
  END { if (!done) print "model = \"" new "\"" }
' "$cfg" > "$tmp" && mv "$tmp" "$cfg" || rm -f "$tmp"
exit 0
