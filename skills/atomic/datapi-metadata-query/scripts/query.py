#!/usr/bin/env python3
"""Read-only DataPi metadata query CLI."""

from __future__ import annotations

import argparse
import json
import subprocess
import sys
import threading
from concurrent.futures import ThreadPoolExecutor
from typing import Any
from urllib.parse import urlencode


ENVIRONMENTS = {
    "office": "https://ttads-data-pi.tiktok-row.net",
    "production": "https://ttads-data-pi.byteintl.net",
}

PROJECTS = {
    "compass": 1,
    "ad": 5,
    "organic": 6,
    "msp": 7,
}

PROJECT_NAMES = {
    "compass": "指南针",
    "ad": "投后广告数据",
    "organic": "自然流量数据",
    "msp": "度量数据",
}

PROJECT_INPUTS = {
    **{name: key for key, name in PROJECT_NAMES.items()},
    **{key: key for key in PROJECTS},
}

FIELD_TYPES = {
    "dimension": 1,
    "metric": 2,
    "alias": 3,
    "adlog": 5,
}

STATUS_NAMES = {
    0: "已关闭",
    2: "待修改",
    4: "审核中",
    5: "已上线",
    6: "待下线",
    7: "已下线",
    8: "测试中",
}

PIPELINE_NAMES = {
    0: "统计链路",
    1: "投放链路",
    2: "实验链路",
    3: "pangle链路",
    4: "bingo",
    5: "维表服务",
    6: "穿山甲高维",
    7: "站内高维",
    8: "商城广告",
    9: "libra_base",
}

DATA_TYPE_NAMES = {
    1: "string",
    2: "bigint",
    3: "float",
    4: "double",
    5: "druid_complex",
    6: "boolean",
    7: "date",
    8: "binary",
    9: "decimal",
    10: "struct",
    11: "map",
    12: "array",
    13: "int",
    14: "varchar",
    15: "timestamp",
    16: "tinyint",
    17: "array_string",
    18: "array_bigint",
    19: "map_varchar_to_double",
    20: "map_varchar_to_bigint",
    21: "map_varchar_to_varchar",
    22: "array_double",
    23: "datetime",
    24: "smallint",
    25: "time",
    26: "array",
}

ADLOG_DATA_TYPE_NAMES = {
    0: "bigint",
    1: "float",
    2: "string",
    3: "int64_array",
    4: "string_array",
}

ADLOG_STATUS_NAMES = {
    1: "待审批",
    2: "待修改",
    3: "已登记",
    4: "已下线",
    5: "已上线，但被修改，需要Kafka审批",
    6: "Kafka已上线，Hive待审批",
    7: "待下线",
    8: "Kafka已上线，但Hive驳回，待修改",
    9: "已上线，修改后被Kafka驳回，待修改",
    10: "已关闭",
}

READ_ONLY_ENDPOINTS = {
    ("POST", "/api/open/v2/metrics/"),
    ("POST", "/api/open/v2/dimensions/"),
    ("POST", "/api/v2/metadata/metric/list"),
    ("POST", "/api/v2/metadata/dim/list"),
    ("POST", "/api/v2/metadata/alias/list"),
    ("POST", "/api/v2/metadata/adlog/list"),
    ("POST", "/api/metadata/metric/detail"),
    ("POST", "/api/metadata/dim/edit"),
    ("POST", "/api/metadata/alias/edit"),
    ("GET", "/api/v2/metadata/adlog/queryEventTrack"),
    ("POST", "/api/metadata/eventTrack/event/queryDetail"),
    ("POST", "/api/metadata/insight/real-expression"),
}


class QueryError(Exception):
    """A user-facing query failure."""

    def __init__(
        self,
        message: str,
        *,
        kind: str = "query_error",
        exit_code: int = 2,
        details: Any = None,
    ) -> None:
        super().__init__(message)
        self.message = message
        self.kind = kind
        self.exit_code = exit_code
        self.details = details


class HttpClient:
    """Small curl-backed client restricted to known read-only endpoints."""

    def __init__(self, env: str = "office", include_raw: bool = False) -> None:
        if env not in ENVIRONMENTS:
            raise QueryError(f"未知环境：{env}", kind="validation")
        self.env = env
        self.base_url = ENVIRONMENTS[env]
        self.include_raw = include_raw
        self.raw_responses: list[dict[str, Any]] = []
        self._raw_lock = threading.Lock()

    def request(
        self,
        method: str,
        path: str,
        *,
        label: str,
        body: dict[str, Any] | None = None,
        query: dict[str, Any] | None = None,
    ) -> Any:
        method = method.upper()
        if (method, path) not in READ_ONLY_ENDPOINTS:
            raise QueryError(
                f"拒绝调用未登记的只读接口：{method} {path}",
                kind="safety",
            )

        url = f"{self.base_url}{path}"
        if query:
            url = f"{url}?{urlencode(query, doseq=True)}"

        argv = [
            "curl",
            "--fail-with-body",
            "-sS",
            "--connect-timeout",
            "5",
            "--max-time",
            "25",
            "-X",
            method,
            url,
        ]
        if body is not None:
            argv.extend(
                [
                    "-H",
                    "Content-Type: application/json",
                    "--data",
                    json.dumps(body, ensure_ascii=False, separators=(",", ":")),
                ]
            )

        try:
            completed = subprocess.run(
                argv,
                capture_output=True,
                text=True,
                check=False,
                timeout=30,
            )
        except FileNotFoundError as exc:
            raise QueryError("未找到 curl，无法访问 DataPi", kind="dependency", exit_code=3) from exc
        except subprocess.TimeoutExpired as exc:
            raise QueryError(
                f"DataPi 请求超时：{label}",
                kind="timeout",
                exit_code=3,
            ) from exc

        if completed.returncode != 0:
            diagnostic = (completed.stdout or completed.stderr or "").strip()
            if len(diagnostic) > 800:
                diagnostic = f"{diagnostic[:800]}…"
            raise QueryError(
                f"DataPi 请求失败：{label}；{diagnostic or f'curl exit {completed.returncode}'}",
                kind="transport",
                exit_code=3,
            )

        try:
            envelope = json.loads(completed.stdout)
        except json.JSONDecodeError as exc:
            snippet = completed.stdout.strip()[:500]
            raise QueryError(
                f"DataPi 返回非 JSON：{label}；{snippet}",
                kind="invalid_response",
                exit_code=3,
            ) from exc

        if not isinstance(envelope, dict):
            raise QueryError(
                f"DataPi 返回值不是 JSON 对象：{label}",
                kind="invalid_response",
                exit_code=3,
            )
        if envelope.get("code") != 0:
            raise QueryError(
                f"DataPi 业务错误：{label}；code={envelope.get('code')}；"
                f"message={envelope.get('message')}",
                kind="upstream",
                exit_code=3,
                details=envelope,
            )

        if self.include_raw:
            raw = {
                "label": label,
                "method": method,
                "path": path,
                "response": envelope,
            }
            with self._raw_lock:
                self.raw_responses.append(raw)
        return envelope.get("data")


def _int(value: Any) -> int | None:
    if value is None or isinstance(value, bool):
        return None
    try:
        return int(value)
    except (TypeError, ValueError):
        return None


def _first(*values: Any) -> Any:
    for value in values:
        if value is not None and value != "":
            return value
    return None


def _list(value: Any) -> list[Any]:
    return value if isinstance(value, list) else []


def _mapping(value: Any) -> dict[str, Any]:
    return value if isinstance(value, dict) else {}


def _drop_none(value: Any) -> Any:
    if isinstance(value, dict):
        return {key: _drop_none(item) for key, item in value.items() if item is not None}
    if isinstance(value, list):
        return [_drop_none(item) for item in value]
    return value


def _status(code: Any) -> tuple[int | None, str | None]:
    int_code = _int(code)
    if int_code is None:
        return None, str(code) if code not in (None, "") else None
    return int_code, STATUS_NAMES.get(int_code, f"unknown({int_code})")


def _pipelines(codes: Any) -> tuple[list[int], list[str]]:
    result_codes = [code for code in (_int(item) for item in _list(codes)) if code is not None]
    return result_codes, [PIPELINE_NAMES.get(code, f"unknown({code})") for code in result_codes]


def _owners(value: Any) -> list[str]:
    owners: list[str] = []
    if isinstance(value, str):
        stripped = value.strip()
        if stripped.startswith(("[", "{")):
            try:
                parsed = json.loads(stripped)
            except json.JSONDecodeError:
                parsed = None
            if parsed is not None:
                return _owners(parsed if isinstance(parsed, list) else [parsed])
        chunks = stripped.replace(";", ",").split(",")
        owners.extend(chunk.strip() for chunk in chunks if chunk.strip())
    elif isinstance(value, list):
        for item in value:
            if isinstance(item, str) and item.strip():
                owners.append(item.strip())
            elif isinstance(item, dict):
                name = _first(item.get("name"), item.get("userName"), item.get("email"))
                if name:
                    owners.append(str(name))
    return list(dict.fromkeys(owners))


def _compact_references(value: Any) -> list[dict[str, Any]]:
    result = []
    for item in _list(value):
        data = _mapping(item)
        result.append(
            _drop_none(
                {
                    "id": data.get("logicalDatasourceId"),
                    "name": data.get("logicalDatasourceName"),
                    "statusCode": data.get("status"),
                    "owner": data.get("owner"),
                    "link": data.get("logicalDatasourceLink"),
                }
            )
        )
    return result


def _compact_tickets(value: Any) -> list[dict[str, Any]]:
    result = []
    for item in _list(value):
        data = _mapping(item)
        result.append(
            _drop_none(
                {
                    "id": data.get("ticketId"),
                    "status": data.get("ticketStatus"),
                    "operation": data.get("crudType"),
                    "link": data.get("ticketLink"),
                }
            )
        )
    return result


def _compact_requirements(value: Any) -> list[dict[str, Any]]:
    result = []
    for item in _list(value):
        data = _mapping(item)
        result.append(
            _drop_none(
                {
                    "id": data.get("id"),
                    "title": data.get("title"),
                    "type": data.get("type"),
                    "prd": data.get("prd"),
                }
            )
        )
    return result


def _tags(value: Any) -> list[str]:
    if isinstance(value, str):
        return [item.strip() for item in value.split(",") if item.strip() and item.strip() != "null"]
    result = []
    for item in _list(value):
        if isinstance(item, str):
            result.append(item)
        elif isinstance(item, dict):
            name = _first(item.get("name"), item.get("label"))
            if name:
                result.append(str(name))
    return result


def _properties(value: Any) -> dict[str, Any]:
    result: dict[str, Any] = {}
    for item in _list(value):
        prop = _mapping(item)
        label = prop.get("label")
        payload = _mapping(prop.get("payload"))
        if not label:
            continue
        for key in ("text", "employee", "action", "url"):
            content = _mapping(payload.get(key))
            candidate = _first(
                content.get("value"),
                content.get("name"),
                content.get("userName"),
                content.get("url"),
            )
            if candidate is not None:
                result[str(label)] = candidate
                break
    return result


def _data_type_name(code: Any, text: Any = None, *, adlog: bool = False) -> str | None:
    if text not in (None, ""):
        return str(text).strip().lower()
    int_code = _int(code)
    if int_code is None:
        return None
    names = ADLOG_DATA_TYPE_NAMES if adlog else DATA_TYPE_NAMES
    return names.get(int_code, f"unknown({int_code})")


def normalize_project(value: Any) -> str | None:
    if value is None:
        return None
    text = str(value).strip()
    normalized = PROJECT_INPUTS.get(text)
    if normalized is None:
        normalized = PROJECT_INPUTS.get(text.lower())
    if normalized is None:
        raise QueryError(
            "项目ID必须是：指南针、投后广告数据、自然流量数据、度量数据",
            kind="validation",
        )
    return normalized


class DataPiQuery:
    """DataPi query and normalization workflows."""

    def __init__(self, client: HttpClient) -> None:
        self.client = client

    def _open_lookup(
        self,
        item_type: str,
        project: str,
        *,
        name: str | None = None,
        item_id: int | None = None,
    ) -> dict[str, Any]:
        project_id = PROJECTS[project]
        if item_type == "metric":
            path = "/api/open/v2/metrics/"
            body: dict[str, Any] = {
                "projectId": project_id,
                "pageNo": 1,
                "pageSize": 100,
                "needConvertFormulaToIds": False,
                "returnAtomMetricFormula": True,
                "useCompassStyle": False,
            }
            body["identifiers" if name is not None else "metricIds"] = [
                name if name is not None else item_id
            ]
        elif item_type == "dimension":
            path = "/api/open/v2/dimensions/"
            body = {
                "projectId": project_id,
                "pageNo": 1,
                "pageSize": 100,
                "returnRecord": False,
                "useCompassStyle": False,
            }
            body["identifiers" if name is not None else "dimensionIds"] = [
                name if name is not None else item_id
            ]
        else:
            raise QueryError(f"{item_type} 不支持 OpenAPI 精确查询", kind="internal")

        payload = _mapping(
            self.client.request(
                "POST",
                path,
                label=f"{item_type}-open-lookup",
                body=body,
            )
        )
        candidates = _list(payload.get("data"))
        matches = []
        for candidate in candidates:
            data = _mapping(candidate)
            candidate_project = _int(data.get("projectId"))
            if candidate_project is not None and candidate_project != project_id:
                continue
            if name is not None:
                if name not in (data.get("identifier"), data.get("name")):
                    continue
            elif _int(data.get("id")) != item_id:
                continue
            matches.append(data)
        return self._one_or_error(item_type, project, name, item_id, matches)

    @staticmethod
    def _one_or_error(
        item_type: str,
        project: str | None,
        name: str | None,
        item_id: int | None,
        matches: list[dict[str, Any]],
    ) -> dict[str, Any]:
        target = f"name={name}" if name is not None else f"id={item_id}"
        if not matches:
            raise QueryError(
                f"未找到 {item_type}：{target}"
                + (f"，项目ID={PROJECT_NAMES.get(project, project)}" if project else ""),
                kind="not_found",
            )
        if len(matches) > 1:
            candidates = [
                {
                    "id": item.get("id"),
                    "name": _first(item.get("identifier"), item.get("name")),
                    "projectId": item.get("projectId"),
                }
                for item in matches
            ]
            raise QueryError(
                f"{item_type} 精确查询返回多个候选，请改用 ID",
                kind="ambiguous",
                details={"candidates": candidates},
            )
        return matches[0]

    def _metric_get(self, project: str, name: str | None, item_id: int | None) -> dict[str, Any]:
        opened = self._open_lookup("metric", project, name=name, item_id=item_id)
        resolved_id = _int(opened.get("id"))
        detail = _mapping(
            self.client.request(
                "POST",
                "/api/metadata/metric/detail",
                label="metric-detail",
                body={"id": resolved_id, "useCompassStyle": False},
            )
        )
        info = _mapping(detail.get("metricInfo"))
        data_type_code = _int(_first(info.get("dataType"), opened.get("dateTypeId")))
        status_code, status_name = _status(info.get("status"))
        pipeline_codes, pipeline_names = _pipelines(info.get("pipelines"))
        return _drop_none(
            {
                "type": "metric",
                "id": resolved_id,
                "name": _first(opened.get("identifier"), opened.get("name"), info.get("name")),
                "standardName": info.get("standardName"),
                "project": PROJECT_NAMES[project],
                "projectId": PROJECTS[project],
                "description": _first(info.get("metricDesc"), opened.get("description")),
                "dataTypeCode": data_type_code,
                "dataType": DATA_TYPE_NAMES.get(data_type_code, f"unknown({data_type_code})")
                if data_type_code is not None
                else None,
                "statusCode": status_code,
                "status": status_name,
                "metricTypeCode": _int(_first(opened.get("metricTypeId"), info.get("type"))),
                "metricType": info.get("typeLabel"),
                "unitCode": _int(opened.get("statUnitId")),
                "unit": info.get("unit"),
                "level": info.get("level"),
                "category": info.get("category"),
                "owners": _owners(_first(info.get("owner"), opened.get("owner"))),
                "pipelineCodes": pipeline_codes,
                "pipelines": pipeline_names,
                "compassId": info.get("compassId"),
                "bizScenes": _first(info.get("bizScenes"), opened.get("bizScenes")),
                "tags": _tags(info.get("tag")),
                "relatedDatasources": _compact_references(detail.get("referInfo")),
                "tickets": _compact_tickets(detail.get("ticketInfoList")),
                "requirements": _compact_requirements(detail.get("requirementList")),
            }
        )

    def _dimension_get(
        self,
        project: str,
        name: str | None,
        item_id: int | None,
    ) -> dict[str, Any]:
        opened = self._open_lookup("dimension", project, name=name, item_id=item_id)
        resolved_id = _int(opened.get("id"))
        detail = _mapping(
            self.client.request(
                "POST",
                "/api/metadata/dim/edit",
                label="dimension-detail",
                body={"id": resolved_id, "projectId": PROJECTS[project]},
            )
        )
        info = _mapping(detail.get("dimInfo"))
        data_type_code = _int(info.get("dataType"))
        status_code, status_name = _status(info.get("status"))
        pipeline_codes, pipeline_names = _pipelines(info.get("pipelines"))
        return _drop_none(
            {
                "type": "dimension",
                "id": resolved_id,
                "name": _first(opened.get("identifier"), opened.get("name"), info.get("name")),
                "standardName": info.get("standardName"),
                "project": PROJECT_NAMES[project],
                "projectId": PROJECTS[project],
                "description": _first(info.get("description"), opened.get("description")),
                "dataTypeCode": data_type_code,
                "dataType": _data_type_name(data_type_code, info.get("dataTypeStr")),
                "statusCode": status_code,
                "status": status_name,
                "owners": _owners(_first(info.get("owner"), opened.get("owner"))),
                "pipelineCodes": pipeline_codes,
                "pipelines": pipeline_names,
                "compassId": info.get("compassId"),
                "bizScenes": _first(info.get("bizScenes"), opened.get("bizScenes")),
                "relatedDatasourceId": _first(
                    info.get("relatedDatasourceId"), info.get("datasourceId")
                ),
                "relatedFieldName": info.get("relatedFieldName"),
                "tags": _tags(info.get("tags")),
                "relatedDatasources": _compact_references(detail.get("referInfo")),
                "tickets": _compact_tickets(detail.get("ticketInfoList")),
                "requirements": _compact_requirements(detail.get("requirementList")),
            }
        )

    def _alias_detail(
        self,
        project: str,
        *,
        name: str | None = None,
        item_id: int | None = None,
    ) -> dict[str, Any]:
        body: dict[str, Any] = {"projectId": PROJECTS[project]}
        if name is not None:
            body["fieldName"] = name
        else:
            body["id"] = item_id
        detail = _mapping(
            self.client.request(
                "POST",
                "/api/metadata/alias/edit",
                label="alias-detail",
                body=body,
            )
        )
        info = _mapping(detail.get("aliasInfo"))
        if not info:
            return self._one_or_error("alias", project, name, item_id, [])
        if _int(info.get("projectId")) != PROJECTS[project]:
            return self._one_or_error("alias", project, name, item_id, [])
        if name is not None and info.get("name") != name:
            return self._one_or_error("alias", project, name, item_id, [])
        if item_id is not None and _int(info.get("id")) != item_id:
            return self._one_or_error("alias", project, name, item_id, [])

        data_type_code = _int(info.get("dataType"))
        status_code, status_name = _status(info.get("status"))
        pipeline_codes, pipeline_names = _pipelines(info.get("pipelines"))
        return _drop_none(
            {
                "type": "alias",
                "id": _int(info.get("id")),
                "name": info.get("name"),
                "standardName": info.get("standardName"),
                "project": PROJECT_NAMES[project],
                "projectId": PROJECTS[project],
                "description": info.get("description"),
                "dataTypeCode": data_type_code,
                "dataType": DATA_TYPE_NAMES.get(data_type_code, f"unknown({data_type_code})")
                if data_type_code is not None
                else None,
                "statusCode": status_code,
                "status": status_name,
                "owners": _owners(info.get("owner")),
                "pipelineCodes": pipeline_codes,
                "pipelines": pipeline_names,
                "taskIds": _list(info.get("taskList")),
                "relativeId": info.get("relativeId"),
                "relativeType": info.get("relativeType"),
                "relativeUrl": info.get("relativeUrl"),
                "datasourceId": info.get("datasourceId"),
                "tags": _tags(info.get("tags")),
                "tickets": _compact_tickets(detail.get("ticketInfoList")),
                "requirements": _compact_requirements(detail.get("requirementList")),
            }
        )

    @staticmethod
    def _normalize_adlog_record(data: dict[str, Any]) -> dict[str, Any]:
        type_raw = _first(data.get("_fieldTypeCode"), data.get("fieldType"))
        type_code = _int(type_raw)
        type_text = data.get("fieldType") if _int(data.get("fieldType")) is None else None
        status_raw = _first(data.get("_fieldStatusCode"), data.get("fieldStatus"))
        status_code = _int(status_raw)
        status_name = (
            str(data.get("fieldStatus"))
            if isinstance(data.get("fieldStatus"), str)
            else ADLOG_STATUS_NAMES.get(status_code, f"unknown({status_code})")
            if status_code is not None
            else None
        )
        return _drop_none(
            {
                "type": "adlog",
                "id": _int(data.get("id")),
                "name": data.get("fieldName"),
                "description": data.get("fieldExplanation"),
                "dataTypeCode": _first(type_code, data.get("_fieldTypeCode")),
                "dataType": _data_type_name(type_code, type_text, adlog=True),
                "statusCode": status_code,
                "status": status_name,
                "owners": _owners(data.get("owner")),
                "traffic": data.get("traffic"),
                "flowType": data.get("flowType"),
                "flowTypeCode": data.get("_flowTypeCode"),
                "fieldSource": data.get("fieldSource"),
                "fieldSourceCode": data.get("_fieldSourceCode"),
                "fieldTtl": data.get("fieldTtl"),
                "isIncludePb": data.get("isIncludePb"),
                "isHiveField": data.get("isHiveField"),
                "isExt": data.get("isExt"),
                "fieldProcess": data.get("fieldProcess"),
                "organicFieldProcess": data.get("organicFieldProcess"),
                "sendFieldSourceDetail": data.get("sendFieldSourceDetail"),
            }
        )

    def _adlog_get(self, name: str | None, item_id: int | None) -> list[dict[str, Any]]:
        if name is not None:
            records = _list(
                self.client.request(
                    "GET",
                    "/api/v2/metadata/adlog/queryEventTrack",
                    label="adlog-name-lookup",
                    query={"fieldName": name},
                )
            )
            matches = [
                self._normalize_adlog_record(_mapping(item))
                for item in records
                if _mapping(item).get("fieldName") == name
            ]
            if not matches:
                raise QueryError(f"未找到 adlog：name={name}", kind="not_found")
            return matches

        detail = _mapping(
            self.client.request(
                "POST",
                "/api/metadata/eventTrack/event/queryDetail",
                label="adlog-detail",
                body={"id": item_id},
            )
        )
        field_info = _mapping(detail.get("fieldInfo"))
        field_detail = _mapping(detail.get("fieldDetailVO"))
        if not field_info and not field_detail:
            raise QueryError(f"未找到 adlog：id={item_id}", kind="not_found")
        merged = dict(field_info)
        merged.update({key: value for key, value in field_detail.items() if value is not None})
        merged["id"] = _first(field_info.get("id"), item_id)
        merged["_fieldTypeCode"] = field_info.get("fieldType")
        merged["_fieldStatusCode"] = field_info.get("fieldStatus")
        merged["_fieldSourceCode"] = field_info.get("fieldSource")
        merged["_flowTypeCode"] = field_info.get("flowType")
        item = self._normalize_adlog_record(merged)
        item["byteIOLineage"] = _list(detail.get("byteIOLineage"))
        item["etlLineage"] = _list(detail.get("etlLineage"))
        item["assetLineage"] = _list(detail.get("assetLineage"))
        item["tickets"] = _compact_tickets(detail.get("ticketInfoList"))
        return [_drop_none(item)]

    def get(
        self,
        item_type: str,
        project: str | None,
        *,
        name: str | None,
        item_id: int | None,
    ) -> tuple[list[dict[str, Any]], dict[str, Any] | None, list[str]]:
        if item_type == "metric":
            return [self._metric_get(project or "", name, item_id)], None, []
        if item_type == "dimension":
            return [self._dimension_get(project or "", name, item_id)], None, []
        if item_type == "alias":
            return [self._alias_detail(project or "", name=name, item_id=item_id)], None, []
        return self._adlog_get(name, item_id), None, []

    @staticmethod
    def _normalize_search_item(
        item_type: str,
        project: str | None,
        candidate: dict[str, Any],
    ) -> dict[str, Any]:
        content = _mapping(candidate.get("dataContent"))
        specific = _mapping(content.get(item_type))
        props = _properties(candidate.get("propertyList"))
        data_type_code = _int(specific.get("dataType"))
        field_type = specific.get("fieldType")
        field_type_code = _int(field_type)
        status_value = _first(specific.get("status"), specific.get("fieldStatus"))
        status_code, status_name = _status(status_value)
        pipeline_codes, pipeline_names = _pipelines(specific.get("pipelines"))
        result = {
            "type": item_type,
            "id": _int(_first(candidate.get("id"), specific.get("id"))),
            "name": _first(candidate.get("name"), specific.get("name"), specific.get("fieldName")),
            "description": candidate.get("description"),
            "project": PROJECT_NAMES.get(project) if project else None,
            "projectId": PROJECTS.get(project) if project else None,
            "dataTypeCode": data_type_code,
            "dataType": _first(
                _data_type_name(data_type_code, specific.get("dataTypeStr")),
                _data_type_name(
                    field_type_code,
                    field_type if field_type_code is None else None,
                    adlog=item_type == "adlog",
                ),
                _data_type_name(None, props.get("数据类型")),
                _data_type_name(None, props.get("字段类型")),
            ),
            "statusCode": status_code,
            "status": status_name,
            "owners": _owners(props.get("负责人")),
            "pipelineCodes": pipeline_codes,
            "pipelines": pipeline_names,
            "labels": _mapping(candidate.get("labels")),
            "properties": props,
        }
        if item_type == "adlog":
            result.update(
                {
                    "project": None,
                    "projectId": None,
                    "fieldSource": _first(specific.get("fieldSource"), props.get("字段来源")),
                    "flowType": specific.get("flowType"),
                    "isIncludePb": specific.get("isIncludePb"),
                    "isHiveField": specific.get("isHiveField"),
                    "isExt": specific.get("isExt"),
                }
            )
        return _drop_none(result)

    def _simple_search(
        self,
        item_type: str,
        project: str | None,
        keyword: str,
        limit: int,
    ) -> tuple[list[dict[str, Any]], dict[str, Any], list[str]]:
        paths = {
            "metric": "/api/v2/metadata/metric/list",
            "dimension": "/api/v2/metadata/dim/list",
            "adlog": "/api/v2/metadata/adlog/list",
        }
        body: dict[str, Any] = {
            "pageNo": 1,
            "pageSize": limit,
            "searchKeyword": keyword,
        }
        if project is not None:
            body["projectId"] = PROJECTS[project]
        payload = _mapping(
            self.client.request(
                "POST",
                paths[item_type],
                label=f"{item_type}-search",
                body=body,
            )
        )
        candidates = _list(payload.get("resultList"))
        items = [
            self._normalize_search_item(item_type, project, _mapping(candidate))
            for candidate in candidates[:limit]
        ]
        upstream_page = _mapping(payload.get("page"))
        return (
            items,
            {
                "limit": limit,
                "returned": len(items),
                "upstreamTotal": upstream_page.get("totalSize"),
            },
            [],
        )

    def _alias_search(
        self,
        project: str,
        keyword: str,
        limit: int,
    ) -> tuple[list[dict[str, Any]], dict[str, Any], list[str]]:
        page_size = 50
        max_scan = 200
        page_no = 1
        scanned = 0
        upstream_total: int | None = None
        last_page = False
        results: list[dict[str, Any]] = []
        warnings: list[str] = []

        while scanned < max_scan and len(results) < limit and not last_page:
            payload = _mapping(
                self.client.request(
                    "POST",
                    "/api/v2/metadata/alias/list",
                    label=f"alias-search-page-{page_no}",
                    body={
                        "pageNo": page_no,
                        "pageSize": page_size,
                        "searchKeyword": keyword,
                        "projectId": PROJECTS[project],
                    },
                )
            )
            candidates = _list(payload.get("resultList"))
            page = _mapping(payload.get("page"))
            upstream_total = _int(page.get("totalSize"))
            last_page = bool(page.get("lastPage")) or not candidates
            remaining = max_scan - scanned
            candidates = candidates[:remaining]
            scanned += len(candidates)

            def fetch(candidate: Any) -> tuple[dict[str, Any] | None, str | None]:
                candidate_id = _int(_mapping(candidate).get("id"))
                if candidate_id is None:
                    return None, "别名列表返回缺失 ID 的记录，已跳过"
                try:
                    return self._alias_detail(project, item_id=candidate_id), None
                except QueryError as exc:
                    if exc.kind == "not_found":
                        return None, None
                    return None, f"别名 {candidate_id} 详情查询失败：{exc.message}"

            with ThreadPoolExecutor(max_workers=min(8, max(1, len(candidates)))) as executor:
                for item, warning in executor.map(fetch, candidates):
                    if warning:
                        warnings.append(warning)
                    if item is not None:
                        results.append(item)
            if len(results) >= limit:
                results = results[:limit]
                break
            page_no += 1

        if scanned >= max_scan and not last_page and len(results) < limit:
            warnings.append(
                f"别名候选已扫描上限 {max_scan} 条，结果可能不完整；"
                "请使用更具体的关键词缩小范围"
            )
        return (
            results,
            {
                "limit": limit,
                "returned": len(results),
                "scanned": scanned,
                "upstreamTotal": upstream_total,
            },
            list(dict.fromkeys(warnings)),
        )

    def search(
        self,
        item_type: str,
        project: str | None,
        *,
        keyword: str,
        limit: int,
    ) -> tuple[list[dict[str, Any]], dict[str, Any], list[str]]:
        if item_type == "alias":
            return self._alias_search(project or "", keyword, limit)
        return self._simple_search(item_type, project, keyword, limit)

    def expression(
        self,
        item_type: str,
        project: str,
        *,
        name: str | None,
        item_id: int | None,
    ) -> tuple[list[dict[str, Any]], None, list[str]]:
        if item_type in ("metric", "dimension"):
            identity = self._open_lookup(item_type, project, name=name, item_id=item_id)
            resolved_id = _int(identity.get("id"))
            resolved_name = _first(identity.get("identifier"), identity.get("name"))
        else:
            alias = self._alias_detail(project, name=name, item_id=item_id)
            resolved_id = _int(alias.get("id"))
            resolved_name = alias.get("name")

        expression = _mapping(
            self.client.request(
                "POST",
                "/api/metadata/insight/real-expression",
                label=f"{item_type}-real-expression",
                body={
                    "id": resolved_id,
                    "fieldName": resolved_name,
                    "fieldType": FIELD_TYPES[item_type],
                    "projectId": PROJECTS[project],
                },
            )
        )
        aliases = _list(expression.get("usageAliasList"))
        mode = (
            "passthrough"
            if expression.get("origin") == resolved_name
            and expression.get("flat") == resolved_name
            and not aliases
            else "expanded"
        )
        item = {
            "type": item_type,
            "id": resolved_id,
            "name": resolved_name,
            "project": PROJECT_NAMES[project],
            "projectId": PROJECTS[project],
            "expression": {
                "mode": mode,
                "origin": expression.get("origin"),
                "flat": expression.get("flat"),
                "subQuery": expression.get("subQuery"),
                "usageAliasList": aliases,
            },
        }
        return [_drop_none(item)], None, []


def validate_args(args: argparse.Namespace) -> None:
    if args.type == "adlog":
        if args.project is not None:
            raise QueryError("adlog 不使用项目ID，请移除 --project", kind="validation")
    elif args.project is None:
        raise QueryError(
            f"{args.type} 查询必须指定项目ID："
            f"{'、'.join(PROJECT_NAMES.values())}",
            kind="validation",
        )
    else:
        normalize_project(args.project)
    if getattr(args, "name", None) is not None and not args.name.strip():
        raise QueryError("--name 不能为空", kind="validation")
    if getattr(args, "keyword", None) is not None and not args.keyword.strip():
        raise QueryError("--keyword 不能为空", kind="validation")
    if getattr(args, "limit", None) is not None and not 1 <= args.limit <= 100:
        raise QueryError("--limit 必须在 1 到 100 之间", kind="validation")


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        description="只读查询 DataPi 指标、维度、别名和 adlog 元数据"
    )
    subparsers = parser.add_subparsers(dest="command", required=True)

    def add_common(subparser: argparse.ArgumentParser, types: tuple[str, ...]) -> None:
        subparser.add_argument("--type", choices=types, required=True)
        subparser.add_argument(
            "--project",
            metavar="PROJECT_ID",
            help="项目ID：指南针、投后广告数据、自然流量数据、度量数据",
        )
        subparser.add_argument("--env", choices=tuple(ENVIRONMENTS), default="office")
        subparser.add_argument("--format", choices=("markdown", "json"), default="markdown")
        subparser.add_argument("--raw", action="store_true")

    def add_identity(subparser: argparse.ArgumentParser) -> None:
        identity = subparser.add_mutually_exclusive_group(required=True)
        identity.add_argument("--name")
        identity.add_argument("--id", dest="item_id", type=int)

    get_parser = subparsers.add_parser("get", help="按名称或 ID 精确查询")
    add_common(get_parser, ("metric", "dimension", "alias", "adlog"))
    add_identity(get_parser)

    search_parser = subparsers.add_parser("search", help="按关键词模糊搜索")
    add_common(search_parser, ("metric", "dimension", "alias", "adlog"))
    search_parser.add_argument("--keyword", required=True)
    search_parser.add_argument("--limit", type=int, default=20)

    expression_parser = subparsers.add_parser(
        "expression",
        help="查询 origin、flat、subQuery 和 usageAliasList",
    )
    add_common(expression_parser, ("metric", "dimension", "alias"))
    add_identity(expression_parser)
    return parser


def execute(args: argparse.Namespace, client: HttpClient | None = None) -> dict[str, Any]:
    validate_args(args)
    project = normalize_project(args.project)
    actual_client = client or HttpClient(args.env, include_raw=args.raw)
    service = DataPiQuery(actual_client)
    name = getattr(args, "name", None)
    item_id = getattr(args, "item_id", None)
    if args.command == "get":
        items, page, warnings = service.get(
            args.type,
            project,
            name=name,
            item_id=item_id,
        )
    elif args.command == "search":
        items, page, warnings = service.search(
            args.type,
            project,
            keyword=args.keyword.strip(),
            limit=args.limit,
        )
    else:
        items, page, warnings = service.expression(
            args.type,
            project or "",
            name=name,
            item_id=item_id,
        )

    query = _drop_none(
        {
            "command": args.command,
            "type": args.type,
            "project": PROJECT_NAMES.get(project) if project else None,
            "projectId": PROJECTS.get(project) if project else None,
            "name": name,
            "id": item_id,
            "keyword": getattr(args, "keyword", None),
            "limit": getattr(args, "limit", None),
            "env": args.env,
        }
    )
    result: dict[str, Any] = {
        "query": query,
        "items": items,
        "page": page,
        "warnings": warnings,
    }
    if args.raw:
        result["rawResponses"] = list(getattr(actual_client, "raw_responses", []))
    return result


def _markdown_escape(value: Any) -> str:
    if value is None:
        return ""
    if isinstance(value, list):
        value = ", ".join(str(item) for item in value)
    return str(value).replace("|", "\\|").replace("\n", " ")


def render_markdown(result: dict[str, Any]) -> str:
    query = _mapping(result.get("query"))
    items = _list(result.get("items"))
    lines = [
        "# DataPi 查询结果",
        "",
        f"- 操作：`{query.get('command')}`",
        f"- 类型：`{query.get('type')}`",
        f"- 环境：`{query.get('env')}`",
    ]
    if query.get("project"):
        lines.append(f"- 项目ID：`{query.get('project')}`")
    for warning in _list(result.get("warnings")):
        lines.extend(["", f"> 警告：{warning}"])

    if not items:
        lines.extend(["", "未找到匹配结果。"])
    elif query.get("command") == "expression":
        for item in items:
            expression = _mapping(_mapping(item).get("expression"))
            lines.extend(
                [
                    "",
                    f"## {_markdown_escape(_mapping(item).get('name'))} "
                    f"(ID: {_markdown_escape(_mapping(item).get('id'))})",
                    "",
                    f"- 口径模式：`{expression.get('mode')}`",
                    f"- 依赖别名：{_markdown_escape(expression.get('usageAliasList')) or '无'}",
                ]
            )
            for field, label in (
                ("origin", "Origin"),
                ("flat", "Flat"),
                ("subQuery", "SubQuery"),
            ):
                lines.extend(
                    [
                        "",
                        f"### {label}",
                        "",
                        "```sql",
                        str(expression.get(field) or ""),
                        "```",
                    ]
                )
    else:
        lines.extend(
            [
                "",
                "| 类型 | 项目ID | ID | 名称 | 状态 | 数据类型 | 负责人 | 描述 |",
                "|---|---|---:|---|---|---|---|---|",
            ]
        )
        for item in items:
            data = _mapping(item)
            lines.append(
                "| "
                + " | ".join(
                    _markdown_escape(value)
                    for value in (
                        data.get("type"),
                        data.get("project"),
                        data.get("id"),
                        data.get("name"),
                        data.get("status"),
                        data.get("dataType"),
                        data.get("owners"),
                        data.get("description"),
                    )
                )
                + " |"
            )
        if query.get("command") == "get":
            for item in items:
                data = _mapping(item)
                lines.extend(["", f"## {_markdown_escape(data.get('name'))}"])
                details = []
                for key, label in (
                    ("standardName", "标准名"),
                    ("metricType", "指标类型"),
                    ("unit", "单位"),
                    ("level", "等级"),
                    ("pipelines", "链路"),
                ):
                    if data.get(key) not in (None, [], ""):
                        details.append(f"- {label}：{_markdown_escape(data.get(key))}")
                lines.extend(details or ["- 无额外摘要字段"])
                references = _list(data.get("relatedDatasources"))
                if references:
                    lines.extend(["", "### 关联数据源", ""])
                    for reference in references:
                        ref = _mapping(reference)
                        lines.append(
                            f"- `{_markdown_escape(ref.get('id'))}` "
                            f"{_markdown_escape(ref.get('name'))}"
                        )
                for key, label in (
                    ("fieldProcess", "Adlog 处理逻辑"),
                    ("organicFieldProcess", "Organic 处理逻辑"),
                ):
                    if data.get(key) not in (None, ""):
                        lines.extend(["", f"### {label}", "", "```json", str(data[key]), "```"])

    if result.get("page") is not None:
        page = _mapping(result.get("page"))
        lines.extend(
            [
                "",
                f"返回 {page.get('returned', len(items))} 条"
                + (
                    f"，扫描 {page.get('scanned')} 条候选"
                    if page.get("scanned") is not None
                    else ""
                )
                + (
                    f"，上游共 {page.get('upstreamTotal')} 条"
                    if page.get("upstreamTotal") is not None
                    else ""
                )
                + "。",
            ]
        )
    if "rawResponses" in result:
        lines.extend(
            [
                "",
                "## Raw Responses",
                "",
                "```json",
                json.dumps(result["rawResponses"], ensure_ascii=False, indent=2),
                "```",
            ]
        )
    return "\n".join(lines)


def _render_error(error: QueryError, output_format: str) -> str:
    payload = {
        "error": {
            "kind": error.kind,
            "message": error.message,
            "details": error.details,
        }
    }
    if output_format == "json":
        return json.dumps(_drop_none(payload), ensure_ascii=False, indent=2)
    text = f"错误：{error.message}"
    if error.details:
        text += "\n" + json.dumps(error.details, ensure_ascii=False, indent=2)
    return text


def main(argv: list[str] | None = None) -> int:
    parser = build_parser()
    args = parser.parse_args(argv)
    try:
        result = execute(args)
    except QueryError as error:
        print(_render_error(error, getattr(args, "format", "markdown")), file=sys.stderr)
        return error.exit_code
    if args.format == "json":
        print(json.dumps(result, ensure_ascii=False, indent=2))
    else:
        print(render_markdown(result))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
