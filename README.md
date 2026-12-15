# claude-dotfiles

My Claude Code environment, exported by [belay](https://github.com/cwaku/belay)'s `export-setup.sh`: plugin declarations, personal skills, and the global `CLAUDE.md` that makes the workflow instruction-strength in every session.

## What's here

- **`plugins.json`** — enabled plugins and the marketplaces they come from. The two that pair with the workflow (`superpowers` and `code-review`) are what the kit's importer marks as recommended; the rest are my taste.
- **`CLAUDE.md`** — the global standing instruction: route every subagent dispatch through `task-router`, Codex review gates on T1 projects, checkpoints per task wave, 2-cycle review caps.
- **`hooks/`** and **`hooks.json`**: my own hook scripts from `~/.claude/hooks/` and the `settings.json` entries that run them. My writing rules and the hooks that check them come from the [longhand](https://github.com/cwaku/longhand) plugin, listed in `plugins.json`.

Pure config, no vendored skills — machine-managed skills (like Omarchy's desktop-config skill, which the distro installs itself) are excluded via `EXPORT_SKIP="omarchy"` when re-exporting.

## Setting up a new machine

```bash
git clone https://github.com/cwaku/belay.git
cd belay && ./install.sh                        # rope up

git clone https://github.com/cwaku/claude-dotfiles.git ~/claude-dotfiles
./scripts/import-setup.sh --from ~/claude-dotfiles   # interactive picker
# or --recommended / --all for non-interactive

codex login                                     # for the Codex review skills
```

The importer prompts per plugin and skill (recommended ones default to yes, the rest to no), merges into `~/.claude/settings.json` with a backup, and never overwrites existing skills or an existing `CLAUDE.md`.

## Notes

- Plugin *data* doesn't live here — a plugin's own database and per-project memory stay on each machine.
- Refresh this repo after changing your setup: run `EXPORT_SKIP="omarchy" ./scripts/export-setup.sh` in [Belay](https://github.com/cwaku/belay), copy `my-setup/`'s contents here, commit.
