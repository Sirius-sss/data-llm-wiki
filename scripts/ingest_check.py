#!/usr/bin/env python3

"""Minimal ingest guard with before/after rollback snapshots.

Checks only the mechanical ingest rules:

- one ingest may touch wiki pages for at most one business;
- any wiki ingest must include an updated WIKI-LOG.md;
- ingest starts with a before snapshot, then finishes with an after snapshot;
- WIKI-LOG.md entries are prepended immediately after the # Change Log heading;
- rollback restores only saved paths and refuses to overwrite later manual edits;
- only the newest five finished versions are kept.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import re
import shutil
import subprocess
import sys
from datetime import datetime
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
LOG_FILE = Path("WIKI-LOG.md")
VERSION_ROOT = Path(".ingest-versions")
KEEP_FINISHED_VERSIONS = 5
WIKI_CATEGORIES = {"topics", "tables", "metrics", "dimensions", "datasets", "pipelines", "playbooks"}


def git(args: list[str], *, check: bool = True, data: bytes | None = None) -> subprocess.CompletedProcess:
    return subprocess.run(["git", *args], cwd=ROOT, check=check, input=data, capture_output=True)


def git_text(args: list[str], *, check: bool = True) -> str:
    return git(args, check=check).stdout.decode("utf-8", errors="replace")


def rel_path(value: str | Path) -> Path:
    path = Path(value)
    return path.resolve().relative_to(ROOT) if path.is_absolute() else path


def expand_inputs(values: list[str]) -> list[Path]:
    seen: set[Path] = set()
    result: list[Path] = []
    for value in values:
        rel = rel_path(value)
        abs_path = ROOT / rel
        paths = sorted(p.relative_to(ROOT) for p in abs_path.rglob("*") if p.is_file()) if abs_path.is_dir() else [rel]
        for path in paths:
            if path not in seen:
                seen.add(path)
                result.append(path)
    return result


def path_has_git_change(path: Path) -> bool:
    return bool(git_text(["status", "--porcelain", "--", str(path)]).strip())


def path_is_tracked(path: Path) -> bool:
    return git(["ls-files", "--error-unmatch", "--", str(path)], check=False).returncode == 0


def file_sha(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def safe_name(value: str) -> str:
    return re.sub(r"[^A-Za-z0-9_.-]+", "-", value.strip()).strip("-._") or "ingest"


def wiki_business(path: Path, errors: list[str]) -> str | None:
    if not path.parts or path.parts[0] != "wiki":
        return None
    if len(path.parts) < 3:
        errors.append(f"{path}: wiki files must live under wiki/<business>/<category>/.")
        return None
    business, category = path.parts[1], path.parts[2]
    if business in WIKI_CATEGORIES:
        errors.append(f"{path}: flat wiki/{business}/ paths are not allowed; use wiki/<business>/...")
        return None
    if category not in WIKI_CATEGORIES:
        errors.append(f"{path}: unknown wiki category '{category}'.")
        return business
    return None if business == "common" else business


def path_summary(paths: list[Path], *, require_log: bool) -> tuple[set[str], bool, list[str]]:
    errors: list[str] = []
    businesses = {business for path in paths if (business := wiki_business(path, errors))}
    wiki_touched = any(path.parts and path.parts[0] == "wiki" for path in paths)
    log_in_inputs = LOG_FILE in paths

    if wiki_touched and len(businesses) > 1:
        errors.append(f"one ingest may touch only one business; got: {', '.join(sorted(businesses))}.")
    if require_log:
        if wiki_touched:
            if not log_in_inputs:
                errors.append("wiki/ changed during ingest, but WIKI-LOG.md was not included.")
            elif not path_has_git_change(LOG_FILE):
                errors.append("wiki/ changed during ingest, but WIKI-LOG.md has no git-visible change.")
        elif log_in_inputs:
            errors.append("WIKI-LOG.md may change only together with wiki/ paths.")

    for path in paths:
        if require_log and not (ROOT / path).exists() and not path_has_git_change(path):
            errors.append(f"{path}: path does not exist and has no git-visible change.")
    return businesses, wiki_touched, errors


def version_dirs(*, include_pending: bool = True) -> list[Path]:
    root = ROOT / VERSION_ROOT
    if not root.is_dir():
        return []
    result = []
    for path in root.iterdir():
        manifest_path = path / "manifest.json"
        if not manifest_path.is_file():
            continue
        if include_pending or read_manifest(path).get("status") != "pending":
            result.append(path)
    return sorted(result, key=lambda p: p.name, reverse=True)


def read_manifest(version_dir: Path) -> dict:
    return json.loads((version_dir / "manifest.json").read_text(encoding="utf-8"))


def write_manifest(version_dir: Path, manifest: dict) -> None:
    (version_dir / "manifest.json").write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def latest_version_dir() -> Path | None:
    for version_dir in version_dirs(include_pending=False):
        manifest = read_manifest(version_dir)
        if not manifest.get("rolled_back_at"):
            return version_dir
    return None


def latest_pending_dir(paths: list[Path]) -> Path | None:
    wanted = [str(path) for path in paths]
    for version_dir in version_dirs(include_pending=True):
        manifest = read_manifest(version_dir)
        if manifest.get("status") == "pending" and manifest.get("paths") == wanted:
            return version_dir
    return None


def snapshot(version_dir: Path, name: str, paths: list[Path]) -> list[dict]:
    items = []
    for path in paths:
        source = ROOT / path
        item = {"path": str(path), "exists": source.is_file()}
        if source.is_file():
            target = version_dir / name / path
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(source, target)
            item["sha256"] = file_sha(source)
        items.append(item)
    return items


def snapshot_matches(items: list[dict]) -> bool:
    for item in items:
        path = ROOT / item["path"]
        if not item.get("exists"):
            if path.exists():
                return False
            continue
        if not path.is_file() or file_sha(path) != item.get("sha256"):
            return False
    return True


def snapshot_text(version_dir: Path, name: str, path: Path) -> str:
    source = version_dir / name / path
    return source.read_text(encoding="utf-8") if source.is_file() else ""


def log_body_start(text: str) -> int | None:
    if not text.startswith("# Change Log"):
        return None
    first_line_end = text.find("\n")
    if first_line_end == -1:
        return len(text)
    return first_line_end + 1


def validate_wiki_log_prepend(version_dir: Path, paths: list[Path]) -> list[str]:
    if LOG_FILE not in paths:
        return []

    before = snapshot_text(version_dir, "before", LOG_FILE)
    after = (ROOT / LOG_FILE).read_text(encoding="utf-8") if (ROOT / LOG_FILE).is_file() else ""
    before_start = log_body_start(before)
    after_start = log_body_start(after)
    errors: list[str] = []

    if before_start is None or after_start is None:
        return ["WIKI-LOG.md must start with '# Change Log'."]

    before_tail = before[before_start:]
    after_tail = after[after_start:]
    if not after_tail.endswith(before_tail):
        errors.append("WIKI-LOG.md new ingest entry must be prepended immediately after '# Change Log', not appended or mixed into older entries.")
        return errors

    inserted = after_tail[: len(after_tail) - len(before_tail)] if before_tail else after_tail
    if not inserted.strip():
        errors.append("WIKI-LOG.md has no new prepended ingest entry.")
        return errors
    if not inserted.lstrip().startswith("## "):
        errors.append("WIKI-LOG.md prepended content must start with a level-2 ingest heading, e.g. '## YYYY-MM-DD-timestamp'.")
        return errors
    first_heading = inserted.lstrip().splitlines()[0]
    if not re.match(r"^## \d{4}-\d{2}-\d{2}-.+", first_heading):
        errors.append("WIKI-LOG.md newest ingest heading must use '## YYYY-MM-DD-timestamp'.")
    return errors


def restore_snapshot(version_dir: Path, items: list[dict], name: str) -> None:
    tracked = [Path(item["path"]) for item in items if path_is_tracked(Path(item["path"]))]
    if tracked:
        git(["restore", "--staged", "--", *map(str, tracked)], check=False)

    for item in items:
        path = ROOT / item["path"]
        if item.get("exists"):
            source = version_dir / name / item["path"]
            path.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(source, path)
        elif path.exists():
            path.unlink()
            remove_empty_parents(path)


def begin_version(paths: list[Path]) -> int:
    businesses, _, errors = path_summary(paths, require_log=False)
    if errors:
        print("ingest begin: FAILED", file=sys.stderr)
        for error in errors:
            print(f"- {error}", file=sys.stderr)
        return 1

    now = datetime.now()
    suffix = safe_name(",".join(sorted(businesses)) or "raw-infra")
    version_id = f"{now:%Y%m%d-%H%M%S}-{suffix}"
    version_dir = ROOT / VERSION_ROOT / version_id
    version_dir.mkdir(parents=True, exist_ok=False)
    manifest = {
        "version_id": version_id,
        "status": "pending",
        "created_at": now.strftime("%Y-%m-%dT%H:%M:%S"),
        "base_head": git_text(["rev-parse", "HEAD"], check=False).strip() or "unknown",
        "businesses": sorted(businesses),
        "paths": [str(path) for path in paths],
        "before": snapshot(version_dir, "before", paths),
    }
    write_manifest(version_dir, manifest)
    print(f"started ingest version: {version_id}")
    print(f"finish command: python3 scripts/ingest_check.py --finish-version {version_id} <paths...>")
    return 0


def prune_finished_versions(keep: int = KEEP_FINISHED_VERSIONS) -> list[str]:
    finished = [p for p in version_dirs(include_pending=False) if read_manifest(p).get("status") != "pending"]
    removed = []
    for version_dir in finished[keep:]:
        removed.append(version_dir.name)
        shutil.rmtree(version_dir)
    return removed


def finish_version(version_id: str | None, paths: list[Path]) -> tuple[str | None, bool, list[str]]:
    version_dir = (ROOT / VERSION_ROOT / version_id) if version_id else latest_pending_dir(paths)
    if not version_dir or not (version_dir / "manifest.json").is_file():
        return None, False, ["no matching pending before snapshot; run scripts/ingest_check.py --begin before editing."]

    manifest = read_manifest(version_dir)
    if manifest.get("status") != "pending":
        return manifest.get("version_id"), False, []
    if manifest.get("paths") != [str(path) for path in paths]:
        return None, False, ["finish paths do not match the pending before snapshot paths."]

    log_errors = validate_wiki_log_prepend(version_dir, paths)
    if log_errors:
        return None, False, log_errors

    before = manifest.get("before", [])
    after = snapshot(version_dir, "after", paths)
    checksum = hashlib.sha256(json.dumps({"before": before, "after": after}, sort_keys=True).encode()).hexdigest()
    manifest.update(
        {
            "status": "finished",
            "finished_at": datetime.now().strftime("%Y-%m-%dT%H:%M:%S"),
            "after": after,
            "checksum": checksum,
            "rollback_command": "python3 scripts/ingest_check.py --rollback-version latest",
        }
    )
    write_manifest(version_dir, manifest)
    prune_finished_versions()
    return manifest.get("version_id"), True, []


def resolve_version(value: str) -> Path | None:
    if value == "latest":
        return latest_version_dir()
    candidate = ROOT / VERSION_ROOT / value
    return candidate if (candidate / "manifest.json").is_file() else None


def remove_empty_parents(path: Path) -> None:
    parent = path.parent
    while parent != ROOT and parent.exists():
        try:
            parent.rmdir()
        except OSError:
            break
        parent = parent.parent


def legacy_rollback(version_dir: Path, manifest: dict) -> int:
    paths = [Path(p) for p in manifest.get("paths", [])]
    patch = (version_dir / manifest.get("patch_file", "after.patch")).read_bytes()
    current_patch = git(["diff", "--binary", "HEAD", "--", *map(str, paths)]).stdout
    if current_patch != patch:
        print("ingest rollback: refused because current changes no longer match the saved version.", file=sys.stderr)
        return 1
    for item in manifest.get("untracked", []):
        path = ROOT / item["path"]
        if not path.is_file() or file_sha(path) != item.get("sha256"):
            print(f"ingest rollback: refused because untracked path changed after save: {item['path']}", file=sys.stderr)
            return 1
    tracked = [p for p in paths if path_is_tracked(p)]
    if tracked:
        git(["restore", "--staged", "--", *map(str, tracked)], check=False)
    if patch:
        git(["apply", "-R", "--binary", "--whitespace=nowarn"], data=patch)
    for item in manifest.get("untracked", []):
        path = ROOT / item["path"]
        if path.exists():
            path.unlink()
            remove_empty_parents(path)
    manifest["rolled_back_at"] = datetime.now().strftime("%Y-%m-%dT%H:%M:%S")
    write_manifest(version_dir, manifest)
    print(f"ingest rollback: restored version {manifest.get('version_id', version_dir.name)}")
    return 0


def rollback(value: str) -> int:
    version_dir = resolve_version(value)
    if not version_dir:
        print(f"ingest rollback: no saved version found for '{value}'.", file=sys.stderr)
        return 1
    manifest = read_manifest(version_dir)
    if "before" not in manifest or "after" not in manifest:
        return legacy_rollback(version_dir, manifest)
    if not snapshot_matches(manifest["after"]):
        print("ingest rollback: refused because current files no longer match the saved after snapshot.", file=sys.stderr)
        print("This protects later manual edits. Review manually or save a new version first.", file=sys.stderr)
        return 1
    restore_snapshot(version_dir, manifest["before"], "before")
    manifest["rolled_back_at"] = datetime.now().strftime("%Y-%m-%dT%H:%M:%S")
    write_manifest(version_dir, manifest)
    print(f"ingest rollback: restored version {manifest.get('version_id', version_dir.name)}")
    return 0


def rollback_wiki_paths(paths: list[Path]) -> None:
    wiki_paths = sorted({p for p in paths if p.parts and p.parts[0] == "wiki"})
    tracked = [p for p in wiki_paths if path_is_tracked(p)]
    if tracked:
        git(["restore", "--staged", "--worktree", "--source=HEAD", "--", *map(str, tracked)])
    for path in wiki_paths:
        abs_path = ROOT / path
        if not path_is_tracked(path) and abs_path.exists():
            shutil.rmtree(abs_path) if abs_path.is_dir() else abs_path.unlink()


def stage_on_pass(paths: list[Path]) -> None:
    stage_set = sorted({p for p in paths if p.parts and p.parts[0] == "wiki"})
    if path_has_git_change(LOG_FILE):
        stage_set.append(LOG_FILE)
    if stage_set:
        git(["add", "--", *map(str, dict.fromkeys(stage_set))])


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Check a wiki ingest and save/rollback a path-scoped ingest version.")
    parser.add_argument("paths", nargs="*", help="Changed paths from this ingest. Include WIKI-LOG.md for wiki changes.")
    parser.add_argument("--begin", action="store_true", help="Save a before snapshot before editing ingest paths.")
    parser.add_argument("--finish-version", metavar="VERSION", help="Finish the named pending before snapshot after ingest.")
    parser.add_argument("--rollback-version", metavar="VERSION_OR_LATEST", help="Rollback a saved ingest version.")
    parser.add_argument("--no-save-version", action="store_true", help="Check only; skip finishing/saving .ingest-versions.")
    parser.add_argument("--rollback-wiki-on-fail", action="store_true", help="Restore provided wiki paths to HEAD if the check fails.")
    parser.add_argument("--stage-on-pass", action="store_true", help="Stage passing wiki paths plus WIKI-LOG.md.")
    return parser.parse_args()


def main() -> int:
    args = parse_args()
    paths = expand_inputs(args.paths)
    if args.rollback_version:
        if paths:
            print("ingest rollback: do not pass paths when rolling back.", file=sys.stderr)
            return 1
        return rollback(args.rollback_version)
    if not paths:
        print("ingest check: FAILED", file=sys.stderr)
        print("- no paths were provided.", file=sys.stderr)
        return 1
    if args.begin:
        return begin_version(paths)

    businesses, wiki_touched, errors = path_summary(paths, require_log=True)
    if errors:
        if args.rollback_wiki_on_fail:
            rollback_wiki_paths(paths)
        print("ingest check: FAILED", file=sys.stderr)
        for error in errors:
            print(f"- {error}", file=sys.stderr)
        return 1

    if args.stage_on_pass and wiki_touched:
        stage_on_pass(paths)

    version_id = None
    created = False
    if wiki_touched and not args.no_save_version:
        version_id, created, errors = finish_version(args.finish_version, paths)
        if errors:
            print("ingest check: FAILED", file=sys.stderr)
            for error in errors:
                print(f"- {error}", file=sys.stderr)
            return 1

    print(f"ingest check: OK ({', '.join(sorted(businesses)) if businesses else 'raw/infra only'})")
    if version_id:
        suffix = "" if created else " (already current)"
        print(f"saved ingest version: {version_id}{suffix}")
        print("rollback command: python3 scripts/ingest_check.py --rollback-version latest")
        print(f"version retention: kept newest {KEEP_FINISHED_VERSIONS} finished versions")
    elif wiki_touched and not args.no_save_version:
        print("saved ingest version: skipped (no matching before snapshot)")
    if args.stage_on_pass and wiki_touched:
        print("staged: wiki paths from this ingest plus WIKI-LOG.md")
    return 0


if __name__ == "__main__":
    sys.exit(main())
