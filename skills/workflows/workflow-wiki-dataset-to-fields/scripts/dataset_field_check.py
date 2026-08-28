#!/usr/bin/env python3

"""Generate a dataset field check table and local explanation document.

The script wraps the sibling export_aeolus_field_heat.mjs for read-only Aeolus field
metadata plus the endpoint's field heat value. Aeolus dataManage frontend labels
that value as recent-30-day field query count, but the API response does not
return window metadata. It creates a local XLSX fallback unless a Feishu table
link is provided, and always writes a Markdown explanation under raw/references/.
"""

from __future__ import annotations

import argparse
import csv
import html
import re
import subprocess
import sys
import tempfile
import zipfile
from datetime import datetime
from pathlib import Path


ROOT = Path(__file__).resolve().parents[4]
SCRIPT_DIR = Path(__file__).resolve().parent
DEFAULT_OUT_DIR = ROOT / "raw" / "references"
NUMERIC_COLUMNS = {"appId", "datasetId", "fieldId", "mapType", "accessCount", "heat"}
INVALID_FILENAME_CHARS_RE = re.compile(r"[\\/:*?\"<>|]+")


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Export Aeolus dataset fields with heat and write check artifacts.")
    parser.add_argument("--region", default="sg", help="Aeolus region, for example sg, va, cn. Default: sg")
    parser.add_argument("--app-id", required=True, help="Aeolus app id.")
    parser.add_argument("--dataset-id", required=True, help="Aeolus dataset id.")
    parser.add_argument("--dataset-name", default="", help="Optional dataset display name.")
    parser.add_argument("--input-csv", help="Use an existing CSV exported by export_aeolus_field_heat.mjs instead of querying.")
    parser.add_argument("--table-link", help="Feishu table link to reference in the Markdown doc. Skips local XLSX output.")
    parser.add_argument("--out-dir", default=str(DEFAULT_OUT_DIR), help="Output directory for local artifacts.")
    parser.add_argument("--date", default=datetime.now().strftime("%Y-%m-%d"), help="Artifact date suffix. Default: today.")
    return parser.parse_args()


def safe_id(value: str) -> str:
    return re.sub(r"[^A-Za-z0-9_.-]+", "-", value.strip()).strip("-._") or "dataset"


def safe_filename(value: str) -> str:
    cleaned = INVALID_FILENAME_CHARS_RE.sub("-", value.strip())
    cleaned = re.sub(r"\s+", " ", cleaned).strip(" .")
    return cleaned or "workflow-wiki-dataset-to-fields"


def safe_sheet_name(value: str) -> str:
    cleaned = re.sub(r"[\\/*?:\[\]]+", "-", value.strip()).strip(" '")
    return (cleaned or "dataset")[:31]


def run_export(args: argparse.Namespace, csv_path: Path) -> None:
    cmd = [
        "node",
        str(SCRIPT_DIR / "export_aeolus_field_heat.mjs"),
        "--region",
        args.region,
        "--app-id",
        str(args.app_id),
        "--dataset-id",
        str(args.dataset_id),
        "--out",
        str(csv_path),
    ]
    if args.dataset_name:
        cmd.extend(["--dataset-name", args.dataset_name])
    subprocess.run(cmd, cwd=ROOT, check=True)


def read_csv(path: Path) -> tuple[list[str], list[dict[str, str]]]:
    with path.open(newline="", encoding="utf-8") as handle:
        reader = csv.DictReader(handle)
        rows = list(reader)
        return (reader.fieldnames or [], rows)


def col_name(index: int) -> str:
    name = ""
    index += 1
    while index:
        index, remainder = divmod(index - 1, 26)
        name = chr(65 + remainder) + name
    return name


def cell_xml(ref: str, value: str, numeric: bool) -> str:
    if value == "":
        return f'<c r="{ref}"/>'
    if numeric:
        try:
            number = float(value)
        except ValueError:
            number = None
        if number is not None:
            return f'<c r="{ref}"><v>{html.escape(str(value))}</v></c>'
    escaped = html.escape(value, quote=False)
    return f'<c r="{ref}" t="inlineStr"><is><t>{escaped}</t></is></c>'


def write_xlsx(path: Path, headers: list[str], rows: list[dict[str, str]], sheet_name: str) -> None:
    sheet_rows = [headers] + [[row.get(header, "") for header in headers] for row in rows]
    xml_rows = []
    for row_idx, values in enumerate(sheet_rows, start=1):
        cells = []
        for col_idx, value in enumerate(values):
            header = headers[col_idx] if row_idx > 1 and col_idx < len(headers) else ""
            ref = f"{col_name(col_idx)}{row_idx}"
            cells.append(cell_xml(ref, str(value), header in NUMERIC_COLUMNS))
        xml_rows.append(f'<row r="{row_idx}">{"".join(cells)}</row>')

    worksheet = (
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" '
        'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">'
        f'<sheetData>{"".join(xml_rows)}</sheetData>'
        '</worksheet>'
    )
    workbook = (
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" '
        'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">'
        f'<sheets><sheet name="{html.escape(sheet_name, quote=True)}" sheetId="1" r:id="rId1"/></sheets></workbook>'
    )
    workbook_rels = (
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" '
        'Target="worksheets/sheet1.xml"/></Relationships>'
    )
    root_rels = (
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" '
        'Target="xl/workbook.xml"/></Relationships>'
    )
    content_types = (
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
        '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
        '<Default Extension="xml" ContentType="application/xml"/>'
        '<Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>'
        '<Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>'
        '</Types>'
    )
    with zipfile.ZipFile(path, "w", compression=zipfile.ZIP_DEFLATED) as archive:
        archive.writestr("[Content_Types].xml", content_types)
        archive.writestr("_rels/.rels", root_rels)
        archive.writestr("xl/workbook.xml", workbook)
        archive.writestr("xl/_rels/workbook.xml.rels", workbook_rels)
        archive.writestr("xl/worksheets/sheet1.xml", worksheet)


def heat_value(row: dict[str, str]) -> float:
    try:
        return float(row.get("heat") or 0)
    except ValueError:
        return 0.0


def markdown_link_for(path: Path) -> str:
    try:
        rel = path.resolve().relative_to(ROOT)
        return f"[{path.name}](</{rel}>)"
    except ValueError:
        return f"[{path.name}](<{path.resolve()}>)"


def display_path(path: Path) -> str:
    try:
        return str(path.resolve().relative_to(ROOT))
    except ValueError:
        return str(path.resolve())


def write_summary(path: Path, args: argparse.Namespace, rows: list[dict[str, str]], table_ref: str) -> None:
    role_counts: dict[str, int] = {}
    for row in rows:
        role = row.get("role") or "unknown"
        role_counts[role] = role_counts.get(role, 0) + 1
    top_rows = sorted(rows, key=heat_value, reverse=True)[:20]
    top_lines = ["| 字段 | 角色 | 类型 | 热度 | 说明 |", "|---|---|---|---:|---|"]
    for row in top_rows:
        top_lines.append(
            "| "
            + " | ".join(
                [
                    f"`{row.get('fieldName') or ''}`",
                    row.get("role") or "unknown",
                    row.get("dataType") or "",
                    str(row.get("heat") or "0"),
                    (row.get("descr") or "").replace("|", "\\|"),
                ]
            )
            + " |"
        )
    role_text = ", ".join(f"{role}: {count}" for role, count in sorted(role_counts.items())) or "none"
    content = f"""# Dataset Field Check: {args.dataset_name or args.dataset_id}

## 数据集

- Region: `{args.region}`
- App ID: `{args.app_id}`
- Dataset ID: `{args.dataset_id}`
- Dataset Name: `{args.dataset_name or 'unknown'}`

## 字段表

- 表格链接: {table_ref}
- 字段总数: {len(rows)}
- 角色分布: {role_text}

## 热度最高字段 Top 20

{chr(10).join(top_lines)}

## 说明

- 字段信息来自 Aeolus dataFactory 字段预览接口。
- 热度来自 `skills/workflows/workflow-wiki-dataset-to-fields/scripts/export_aeolus_field_heat.mjs` 调用的 `previewDimMetList` 返回值；按 Aeolus dataManage 前端文案语义理解为近 30 天字段查询次数。
- 注意：接口响应本身只返回数值型 `heat`，不返回窗口元信息；真实前端请求也未携带天数参数，当前未发现可配置 50/60/90 天窗口的可用接口参数。
- 本文档是字段检查说明，不代表已经 ingest 到 `wiki/`；需要沉淀核心指标或核心维度时，必须另走明确的 `ingest` 流程。
"""
    path.write_text(content, encoding="utf-8")


def main() -> int:
    args = parse_args()
    out_dir = Path(args.out_dir)
    if not out_dir.is_absolute():
        out_dir = ROOT / out_dir
    out_dir.mkdir(parents=True, exist_ok=True)

    doc_prefix = f"aeolus-dataset-{safe_id(str(args.dataset_id))}-field-check-{args.date}"
    table_name = args.dataset_name or f"aeolus-dataset-{args.dataset_id}"
    temp_csv: Path | None = None
    if args.input_csv:
        csv_path = Path(args.input_csv)
        if not csv_path.is_absolute():
            csv_path = ROOT / csv_path
    else:
        handle = tempfile.NamedTemporaryFile(prefix=doc_prefix, suffix=".csv", delete=False)
        handle.close()
        temp_csv = Path(handle.name)
        run_export(args, temp_csv)
        csv_path = temp_csv

    try:
        headers, rows = read_csv(csv_path)
        if not headers:
            raise ValueError("field CSV has no header")
        table_ref = args.table_link
        xlsx_path: Path | None = None
        if not table_ref:
            xlsx_path = out_dir / f"{safe_filename(table_name)}.xlsx"
            write_xlsx(xlsx_path, headers, rows, safe_sheet_name(table_name))
            table_ref = markdown_link_for(xlsx_path)
        md_path = out_dir / f"{doc_prefix}.md"
        write_summary(md_path, args, rows, table_ref)
    finally:
        if temp_csv and temp_csv.exists():
            temp_csv.unlink()

    print(f"dataset field check: OK - {display_path(md_path)}")
    if xlsx_path:
        print(f"local table: {display_path(xlsx_path)}")
    else:
        print(f"table link: {table_ref}")
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except Exception as exc:
        print(f"dataset field check: FAILED - {exc}", file=sys.stderr)
        sys.exit(1)
