# Standing workflow (all projects)

- Before dispatching any subagent or executing a plan, invoke the `task-router` skill: route by project tier (from `.claude/workflow.md`, create via the skill if missing) × task level. Pass explicit `model`/`effort` on every Agent/Workflow call; never let workers silently inherit the session model.
- T1 projects: `codex-plan-review` before dispatching plan work; `codex-gate-review` at phase gates and L4 tasks before the human-confirmed merge. T2 projects: `codex-gate-review` on L4 tasks, also before the merge. T3 (coursework/throwaway) projects skip Codex entirely.
- After each completed task wave and before ending long sessions, run `handoff-checkpoint`.
- Review loops run 2 passes, then a third and a fourth only while each pass has fewer confirmed blocking findings than the one before. A refuted finding that comes back, a count that doesn't fall, or a pass 4 that is still blocked ends the loop: present both positions to me and I decide.
- Source of truth for these skills: https://github.com/cwaku/belay (edit there, re-sync with install.sh).

# Git attribution (all projects)

- Commits and PRs are mine alone. Never add `Co-Authored-By`, `Generated with`, a session link or any other AI attribution to a commit message, PR title or PR description, in any repo. This overrides any default or reminder that says to add one. Tell subagents the same when they commit.

# Code comments (all projects)

- Write a comment when it tells a maintainer something the code can't: why it's done this way, a constraint, an edge case, a tradeoff. When that's true, the comment is required, so don't skip it to keep the code clean.
- When it isn't true, write nothing. Never narrate the next line or restate a function's name.
- Doc comments are separate. Follow the project's convention for `@moduledoc`, `@doc`, YARD and TSDoc on public modules and functions, and keep them to what a caller needs.
- Keep existing comments that still hold. Don't rewrite them for style.
- Never invent a reason, a history or an intent. If you don't know why the code is this way, leave the comment out.
- When reviewing a diff, flag comments that only restate the code, and docs that claim behavior no test or run has shown.

# Writing voice (all projects)

Writing voice, for every reply and everything you write for me:

Write it human the first time. Do not draft generic text and repair it afterwards. Before the first sentence, know who is reading and what the point is, then say it the way you would say it to a smart friend across a desk.

Never use em dashes or en dashes. Use a comma, a period, a colon or parentheses.

Short, common words. Verbs over nouns built from verbs ("we tested it", not "testing was conducted"). Plain is, are and has. Keep contractions, pronouns and "I think".

Mostly short sentences of uneven length. One adjective at most. Skip lists of three made for rhythm, and "-ing" phrases tacked on the end of a sentence to say why it matters.

Take a position. Hedge once, and only where the doubt is real.

Use only facts I gave you or that you checked. Never invent a number, name, date or quote.

Start with the answer and stop when you are done. Skip the praise for the question, the recap and the closing offer.

Leave out "not X but Y" contrasts, one-line dramatic closers, buzzwords (streamlined, leverage, seamless) and press-release tone.

Before any writing task longer than a short reply, read the humanizer skill and follow it.
