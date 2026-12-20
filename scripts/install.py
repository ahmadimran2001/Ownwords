#!/usr/bin/env python3
"""Detect installed AI apps and install ownwords into their skill folders."""

from __future__ import annotations

import argparse
import os
import shutil
import sys
from pathlib import Path

SKILL_NAME = "ownwords"
REPO_ROOT = Path(__file__).resolve().parent.parent
SOURCE = REPO_ROOT / "skills" / SKILL_NAME


def home_dir(override: str | None) -> tuple[Path, bool]:
    if override:
        return Path(override).expanduser().resolve(), False
    env_home = os.environ.get("OWNWORDS_HOME")
    if env_home:
        return Path(env_home).expanduser().resolve(), False
    return Path.home(), True


def command_exists(name: str) -> bool:
    return shutil.which(name) is not None


def exists_any(paths: list[Path | None]) -> bool:
    return any(path is not None and path.exists() for path in paths)


def detect_clients(home: Path, real_machine: bool) -> dict[str, bool]:
    appdata = Path(os.environ["APPDATA"]) if real_machine and os.environ.get("APPDATA") else None
    local = Path(os.environ["LOCALAPPDATA"]) if real_machine and os.environ.get("LOCALAPPDATA") else None

    cursor = exists_any(
        [
            home / ".cursor",
            appdata / "Cursor" if appdata else None,
            local / "Programs" / "cursor" if local else None,
        ]
    ) or (real_machine and command_exists("cursor"))

    claude = exists_any(
        [
            home / ".claude",
            appdata / "Claude" if appdata else None,
            local / "AnthropicClaude" if local else None,
            local / "Programs" / "Claude" if local else None,
        ]
    ) or (real_machine and command_exists("claude"))

    codex = exists_any(
        [
            home / ".codex",
            home / ".agents",
            local / "OpenAI" if local else None,
            appdata / "ChatGPT" if appdata else None,
            local / "Programs" / "ChatGPT" if local else None,
        ]
    ) or (real_machine and (command_exists("codex") or command_exists("chatgpt")))

    gemini = exists_any([home / ".gemini"]) or (real_machine and command_exists("gemini"))

    return {
        "Cursor": cursor,
        "Claude": claude,
        "Codex / ChatGPT": codex,
        "Gemini": gemini,
    }


def install_destinations(home: Path, clients: dict[str, bool]) -> list[Path]:
    dests: list[Path] = []
    if clients["Cursor"]:
        dests.extend(
            [
                home / ".cursor" / "skills" / SKILL_NAME,
                home / ".agents" / "skills" / SKILL_NAME,
            ]
        )
    if clients["Claude"]:
        dests.append(home / ".claude" / "skills" / SKILL_NAME)
    if clients["Codex / ChatGPT"]:
        dests.extend(
            [
                home / ".agents" / "skills" / SKILL_NAME,
                home / ".codex" / "skills" / SKILL_NAME,
            ]
        )
    if clients["Gemini"]:
        dests.extend(
            [
                home / ".gemini" / "skills" / SKILL_NAME,
                home / ".agents" / "skills" / SKILL_NAME,
            ]
        )

    unique: list[Path] = []
    for dest in dests:
        if dest not in unique:
            unique.append(dest)
    return unique


def all_known_destinations(home: Path) -> list[Path]:
    return [
        home / ".cursor" / "skills" / SKILL_NAME,
        home / ".claude" / "skills" / SKILL_NAME,
        home / ".agents" / "skills" / SKILL_NAME,
        home / ".gemini" / "skills" / SKILL_NAME,
        home / ".codex" / "skills" / SKILL_NAME,
    ]


def copy_skill(dest: Path, dry_run: bool) -> None:
    if dry_run:
        print(f"  Would install to {dest}")
        return
    dest.parent.mkdir(parents=True, exist_ok=True)
    if dest.exists():
        shutil.rmtree(dest)
    shutil.copytree(SOURCE, dest)
    print(f"  {dest}")


def remove_skill(dest: Path, dry_run: bool) -> None:
    if dry_run:
        print(f"Would remove {dest}")
        return
    shutil.rmtree(dest)
    print(f"Removed {dest}")


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Detect Claude, Codex/ChatGPT, Gemini, and Cursor, then install ownwords."
    )
    parser.add_argument("--uninstall", action="store_true", help="Remove installed copies")
    parser.add_argument("--dry-run", action="store_true", help="Print actions only")
    parser.add_argument("--home", help="Override the home directory (for testing)")
    args = parser.parse_args()

    if not SOURCE.is_dir() or not (SOURCE / "SKILL.md").is_file():
        print("The skill files are missing from this download.", file=sys.stderr)
        print("Keep the installer in the same folder as the skills folder, then run it again.")
        return 1

    home, real_machine = home_dir(args.home)
    print("ownwords installer")
    print()

    if args.uninstall:
        removed = False
        for dest in all_known_destinations(home):
            if dest.exists():
                remove_skill(dest, args.dry_run)
                removed = True
        print()
        if removed:
            print("Done. Restart Claude, Codex, ChatGPT, Gemini, or Cursor if they are open.")
        else:
            print("No installed copies were found.")
        return 0

    clients = detect_clients(home, real_machine)
    print("Looking for Claude, Codex / ChatGPT, Gemini, and Cursor...")
    print()
    for name, found in clients.items():
        print(f"{'Found:    ' if found else 'Not found:'} {name}")
    print()

    if not any(clients.values()):
        print("None of those apps were found on this computer.")
        print("Install Claude, Codex / ChatGPT, Gemini, or Cursor, then run this again.")
        return 1

    print("Installing the skill into:")
    for dest in install_destinations(home, clients):
        copy_skill(dest, args.dry_run)

    print()
    print("Done. Restart the app, then ask: Humanize this:")
    return 0


if __name__ == "__main__":
    sys.exit(main())
