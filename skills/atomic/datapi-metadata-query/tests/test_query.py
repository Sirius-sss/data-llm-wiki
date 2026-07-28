from __future__ import annotations

import importlib.util
import json
import subprocess
import sys
import threading
import unittest
from argparse import Namespace
from pathlib import Path
from unittest.mock import patch


SCRIPT = Path(__file__).resolve().parents[1] / "scripts" / "query.py"
SPEC = importlib.util.spec_from_file_location("datapi_query", SCRIPT)
assert SPEC and SPEC.loader
query = importlib.util.module_from_spec(SPEC)
sys.modules[SPEC.name] = query
SPEC.loader.exec_module(query)


class SequenceClient:
    def __init__(self, responses):
        self.responses = list(responses)
        self.calls = []
        self.raw_responses = []

    def request(self, method, path, *, label, body=None, query=None):
        self.calls.append(
            {
                "method": method,
                "path": path,
                "label": label,
                "body": body,
                "query": query,
            }
        )
        if not self.responses:
            raise AssertionError(f"unexpected request: {method} {path}")
        response = self.responses.pop(0)
        if isinstance(response, Exception):
            raise response
        return response


class AliasRoutingClient:
    def __init__(self):
        self.calls = []
        self.raw_responses = []
        self.lock = threading.Lock()

    def request(self, method, path, *, label, body=None, query=None):
        with self.lock:
            self.calls.append((method, path, body))
        if path == "/api/v2/metadata/alias/list":
            return {
                "page": {"totalSize": 2, "lastPage": True},
                "resultList": [{"id": 11, "name": "valid"}, {"id": 12, "name": "valid"}],
            }
        if path == "/api/metadata/alias/edit":
            item_id = body["id"]
            project_id = 5 if item_id == 11 else 6
            return {
                "aliasInfo": {
                    "id": item_id,
                    "name": "valid",
                    "projectId": project_id,
                    "dataType": 6,
                    "status": 5,
                    "owner": [{"name": "owner"}],
                },
                "ticketInfoList": [],
                "requirementList": [],
            }
        raise AssertionError(f"unexpected path: {path}")


def make_args(**updates):
    values = {
        "command": "get",
        "type": "metric",
        "project": "投后广告数据",
        "name": None,
        "item_id": 26378,
        "keyword": None,
        "limit": None,
        "env": "office",
        "format": "json",
        "raw": False,
    }
    values.update(updates)
    return Namespace(**values)


class DataPiQueryTests(unittest.TestCase):
    def test_metric_get_merges_openapi_and_detail(self):
        client = SequenceClient(
            [
                {
                    "page": {"totalSize": 1},
                    "data": [
                        {
                            "id": 26378,
                            "identifier": "onsite_roi2_estimate_ads_commission_pre_value",
                            "projectId": 5,
                            "dateTypeId": 2,
                            "statUnitId": 3,
                            "metricTypeId": 1,
                            "formula": "",
                            "formulaStr": "",
                            "owner": ["fallback-owner"],
                        }
                    ],
                },
                {
                    "metricInfo": {
                        "id": 26378,
                        "name": "onsite_roi2_estimate_ads_commission_pre_value",
                        "standardName": "onsite_roi2_estimate_ads_commission_pre_value",
                        "type": 1,
                        "typeLabel": "原子指标",
                        "statsScale": "",
                        "unit": "次",
                        "level": "T1",
                        "owner": [{"name": "metric-owner"}],
                        "dataType": 2,
                        "status": 4,
                        "pipelines": None,
                    },
                    "referInfo": [
                        {
                            "logicalDatasourceId": 4300,
                            "logicalDatasourceName": "ad_organic_etl",
                        }
                    ],
                    "ticketInfoList": [],
                    "requirementList": [],
                },
            ]
        )
        result = query.execute(make_args(), client)
        item = result["items"][0]
        self.assertEqual(result["query"]["project"], "投后广告数据")
        self.assertEqual(result["query"]["projectId"], 5)
        self.assertEqual(item["project"], "投后广告数据")
        self.assertEqual(item["projectId"], 5)
        self.assertEqual(item["dataTypeCode"], 2)
        self.assertEqual(item["dataType"], "bigint")
        self.assertEqual(item["statusCode"], 4)
        self.assertEqual(item["status"], "审核中")
        self.assertEqual(item["unit"], "次")
        self.assertEqual(item["owners"], ["metric-owner"])
        self.assertEqual(item["relatedDatasources"][0]["name"], "ad_organic_etl")
        self.assertNotIn("formula", item)
        self.assertNotIn("statsScale", item)

    def test_passthrough_expression_is_valid_when_base_formula_is_empty(self):
        name = "onsite_roi2_estimate_ads_commission_pre_value"
        client = SequenceClient(
            [
                {
                    "page": {"totalSize": 1},
                    "data": [
                        {
                            "id": 26378,
                            "identifier": name,
                            "projectId": 5,
                            "formula": "",
                        }
                    ],
                },
                {
                    "origin": name,
                    "flat": name,
                    "subQuery": f"CREATE VIEW target AS SELECT {name} FROM adlog;",
                    "usageAliasList": [],
                },
            ]
        )
        args = make_args(
            command="expression",
            name=name,
            item_id=None,
            limit=None,
        )
        result = query.execute(args, client)
        expression = result["items"][0]["expression"]
        self.assertEqual(expression["mode"], "passthrough")
        self.assertEqual(expression["origin"], name)
        self.assertEqual(expression["usageAliasList"], [])
        self.assertEqual(len(client.calls), 2)
        self.assertEqual(
            client.calls[1]["path"],
            "/api/metadata/insight/real-expression",
        )

    def test_expanded_expression_keeps_alias_dependencies(self):
        name = "unique_nonshop_onsite_shopping_subscribe_count"
        dependencies = [
            "valid",
            "attribution_source_nonshop",
            "first_event",
            "subscribe_event",
            "report_attribution_event_count",
        ]
        client = SequenceClient(
            [
                {
                    "data": [
                        {
                            "id": 27149,
                            "identifier": name,
                            "projectId": 5,
                        }
                    ]
                },
                {
                    "origin": "if(valid, report_attribution_event_count, 0)",
                    "flat": "if(expanded_valid, expanded_count, 0)",
                    "subQuery": "CREATE VIEW layer1 AS SELECT * FROM adlog;",
                    "usageAliasList": dependencies,
                },
            ]
        )
        args = make_args(
            command="expression",
            name=name,
            item_id=None,
            limit=None,
        )
        result = query.execute(args, client)
        expression = result["items"][0]["expression"]
        self.assertEqual(expression["mode"], "expanded")
        self.assertEqual(expression["usageAliasList"], dependencies)

    def test_exact_name_filters_similar_openapi_candidates(self):
        client = SequenceClient(
            [
                {
                    "data": [
                        {
                            "id": 1,
                            "identifier": "target_metric_suffix",
                            "projectId": 5,
                        },
                        {
                            "id": 2,
                            "identifier": "target_metric",
                            "projectId": 5,
                            "dateTypeId": 2,
                        },
                    ]
                },
                {
                    "metricInfo": {
                        "id": 2,
                        "name": "target_metric",
                        "dataType": 2,
                        "status": 5,
                    }
                },
            ]
        )
        args = make_args(name="target_metric", item_id=None)
        result = query.execute(args, client)
        self.assertEqual(result["items"][0]["id"], 2)

    def test_alias_search_filters_project_using_details(self):
        client = AliasRoutingClient()
        args = make_args(
            command="search",
            type="alias",
            project="投后广告数据",
            name=None,
            item_id=None,
            keyword="valid",
            limit=20,
        )
        result = query.execute(args, client)
        self.assertEqual([item["id"] for item in result["items"]], [11])
        self.assertEqual(result["page"]["scanned"], 2)

    def test_adlog_name_returns_all_matching_records(self):
        client = SequenceClient(
            [
                [
                    {
                        "id": 38078,
                        "fieldName": "touch_session_id",
                        "fieldType": 2,
                        "fieldStatus": 3,
                    },
                    {
                        "id": 38079,
                        "fieldName": "touch_session_id",
                        "fieldType": 2,
                        "fieldStatus": 4,
                    },
                ]
            ]
        )
        args = make_args(
            type="adlog",
            project=None,
            name="touch_session_id",
            item_id=None,
        )
        result = query.execute(args, client)
        self.assertEqual(len(result["items"]), 2)
        self.assertEqual({item["id"] for item in result["items"]}, {38078, 38079})
        first = next(item for item in result["items"] if item["id"] == 38078)
        self.assertEqual(first["dataType"], "string")
        self.assertEqual(first["statusCode"], 3)
        self.assertEqual(first["status"], "已登记")

    def test_data_type_text_is_canonical_lowercase(self):
        self.assertEqual(query._data_type_name(2, "BIGINT"), "bigint")

    def test_project_display_values_map_to_backend_ids(self):
        expected = {
            "指南针": ("compass", 1),
            "投后广告数据": ("ad", 5),
            "自然流量数据": ("organic", 6),
            "度量数据": ("msp", 7),
        }
        for display_name, (internal_key, backend_id) in expected.items():
            with self.subTest(display_name=display_name):
                normalized = query.normalize_project(display_name)
                self.assertEqual(normalized, internal_key)
                self.assertEqual(query.PROJECTS[normalized], backend_id)

    def test_legacy_project_key_remains_accepted_but_is_not_displayed(self):
        self.assertEqual(query.normalize_project("ad"), "ad")
        help_text = query.build_parser().format_help()
        self.assertNotIn("compass", help_text)
        self.assertNotIn("organic", help_text)
        self.assertNotIn("msp", help_text)

    def test_owner_json_string_is_parsed(self):
        value = json.dumps(
            [
                {
                    "name": "owner.name",
                    "email": "owner.name@example.com",
                }
            ]
        )
        self.assertEqual(query._owners(value), ["owner.name"])

    def test_metric_requires_project(self):
        with self.assertRaises(query.QueryError) as context:
            query.validate_args(make_args(project=None))
        self.assertEqual(context.exception.kind, "validation")

    def test_adlog_rejects_project(self):
        with self.assertRaises(query.QueryError) as context:
            query.validate_args(make_args(type="adlog", project="投后广告数据"))
        self.assertEqual(context.exception.kind, "validation")

    def test_limit_validation(self):
        with self.assertRaises(query.QueryError):
            query.validate_args(
                make_args(
                    command="search",
                    name=None,
                    item_id=None,
                    keyword="x",
                    limit=101,
                )
            )

    def test_http_client_rejects_unregistered_endpoint(self):
        client = query.HttpClient()
        with self.assertRaises(query.QueryError) as context:
            client.request("POST", "/api/metadata/metric/delete", label="unsafe")
        self.assertEqual(context.exception.kind, "safety")

    @patch.object(query.subprocess, "run")
    def test_http_client_reports_business_error(self, run):
        run.return_value = subprocess.CompletedProcess(
            args=[],
            returncode=0,
            stdout=json.dumps({"code": 500, "message": "failed", "data": None}),
            stderr="",
        )
        client = query.HttpClient()
        with self.assertRaises(query.QueryError) as context:
            client.request(
                "POST",
                "/api/open/v2/metrics/",
                label="metric",
                body={},
            )
        self.assertEqual(context.exception.kind, "upstream")

    @patch.object(query.subprocess, "run")
    def test_http_client_reports_non_json(self, run):
        run.return_value = subprocess.CompletedProcess(
            args=[],
            returncode=0,
            stdout="<html>login</html>",
            stderr="",
        )
        client = query.HttpClient()
        with self.assertRaises(query.QueryError) as context:
            client.request(
                "POST",
                "/api/open/v2/metrics/",
                label="metric",
                body={},
            )
        self.assertEqual(context.exception.kind, "invalid_response")

    def test_production_environment_never_falls_back(self):
        client = query.HttpClient("production")
        self.assertEqual(client.base_url, "https://ttads-data-pi.byteintl.net")

    def test_markdown_renders_expression(self):
        rendered = query.render_markdown(
            {
                "query": {
                    "command": "expression",
                    "type": "metric",
                    "project": "投后广告数据",
                    "projectId": 5,
                    "env": "office",
                },
                "items": [
                    {
                        "id": 1,
                        "name": "metric_name",
                        "expression": {
                            "mode": "expanded",
                            "origin": "a + b",
                            "flat": "x + y",
                            "subQuery": "SELECT x + y",
                            "usageAliasList": ["a", "b"],
                        },
                    }
                ],
                "page": None,
                "warnings": [],
            }
        )
        self.assertIn("### Origin", rendered)
        self.assertIn("a, b", rendered)
        self.assertIn("```sql", rendered)
        self.assertIn("- 项目ID：`投后广告数据`", rendered)


if __name__ == "__main__":
    unittest.main()
