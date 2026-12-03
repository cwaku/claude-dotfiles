#!/usr/bin/env bash
# PostToolUse hook for Edit|Write: format the file Claude just changed, then
# send any remaining lint offenses back to Claude (exit 2). Only uses tools
# the project already has, so it does nothing in repos without them.
set -u
input=$(cat)
file=$(jq -r '.tool_input.file_path // empty' <<<"$input")
[ -f "$file" ] || exit 0
case "$file" in */node_modules/*|*/deps/*|*/_build/*|*/vendor/*) exit 0 ;; esac

# Print the nearest parent directory that contains $1.
up() {
  local d; d=$(dirname "$file")
  while [ "$d" != "/" ]; do
    [ -e "$d/$1" ] && { echo "$d"; return 0; }
    d=$(dirname "$d")
  done
  return 1
}

out=""; rc=0
case "$file" in
  *.ex|*.exs|*.heex)
    root=$(up mix.exs) || exit 0
    cd "$root" || exit 0
    out=$(mix format "$file" 2>&1) || rc=1
    lock=$(up mix.lock) || lock=""
    if [ $rc -eq 0 ] && [ -n "$lock" ] && grep -q '"credo":' "$lock/mix.lock"; then
      out=$(mix credo --strict --format oneline "$file" 2>&1) || rc=1
    fi
    ;;
  *.rb|*.rake)
    root=$(up Gemfile.lock) || exit 0
    grep -q rubocop "$root/Gemfile.lock" || exit 0
    cd "$root" || exit 0
    out=$(bundle exec rubocop -a --format emacs "$file" 2>&1) || rc=1
    ;;
  *.ts|*.tsx|*.js|*.jsx|*.mjs|*.cjs)
    root=$(up node_modules/.bin/eslint) || exit 0
    cd "$root" || exit 0
    out=$(node_modules/.bin/eslint --fix "$file" 2>&1) || rc=1
    ;;
  *) exit 0 ;;
esac

if [ $rc -ne 0 ]; then
  { echo "Lint or format problems in $file. Fix them before moving on:"; echo "$out" | tail -n 40; } >&2
  exit 2
fi
exit 0
