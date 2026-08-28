#!/usr/bin/env python3
"""Validate eval-develop-recording row drafts.

The workflow appends measurable agent-development evaluation records to a
fixed Lark sheet. This guard keeps the row schema, enum cells, and count
relationships strict before any draft is shown or approved data is written.
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path
from typing import Any


HEADERS = [
    "使用Agent",
    "开发DE",
    "PRD链接 / 需求名称",
    "对话摘要（落文档）",
    "需求状态（是否完成）",
    "澄清轮次：定义为在用户给出prd要求生成tech design到认可这个tech design并进行开发的时候，中间进行的有关修改tech design相关内容的最少总轮次",
    "用户纠错tech design次数",
    "用户补充tech design细节次数",
    "prd中开发项总数（也可以某种程度上定义复杂程度）",
    "开发一次通过的开发项数",
    "代码产物数",
    "可直接使用的代码产物数",
    "需修改的代码产物数",
    "不可用的代码产物数",
    "最终是否采纳（是/否）",
    "主要失败类型和原因（优化参考）",
    "可沉淀内容（需要ingest到wiki的重点开发知识）",
    "备注",
]

STATUS_VALUES = {"", "未完成", "进行中", "完成"}
ADOPTION_VALUES = {"", "是", "否"}

COUNT_COLUMNS = [
    "澄清轮次：定义为在用户给出prd要求生成tech design到认可这个tech design并进行开发的时候，中间进行的有关修改tech design相关内容的最少总轮次",
    "用户纠错tech design次数",
    "用户补充tech design细节次数",
    "prd中开发项总数（也可以某种程度上定义复杂程度）",
    "开发一次通过的开发项数",
    "代码产物数",
    "可直接使用的代码产物数",
    "需修改的代码产物数",
    "不可用的代码产物数",
]

IDENTITY_FIELDS = [
    "PRD链接 / 需求名称",
    "对话摘要（落文档）",
    "备注",
]

INTEGER_PATTERN = re.compile(r"^[0-9]+$")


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


def has_evidence_content(evidence: Any) -> bool:
    if not isinstance(evidence, dict):
        return False

    if non_empty(evidence.get("conversation_summary")):
        return True


    project_records = evidence.get("project_records")
    if isinstance(project_records, list) and project_records:
        return True
    if isinstance(project_records, dict) and project_records:
        return True
    if isinstance(project_records, str) and non_empty(project_records):
        return True

    evidence_rows = evidence.get("rows")
    return isinstance(evidence_rows, list) and bool(evidence_rows)


def normalized_text(value: Any) -> str:
    if value is None:
        return ""
    return str(value).strip()


def parse_count(value: Any, field: str, row_index: int, errors: list[str]) -> int | None:
    if value is None:
        return None
    if isinstance(value, bool):
        errors.append(f"row {row_index}: {field} must be blank or a non-negative integer")
        return None
    if isinstance(value, int):
        if value < 0:
            errors.append(f"row {row_index}: {field} must be blank or a non-negative integer")
            return None
        return value

    text = str(value).strip()
    if text == "":
        return None
    if not INTEGER_PATTERN.match(text):
        errors.append(f"row {row_index}: {field} must be blank or a non-negative integer")
        return None
    return int(text)


def validate_row(row: dict[str, Any], row_index: int) -> list[str]:
    errors: list[str] = []

    status = normalized_text(row.get("需求状态（是否完成）"))
    if status not in STATUS_VALUES:
        errors.append(
            f"row {row_index}: 需求状态（是否完成） must be blank or one of "
            f"{sorted(value for value in STATUS_VALUES if value)}"
        )

    adoption = normalized_text(row.get("最终是否采纳（是/否）"))
    if adoption not in ADOPTION_VALUES:
        errors.append(
            f"row {row_index}: 最终是否采纳（是/否） must be blank or one of "
            f"{sorted(value for value in ADOPTION_VALUES if value)}"
        )

    counts = {
        field: parse_count(row.get(field), field, row_index, errors)
        for field in COUNT_COLUMNS
    }

    dev_total = counts["prd中开发项总数（也可以某种程度上定义复杂程度）"]
    first_pass = counts["开发一次通过的开发项数"]
    if dev_total is not None and first_pass is not None and first_pass > dev_total:
        errors.append(
            f"row {row_index}: 开发一次通过的开发项数 cannot exceed "
            "prd中开发项总数（也可以某种程度上定义复杂程度）"
        )

    artifact_total = counts["代码产物数"]
    usable = counts["可直接使用的代码产物数"]
    modified = counts["需修改的代码产物数"]
    unusable = counts["不可用的代码产物数"]
    if None not in {artifact_total, usable, modified, unusable}:
        assert artifact_total is not None
        assert usable is not None
        assert modified is not None
        assert unusable is not None
        if usable + modified + unusable > artifact_total:
            errors.append(
                f"row {row_index}: 可直接使用的代码产物数 + 需修改的代码产物数 + "
                "不可用的代码产物数 cannot exceed 代码产物数"
            )

    if not any(non_empty(row.get(field)) for field in IDENTITY_FIELDS):
        errors.append(
            f"row {row_index}: at least one demand identity field is required "
            "(PRD链接 / 需求名称, 对话摘要（落文档）, or 备注)"
        )

    return errors


def validate(rows: list[dict[str, Any]], evidence: Any, phase: str) -> list[str]:
    errors: list[str] = []

    if phase not in {"draft", "final"}:
        errors.append("phase must be draft or final")

    if not has_evidence_content(evidence):
        errors.append(
            "evidence JSON must contain at least one of conversation_summary, "
            "project_records, or non-empty rows evidence"
        )

    for row_index, row in enumerate(rows, start=1):
        errors.extend(validate_row(row, row_index))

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
        rows = []

    if errors:
        print(json.dumps({"ok": False, "errors": errors}, ensure_ascii=False, indent=2))
        return 1

    print(
        json.dumps(
            {"ok": True, "row_count": len(rows), "phase": args.phase},
            ensure_ascii=False,
        )
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
