#!/usr/bin/env python3
"""Check ownwords package shape. Exit 0 on success."""

from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SKILL_DIR = ROOT / "skills" / "ownwords"
SKILL = SKILL_DIR / "SKILL.md"
PATTERNS = SKILL_DIR / "references" / "patterns.md"
README = ROOT / "README.md"
CHANGELOG = ROOT / "CHANGELOG.md"
VERSION = "0.2.0"
WORD_CAP = 5000
LINE_CAP = 500


def fail(message: str) -> None:
    print(f"FAIL: {message}")
    raise SystemExit(1)


def main() -> int:
    if SKILL_DIR.name != "ownwords":
        fail("skill folder must be named ownwords")
    if not SKILL.is_file():
        fail("SKILL.md missing")

    text = SKILL.read_text(encoding="utf-8")
    if not text.startswith("---"):
        fail("SKILL.md missing frontmatter")
    if not re.search(r"(?m)^name:\s*ownwords\s*$", text):
        fail("frontmatter name must be ownwords")
    if "ai-detection" in text.lower():
        fail("SKILL.md must not use the ai-detection keyword")
    if "allowed-tools" in text:
        fail("shared SKILL.md must not set allowed-tools")
    if "disable-model-invocation" in text:
        fail("shared SKILL.md must not set disable-model-invocation")

    body = text.split("---", 2)[-1]
    words = re.findall(r"\S+", body)
    lines = text.splitlines()
    if len(lines) > LINE_CAP:
        fail(f"SKILL.md has {len(lines)} lines; cap is {LINE_CAP}")
    if len(words) > WORD_CAP:
        fail(f"SKILL.md body has {len(words)} words; cap is {WORD_CAP}")

    skill_ids = set(re.findall(r"(?m)^(\d+)\.\s", body))
    pattern_text = PATTERNS.read_text(encoding="utf-8")
    pattern_ids = re.findall(r"(?m)^###\s+(\d+)\.", pattern_text)
    if len(pattern_ids) != len(set(pattern_ids)):
        fail("pattern ids in patterns.md are not unique")
    missing = [pid for pid in sorted(skill_ids, key=int) if pid not in pattern_ids]
    extra = [pid for pid in pattern_ids if pid not in skill_ids]
    if missing:
        fail(f"SKILL.md ids missing from patterns.md: {missing}")
    if extra:
        fail(f"patterns.md ids missing from SKILL.md: {extra}")
    for needed in ("49", "50", "51", "52", "53", "54"):
        if needed not in pattern_ids:
            fail(f"Wikipedia-derived pattern {needed} missing")
    if "penguin" in pattern_text.lower() or "penguin" in text.lower():
        fail("penguin subsection must be absent")

    readme = README.read_text(encoding="utf-8")
    changelog = CHANGELOG.read_text(encoding="utf-8")
    if VERSION not in readme or VERSION not in changelog:
        fail("version 0.2.0 must appear in README and CHANGELOG")

    required = [
        SKILL_DIR / "references" / "vocabulary.md",
        SKILL_DIR / "references" / "genres.md",
        SKILL_DIR / "references" / "preservation.md",
        SKILL_DIR / "examples" / "edits.md",
        ROOT / "Install ownwords.cmd",
        ROOT / "scripts" / "install.py",
        ROOT / "scripts" / "install-remote.ps1",
        ROOT / "scripts" / "install-remote.sh",
        ROOT / "scripts" / "uninstall-remote.ps1",
        ROOT / "scripts" / "uninstall-remote.sh",
    ]
    if "ahmadimran2001/Ownwords" not in readme:
        fail("README must name the GitHub repo")
    if "The problem" not in readme or "The solution" not in readme:
        fail("README must state the problem and the solution")
    if "write" not in text.lower():
        fail("SKILL.md must include write mode")
    for path in required:
        if not path.is_file():
            fail(f"missing {path.relative_to(ROOT)}")

    print("OK")
    print(f"SKILL.md lines: {len(lines)}")
    print(f"SKILL.md body words: {len(words)}")
    print(f"Patterns: {len(pattern_ids)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
