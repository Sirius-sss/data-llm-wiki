#!/usr/bin/env python3

"""Validate ingest hard rules for the repository.

This script validates one declared change set at a time. It checks directory
layout, wiki page placement, frontmatter, cross-business links, and the
coupling between `wiki/` changes and `WIKI-LOG.md` updates. `WIKI-LOG.md`
supports both the current table-style append format and a legacy key-value
append format so old entries do not need to be rewritten immediately.

Important: the enforcement strength depends on the input path set. If you want
this to be non-bypassable, call it from a pre-commit hook or CI job that
collects changed files from git automatically instead of relying on manual
arguments.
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
RAW_DIRS = {
    "onepagers",
    "prds",
    "references",
    "code",
}
WIKI_DIRS = {
    "topics",
    "tables",
    "metrics",
    "dimensions",
    "datasets",
    "pipelines",
    "playbooks",
}
CORE_OTHER_CATEGORIES = {
    "metrics",
    "dimensions",
}
CORE_OTHER_DIRS = {
    "core",
    "other",
}
CATEGORY_TYPES = {
    "topics": "topic",
    "tables": "table",
    "metrics": "metric",
    "dimensions": "dimension",
    "datasets": "dataset",
    "pipelines": "pipeline",
    "playbooks": "playbook",
}
LOG_FILE = Path("WIKI-LOG.md")
INGEST_VERSION_DIR = Path(".ingest-versions")
LOG_LEGACY_REQUIRED_KEYS = {
    "scope",
    "summary",
    "reason",
    "manual_conflict_or_restructure",
}
LOG_TITLE = "# Change Log"
LOG_TABLE_REQUIRED_HEADINGS = (
    "### 本次 ingest 的来源文件",
    "### 本次修改 / 新增的 wiki 文件",
    "### 本次修改的原因",
    "### 本次修改的冲突点和解决方式",
)
LOG_TABLE_REQUIRED_MARKERS = (
    "| 文件名 | 链接 |",
    "| 文件名 | 链接 | 具体修改内容 |",
)
LINK_RE = re.compile(r"\[[^\]]+\]\(([^)]+)\)")
FORBIDDEN_LINK_PREFIXES = (
    f"{ROOT}/",
    "/Users/",
    "Users/",
    "/absolute/path/to/",
)
FORBIDDEN_REPO_ROOT_DIRS = {"Users"}


def git_run(args: list[str], check: bool = True) -> subprocess.CompletedProcess[str]:
    """Run a git command from the repository root and capture its output."""
    return subprocess.run(
        ["git", *args],
        cwd=ROOT,
        check=check,
        capture_output=True,
        text=True,
    )


def git_run_bytes(args: list[str], check: bool = True, input_bytes: bytes | None = None) -> subprocess.CompletedProcess[bytes]:
    """Run a git command from the repository root and capture bytes output."""
    return subprocess.run(
        ["git", *args],
        cwd=ROOT,
        check=check,
        input=input_bytes,
        capture_output=True,
    )


def git_output(args: list[str]) -> list[str]:
    """Return stripped stdout lines for simple git listing commands."""
    result = git_run(args)
    return [line.strip() for line in result.stdout.splitlines() if line.strip()]


def normalize_path(path_str: str) -> Path:
    """Convert an absolute or relative input path into a repo-relative path."""
    path = Path(path_str)
    if path.is_absolute():
        return path.resolve().relative_to(ROOT)
    return path


def repo_relative(path: Path) -> Path:
    """Normalize any path-like value into a path relative to the repo root."""
    if path.is_absolute():
        return path.resolve().relative_to(ROOT)
    return path


def expand_inputs(inputs: list[str]) -> list[Path]:
    """Expand directory arguments into concrete file paths while keeping order stable."""
    expanded: list[Path] = []
    seen: set[Path] = set()

    for item in inputs:
        rel = normalize_path(item)
        abs_path = ROOT / rel
        if abs_path.is_dir():
            candidates = sorted(path for path in abs_path.rglob("*") if path.is_file())
            for candidate in candidates:
                candidate_rel = candidate.resolve().relative_to(ROOT)
                if candidate_rel not in seen:
                    expanded.append(candidate_rel)
                    seen.add(candidate_rel)
            continue

        if rel not in seen:
            expanded.append(rel)
            seen.add(rel)

    return expanded


def parse_args() -> argparse.Namespace:
    """Parse CLI arguments for validation and optional recovery/staging helpers."""
    parser = argparse.ArgumentParser(
        description=(
            "Validate ingest hard rules for the current change set. "
            "On a passing wiki ingest, save a rollback version under .ingest-versions/. "
            "Use --rollback-version latest to undo the last saved ingest when the user asks for ingest roll back."
        )
    )
    parser.add_argument(
        "paths",
        nargs="*",
        help="Repository-relative or absolute paths changed by this ingest. Pass WIKI-LOG.md when wiki/ changes.",
    )
    parser.add_argument(
        "--rollback-version",
        metavar="VERSION_ID_OR_LATEST",
        help="Roll back a saved ingest version. Use 'latest' for the newest non-rolled-back version.",
    )
    parser.add_argument(
        "--no-save-version",
        action="store_true",
        help="Do not save a rollback version after a passing wiki ingest check.",
    )
    parser.add_argument(
        "--rollback-wiki-on-fail",
        action="store_true",
        help="Restore only the wiki paths from this ingest back to HEAD if validation fails.",
    )
    parser.add_argument(
        "--stage-on-pass",
        action="store_true",
        help="git add only the passing wiki paths from this ingest plus WIKI-LOG.md.",
    )
    return parser.parse_args()


def classify(path: Path) -> tuple[str, str | None, str | None]:
    """Classify a path into raw/wiki/legacy buckets used by later validators."""
    rel_path = repo_relative(path)
    parts = rel_path.parts
    if not parts:
        return ("other", None, None)

    if parts[0] == "raw":
        category = parts[1] if len(parts) >= 2 else None
        return ("raw", None, category)

    if parts[0] == "wiki":
        if len(parts) == 1:
            return ("legacy_wiki_root", None, None)
        if parts[1] in WIKI_DIRS:
            return ("legacy_wiki_flat", None, parts[1])
        business = parts[1]
        category = parts[2] if len(parts) >= 3 else None
        return ("wiki_business", business, category)

    if parts[0] in {"domains", "shared"}:
        return ("legacy_removed_root", None, None)

    return ("other", None, None)


def parse_frontmatter(text: str) -> dict[str, str]:
    """Parse simple YAML-like frontmatter key/value pairs from markdown files."""
    if not text.startswith("---\n"):
        return {}
    end = text.find("\n---\n", 4)
    if end == -1:
        return {}
    metadata: dict[str, str] = {}
    for line in text[4:end].splitlines():
        stripped = line.strip()
        if not stripped or stripped.startswith("- ") or ":" not in stripped:
            continue
        key, value = stripped.split(":", 1)
        metadata[key.strip()] = value.strip()
    return metadata


def link_targets(text: str) -> list[str]:
    """Extract markdown link targets for cross-business link validation."""
    return [match.group(1).strip() for match in LINK_RE.finditer(text)]


def clean_link_target(target: str) -> str:
    """Normalize a markdown link target enough for repository-local checks."""
    cleaned = target.strip()
    if cleaned.startswith("<") and cleaned.endswith(">"):
        cleaned = cleaned[1:-1].strip()
    return cleaned


def business_from_target(target: str) -> str | None:
    """Infer the business name from a wiki link target if the target points into wiki/."""
    target = clean_link_target(target)
    match = re.search(r"(?:^|/|\.)wiki/([^/]+)/", target)
    if match:
        return match.group(1)
    return None


def validate_link_targets(path: Path, text: str, errors: list[str]) -> None:
    """Reject repo-internal links that Obsidian would create under the wrong root."""
    for target in link_targets(text):
        cleaned = clean_link_target(target)
        if any(cleaned.startswith(prefix) for prefix in FORBIDDEN_LINK_PREFIXES):
            errors.append(
                f"{path.relative_to(ROOT)}: use vault-root links like /wiki/... or /raw/... instead of '{cleaned}'."
            )


def path_has_repo_changes(path: Path) -> bool:
    """Check whether git currently sees the given path as changed."""
    rel_path = repo_relative(path)
    result = git_run(["status", "--porcelain", "--", str(rel_path)], check=True)
    return bool(result.stdout.strip())


def path_is_tracked(path: Path) -> bool:
    """Check whether the path already exists in git history."""
    rel_path = repo_relative(path)
    result = git_run(["ls-files", "--error-unmatch", "--", str(rel_path)], check=False)
    return result.returncode == 0


def sha256_file(path: Path) -> str:
    """Return a stable sha256 digest for a file."""
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def version_safe_name(raw: str) -> str:
    """Convert a business/check summary into a filesystem-safe suffix."""
    cleaned = re.sub(r"[^A-Za-z0-9_.-]+", "-", raw.strip()).strip("-._")
    return cleaned or "ingest"


def rel_paths_for_version(paths: list[Path]) -> list[Path]:
    """Normalize and de-duplicate paths for version save / rollback."""
    seen: set[Path] = set()
    result: list[Path] = []
    for path in paths:
        rel_path = repo_relative(path)
        if rel_path in seen:
            continue
        seen.add(rel_path)
        result.append(rel_path)
    return result


def ingest_version_dirs() -> list[Path]:
    """Return saved ingest version directories, newest first."""
    root = ROOT / INGEST_VERSION_DIR
    if not root.is_dir():
        return []
    candidates = [path for path in root.iterdir() if path.is_dir() and (path / "manifest.json").exists()]
    return sorted(candidates, key=lambda path: path.name, reverse=True)


def read_manifest(version_dir: Path) -> dict:
    """Read a saved ingest version manifest."""
    return json.loads((version_dir / "manifest.json").read_text(encoding="utf-8"))


def latest_ingest_version_dir() -> Path | None:
    """Return the newest saved ingest version that has not been rolled back."""
    for version_dir in ingest_version_dirs():
        manifest = read_manifest(version_dir)
        if not manifest.get("rolled_back_at"):
            return version_dir
    return None


def save_ingest_version(paths: list[Path], businesses_touched: set[str]) -> tuple[str | None, bool]:
    """Save the current checked ingest diff so it can be rolled back later.

    The saved version is intentionally path-scoped to the declared ingest set.
    Rollback refuses to run if those paths no longer match the saved state,
    which keeps later manual edits from being silently discarded.
    """
    rel_paths = rel_paths_for_version(paths)
    if not rel_paths:
        return (None, False)

    patch_bytes = git_run_bytes(["diff", "--binary", "HEAD", "--", *[str(path) for path in rel_paths]]).stdout
    untracked_paths = [path for path in rel_paths if (ROOT / path).is_file() and not path_is_tracked(path)]
    if not patch_bytes and not untracked_paths:
        return (None, False)

    digest = hashlib.sha256()
    digest.update(patch_bytes)
    for rel_path in sorted(untracked_paths):
        file_bytes = (ROOT / rel_path).read_bytes()
        digest.update(str(rel_path).encode("utf-8"))
        digest.update(file_bytes)
    checksum = digest.hexdigest()

    latest_dir = latest_ingest_version_dir()
    if latest_dir:
        latest_manifest = read_manifest(latest_dir)
        if latest_manifest.get("checksum") == checksum and latest_manifest.get("paths") == [str(path) for path in rel_paths]:
            return (latest_manifest.get("version_id"), False)

    created_at = datetime.now().strftime("%Y-%m-%dT%H:%M:%S")
    version_id = f"{datetime.now().strftime('%Y%m%d-%H%M%S')}-{version_safe_name(','.join(sorted(businesses_touched)) or 'raw-infra')}"
    version_dir = ROOT / INGEST_VERSION_DIR / version_id
    version_dir.mkdir(parents=True, exist_ok=False)

    (version_dir / "after.patch").write_bytes(patch_bytes)
    untracked_manifest = []
    for rel_path in untracked_paths:
        source = ROOT / rel_path
        target = version_dir / "untracked" / rel_path
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(source, target)
        untracked_manifest.append(
            {
                "path": str(rel_path),
                "sha256": sha256_file(source),
            }
        )

    head = git_run(["rev-parse", "HEAD"], check=False).stdout.strip() or "unknown"
    manifest = {
        "version_id": version_id,
        "created_at": created_at,
        "base_head": head,
        "businesses": sorted(businesses_touched),
        "paths": [str(path) for path in rel_paths],
        "patch_file": "after.patch",
        "untracked": untracked_manifest,
        "checksum": checksum,
        "rollback_command": "python3 scripts/ingest_check.py --rollback-version latest",
    }
    (version_dir / "manifest.json").write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    return (version_id, True)


def resolve_version_dir(version: str) -> Path | None:
    """Resolve a version id or the 'latest' alias to a version directory."""
    if version == "latest":
        return latest_ingest_version_dir()
    candidate = ROOT / INGEST_VERSION_DIR / version
    if candidate.is_dir() and (candidate / "manifest.json").exists():
        return candidate
    return None


def remove_empty_parents(path: Path) -> None:
    """Remove empty directories below the repository root after deleting an untracked file."""
    parent = path.parent
    while parent != ROOT and parent.exists():
        try:
            parent.rmdir()
        except OSError:
            break
        parent = parent.parent


def rollback_ingest_version(version: str) -> int:
    """Roll back a saved ingest version if the current paths still match it exactly."""
    version_dir = resolve_version_dir(version)
    if version_dir is None:
        print(f"ingest rollback: no saved version found for '{version}'.", file=sys.stderr)
        return 1

    manifest = read_manifest(version_dir)
    rel_paths = [Path(path) for path in manifest.get("paths", [])]
    patch_bytes = (version_dir / manifest.get("patch_file", "after.patch")).read_bytes()
    current_patch = git_run_bytes(["diff", "--binary", "HEAD", "--", *[str(path) for path in rel_paths]]).stdout
    if current_patch != patch_bytes:
        print(
            "ingest rollback: refused because current changes no longer match the saved ingest version.",
            file=sys.stderr,
        )
        print("This protects later manual edits. Review manually or save a new version first.", file=sys.stderr)
        return 1

    for item in manifest.get("untracked", []):
        rel_path = Path(item["path"])
        abs_path = ROOT / rel_path
        if not abs_path.is_file() or sha256_file(abs_path) != item.get("sha256"):
            print(
                f"ingest rollback: refused because untracked path changed after save: {rel_path}",
                file=sys.stderr,
            )
            return 1

    tracked_paths = [path for path in rel_paths if path_is_tracked(path)]
    if tracked_paths:
        git_run(["restore", "--staged", "--", *[str(path) for path in tracked_paths]], check=False)
    if patch_bytes:
        git_run_bytes(["apply", "-R", "--binary", "--whitespace=nowarn"], input_bytes=patch_bytes)

    for item in manifest.get("untracked", []):
        abs_path = ROOT / Path(item["path"])
        if abs_path.exists():
            abs_path.unlink()
            remove_empty_parents(abs_path)

    manifest["rolled_back_at"] = datetime.now().strftime("%Y-%m-%dT%H:%M:%S")
    (version_dir / "manifest.json").write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"ingest rollback: restored version {manifest.get('version_id', version_dir.name)}")
    return 0


def split_log_sections(text: str) -> list[tuple[str, str]]:
    """Split WIKI-LOG.md into dated sections for per-entry validation."""
    sections: list[tuple[str, str]] = []
    current_heading: str | None = None
    current_lines: list[str] = []

    for raw_line in text.splitlines():
        if raw_line.startswith("## "):
            if current_heading is not None:
                sections.append((current_heading, "\n".join(current_lines)))
            current_heading = raw_line[3:].strip()
            current_lines = []
            continue
        if current_heading is not None:
            current_lines.append(raw_line)

    if current_heading is not None:
        sections.append((current_heading, "\n".join(current_lines)))

    return sections


def extract_legacy_log_keys(section_body: str) -> set[str]:
    """Extract `- key: value` lines from one dated log section."""
    keys: set[str] = set()
    for raw_line in section_body.splitlines():
        line = raw_line.strip()
        match = re.match(r"-\s+([a-z_]+):\s+.+", line)
        if match:
            keys.add(match.group(1))
    return keys


def validate_legacy_log_section(path: Path, heading: str, section_body: str, errors: list[str]) -> None:
    """Validate one legacy key-value WIKI-LOG.md section."""
    keys = extract_legacy_log_keys(section_body)
    missing = LOG_LEGACY_REQUIRED_KEYS - keys
    if missing:
        missing_text = ", ".join(sorted(missing))
        errors.append(
            f"{path.relative_to(ROOT)}: log section '{heading}' is missing required keys: {missing_text}."
        )


def validate_table_log_section(path: Path, heading: str, section_body: str, errors: list[str]) -> None:
    """Validate one table-style WIKI-LOG.md section."""
    missing_headings = [title for title in LOG_TABLE_REQUIRED_HEADINGS if title not in section_body]
    if missing_headings:
        missing_text = ", ".join(missing_headings)
        errors.append(
            f"{path.relative_to(ROOT)}: table-style log section '{heading}' is missing required headings: {missing_text}."
        )

    missing_markers = [marker for marker in LOG_TABLE_REQUIRED_MARKERS if marker not in section_body]
    if missing_markers:
        missing_text = ", ".join(missing_markers)
        errors.append(
            f"{path.relative_to(ROOT)}: table-style log section '{heading}' is missing required table headers: {missing_text}."
        )


def validate_log_file(path: Path, errors: list[str]) -> None:
    """Validate the accepted append-section formats for WIKI-LOG.md itself."""
    text = path.read_text(encoding="utf-8")
    if not text.startswith(LOG_TITLE):
        errors.append(f"{path.relative_to(ROOT)}: WIKI-LOG.md must start with '{LOG_TITLE}'.")
        return

    sections = split_log_sections(text)
    if not sections:
        errors.append(f"{path.relative_to(ROOT)}: WIKI-LOG.md must contain at least one '## YYYY-MM-DD' section.")
        return

    for heading, section_body in sections:
        legacy_keys = extract_legacy_log_keys(section_body)
        is_table_style = any(title in section_body for title in LOG_TABLE_REQUIRED_HEADINGS)

        if legacy_keys:
            validate_legacy_log_section(path, heading, section_body, errors)
            continue

        if is_table_style:
            validate_table_log_section(path, heading, section_body, errors)
            continue

        errors.append(
            f"{path.relative_to(ROOT)}: log section '{heading}' must use either the table-style append format or the legacy key-value format."
        )


def validate_markdown(path: Path, errors: list[str]) -> None:
    """Run markdown-level checks for wiki pages and the log file."""
    if not path.exists() or path.suffix.lower() != ".md":
        return

    text = path.read_text(encoding="utf-8")
    validate_link_targets(path, text, errors)

    if path.resolve() == (ROOT / LOG_FILE).resolve():
        validate_log_file(path, errors)
        return

    metadata = parse_frontmatter(text)
    kind, business, category = classify(path)

    if kind == "wiki_business":
        if category not in WIKI_DIRS:
            errors.append(f"{path.relative_to(ROOT)}: wiki/<business>/ only allows fixed second-level categories.")
        if metadata.get("business") != business:
            errors.append(f"{path.relative_to(ROOT)}: wiki page must declare business: {business}.")
        expected_type = CATEGORY_TYPES.get(category or "")
        if expected_type and metadata.get("type") != expected_type:
            errors.append(f"{path.relative_to(ROOT)}: wiki page must declare type: {expected_type}.")
        for target in link_targets(text):
            target_business = business_from_target(target)
            if target_business and target_business not in {business, "common"}:
                errors.append(
                    f"{path.relative_to(ROOT)}: direct links to other businesses are not allowed ({target_business})."
                )


def validate_log_change_policy(files: list[Path], wiki_touched: bool, errors: list[str]) -> None:
    """Enforce that WIKI-LOG.md changes only travel together with wiki/ page changes.

    This is intentionally scoped to the declared validation set. For truly hard
    enforcement, wire this script into a git-based hook or CI job so callers
    cannot under-report changed files.
    """

    log_in_inputs = LOG_FILE in files

    if wiki_touched:
        if not log_in_inputs:
            errors.append("wiki/ changed during ingest, but WIKI-LOG.md was not included in the validation set.")
        elif not path_has_repo_changes(LOG_FILE):
            errors.append("wiki/ changed during ingest, but WIKI-LOG.md was not updated in git status.")
        return

    if log_in_inputs:
        errors.append("WIKI-LOG.md may change only when wiki/ paths are updated in the same ingest.")


def validate_directory_layout(errors: list[str]) -> None:
    """Validate the repository's fixed raw/wiki directory layout contract."""
    raw_root = ROOT / "raw"
    wiki_root = ROOT / "wiki"

    for dirname in sorted(FORBIDDEN_REPO_ROOT_DIRS):
        if (ROOT / dirname).exists():
            errors.append(f"{dirname}/: forbidden vault-root artifact; internal links must not create OS path fragments.")

    if not raw_root.is_dir():
        errors.append("raw/: directory is missing.")
        return
    if not wiki_root.is_dir():
        errors.append("wiki/: directory is missing.")
        return

    raw_dirs = {path.name for path in raw_root.iterdir() if path.is_dir() and not path.name.startswith(".")}
    if raw_dirs != RAW_DIRS:
        added = sorted(raw_dirs - RAW_DIRS)
        missing = sorted(RAW_DIRS - raw_dirs)
        details: list[str] = []
        if added:
            details.append(f"unexpected raw dirs: {', '.join(added)}")
        if missing:
            details.append(f"missing raw dirs: {', '.join(missing)}")
        errors.append("raw/ directory structure changed: " + "; ".join(details))

    raw_files = [path.name for path in raw_root.iterdir() if path.is_file() and not path.name.startswith(".")]
    if raw_files:
        errors.append("raw/: files cannot be written directly under raw/ root.")

    wiki_root_files = [path.name for path in wiki_root.iterdir() if path.is_file() and not path.name.startswith(".")]
    if wiki_root_files:
        errors.append("wiki/: files cannot be written directly under wiki/ root.")

    business_dirs = [path for path in wiki_root.iterdir() if path.is_dir() and not path.name.startswith(".")]
    if not business_dirs:
        errors.append("wiki/: at least one business directory is required.")
        return

    for business_dir in business_dirs:
        category_dirs = {path.name for path in business_dir.iterdir() if path.is_dir() and not path.name.startswith(".")}
        if category_dirs != WIKI_DIRS:
            added = sorted(category_dirs - WIKI_DIRS)
            missing = sorted(WIKI_DIRS - category_dirs)
            details = []
            if added:
                details.append(f"unexpected categories: {', '.join(added)}")
            if missing:
                details.append(f"missing categories: {', '.join(missing)}")
            errors.append(f"{business_dir.relative_to(ROOT)}: directory structure changed: {'; '.join(details)}")

        business_files = [path.name for path in business_dir.iterdir() if path.is_file() and not path.name.startswith(".")]
        if business_files:
            errors.append(f"{business_dir.relative_to(ROOT)}: files cannot be written directly under wiki/<business>/ root.")

        for category in sorted(CORE_OTHER_CATEGORIES):
            category_dir = business_dir / category
            if not category_dir.is_dir():
                continue

            split_dirs = {path.name for path in category_dir.iterdir() if path.is_dir() and not path.name.startswith(".")}
            if split_dirs != CORE_OTHER_DIRS:
                added = sorted(split_dirs - CORE_OTHER_DIRS)
                missing = sorted(CORE_OTHER_DIRS - split_dirs)
                details = []
                if added:
                    details.append(f"unexpected {category} dirs: {', '.join(added)}")
                if missing:
                    details.append(f"missing {category} dirs: {', '.join(missing)}")
                errors.append(f"{category_dir.relative_to(ROOT)}: core/other structure changed: {'; '.join(details)}")

            direct_markdown = [path.name for path in category_dir.iterdir() if path.is_file() and path.suffix.lower() == ".md"]
            if direct_markdown:
                errors.append(
                    f"{category_dir.relative_to(ROOT)}: metric/dimension pages must live under core/ or other/, not directly under {category}/."
                )


def rollback_wiki_paths(paths: list[Path]) -> None:
    """Restore only wiki paths from the current change set back to HEAD."""
    wiki_paths = sorted({repo_relative(path) for path in paths if path.parts and path.parts[0] == "wiki"})
    tracked_paths = [path for path in wiki_paths if path_is_tracked(path)]
    untracked_paths = [path for path in wiki_paths if not path_is_tracked(path)]

    if tracked_paths:
        git_run(["restore", "--staged", "--worktree", "--source=HEAD", "--", *[str(path) for path in tracked_paths]])

    for rel_path in untracked_paths:
        abs_path = ROOT / rel_path
        if abs_path.is_dir():
            shutil.rmtree(abs_path)
        elif abs_path.exists():
            abs_path.unlink()


def stage_passing_paths(paths: list[Path], wiki_touched: bool) -> None:
    """Stage only the validated wiki paths and the matching WIKI-LOG.md update."""
    if not wiki_touched:
        return

    stage_set = sorted({repo_relative(path) for path in paths if path.parts and path.parts[0] == "wiki"})
    if path_has_repo_changes(LOG_FILE):
        stage_set.append(LOG_FILE)

    if not stage_set:
        return

    unique_stage_set = []
    seen: set[Path] = set()
    for path in stage_set:
        if path not in seen:
            unique_stage_set.append(path)
            seen.add(path)

    git_run(["add", "--", *[str(path) for path in unique_stage_set]])


def main() -> int:
    """Entry point: validate paths, optionally roll back failing wiki changes, or stage passing ones."""
    args = parse_args()
    if args.rollback_version:
        if args.paths:
            print("ingest rollback: do not pass path arguments when rolling back a saved version.", file=sys.stderr)
            return 1
        return rollback_ingest_version(args.rollback_version)

    if not args.paths:
        print("ingest check: FAILED", file=sys.stderr)
        print("- no paths were provided for validation.", file=sys.stderr)
        return 1

    files = expand_inputs(args.paths)

    errors: list[str] = []
    businesses_touched: set[str] = set()
    wiki_touched = any(path.parts and path.parts[0] == "wiki" for path in files)

    validate_log_change_policy(files, wiki_touched, errors)

    template_path = ROOT / "template" / "log-entry-template.md"
    if wiki_touched and not template_path.exists():
        errors.append("template/log-entry-template.md is required when wiki/ is updated.")

    validate_directory_layout(errors)

    for rel_path in files:
        abs_path = ROOT / rel_path
        kind, business, category = classify(rel_path)

        if kind == "raw" and category not in RAW_DIRS:
            errors.append(f"{rel_path}: raw/ only allows fixed first-level categories.")

        if kind == "wiki_business":
            if category not in WIKI_DIRS:
                errors.append(f"{rel_path}: wiki/<business>/ only allows fixed second-level categories.")
            if business and category in WIKI_DIRS and business != "common":
                businesses_touched.add(business)

        if kind == "legacy_wiki_root":
            errors.append(f"{rel_path}: files cannot be written directly under wiki/ root.")

        if kind == "legacy_wiki_flat":
            errors.append(f"{rel_path}: legacy flat wiki/{category}/ paths are forbidden.")

        if kind == "legacy_removed_root":
            errors.append(f"{rel_path}: legacy domains/ or shared/ roots are deprecated.")

        if abs_path.exists():
            validate_markdown(abs_path, errors)
        elif not path_has_repo_changes(rel_path):
            errors.append(f"{rel_path}: path does not exist in the workspace or git status.")

    if len(businesses_touched) > 1:
        touched = ", ".join(sorted(businesses_touched))
        errors.append(f"One ingest operation may touch only one business directory; got: {touched}.")

    if errors:
        if args.rollback_wiki_on_fail:
            rollback_wiki_paths(files)

        print("ingest check: FAILED", file=sys.stderr)
        for error in errors:
            print(f"- {error}", file=sys.stderr)
        if args.rollback_wiki_on_fail:
            print("- rollback: restored the provided wiki paths to HEAD.", file=sys.stderr)
        return 1

    if args.stage_on_pass:
        stage_passing_paths(files, wiki_touched)

    saved_version_id: str | None = None
    saved_new_version = False
    if wiki_touched and not args.no_save_version:
        saved_version_id, saved_new_version = save_ingest_version(files, businesses_touched)

    summary = ", ".join(sorted(businesses_touched)) if businesses_touched else "raw/infra only"
    print(f"ingest check: OK ({summary})")
    if saved_version_id and saved_new_version:
        print(f"saved ingest version: {saved_version_id}")
        print("rollback command: python3 scripts/ingest_check.py --rollback-version latest")
    elif saved_version_id:
        print(f"saved ingest version: {saved_version_id} (already current)")
        print("rollback command: python3 scripts/ingest_check.py --rollback-version latest")
    elif wiki_touched and not args.no_save_version:
        print("saved ingest version: skipped (no git-visible changes for provided paths)")
    if args.stage_on_pass and wiki_touched:
        print("staged: wiki paths from this ingest plus WIKI-LOG.md")
    return 0


if __name__ == "__main__":
    sys.exit(main())
