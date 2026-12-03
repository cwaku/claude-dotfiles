#!/usr/bin/env bash
# Puts the humanizer skill's text into context when a session or a subagent
# starts. A skill only loads when the model decides to open it, and the
# transcripts showed subagents mostly don't (Sonnet workers never did), so
# the harness loads it for them.
#
# Usage: humanizer-inject.sh PART
#
# Claude Code cuts one hook's context to a 2KB preview once it passes about
# 10KB, and the skill is 17KB. So settings.json runs this once per part and
# each run prints one slice that fits. If the skill outgrows the parts
# registered there, add another entry.
set -u
part=${1:-1}
input=$(cat)
event=$(jq -r '.hook_event_name // "SessionStart"' <<<"$input")
cwd=$(jq -r '.cwd // empty' <<<"$input")
agent=$(jq -r '.agent_type // empty' <<<"$input")

# claude-mem's observer sessions write XML for its database. Nobody reads
# their prose, and there are hundreds of them, so the tokens would be wasted.
case "$cwd" in */.claude-mem|*/.claude-mem/*) exit 0 ;; esac

# These agent types search, fetch a page or edit one setting. What they write
# goes back to the orchestrator and no further.
case "$agent" in Explore|web-fetch|statusline-setup|claude-code-guide) exit 0 ;; esac

skill=$(ls "$HOME"/.claude/skills/synced/*/humanizer/SKILL.md 2>/dev/null | head -n1)
if [ -z "$skill" ]; then
  # Say so where the user can see it. A silent exit here would look the same
  # as the rules being applied.
  if [ "$event" = "SessionStart" ] && [ "$part" = 1 ]; then
    jq -n '{systemMessage: "humanizer skill is not synced on this machine, so the writing rules were not loaded for this session."}'
  fi
  exit 0
fi

python3 - "$skill" "$part" "$event" <<'PY'
import json
import re
import sys

path, part, event = sys.argv[1], int(sys.argv[2]), sys.argv[3]
# Room under the 10KB cut for the note that leads each part.
LIMIT = 8500

text = open(path, encoding="utf-8").read()
# The front matter is the skill listing's description, already in context.
text = re.sub(r"\A---\n.*?\n---\n", "", text, flags=re.S).strip()

# Cut only at "## " headings so no section is split across two parts.
sections = re.split(r"(?m)^(?=## )", text)
parts = [""]
for section in sections:
    if parts[-1] and len(parts[-1]) + len(section) > LIMIT:
        parts.append("")
    parts[-1] += section

if part > len(parts):
    sys.exit(0)

folder = path.rsplit("/", 1)[0]
if part == 1:
    note = (
        "The humanizer skill is loaded here by a hook, in %d parts. It applies "
        "to everything you write, in any project: replies, reports, code "
        "comments, docs, commit messages, PR text, tickets and email. It is "
        "already loaded, so you do not need to invoke it again. Its folder is "
        "%s, which holds the reference files and scripts/check.py that it "
        "names.\n\nPart 1 of %d:\n\n" % (len(parts), folder, len(parts))
    )
else:
    note = "The humanizer skill, part %d of %d, loaded by a hook:\n\n" % (part, len(parts))

print(json.dumps({
    "hookSpecificOutput": {
        "hookEventName": event,
        "additionalContext": note + parts[part - 1].strip(),
    }
}))
PY
