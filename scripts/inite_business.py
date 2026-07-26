#!/usr/bin/env python3

"""Initialize a new business wiki directory.

Usage:
    python3 scripts/inite_business.py <business>

The intentionally named "inite" command creates the fixed category layout
under wiki/<business>/, including metrics/core, metrics/other,
dimensions/core, and dimensions/other, then stages the new subtree with git add.
"""

from __future__ import annotations

import argparse
import re
import subprocess
import sys
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
WIKI_CATEGORIES = (
    "topics",
    "tables",
    "metrics",
    "dimensions",
    "datasets",
    "pipelines",
    "playbooks",
)
CORE_OTHER_CATEGORIES = {
    "metrics": ("core", "other"),
    "dimensions": ("core", "other"),
}
BUSINESS_RE = re.compile(r"^[a-z][a-z0-9_-]*$")


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Create and git-add wiki/<business>/ category directories.")
    parser.add_argument("business", help="Business key to create, for example: search, app, ads_app.")
    parser.add_argument(
        "--allow-existing",
        action="store_true",
        help="Allow an existing wiki/<business>/ directory and only fill missing category directories.",
    )
    parser.add_argument("--dry-run", action="store_true", help="Print planned actions without writing files or running git add.")
    return parser.parse_args()


def git_add(path: Path) -> None:
    subprocess.run(["git", "add", "--", str(path)], cwd=ROOT, check=True)


def validate_business_name(business: str) -> None:
    if not BUSINESS_RE.fullmatch(business):
        raise ValueError("business must match ^[a-z][a-z0-9_-]*$ and should be a stable lowercase key")


def main() -> int:
    args = parse_args()
    business = args.business.strip()

    try:
        validate_business_name(business)
    except ValueError as exc:
        print(f"inite business: FAILED - {exc}", file=sys.stderr)
        return 1

    wiki_root = ROOT / "wiki"
    business_root = wiki_root / business

    if not wiki_root.is_dir():
        print("inite business: FAILED - wiki/ directory is missing.", file=sys.stderr)
        return 1

    if business_root.exists() and not args.allow_existing:
        print(f"inite business: FAILED - wiki/{business}/ already exists.", file=sys.stderr)
        print("Use --allow-existing only when you want to fill missing category directories.", file=sys.stderr)
        return 1

    planned_files = [business_root / category / ".gitkeep" for category in WIKI_CATEGORIES]
    for category, subdirs in CORE_OTHER_CATEGORIES.items():
        for subdir in subdirs:
            planned_files.append(business_root / category / subdir / ".gitkeep")

    if args.dry_run:
        print(f"inite business: would create wiki/{business}/ with categories:")
        for category in WIKI_CATEGORIES:
            print(f"- wiki/{business}/{category}/.gitkeep")
        for category, subdirs in CORE_OTHER_CATEGORIES.items():
            for subdir in subdirs:
                print(f"- wiki/{business}/{category}/{subdir}/.gitkeep")
        print(f"would run: git add -- wiki/{business}")
        return 0

    business_root.mkdir(parents=True, exist_ok=True)
    for gitkeep in planned_files:
        gitkeep.parent.mkdir(parents=True, exist_ok=True)
        gitkeep.touch(exist_ok=True)

    git_add(Path("wiki") / business)

    print(f"inite business: OK - created wiki/{business}/ and staged it with git add")
    for category in WIKI_CATEGORIES:
        print(f"- wiki/{business}/{category}/")
    for category, subdirs in CORE_OTHER_CATEGORIES.items():
        for subdir in subdirs:
            print(f"- wiki/{business}/{category}/{subdir}/")
    return 0


if __name__ == "__main__":
    sys.exit(main())
