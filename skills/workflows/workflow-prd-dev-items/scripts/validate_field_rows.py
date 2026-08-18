#!/usr/bin/env python3
"""Validate workflow-prd-dev-items row drafts.

This guard is intentionally small: it checks the fixed append schema,
review-only enum values, direction labels, and that PRD-backed cells have an
evidence bundle.
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path
from typing import Any


HEADERS = [
    "方向",
    "PRD",
    "业务背景",
    "指标/维度",
    "中文名",
    "英文名",
    "指标含义",
    "目标数据集/底表",
    "加工逻辑",
    "涉及原子指标",
    "数据源",
    "难易程度评估",
    "模型能力测试",
    "备注",
]

GENERATED_FIELDS = {"方向", "难易程度评估", "模型能力测试", "备注"}
DIRECTION_LABELS = {"Search", "APP"}
DIFFICULTIES = {"简单", "中等", "复杂"}
MODEL_LABELS = {"检索能力", "泛化能力"}


def load_json(path: str) -> Any:
    try:
        return json.loads(Path(path).read_text(encoding="utf-8"))
    except Exception as exc:  # pragma: no cover - CLI guardrail
        raise ValueError(f"failed to read JSON {path}: {exc}") from exc


def normalize_rows(payload: Any) -> list[dict[str, Any]]:
    rows = payload.get("rows") if isinstance(payload, dict) else payload
    if not isinstance(rows, list):
        raise ValueError("rows JSON must be a list or an object with a rows list")
    if not rows:
        raise ValueError("at least one row is required")
    normalized: list[dict[str, Any]] = []
    for index, row in enumerate(rows, start=1):
        if not isinstance(row, dict):
            raise ValueError(f"row {index} must be an object")
        keys = list(row.keys())
        if keys != HEADERS:
            raise ValueError(
                f"row {index} header order mismatch: expected {HEADERS}, got {keys}"
            )
        normalized.append(row)
    return normalized


def non_empty(value: Any) -> bool:
    return value is not None and str(value).strip() != ""


def evidence_bundle_has_content(evidence: Any) -> bool:
    if not isinstance(evidence, dict):
        return False
    if non_empty(evidence.get("prd_text")):
        return True
    row_evidence = evidence.get("rows")
    return isinstance(row_evidence, list) and bool(row_evidence)


def approved_direction_labels(evidence: Any) -> set[str]:
    labels = set(DIRECTION_LABELS)
    if not isinstance(evidence, dict):
        return labels
    for key in ("direction_labels", "approved_new_directions"):
        value = evidence.get(key)
        if isinstance(value, list):
            labels.update(str(label).strip() for label in value if non_empty(label))
    return labels


def validate(rows: list[dict[str, Any]], evidence: Any, phase: str) -> list[str]:
    errors: list[str] = []
    allowed_directions = approved_direction_labels(evidence)
    if phase not in {"draft", "final"}:
        errors.append("phase must be draft or final")

    if not evidence_bundle_has_content(evidence):
        errors.append("evidence JSON must contain prd_text or rows evidence")

    for index, row in enumerate(rows, start=1):
        direction = str(row.get("方向", "")).strip()
        if direction not in allowed_directions:
            errors.append(
                f"row {index}: 方向 must be one of {sorted(allowed_directions)}; "
                "add an explicitly approved new label to evidence.direction_labels "
                "or evidence.approved_new_directions"
            )

        if not non_empty(row.get("指标/维度")):
            errors.append(f"row {index}: 指标/维度 is required")
        if not (non_empty(row.get("中文名")) or non_empty(row.get("英文名"))):
            errors.append(f"row {index}: 中文名 or 英文名 is required")

        difficulty = str(row.get("难易程度评估", "")).strip()
        if difficulty not in DIFFICULTIES:
            errors.append(
                f"row {index}: 难易程度评估 must be one of {sorted(DIFFICULTIES)}"
            )

        model_label = str(row.get("模型能力测试", "")).strip()
        if model_label not in MODEL_LABELS:
            errors.append(
                f"row {index}: 模型能力测试 must be one of {sorted(MODEL_LABELS)}"
            )

        if not any(non_empty(row.get(header)) for header in HEADERS if header not in GENERATED_FIELDS):
            errors.append(f"row {index}: row has no PRD-backed content")

    return errors


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--rows", required=True)
    parser.add_argument("--evidence", required=True)
    parser.add_argument("--strict-header-order", action="store_true")
    parser.add_argument("--phase", required=True)
    args = parser.parse_args()

    try:
        rows = normalize_rows(load_json(args.rows))
        evidence = load_json(args.evidence)
        errors = validate(rows, evidence, args.phase)
    except ValueError as exc:
        errors = [str(exc)]

    if errors:
        print(json.dumps({"ok": False, "errors": errors}, ensure_ascii=False, indent=2))
        return 1

    print(json.dumps({"ok": True, "row_count": len(rows), "phase": args.phase}, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
