#!/usr/bin/env python3
"""Validate workflow-tech-design local working docs.

This is intentionally lightweight. It checks that the local working doc
contains the mandatory SOP evidence sections and that each section has content.
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path


REQUIRED_SECTIONS = [
    "Current Summary",
    "0. Project Skill Inventory",
    "1. P0 Boundary Status",
    "2. Wiki Context Pack",
    "3. Playbook Triage",
    "4. Implementation Gate Status",
    "5. Draft Notes",
    "6. Review Checklist Result",
    "7. Final Tech Design Link / Write Verification",
]

REQUIRED_TOKENS = {
    "0. Project Skill Inventory": ["workflow-tech-design"],
    "1. P0 Boundary Status": ["action_mode", "business_scope", "source_set"],
    "2. Wiki Context Pack": ["source_set", "touched_assets", "candidate_wiki_pages"],
    "3. Playbook Triage": ["relevant", "not_relevant", "needs_evidence"],
    "4. Implementation Gate Status": ["development_carriers", "source_of_truth", "validation_plan"],
    "6. Review Checklist Result": ["pass", "tbd"],
}

HEADING_RE = re.compile(r"^(#{1,6})\s+(.+?)\s*$", re.MULTILINE)


def normalize_heading(text: str) -> str:
    return re.sub(r"\s+", " ", text.strip())


def extract_sections(text: str) -> dict[str, str]:
    matches = list(HEADING_RE.finditer(text))
    sections: dict[str, str] = {}
    for idx, match in enumerate(matches):
        title = normalize_heading(match.group(2))
        start = match.end()
        end = matches[idx + 1].start() if idx + 1 < len(matches) else len(text)
        sections[title] = text[start:end].strip()
    return sections


def has_content(body: str) -> bool:
    body = re.sub(r"<!--.*?-->", "", body, flags=re.DOTALL).strip()
    body = body.replace("| - |", "").replace("---", "").strip()
    return bool(body)


def validate(path: Path, require_online_link: bool) -> tuple[list[str], list[str]]:
    errors: list[str] = []
    warnings: list[str] = []

    if not path.exists():
        return [f"missing working doc: {path}"], warnings
    if not path.is_file():
        return [f"not a file: {path}"], warnings

    text = path.read_text(encoding="utf-8")
    sections = extract_sections(text)

    for section in REQUIRED_SECTIONS:
        body = sections.get(section)
        if body is None:
            errors.append(f"missing section: ## {section}")
            continue
        if not has_content(body):
            errors.append(f"empty section: ## {section}")

    lowered_sections = {key: value.lower() for key, value in sections.items()}
    for section, tokens in REQUIRED_TOKENS.items():
        body = lowered_sections.get(section, "")
        missing = [token for token in tokens if token.lower() not in body]
        if missing:
            warnings.append(f"section ## {section} may be incomplete; missing tokens: {', '.join(missing)}")

    review_body = lowered_sections.get("6. Review Checklist Result", "")
    if review_body and not re.search(r"\b(pass|fail|tbd|blocked|待确认|通过|失败)\b", review_body, re.I):
        errors.append("review section must include explicit pass/fail/tbd status")

    if require_online_link:
        final_body = sections.get("7. Final Tech Design Link / Write Verification", "")
        if not re.search(r"https?://", final_body):
            errors.append("online write required but final link/verification section has no URL")

    if "## Change Log" not in text:
        warnings.append("optional section missing: ## Change Log")

    return errors, warnings


def main() -> int:
    parser = argparse.ArgumentParser(description="Validate workflow-tech-design local working doc")
    parser.add_argument("path", help="local working doc path")
    parser.add_argument("--require-online-link", action="store_true", help="require final online Tech Design URL")
    parser.add_argument("--json", action="store_true", help="emit JSON")
    args = parser.parse_args()

    errors, warnings = validate(Path(args.path), args.require_online_link)
    result = {"ok": not errors, "errors": errors, "warnings": warnings}

    if args.json:
        print(json.dumps(result, ensure_ascii=False, indent=2))
    else:
        status = "PASS" if result["ok"] else "FAIL"
        print(f"tech_design_check: {status}")
        for warning in warnings:
            print(f"warning: {warning}")
        for error in errors:
            print(f"error: {error}")

    return 0 if result["ok"] else 1


if __name__ == "__main__":
    sys.exit(main())
