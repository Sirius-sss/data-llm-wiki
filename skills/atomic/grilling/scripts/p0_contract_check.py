#!/usr/bin/env python3
"""Validate a grilling P0 Boundary Status JSON file.

This script checks closure mechanics: slot shape, allowed statuses,
non-deferrable gates, evidence fields, and deferred next actions. It cannot
prove the domain facts are true; the caller still owns discovery quality.
"""

from __future__ import annotations

import argparse
import json
import sys
from dataclasses import dataclass
from pathlib import Path
from typing import Any, Iterable


ALLOWED_MODES = {"must_discover", "must_ask", "not_applicable"}
ALLOWED_STATUSES = {
    "known",
    "inferred_with_source",
    "missing",
    "conflict",
    "not_applicable",
    "deferred",
}
OPEN_STATUSES = {"missing", "conflict"}
EVIDENCE_KEYS = ("source", "evidence", "reason", "sources", "command", "link")


@dataclass
class Issue:
    level: str
    path: str
    message: str


def normalize_status(value: Any) -> str | None:
    if value is None:
        return None
    text = str(value).strip().lower()
    aliases = {
        "explicitly_deferred_by_caller": "deferred",
        "na": "not_applicable",
        "n/a": "not_applicable",
    }
    return aliases.get(text, text)


def normalize_mode(value: Any) -> str | None:
    if value is None:
        return None
    text = str(value).strip().lower()
    if text in ALLOWED_MODES:
        return text
    for mode in ("must_discover", "must_ask", "not_applicable"):
        if mode in text:
            return mode
    return text


def has_any(slot: dict[str, Any], keys: Iterable[str]) -> bool:
    for key in keys:
        value = slot.get(key)
        if value not in (None, "", [], {}):
            return True
    return False


def as_bool(value: Any, default: bool) -> bool:
    if value is None:
        return default
    if isinstance(value, bool):
        return value
    if isinstance(value, str):
        return value.strip().lower() in {"1", "true", "yes", "y"}
    return bool(value)


def iter_gates(data: dict[str, Any]) -> Iterable[tuple[str, bool, dict[str, Any]]]:
    if "gates" in data:
        gates = data["gates"]
        if not isinstance(gates, dict):
            yield "gates", False, {"__invalid__": {"status": "missing"}}
            return
        for gate_name, gate in gates.items():
            if not isinstance(gate, dict):
                yield str(gate_name), False, {"__invalid__": {"status": "missing"}}
                continue
            slots = gate.get("slots", {})
            if not isinstance(slots, dict):
                slots = {"__invalid__": {"status": "missing"}}
            defer_allowed = as_bool(gate.get("defer_allowed"), False)
            yield str(gate_name), defer_allowed, slots
        return

    if "slots" in data:
        slots = data["slots"]
        if not isinstance(slots, dict):
            slots = {"__invalid__": {"status": "missing"}}
        defer_allowed = as_bool(data.get("defer_allowed"), False)
        yield "default", defer_allowed, slots
        return

    yield "root", False, {}


def validate_slot(
    gate_name: str,
    gate_defer_allowed: bool,
    slot_name: str,
    raw_slot: Any,
    issues: list[Issue],
) -> None:
    path = f"{gate_name}.{slot_name}"
    if not isinstance(raw_slot, dict):
        issues.append(Issue("P0", path, "slot must be an object"))
        return

    mode = normalize_mode(raw_slot.get("mode", raw_slot.get("type")))
    status = normalize_status(raw_slot.get("status"))
    slot_defer_allowed = as_bool(raw_slot.get("defer_allowed"), gate_defer_allowed)

    if mode is None:
        issues.append(Issue("P0", path, "missing mode/type"))
    elif mode not in ALLOWED_MODES:
        issues.append(Issue("P0", path, f"invalid mode/type: {mode}"))

    if status is None:
        issues.append(Issue("P0", path, "missing status"))
        return
    if status not in ALLOWED_STATUSES:
        issues.append(Issue("P0", path, f"invalid status: {status}"))
        return

    if status in OPEN_STATUSES:
        issues.append(Issue("P0", path, f"unresolved status: {status}"))

    if status == "deferred":
        if not slot_defer_allowed:
            issues.append(Issue("P0", path, "deferred is not allowed for this gate/slot"))
        if not has_any(raw_slot, ("reason", "source", "evidence")):
            issues.append(Issue("P0", path, "deferred requires reason/evidence"))
        if not has_any(raw_slot, ("next_action", "next", "verification")):
            issues.append(Issue("P0", path, "deferred requires next_action/verification"))

    if mode == "must_discover" and status in {"known", "inferred_with_source"}:
        if not has_any(raw_slot, EVIDENCE_KEYS):
            issues.append(
                Issue(
                    "P1",
                    path,
                    "must_discover resolved without source/evidence; add evidence for auditability",
                )
            )

    if status == "not_applicable" and not has_any(raw_slot, ("reason", "source", "evidence")):
        issues.append(Issue("P1", path, "not_applicable should include a reason"))

    if status == "conflict" and not has_any(raw_slot, ("next_action", "next")):
        issues.append(Issue("P0", path, "conflict requires next_action"))


def validate(data: Any) -> list[Issue]:
    issues: list[Issue] = []
    if not isinstance(data, dict):
        return [Issue("P0", "root", "status file must be a JSON object")]

    gates = list(iter_gates(data))
    if not gates or (len(gates) == 1 and gates[0][2] == {}):
        issues.append(Issue("P0", "root", "missing gates or slots"))
        return issues

    for gate_name, defer_allowed, slots in gates:
        if not slots:
            issues.append(Issue("P1", gate_name, "gate has no slots"))
        for slot_name, raw_slot in slots.items():
            validate_slot(gate_name, defer_allowed, str(slot_name), raw_slot, issues)

    return issues


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Validate a grilling P0 Boundary Status JSON file."
    )
    parser.add_argument("status_json", type=Path, help="Path to P0 status JSON")
    parser.add_argument(
        "--fail-on-p1",
        action="store_true",
        help="Treat P1 auditability issues as failures too.",
    )
    args = parser.parse_args()

    try:
        data = json.loads(args.status_json.read_text(encoding="utf-8"))
    except FileNotFoundError:
        print(f"P0 root: file not found: {args.status_json}", file=sys.stderr)
        return 1
    except json.JSONDecodeError as exc:
        print(f"P0 root: invalid JSON: {exc}", file=sys.stderr)
        return 1

    issues = validate(data)
    p0 = [issue for issue in issues if issue.level == "P0"]
    p1 = [issue for issue in issues if issue.level == "P1"]

    if not issues:
        print("OK: P0 contract status is closed.")
        return 0

    for issue in issues:
        print(f"{issue.level} {issue.path}: {issue.message}")

    if p0:
        print(f"FAIL: {len(p0)} P0 issue(s), {len(p1)} P1 issue(s).")
        return 1
    if args.fail_on_p1 and p1:
        print(f"FAIL: 0 P0 issue(s), {len(p1)} P1 issue(s) with --fail-on-p1.")
        return 1

    print(f"OK WITH WARNINGS: 0 P0 issue(s), {len(p1)} P1 issue(s).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
