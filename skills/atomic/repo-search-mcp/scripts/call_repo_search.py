#!/usr/bin/env python3
"""CLI wrapper for the bytedance.mcp.repo_search MCP server."""

from __future__ import annotations

import argparse
import asyncio
import dataclasses
import inspect
import json
import sys
from collections.abc import Mapping, Sequence
from typing import Any, Callable


DEFAULT_PSM = "bytedance.mcp.repo_search"
DEFAULT_CONNECT_TIMEOUT_SECONDS = 10.0
DEFAULT_REQUEST_TIMEOUT_SECONDS = 600.0


class CliError(Exception):
    """User-facing CLI failure."""

    def __init__(self, message: str, *, exit_code: int = 2) -> None:
        super().__init__(message)
        self.message = message
        self.exit_code = exit_code


async def maybe_await(value: Any) -> Any:
    if inspect.isawaitable(value):
        return await value
    return value


async def default_client_factory(psms: list[str]) -> Any:
    try:
        from bytedance.mcp.mcp_client import byted_mcp_client_with_server_psm
    except ImportError as exc:
        raise CliError(
            "未找到 bytedance.mcp.mcp_client；请先在当前 Python 环境安装或启用 ByteDance MCP client。",
            exit_code=3,
        ) from exc

    return await maybe_await(byted_mcp_client_with_server_psm(psms))


def parse_json_object(raw: str) -> dict[str, Any]:
    try:
        value = json.loads(raw)
    except json.JSONDecodeError as exc:
        raise CliError(f"--args 不是合法 JSON：{exc.msg}") from exc
    if not isinstance(value, dict):
        raise CliError("--args 必须是 JSON object，例如 '{\"from\":\"SF\"}'")
    return value


def parse_scalar(raw: str) -> Any:
    try:
        return json.loads(raw)
    except json.JSONDecodeError:
        return raw


def parse_key_value(raw: str) -> tuple[str, Any]:
    if "=" not in raw:
        raise CliError(f"--arg 必须是 key=value 格式：{raw}")
    key, value = raw.split("=", 1)
    key = key.strip()
    if not key:
        raise CliError(f"--arg 的 key 不能为空：{raw}")
    return key, parse_scalar(value)


def build_tool_arguments(args_json: str, key_values: list[str]) -> dict[str, Any]:
    arguments = parse_json_object(args_json)
    for item in key_values:
        key, value = parse_key_value(item)
        arguments[key] = value
    return arguments


def to_jsonable(value: Any) -> Any:
    if value is None or isinstance(value, (str, int, float, bool)):
        return value
    if dataclasses.is_dataclass(value):
        return to_jsonable(dataclasses.asdict(value))
    if hasattr(value, "model_dump"):
        return to_jsonable(value.model_dump())
    if hasattr(value, "dict") and callable(value.dict):
        return to_jsonable(value.dict())
    if isinstance(value, Mapping):
        return {str(key): to_jsonable(item) for key, item in value.items()}
    if isinstance(value, Sequence) and not isinstance(value, (str, bytes, bytearray)):
        return [to_jsonable(item) for item in value]
    if isinstance(value, (bytes, bytearray)):
        return value.decode("utf-8", errors="replace")
    return repr(value)


async def execute(
    args: argparse.Namespace,
    *,
    client_factory: Callable[[list[str]], Any] = default_client_factory,
) -> dict[str, Any]:
    client = await maybe_await(client_factory([args.psm]))

    try:
        if hasattr(client, "set_client_connect_timeout"):
            client.set_client_connect_timeout(args.psm, args.connect_timeout)
        if hasattr(client, "set_client_request_timeout"):
            client.set_client_request_timeout(args.psm, args.request_timeout)

        await maybe_await(client.connect_to_servers())

        if args.command == "list-tools":
            tools = await maybe_await(client.list_tools())
            return {"psm": args.psm, "tools": to_jsonable(tools)}

        if args.command == "call":
            tool_args = build_tool_arguments(args.args_json, args.key_value_args)
            result = await maybe_await(client.call_tool(args.tool, tool_args))
            return {
                "psm": args.psm,
                "tool": args.tool,
                "arguments": tool_args,
                "result": to_jsonable(result),
            }

        raise CliError(f"未知命令：{args.command}")
    finally:
        close = getattr(client, "aclose", None)
        if close is not None:
            await maybe_await(close())


def format_output(payload: dict[str, Any], output_format: str) -> str:
    if output_format == "json":
        return json.dumps(payload, ensure_ascii=False, indent=2, sort_keys=True)
    if output_format == "compact-json":
        return json.dumps(payload, ensure_ascii=False, separators=(",", ":"), sort_keys=True)
    raise CliError(f"未知输出格式：{output_format}")


def parse_args(argv: list[str] | None = None) -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Call tools on bytedance.mcp.repo_search.")
    parser.add_argument("--psm", default=DEFAULT_PSM, help=f"MCP server PSM, default: {DEFAULT_PSM}")
    parser.add_argument(
        "--connect-timeout",
        type=float,
        default=DEFAULT_CONNECT_TIMEOUT_SECONDS,
        help="Connection timeout in seconds.",
    )
    parser.add_argument(
        "--request-timeout",
        type=float,
        default=DEFAULT_REQUEST_TIMEOUT_SECONDS,
        help="Request timeout in seconds.",
    )
    parser.add_argument(
        "--format",
        choices=("json", "compact-json"),
        default="json",
        help="Output format.",
    )

    subparsers = parser.add_subparsers(dest="command", required=True)
    subparsers.add_parser("list-tools", help="List available MCP tools.")

    call_parser = subparsers.add_parser("call", help="Call one MCP tool.")
    call_parser.add_argument("--tool", required=True, help="MCP tool name to call.")
    call_parser.add_argument(
        "--args",
        dest="args_json",
        default="{}",
        help="JSON object passed to the tool.",
    )
    call_parser.add_argument(
        "--arg",
        dest="key_value_args",
        action="append",
        default=[],
        help="Additional key=value argument. Value is parsed as JSON when possible.",
    )

    return parser.parse_args(argv)


def main(argv: list[str] | None = None) -> int:
    try:
        args = parse_args(argv)
        payload = asyncio.run(execute(args))
        print(format_output(payload, args.format))
        return 0
    except CliError as exc:
        print(f"error: {exc.message}", file=sys.stderr)
        return exc.exit_code
    except KeyboardInterrupt:
        print("error: interrupted", file=sys.stderr)
        return 130


if __name__ == "__main__":
    raise SystemExit(main())
