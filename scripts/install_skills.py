#!/usr/bin/env python3
"""Install project skills into a Codex-compatible local skill directory.

The installer creates symlinks instead of copying files, so edits made under
this repository's `skills/` directory are reflected through the installed skill
path without re-running the installer.
"""

from __future__ import annotations

import argparse
import shutil
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
SKILL_ROOT = ROOT / "skills"
SKILL_GROUPS = ("atomic", "workflows")


def discover_skills() -> list[Path]:
    skills: list[Path] = []
    for group in SKILL_GROUPS:
        group_root = SKILL_ROOT / group
        if not group_root.is_dir():
            continue
        skills.extend(sorted(path for path in group_root.iterdir() if (path / "SKILL.md").is_file()))
    return skills


def install_skill(source: Path, target_root: Path, *, force: bool) -> None:
    destination = target_root / source.name
    if destination.exists() or destination.is_symlink():
        if not force:
            raise FileExistsError(f"already exists: {destination}; use --force to replace")
        if destination.is_dir() and not destination.is_symlink():
            shutil.rmtree(destination)
        else:
            destination.unlink()
    destination.symlink_to(source, target_is_directory=True)
    print(f"installed {source.name} -> {destination}")


def remove_stale_project_symlinks(target_root: Path, active_names: set[str]) -> None:
    """Remove renamed/deleted symlinks that still point into this project."""
    for destination in target_root.iterdir():
        if not destination.is_symlink() or destination.name in active_names:
            continue
        resolved_target = destination.resolve(strict=False)
        if resolved_target.is_relative_to(SKILL_ROOT):
            destination.unlink()
            print(f"removed stale project skill -> {destination}")


def main() -> int:
    parser = argparse.ArgumentParser(description="Symlink data-llm-wiki skills into a local Codex skill directory.")
    parser.add_argument("--target", default=str(Path.home() / ".agents" / "skills"))
    parser.add_argument("--force", action="store_true")
    parser.add_argument("--list", action="store_true", help="List discovered project skills without installing.")
    args = parser.parse_args()

    skills = discover_skills()
    if args.list:
        for skill in skills:
            print(skill.relative_to(ROOT))
        return 0

    target = Path(args.target).expanduser()
    target.mkdir(parents=True, exist_ok=True)
    remove_stale_project_symlinks(target, {skill.name for skill in skills})
    for skill in skills:
        install_skill(skill, target, force=args.force)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
