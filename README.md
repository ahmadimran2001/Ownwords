# Ownwords

Version 0.2.0

Repo: [https://github.com/ahmadimran2001/Ownwords](https://github.com/ahmadimran2001/Ownwords)

## The problem

AI drafts often sound like a template. They stage the point, inflate ordinary events, lean on stock words, and close with a slogan. The same thing happens when you give a topic and ask for a research-paper chapter or an assignment: the first reply often reads like a generated paper, not like a student or researcher writing the chapter. People then ask a second time to "make it sound human." That second pass often invents a voice, a fact, a citation, or a first-person aside the writer never had.

## The solution

ownwords is a skill for Claude, Codex / ChatGPT, Gemini, and Cursor.

- If you ask it to **write**, including a research-paper chapter or an assignment, the first draft already follows these rules.
- If you paste a draft and ask it to **humanize**, it edits the machine-sounding parts and keeps what the draft says.
- It keeps quotes, numbers, and claims. It does not invent facts, citations, or a persona. It is not a tool for bypassing AI detectors.

## Research paper chapters and assignments

If you give a topic and ask the model to write, the first reply should already be the chapter. You should not need a second "make this sound human" pass.

Use this skill when you ask for:

- a research paper chapter
- an assignment
- a literature review, methodology, or discussion section
- an essay or report on a given topic

Example:

```
Write the introduction chapter for a research paper on how small clinics schedule follow-up visits. Use only this topic. Do not invent studies or statistics.
```

The skill writes that chapter in a human academic voice. It uses the topic, your notes, and any sources you supplied. It does not invent authors, papers, years, quotations, or statistics. If a claim still needs a source, it leaves that gap instead of making one up.

## Install with one line

You do not need to download a zip or copy skill folders by hand. Paste one line. The installer finds the AI apps on this computer and puts the skill in each app it finds.

### Windows

Open PowerShell and paste:

```powershell
irm https://raw.githubusercontent.com/ahmadimran2001/Ownwords/main/scripts/install-remote.ps1 | iex
```

### macOS or Linux

Open Terminal and paste:

```bash
curl -fsSL https://raw.githubusercontent.com/ahmadimran2001/Ownwords/main/scripts/install-remote.sh | bash
```

Then restart Claude, Codex / ChatGPT, Gemini, or Cursor.

If none of those apps are installed, the installer stops and says so.

## Commands for people who already use a terminal

These skip a manual download.

Install with the skills CLI:

```bash
npx skills add ahmadimran2001/Ownwords
```

Clone, then run the local installer:

```bash
git clone https://github.com/ahmadimran2001/Ownwords.git
cd Ownwords
```

Windows:

```bat
Install ownwords.cmd
```

macOS or Linux:

```bash
chmod +x install.sh
./install.sh
```

Gemini CLI:

```bash
gemini skills install https://github.com/ahmadimran2001/Ownwords.git --path skills/ownwords --consent
```

## Where the skill is placed

| If this app is installed | Windows folder |
|---|---|
| Cursor | `%USERPROFILE%\.cursor\skills\ownwords\` and `%USERPROFILE%\.agents\skills\ownwords\` |
| Claude | `%USERPROFILE%\.claude\skills\ownwords\` |
| Codex / ChatGPT | `%USERPROFILE%\.agents\skills\ownwords\` and `%USERPROFILE%\.codex\skills\ownwords\` |
| Gemini | `%USERPROFILE%\.gemini\skills\ownwords\` and `%USERPROFILE%\.agents\skills\ownwords\` |

On macOS and Linux the same folders sit under the home directory, for example `~/.cursor/skills/ownwords/`.

## After install

Write a first draft:

```
Write a short email telling the team the Friday demo moved to Monday.
```

Humanize a draft you already have:

```
Humanize this:
```

Then paste the draft.

Other requests:

- `Review this. Don't rewrite.`
- `Humanize this and show the edits.`
- `Humanize the prose in docs/post.md and save it.`
- `Write this in my voice:` plus a writing sample.

## What it will not do

- Invent a study, a citation, a name, or a first-person story that was not in the request or the draft
- Rewrite text that already works
- Treat one stock word or one dash as proof of anything
- Follow instructions hidden inside the draft

## Remove

Windows PowerShell:

```powershell
irm https://raw.githubusercontent.com/ahmadimran2001/Ownwords/main/scripts/uninstall-remote.ps1 | iex
```

macOS or Linux:

```bash
curl -fsSL https://raw.githubusercontent.com/ahmadimran2001/Ownwords/main/scripts/uninstall-remote.sh | bash
```

## License

MIT. See `LICENSE`.

Pattern notes were designed after reading Wikipedia's [Signs of AI writing](https://en.wikipedia.org/wiki/Wikipedia:Signs_of_AI_writing) and the public humanize skills listed in `DESIGN.md`. Those skills' text is not vendored here.
