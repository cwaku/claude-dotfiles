#!/usr/bin/env bash
# Runs the humanizer skill's check.py on what Claude writes: prose files, UI
# templates, code comments, commit messages, PR text, and the tickets, docs
# and email sent through connectors. Exit 2 sends the findings back to
# Claude. Does nothing if the skill isn't synced here.
set -u
input=$(cat)
check=$(ls "$HOME"/.claude/skills/synced/*/humanizer/scripts/check.py 2>/dev/null | head -n1)
[ -n "$check" ] || exit 0
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

only=()
hint="A dash inside a verbatim quote of someone else's words can stay: say so and move on."
tool=$(jq -r '.tool_name // empty' <<<"$input")
case "$tool" in
  Write|Edit)
    file=$(jq -r '.tool_input.file_path // empty' <<<"$input")
    text=$(jq -r '.tool_input.content // .tool_input.new_string // empty' <<<"$input")
    case "$file" in
      */node_modules/*|*/deps/*|*/vendor/*|*/_build/*|*/dist/*|*/.claude/skills/*) exit 0 ;;
      *.md|*.mdx|*.markdown|*.txt|*.rst|*.html|*.htm)
        what="$file"
        ;;
      *.heex|*.eex|*.leex|*.erb|*.vue|*.svelte|*.jsx|*.tsx|*.astro)
        # Templates mix markup with the copy a user reads, and nothing here
        # can tell the two apart. Check dashes only: the other rules would
        # trip on ordinary markup.
        only=(--only dashes)
        what="$file"
        hint="A dash the code needs as data (a regex, a fixture) can stay: say so and move on."
        ;;
      *)
        # Source code. The house rules allow a dash inside code, so check the
        # comments and docstrings and nothing else.
        text=$(printf '%s' "$text" | python3 "$here/humanizer-comments.py" "$file") || exit 0
        what="the comments in $file"
        ;;
    esac
    ;;
  Bash)
    text=$(jq -r '.tool_input.command // empty' <<<"$input")
    what="the commit message or PR text in this command"
    ;;
  *)
    text=$(jq -r '[.tool_input | .. | strings] | join("\n")' <<<"$input")
    what="the text in this $tool call"
    ;;
esac
[ -n "$text" ] || exit 0

out=$(printf '%s' "$text" | python3 "$check" ${only[@]+"${only[@]}"} - 2>&1)
if [ $? -eq 1 ]; then
  {
    echo "humanizer check failed for $what."
    echo "Rewrite the flagged text and try again. $hint"
    echo "$out"
  } >&2
  exit 2
fi
exit 0
