from __future__ import annotations

import argparse
import asyncio
import importlib.util
import sys
import unittest
from pathlib import Path


SCRIPT = Path(__file__).resolve().parents[1] / "scripts" / "call_repo_search.py"
SPEC = importlib.util.spec_from_file_location("repo_search_mcp_cli", SCRIPT)
assert SPEC and SPEC.loader
repo_search_mcp = importlib.util.module_from_spec(SPEC)
sys.modules[SPEC.name] = repo_search_mcp
SPEC.loader.exec_module(repo_search_mcp)


class FakeClient:
    def __init__(self):
        self.connect_timeouts = []
        self.request_timeouts = []
        self.connected = False
        self.closed = False
        self.tool_calls = []

    def set_client_connect_timeout(self, psm, timeout):
        self.connect_timeouts.append((psm, timeout))

    def set_client_request_timeout(self, psm, timeout):
        self.request_timeouts.append((psm, timeout))

    async def connect_to_servers(self):
        self.connected = True

    def list_tools(self):
        return {"bytedance.mcp.repo_search": ["get_airplane"]}

    async def call_tool(self, tool, arguments):
        self.tool_calls.append((tool, arguments))
        return {"ok": True, "echo": arguments}

    async def aclose(self):
        self.closed = True


def make_args(**updates):
    values = {
        "command": "list-tools",
        "psm": "bytedance.mcp.repo_search",
        "connect_timeout": 10,
        "request_timeout": 600,
        "format": "json",
        "tool": None,
        "args_json": "{}",
        "key_value_args": [],
    }
    values.update(updates)
    return argparse.Namespace(**values)


class RepoSearchMcpCliTests(unittest.TestCase):
    def test_list_tools_sets_timeouts_connects_and_closes(self):
        fake = FakeClient()

        async def factory(psms):
            self.assertEqual(psms, ["bytedance.mcp.repo_search"])
            return fake

        result = asyncio.run(repo_search_mcp.execute(make_args(), client_factory=factory))

        self.assertTrue(fake.connected)
        self.assertTrue(fake.closed)
        self.assertEqual(fake.connect_timeouts, [("bytedance.mcp.repo_search", 10)])
        self.assertEqual(fake.request_timeouts, [("bytedance.mcp.repo_search", 600)])
        self.assertEqual(result["tools"], {"bytedance.mcp.repo_search": ["get_airplane"]})

    def test_call_merges_json_args_and_key_value_overrides(self):
        fake = FakeClient()

        async def factory(psms):
            return fake

        args = make_args(
            command="call",
            tool="get_airplane",
            args_json='{"from":"SF","passengers":1}',
            key_value_args=["to=Paris", "passengers=2", "direct=true"],
        )
        result = asyncio.run(repo_search_mcp.execute(args, client_factory=factory))

        expected_arguments = {"from": "SF", "to": "Paris", "passengers": 2, "direct": True}
        self.assertEqual(fake.tool_calls, [("get_airplane", expected_arguments)])
        self.assertEqual(result["arguments"], expected_arguments)
        self.assertEqual(result["result"], {"ok": True, "echo": expected_arguments})

    def test_args_must_be_json_object(self):
        with self.assertRaises(repo_search_mcp.CliError):
            repo_search_mcp.build_tool_arguments('["not", "object"]', [])

    def test_arg_must_be_key_value(self):
        with self.assertRaises(repo_search_mcp.CliError):
            repo_search_mcp.build_tool_arguments("{}", ["missing_equals"])


if __name__ == "__main__":
    unittest.main()
