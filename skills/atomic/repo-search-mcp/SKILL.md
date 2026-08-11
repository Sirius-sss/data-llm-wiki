---
name: repo-search-mcp
description: "通过 ByteDance MCP client 连接 bytedance.mcp.repo_search 并调用其 MCP tools。Use when users explicitly ask to use/wrap/call the repo_search MCP server, list its tools, or invoke a repo_search MCP tool such as get_airplane through a skill."
---

# Repo Search MCP

Use this skill to call the ByteDance MCP server `bytedance.mcp.repo_search` through the bundled script. The skill is a thin wrapper: it discovers available tools, validates arguments as JSON, connects with explicit timeouts, calls one MCP tool, and returns the server result.

## Safety

- Default server PSM: `bytedance.mcp.repo_search`.
- Treat MCP tool calls as online actions. If the target tool may write, mutate state, create resources, or trigger jobs, require explicit user authorization for that specific action before calling it.
- For read-only discovery, prefer `list-tools` before calling an unfamiliar tool.
- Do not edit `wiki/` or `WIKI-LOG.md` just because a repo_search result looks useful; durable wiki writes require the separate project ingest workflow.

## Commands

Run commands from the repository root.

List tools:

```bash
python3 skills/atomic/repo-search-mcp/scripts/call_repo_search.py list-tools
```

Call a tool with a JSON object:

```bash
python3 skills/atomic/repo-search-mcp/scripts/call_repo_search.py call --tool get_airplane --args '{"from":"SF","to":"Paris"}'
```

Call a tool with repeated key/value arguments. Values are parsed as JSON when possible; otherwise they are strings.

```bash
python3 skills/atomic/repo-search-mcp/scripts/call_repo_search.py call --tool get_airplane --arg from=SF --arg to=Paris
```

Override defaults only when needed:

```bash
python3 skills/atomic/repo-search-mcp/scripts/call_repo_search.py --psm bytedance.mcp.repo_search --connect-timeout 10 --request-timeout 600 call --tool get_airplane --args '{"from":"SF","to":"Paris"}'
```

## Workflow

1. Identify the intended MCP tool name and argument object. If the user only provided intent, run `list-tools` first and choose only when the mapping is obvious; otherwise ask a short clarification.
2. Run the script with `call --tool <name> --args '<json-object>'` or `--arg key=value`.
3. Return the result, preserving tool names, input arguments, warnings, and server errors.
4. If the script reports dependency, authentication, timeout, or transport failure, surface that failure directly; do not rewrite the client from scratch unless the user asks to improve the wrapper.

## Companion Files

- `scripts/call_repo_search.py`: deterministic CLI wrapper around `bytedance.mcp.mcp_client.byted_mcp_client_with_server_psm`.
- `tests/test_call_repo_search.py`: offline tests with fake MCP clients.
- `agents/openai.yaml`: display metadata and default prompt.
