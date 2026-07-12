# claude-dotfiles

My Claude Code environment, exported by [claude-workflow-kit](https://github.com/cwaku/claude-workflow-kit)'s `export-setup.sh`: plugin declarations, personal skills, and the global `CLAUDE.md` that makes the workflow instruction-strength in every session.

## What's here

- **`plugins.json`** — enabled plugins and the marketplaces they come from. The workflow-paired trio (`superpowers`, `claude-mem`, `code-review`) is what the kit's importer marks as recommended; the rest are my taste.
- **`skills/`** — personal skills that aren't part of any plugin (currently `omarchy`, for Hyprland/Omarchy desktop config on my Linux machines).
- **`CLAUDE.md`** — the global standing instruction: route every subagent dispatch through `task-router`, Codex review gates on T1 projects, checkpoints per task wave, 2-cycle review caps.

## Setting up a new machine

```bash
git clone https://github.com/cwaku/claude-workflow-kit.git
cd claude-workflow-kit && ./install.sh          # the workflow itself

git clone https://github.com/cwaku/claude-dotfiles.git ~/claude-dotfiles
./scripts/import-setup.sh --from ~/claude-dotfiles   # interactive picker
# or --recommended / --all for non-interactive

codex login                                     # for the Codex review skills
```

The importer prompts per plugin and skill (recommended ones default to yes, the rest to no), merges into `~/.claude/settings.json` with a backup, and never overwrites existing skills or an existing `CLAUDE.md`.

## Notes

- Plugin *data* doesn't live here — claude-mem's memory database and per-project memory stay on each machine.
- Refresh this repo after changing your setup: run `export-setup.sh` in workflow-kit, copy `my-setup/`'s contents here, commit.
