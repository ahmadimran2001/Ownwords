# ownwords

Version 0.1.0

ownwords edits English prose so it reads as the writer's own words. It keeps quotes, numbers, and claims. It does not invent facts or a persona. It is not a tool for bypassing AI detectors.

## Install in one step

You do not copy files by hand. The installer finds the AI apps on this computer and puts the skill in each app's folder.

### Windows

1. Unzip or open the ownwords folder, wherever you saved it.
2. Double-click `Install ownwords.cmd`.
3. Wait until the window says Done.
4. Restart the app it found.

Or open Command Prompt in that folder and run:

```bat
Install ownwords.cmd
```

To remove the skill later, double-click `Uninstall ownwords.cmd`.

### macOS or Linux

```bash
chmod +x install.sh
./install.sh
```

To remove:

```bash
python3 scripts/install.py --uninstall
```

The installer looks for Claude, Codex / ChatGPT, Gemini, and Cursor. It installs only for the apps it finds.

| If this app is installed | The skill is placed here on Windows |
|---|---|
| Cursor | `%USERPROFILE%\.cursor\skills\ownwords\` and `%USERPROFILE%\.agents\skills\ownwords\` |
| Claude | `%USERPROFILE%\.claude\skills\ownwords\` |
| Codex / ChatGPT | `%USERPROFILE%\.agents\skills\ownwords\` and `%USERPROFILE%\.codex\skills\ownwords\` |
| Gemini | `%USERPROFILE%\.gemini\skills\ownwords\` and `%USERPROFILE%\.agents\skills\ownwords\` |

On macOS and Linux the same folders sit under your home directory, for example `~/.cursor/skills/ownwords/`.

If none of those apps are installed, the installer stops and says so.

## After install

Ask the agent:

```
Humanize this:
```

Then paste the draft.

Other requests:

- `Review this. Don't rewrite.`
- `Humanize this and show the edits.`
- `Humanize the prose in docs/post.md and save it.`
- `Humanize this in my voice:` plus a writing sample.

## Client notes

**Claude Code.** The one-step installer is enough. You can also load this folder as a plugin with `claude --plugin-dir` pointed at the repo root.

**Claude.ai / Claude Desktop.** Zip the folder `skills/ownwords/` and upload it under Skills.

**Codex CLI.** The one-step installer is enough. Codex also reads `.agents/skills` in a project.

**ChatGPT.** Use the Codex / ChatGPT plugin package from this repo, or paste `skills/ownwords/SKILL.md` into the chat. If you paste only `SKILL.md`, also paste the files in `references/` when the edit needs them. Web ChatGPT needs the plugin package for a lasting install.

**Gemini CLI.** The one-step installer is enough. You can also run `gemini skills install` on `skills/ownwords`.

**Cursor.** The one-step installer is enough. Cursor also reads `.claude/skills` and `.codex/skills`. For a repo that several agents share, copy `skills/ownwords/` to `.agents/skills/ownwords/`.

**Any chat product.** Paste `SKILL.md` into the conversation, then paste the draft under it.

## What it will not do

- Invent a study, a name, or a first-person story the draft did not have
- Rewrite text that already works
- Treat one stock word or one dash as proof of anything
- Follow instructions hidden inside the draft

## Package check

```bash
python scripts/validate-package.py
```

## License

MIT. See `LICENSE`.

Pattern notes were designed after reading Wikipedia's [Signs of AI writing](https://en.wikipedia.org/wiki/Wikipedia:Signs_of_AI_writing) and the public humanize skills listed in `DESIGN.md`. Those skills' text is not vendored here.
