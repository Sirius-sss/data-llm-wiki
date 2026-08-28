#!/usr/bin/env python3
"""Query Datapi common-dimension candidates and apply conservative selection rules."""

from __future__ import annotations

import argparse
import ast
import json
import os
import sys
from pathlib import Path
from typing import Any
from urllib import error, request


DEFAULT_BASE_URL = "http://datapulse.tiktok-row.net/dify/v1"
DEFAULT_USER = "common_dimension_source_table"
DEFAULT_QUERY_INPUT = "query"
APP_MODES = ("auto", "workflow", "chat", "completion")


def load_local_env() -> None:
    candidates = [
        Path.cwd() / ".env.local",
        Path(__file__).resolve().parents[4] / ".env.local",
        Path(__file__).resolve().parents[1] / ".env.local",
    ]
    for env_path in candidates:
        if not env_path.is_file():
            continue
        for raw_line in env_path.read_text(encoding="utf-8").splitlines():
            line = raw_line.strip()
            if not line or line.startswith("#") or "=" not in line:
                continue
            key, value = line.split("=", 1)
            key = key.strip()
            value = value.strip().strip("'").strip('"')
            if key and key not in os.environ:
                os.environ[key] = value


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Query Datapi and normalize common-dimension candidates.",
    )
    parser.add_argument("--query", required=True, help="Dimension field name to query.")
    parser.add_argument(
        "--baseline-bp",
        default="",
        help="Optional business direction used to narrow multi-candidate results.",
    )
    parser.add_argument(
        "--table-type",
        default="",
        help="Optional table type used to narrow multi-candidate results.",
    )
    parser.add_argument(
        "--format",
        choices=("text", "json", "wiki"),
        default="text",
        help="Output format.",
    )
    parser.add_argument(
        "--base-url",
        default=os.environ.get("SOURCE_TABLE_WORKFLOW_BASE_URL")
        or os.environ.get("DATAPI_WORKFLOW_BASE_URL")
        or os.environ.get("DATAPI_DEFINITION_WORKFLOW_BASE_URL")
        or os.environ.get("DIFY_BASE_URL")
        or DEFAULT_BASE_URL,
        help="Datapi Dify API base URL.",
    )
    parser.add_argument(
        "--api-key",
        default=os.environ.get("SOURCE_TABLE_WORKFLOW_API_KEY")
        or os.environ.get("DATAPI_WORKFLOW_API_KEY")
        or os.environ.get("DATAPI_DEFINITION_WORKFLOW_API_KEY")
        or os.environ.get("DATAPI_DIFY_API_KEY")
        or os.environ.get("DIFY_API_KEY")
        or os.environ.get("DATAPI_API_KEY"),
        help="Datapi Dify app API key.",
    )
    parser.add_argument(
        "--mode",
        choices=APP_MODES,
        default=os.environ.get("DATAPI_DIFY_APP_MODE", "auto"),
        help="Dify app API mode. auto probes /info when possible, then falls back to workflow.",
    )
    parser.add_argument(
        "--query-input-name",
        default=os.environ.get("SOURCE_TABLE_WORKFLOW_QUERY_INPUT")
        or os.environ.get("DATAPI_WORKFLOW_QUERY_INPUT")
        or os.environ.get("DATAPI_DEFINITION_WORKFLOW_QUERY_INPUT")
        or os.environ.get("DATAPI_DIFY_QUERY_INPUT")
        or "",
        help="Workflow input variable name for the dimension query. Auto-probed when possible; defaults to query.",
    )
    parser.add_argument(
        "--baseline-input-name",
        default=os.environ.get("SOURCE_TABLE_WORKFLOW_BASELINE_INPUT")
        or os.environ.get("DATAPI_WORKFLOW_BASELINE_INPUT")
        or "baseline_bp",
        help="Optional Dify input variable name for baseline_bp when --send-context-inputs is used.",
    )
    parser.add_argument(
        "--table-type-input-name",
        default=os.environ.get("SOURCE_TABLE_WORKFLOW_TABLE_TYPE_INPUT")
        or os.environ.get("DATAPI_WORKFLOW_TABLE_TYPE_INPUT")
        or "table_type",
        help="Optional Dify input variable name for table_type when --send-context-inputs is used.",
    )
    parser.add_argument(
        "--send-context-inputs",
        action="store_true",
        help="Send baseline_bp and table_type to Dify inputs in addition to using them for local filtering.",
    )
    parser.add_argument(
        "--no-probe",
        action="store_true",
        help="Skip /info and /parameters probing and use explicit/default mode and input names.",
    )
    parser.add_argument(
        "--user",
        default=os.environ.get("SOURCE_TABLE_WORKFLOW_USER")
        or os.environ.get("DATAPI_WORKFLOW_USER")
        or os.environ.get("DATAPI_DEFINITION_WORKFLOW_USER")
        or DEFAULT_USER,
        help="User identifier sent to the Datapi workflow.",
    )
    parser.add_argument(
        "--timeout",
        type=int,
        default=60,
        help="HTTP timeout in seconds.",
    )
    parser.add_argument(
        "--top",
        type=int,
        default=5,
        help="Maximum number of ranked candidates to return in shortened views.",
    )
    return parser.parse_args()


def require_api_key(api_key: str | None) -> str:
    if api_key:
        return api_key
    raise SystemExit(
        "Missing Datapi Dify API key. Set SOURCE_TABLE_WORKFLOW_API_KEY, "
        "DATAPI_WORKFLOW_API_KEY, DATAPI_DIFY_API_KEY, DIFY_API_KEY, or pass --api-key explicitly."
    )


def explain_http_error(exc: error.HTTPError) -> str:
    detail = exc.read().decode("utf-8", errors="replace")
    if exc.code == 403 and ("网络权限受限" in detail or "rd-network" in detail):
        return (
            "Datapi Dify HTTP 403: current network segment cannot access the endpoint. "
            "This is a network ACL issue, not a no-data result. Apply/enable access to "
            "the configured DataPulse Dify endpoint, then retry."
        )
    if "<html" in detail.lower():
        detail = detail[:1000]
    return f"Datapi Dify HTTP {exc.code}: {detail}"


def request_json(
    base_url: str,
    api_key: str,
    path: str,
    timeout: int,
    payload: dict[str, Any] | None = None,
) -> dict[str, Any]:
    url = base_url.rstrip("/") + path
    data = None if payload is None else json.dumps(payload).encode("utf-8")
    method = "GET" if payload is None else "POST"
    req = request.Request(
        url,
        data=data,
        method=method,
        headers={
            "Authorization": f"Bearer {api_key}",
            "Content-Type": "application/json",
        },
    )
    try:
        with request.urlopen(req, timeout=timeout) as resp:
            return json.loads(resp.read().decode("utf-8"))
    except error.HTTPError as exc:
        raise SystemExit(explain_http_error(exc)) from exc
    except error.URLError as exc:
        raise SystemExit(f"Datapi Dify request failed: {exc}") from exc


def collect_variables(value: Any) -> list[str]:
    variables: list[str] = []
    if isinstance(value, dict):
        variable = value.get("variable")
        if isinstance(variable, str) and variable:
            variables.append(variable)
        for nested in value.values():
            variables.extend(collect_variables(nested))
    elif isinstance(value, list):
        for item in value:
            variables.extend(collect_variables(item))
    return variables


def probe_app(base_url: str, api_key: str, timeout: int) -> tuple[str | None, str | None]:
    mode: str | None = None
    query_input_name: str | None = None

    try:
        info = request_json(base_url, api_key, "/info", timeout)
        raw_mode = str(info.get("mode") or info.get("app_mode") or "").strip().lower()
        if raw_mode in {"workflow", "advanced-workflow"}:
            mode = "workflow"
        elif raw_mode in {"chat", "advanced-chat", "agent-chat"}:
            mode = "chat"
        elif raw_mode in {"completion", "text-generation"}:
            mode = "completion"
    except SystemExit as exc:
        if "network segment cannot access" in str(exc):
            raise
    except Exception:
        pass

    try:
        params = request_json(base_url, api_key, "/parameters", timeout)
        variables = collect_variables(params)
        preferred = (
            "query",
            "input",
            "dimension",
            "dimension_name",
            "field",
            "field_name",
            "name",
        )
        for candidate in preferred:
            if candidate in variables:
                query_input_name = candidate
                break
        if not query_input_name and variables:
            query_input_name = variables[0]
    except SystemExit as exc:
        if "network segment cannot access" in str(exc):
            raise
    except Exception:
        pass

    return mode, query_input_name


def build_inputs(
    query: str,
    query_input_name: str,
    baseline_bp: str,
    table_type: str,
    baseline_input_name: str,
    table_type_input_name: str,
    send_context_inputs: bool,
) -> dict[str, Any]:
    inputs: dict[str, Any] = {query_input_name: query}
    if send_context_inputs and baseline_bp:
        inputs[baseline_input_name] = baseline_bp
    if send_context_inputs and table_type:
        inputs[table_type_input_name] = table_type
    return inputs


def post_dify_app(
    base_url: str,
    api_key: str,
    mode: str,
    inputs: dict[str, Any],
    query: str,
    user: str,
    timeout: int,
) -> dict[str, Any]:
    if mode == "workflow":
        path = "/workflows/run"
        payload = {
            "inputs": inputs,
            "user": user,
            "response_mode": "blocking",
        }
    elif mode == "chat":
        path = "/chat-messages"
        payload = {
            "inputs": inputs,
            "query": query,
            "user": user,
            "response_mode": "blocking",
        }
    elif mode == "completion":
        path = "/completion-messages"
        payload = {
            "inputs": inputs,
            "user": user,
            "response_mode": "blocking",
        }
    else:
        raise ValueError(f"unsupported Dify mode: {mode}")

    response = request_json(base_url, api_key, path, timeout, payload)
    response["_dify_call"] = {"mode": mode, "path": path, "input_keys": sorted(inputs)}
    return response


def post_auto(
    base_url: str,
    api_key: str,
    requested_mode: str,
    query_input_name: str,
    query: str,
    baseline_bp: str,
    table_type: str,
    baseline_input_name: str,
    table_type_input_name: str,
    send_context_inputs: bool,
    user: str,
    timeout: int,
    no_probe: bool,
) -> dict[str, Any]:
    probed_mode: str | None = None
    probed_query_input: str | None = None
    if not no_probe:
        probed_mode, probed_query_input = probe_app(base_url, api_key, timeout)

    mode = requested_mode
    if mode == "auto":
        mode = probed_mode or "workflow"
    input_name = query_input_name or probed_query_input or DEFAULT_QUERY_INPUT
    inputs = build_inputs(
        query,
        input_name,
        baseline_bp,
        table_type,
        baseline_input_name,
        table_type_input_name,
        send_context_inputs,
    )

    if requested_mode != "auto":
        return post_dify_app(base_url, api_key, mode, inputs, query, user, timeout)

    modes = [mode] + [item for item in ("workflow", "chat", "completion") if item != mode]
    errors: list[str] = []
    for candidate_mode in modes:
        try:
            return post_dify_app(base_url, api_key, candidate_mode, inputs, query, user, timeout)
        except SystemExit as exc:
            message = str(exc)
            if "network segment cannot access" in message:
                raise
            errors.append(f"{candidate_mode}: {message}")
    raise SystemExit("Datapi Dify auto mode failed. Tried modes: " + " | ".join(errors))


def try_parse_embedded_result(raw_result: Any) -> Any:
    if raw_result is None:
        return None
    if isinstance(raw_result, (dict, list)):
        return raw_result
    if not isinstance(raw_result, str):
        return raw_result

    text = raw_result.strip()
    if not text:
        return text

    for parser in (json.loads, ast.literal_eval):
        try:
            return parser(text)
        except Exception:
            continue
    return raw_result


def extract_candidates(parsed_result: Any) -> list[dict[str, Any]]:
    if isinstance(parsed_result, dict):
        for key in ("candidates", "result", "data", "records", "items"):
            nested = parsed_result.get(key)
            if isinstance(nested, list):
                nested_candidates = [item for item in nested if isinstance(item, dict)]
                if nested_candidates:
                    return nested_candidates
        return [parsed_result]
    if isinstance(parsed_result, list):
        return [item for item in parsed_result if isinstance(item, dict)]
    return []


def classify_result(parsed_result: Any, candidates: list[dict[str, Any]]) -> str:
    if parsed_result in (None, "", "No data found"):
        return "no_data"
    if len(candidates) == 1:
        return "single_candidate"
    if len(candidates) > 1:
        return "multi_candidate"
    if isinstance(parsed_result, str):
        return "raw_text"
    return "unknown"


def normalize_text(text: str) -> str:
    return " ".join((text or "").strip().lower().split())


def matches(candidate_value: Any, expected_value: str) -> bool:
    if not expected_value:
        return True
    return normalize_text(str(candidate_value or "")) == normalize_text(expected_value)


def candidate_score(candidate: dict[str, Any], baseline_bp: str, table_type: str) -> tuple[int, int, int, int]:
    bp_match = 1 if baseline_bp and matches(candidate.get("baseline_bp"), baseline_bp) else 0
    table_type_match = 1 if table_type and matches(candidate.get("table_type"), table_type) else 0
    definition_completeness = sum(
        1
        for key in ("definition_table", "definition_column", "source_simply_code", "simply_code")
        if candidate.get(key)
    )
    downstream_cnt = candidate.get("downstream_cnt")
    if not isinstance(downstream_cnt, int):
        downstream_cnt = -1
    return (bp_match, table_type_match, definition_completeness, downstream_cnt)


def rank_candidates(
    candidates: list[dict[str, Any]],
    baseline_bp: str,
    table_type: str,
) -> list[dict[str, Any]]:
    return sorted(
        candidates,
        key=lambda item: candidate_score(item, baseline_bp, table_type),
        reverse=True,
    )


def select_candidates(
    candidates: list[dict[str, Any]],
    baseline_bp: str,
    table_type: str,
) -> tuple[str, dict[str, Any] | None, dict[str, Any] | None, str, list[dict[str, Any]]]:
    ranked = rank_candidates(candidates, baseline_bp, table_type)
    if not ranked:
        return ("no_candidate", None, None, "Datapi did not return any candidate record.", ranked)

    if len(ranked) == 1:
        return (
            "direct_hit",
            ranked[0],
            ranked[0],
            "Datapi returned exactly one candidate.",
            ranked,
        )

    filtered = ranked
    filter_reasons: list[str] = []
    if baseline_bp:
        narrowed = [item for item in filtered if matches(item.get("baseline_bp"), baseline_bp)]
        if narrowed:
            filtered = narrowed
            filter_reasons.append(f"baseline_bp={baseline_bp}")
    if table_type:
        narrowed = [item for item in filtered if matches(item.get("table_type"), table_type)]
        if narrowed:
            filtered = narrowed
            filter_reasons.append(f"table_type={table_type}")

    if len(filtered) == 1:
        reason = "Explicit context reduced Datapi candidates to one record."
        if filter_reasons:
            reason += f" Applied filters: {', '.join(filter_reasons)}."
        return ("selected_by_context", filtered[0], filtered[0], reason, ranked)

    recommended = ranked[0]
    if len(ranked) > 1:
        first_score = candidate_score(ranked[0], baseline_bp, table_type)
        second_score = candidate_score(ranked[1], baseline_bp, table_type)
        if first_score == second_score:
            recommended = None

    reason = "Multiple Datapi candidates remain; keep them ambiguous until business context or code evidence disambiguates."
    if filter_reasons:
        reason += f" Applied filters but still ambiguous: {', '.join(filter_reasons)}."
    return ("ambiguous", None, recommended, reason, ranked)


def extract_raw_result(response: dict[str, Any]) -> Any:
    workflow_data = response.get("data") or {}
    outputs = workflow_data.get("outputs") or {}
    if isinstance(outputs, dict):
        for key in ("result", "text", "answer", "output", "data"):
            if key in outputs:
                return outputs[key]
        if len(outputs) == 1:
            return next(iter(outputs.values()))
        if outputs:
            return outputs

    for key in ("answer", "result", "text", "output", "data"):
        if key in response and key != "data":
            return response[key]
    return None


def normalize_result(
    query: str,
    response: dict[str, Any],
    baseline_bp: str,
    table_type: str,
    top: int,
) -> dict[str, Any]:
    workflow_data = response.get("data") or {}
    parsed_result = try_parse_embedded_result(extract_raw_result(response))
    candidates = extract_candidates(parsed_result)
    result_kind = classify_result(parsed_result, candidates)
    selection_status, selected_candidate, recommended_candidate, selection_reason, ranked = select_candidates(
        candidates,
        baseline_bp,
        table_type,
    )
    return {
        "query": query,
        "result_kind": result_kind,
        "candidate_count": len(candidates),
        "selection_status": selection_status,
        "selection_reason": selection_reason,
        "filters": {
            "baseline_bp": baseline_bp or None,
            "table_type": table_type or None,
        },
        "selected_candidate": selected_candidate,
        "recommended_candidate": recommended_candidate,
        "top_candidates": ranked[:top],
        "candidates": candidates,
        "source": {
            "base_url": response.get("base_url"),
            "dify_mode": (response.get("_dify_call") or {}).get("mode"),
            "dify_path": (response.get("_dify_call") or {}).get("path"),
            "input_keys": (response.get("_dify_call") or {}).get("input_keys"),
            "task_id": response.get("task_id"),
            "workflow_run_id": workflow_data.get("workflow_run_id") or response.get("workflow_run_id"),
            "status": workflow_data.get("status"),
            "conversation_id": response.get("conversation_id"),
            "message_id": response.get("message_id"),
        },
        "raw_result": parsed_result,
    }


def render_text(result: dict[str, Any]) -> str:
    selected = result.get("selected_candidate") or {}
    recommended = result.get("recommended_candidate") or {}
    lines = [
        f"query: {result.get('query') or ''}",
        f"result_kind: {result.get('result_kind') or ''}",
        f"candidate_count: {result.get('candidate_count') or 0}",
        f"selection_status: {result.get('selection_status') or ''}",
        f"selection_reason: {result.get('selection_reason') or ''}",
        f"selected_table: {selected.get('table_name') or ''}",
        f"selected_column: {selected.get('column_name') or ''}",
        f"recommended_table: {recommended.get('table_name') or ''}",
        f"recommended_column: {recommended.get('column_name') or ''}",
    ]
    return "\n".join(lines)


def render_wiki(result: dict[str, Any]) -> str:
    selected = result.get("selected_candidate") or {}
    recommended = result.get("recommended_candidate") or {}
    lines = [
        f"## Common Dimension Definition: `{result.get('query') or ''}`",
        "",
        f"- Result Kind: `{result.get('result_kind') or 'unknown'}`",
        f"- Candidate Count: `{result.get('candidate_count') or 0}`",
        f"- Selection Status: `{result.get('selection_status') or 'unknown'}`",
        f"- Selection Reason: {result.get('selection_reason') or 'N/A'}",
        f"- Selected Candidate: `{selected.get('table_name') or 'N/A'}`.`{selected.get('column_name') or result.get('query') or 'N/A'}`",
        f"- Recommended Candidate: `{recommended.get('table_name') or 'N/A'}`.`{recommended.get('column_name') or result.get('query') or 'N/A'}`",
        "",
        "### Top Candidates",
    ]
    for candidate in result.get("top_candidates") or []:
        lines.append(
            f"- `{candidate.get('table_name') or 'unknown'}`.`{candidate.get('column_name') or result.get('query') or 'unknown'}`"
            f" | bp=`{candidate.get('baseline_bp') or 'N/A'}`"
            f" | table_type=`{candidate.get('table_type') or 'N/A'}`"
            f" | downstream_cnt=`{candidate.get('downstream_cnt') if candidate.get('downstream_cnt') is not None else 'N/A'}`"
            f" | comment={candidate.get('column_comment') or 'N/A'}"
        )
    return "\n".join(lines)


def emit(result: dict[str, Any], output_format: str) -> None:
    if output_format == "json":
        print(json.dumps(result, ensure_ascii=False, indent=2, sort_keys=True))
        return
    if output_format == "wiki":
        print(render_wiki(result))
        return
    print(render_text(result))


def main() -> int:
    load_local_env()
    args = parse_args()
    api_key = require_api_key(args.api_key)
    response = post_auto(
        args.base_url,
        api_key,
        args.mode,
        args.query_input_name,
        args.query,
        args.baseline_bp,
        args.table_type,
        args.baseline_input_name,
        args.table_type_input_name,
        args.send_context_inputs,
        args.user,
        args.timeout,
        args.no_probe,
    )
    response["base_url"] = args.base_url.rstrip("/")
    result = normalize_result(
        args.query,
        response,
        args.baseline_bp,
        args.table_type,
        args.top,
    )
    emit(result, args.format)
    return 0


if __name__ == "__main__":
    sys.exit(main())
