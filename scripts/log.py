#!/usr/bin/env python3
"""Local engineering change log helper.

Usage:
  scripts/log.py "brief change summary"
  scripts/log.py --check

The script writes local-only logs to log/YYYY-MM-DD.log. The log directory is
ignored by git; this script is tracked so the workflow is reusable.
"""

from __future__ import annotations

import argparse
import subprocess
import sys
from datetime import datetime
from pathlib import Path


REPO_ROOT = Path(__file__).resolve().parents[1]
LOG_DIR = REPO_ROOT / "log"

ENGINEERING_PREFIXES = (
    "skills/",
    "scripts/",
    "template/",
)
ENGINEERING_FILES = {
    ".gitignore",
    "README.md",
    "AGENTS.md",
    "skills/INDEX.md",
}


def run_git_status() -> list[str]:
    result = subprocess.run(
        ["git", "status", "--porcelain=v1", "-uall"],
        cwd=REPO_ROOT,
        check=True,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        text=True,
    )
    return [line for line in result.stdout.splitlines() if line]


def changed_paths(status_lines: list[str]) -> set[str]:
    paths: set[str] = set()
    for line in status_lines:
        path = line[3:]
        if " -> " in path:
            old_path, new_path = path.split(" -> ", 1)
            paths.add(old_path)
            paths.add(new_path)
        else:
            paths.add(path)
    return paths


def is_engineering_path(path: str) -> bool:
    if path.startswith("log/") or path == ".local-change.log":
        return False
    return path in ENGINEERING_FILES or path.startswith(ENGINEERING_PREFIXES)


def today_log_path() -> Path:
    return LOG_DIR / f"{datetime.now().date().isoformat()}.log"


def write_log(message: str) -> Path:
    LOG_DIR.mkdir(parents=True, exist_ok=True)
    log_path = today_log_path()
    timestamp = datetime.now().isoformat(timespec="seconds")
    with log_path.open("a", encoding="utf-8") as fp:
        fp.write(f"[{timestamp}] {message.strip()}\n")
    return log_path


def check_log() -> int:
    paths = changed_paths(run_git_status())
    engineering_changes = sorted(path for path in paths if is_engineering_path(path))

    if not engineering_changes:
        print("ok: no engineering changes detected")
        return 0

    log_path = today_log_path()
    if not log_path.exists():
        print(f"missing local log: {log_path.relative_to(REPO_ROOT)}", file=sys.stderr)
        print("Engineering paths changed:", file=sys.stderr)
        for path in engineering_changes:
            print(f"- {path}", file=sys.stderr)
        return 1

    existing_paths = [REPO_ROOT / path for path in engineering_changes if (REPO_ROOT / path).exists()]
    newest_change_mtime = max((path.stat().st_mtime for path in existing_paths), default=0)
    if log_path.stat().st_mtime + 1 < newest_change_mtime:
        print(f"local log is older than latest engineering change: {log_path.relative_to(REPO_ROOT)}", file=sys.stderr)
        print("Run scripts/log.py with a brief summary before handoff.", file=sys.stderr)
        print("Engineering paths changed:", file=sys.stderr)
        for path in engineering_changes:
            print(f"- {path}", file=sys.stderr)
        return 1

    print(f"ok: local engineering log is up to date ({log_path.relative_to(REPO_ROOT)})")
    return 0


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Write or check local engineering change logs.")
    parser.add_argument("message", nargs="*", help="Change summary to append to today's local log.")
    parser.add_argument("--check", action="store_true", help="Check that engineering changes have a fresh local log.")
    return parser.parse_args()


def main() -> int:
    args = parse_args()
    if args.check:
        return check_log()

    message = " ".join(args.message).strip()
    if not message:
        print("Provide a log message, or use --check.", file=sys.stderr)
        return 2

    log_path = write_log(message)
    print(f"wrote {log_path.relative_to(REPO_ROOT)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
