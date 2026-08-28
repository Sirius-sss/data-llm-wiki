#!/usr/bin/env node

// Export Aeolus dataset field metadata and field heat to CSV for Data LLM Wiki
// inventory work.
//
// What this script does:
// - Reads Aeolus dataset field definitions through the same DataFactory preview
//   endpoint used by the Aeolus dataManage field table.
// - Exports field name, role, data type, expression, description, source table
//   info, and `heat` into a flat CSV that can be imported into Feishu Sheets.
// - Supports a single dataset, every dataset under one Aeolus app, or a dataset
//   list/tree file exported from DataHub.
//
// Important details:
// - Field heat comes from `/dataFactory/previewDimMetList`; the normal
//   `bytedcli aeolus dataset-fields` path does not currently expose `heat`.
// - The Aeolus dataManage frontend labels this value as the dataset field query
//   count in the recent 30 days, sortable in the field table. The endpoint
//   response only returns the numeric `heat` value and no window metadata; the
//   real frontend request does not include a day/window parameter, and common
//   50/60/90-day candidate parameters are ignored by the current endpoint.
// - The script is read-only. It does not write Aeolus/DataHub/Feishu state and
//   does not print auth headers or cookies.
// - Authentication is delegated to the local `bytedcli` Aeolus helpers, so run
//   `bytedcli auth login` first if your local session is not ready.
//
// Typical usage:
//   node skills/workflows/workflow-wiki-dataset-to-fields/scripts/export_aeolus_field_heat.mjs \
//     --region sg --app-id 801258 --dataset-id 1291871 \
//     --out /tmp/field_heat_1291871.csv
//
//   node skills/workflows/workflow-wiki-dataset-to-fields/scripts/export_aeolus_field_heat.mjs \
//     --region sg --app-id 801258 --all-app-datasets --concurrency 3 \
//     --out /tmp/search_app_801258_field_heat.csv
//
//   node skills/workflows/workflow-wiki-dataset-to-fields/scripts/export_aeolus_field_heat.mjs \
//     --region sg --dataset-file /tmp/datahub_tree.json --concurrency 3 \
//     --out /tmp/datahub_field_heat.csv

import { execFileSync } from 'node:child_process';
import { dirname, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
import { realpathSync, readFileSync, writeFileSync } from 'node:fs';

function usage() {
  return `Usage:
  node skills/workflows/workflow-wiki-dataset-to-fields/scripts/export_aeolus_field_heat.mjs --region sg --app-id 801258 --dataset-id 1291871 --out field_heat.csv
  node skills/workflows/workflow-wiki-dataset-to-fields/scripts/export_aeolus_field_heat.mjs --region sg --app-id 801258 --all-app-datasets --out field_heat.csv
  node skills/workflows/workflow-wiki-dataset-to-fields/scripts/export_aeolus_field_heat.mjs --region sg --dataset-file datasets.json --out field_heat.csv

Options:
  --region <region>          Aeolus region, e.g. sg, va, cn. Default: sg
  --app-id <id>              Aeolus appId. Required for --dataset-id and --all-app-datasets
  --dataset-id <id>          Single Aeolus dataset id
  --dataset-name <name>      Optional display name for --dataset-id
  --dataset-file <path>      JSON/CSV dataset list. JSON may be DataHub node tree/list or [{appId,datasetId,name}]
  --all-app-datasets         Enumerate all datasets under --app-id via dataSetOverviewPageLLMV2
  --limit <n>                Limit dataset count after enumeration
  --concurrency <n>          Concurrent field calls. Default: 4
  --out <path>               CSV output path. Default: stdout
`;
}

function parseArgs(argv) {
  const args = { region: 'sg', concurrency: 4 };
  for (let i = 0; i < argv.length; i += 1) {
    const key = argv[i];
    if (!key.startsWith('--')) throw new Error(`Unexpected argument: ${key}`);
    const name = key.slice(2);
    if (['all-app-datasets', 'help'].includes(name)) {
      args[name] = true;
      continue;
    }
    const value = argv[++i];
    if (value == null) throw new Error(`Missing value for ${key}`);
    args[name] = value;
  }
  return args;
}

function toInt(value, label) {
  if (value == null || value === '') return undefined;
  const n = Number(value);
  if (!Number.isFinite(n)) throw new Error(`Invalid ${label}: ${value}`);
  return n;
}

async function loadBytedcli() {
  const bin = realpathSync(execFileSync('which', ['bytedcli'], { encoding: 'utf8' }).trim());
  const distDir = dirname(bin);
  const mod = await import(pathToFileURL(resolve(distDir, 'index.js')).href);
  if (!mod.api?.aeolus || !mod.utils) throw new Error('Unable to load bytedcli Aeolus API exports.');
  return { aeolus: mod.api.aeolus, utils: mod.utils };
}

function aeolusHeaders(baseHeaders, appId) {
  return {
    ...baseHeaders,
    'App-Id': String(appId),
    'Data-Format-Unit': 'auto',
  };
}

function isDatasetNode(node) {
  return Number(node?.type ?? node?.nodeType) === 1 && (node.aeolusAssetId || node.datasetId || node.dataSetId);
}

function flattenDataHubNodes(input) {
  const roots = Array.isArray(input) ? input : [input];
  const out = [];
  function walk(node, path = []) {
    if (!node || typeof node !== 'object') return;
    const name = node.displayName ?? node.name ?? '';
    const nextPath = name ? [...path, name] : path;
    if (isDatasetNode(node)) {
      out.push({
        source: 'datahub',
        datahubNodeId: node.id ?? node.nodeId ?? '',
        datahubPath: nextPath.join(' / '),
        appId: Number(node.aeolusAppId ?? node.appId),
        datasetId: Number(node.aeolusAssetId ?? node.datasetId ?? node.dataSetId),
        datasetName: name,
        aeolusRegionType: node.aeolusRegionType ?? '',
        groupName: node.groupName ?? '',
        owner: node.owner?.email ?? node.ownerEmailPrefix ?? '',
      });
    }
    for (const child of node.childNodeList ?? node.children ?? []) walk(child, nextPath);
  }
  for (const root of roots) walk(root);
  return out;
}

function loadDatasetFile(path) {
  const text = readFileSync(path, 'utf8');
  if (path.endsWith('.json')) {
    const parsed = JSON.parse(text);
    const data = parsed.data?.childNodeList ?? parsed.data?.dataSetList ?? parsed.data ?? parsed;
    const flattened = flattenDataHubNodes(data);
    if (flattened.length) return flattened;
    const list = Array.isArray(data) ? data : [data];
    return list.map((row) => ({
      source: row.source ?? 'file',
      appId: Number(row.appId ?? row.aeolusAppId),
      datasetId: Number(row.datasetId ?? row.dataSetId ?? row.id ?? row.aeolusAssetId),
      datasetName: row.datasetName ?? row.name ?? row.displayName ?? '',
      groupName: row.groupName ?? '',
      owner: row.ownerEmailPrefix ?? row.owner ?? '',
      datahubNodeId: row.datahubNodeId ?? row.nodeId ?? '',
      datahubPath: row.datahubPath ?? '',
    }));
  }
  const [headerLine, ...lines] = text.trim().split(/\r?\n/);
  const headers = splitCsvLine(headerLine);
  return lines.filter(Boolean).map((line) => {
    const values = splitCsvLine(line);
    const row = Object.fromEntries(headers.map((h, idx) => [h, values[idx] ?? '']));
    return {
      source: row.source || 'file',
      appId: Number(row.appId || row.aeolusAppId),
      datasetId: Number(row.datasetId || row.dataSetId || row.id || row.aeolusAssetId),
      datasetName: row.datasetName || row.name || row.displayName || '',
      groupName: row.groupName || '',
      owner: row.ownerEmailPrefix || row.owner || '',
      datahubNodeId: row.datahubNodeId || row.nodeId || '',
      datahubPath: row.datahubPath || '',
    };
  });
}

function splitCsvLine(line) {
  const out = [];
  let cur = '';
  let quoted = false;
  for (let i = 0; i < line.length; i += 1) {
    const ch = line[i];
    if (quoted && ch === '"' && line[i + 1] === '"') {
      cur += '"';
      i += 1;
    } else if (ch === '"') {
      quoted = !quoted;
    } else if (!quoted && ch === ',') {
      out.push(cur);
      cur = '';
    } else {
      cur += ch;
    }
  }
  out.push(cur);
  return out;
}

async function listAppDatasets({ aeolus, utils, region, appId }) {
  const base = aeolus.aeolousApiBaseUrl(region);
  const baseHeaders = await aeolus.getAeolusHeaders(region);
  const headers = aeolusHeaders(baseHeaders, appId);
  const url = `${base}/dataFactory/dataSetOverviewPageLLMV2`;
  const perPage = 100;
  const results = [];
  for (let page = 1; ; page += 1) {
    const body = {
      page,
      perPage,
      appId,
      kw: '',
      dbTableKw: '',
      orderBy: 'accessCount',
      order: 'desc',
      struct: 'plain',
      groupList: '',
      ownerList: [],
      monitorUserList: [],
      enableAi: false,
      searchType: 'kw',
      grantedRole: [],
      category: null,
      stage: null,
      driverName: null,
      doradoPriority: null,
      yarnName: null,
      frequency: null,
    };
    const response = await utils.httpPostJson(url, body, headers);
    const list = response.data?.dataSetList ?? [];
    for (const item of list) {
      results.push({
        source: 'aeolus_app',
        appId: item.appId ?? appId,
        datasetId: item.id,
        datasetName: item.name ?? '',
        groupName: item.groupName ?? '',
        accessCount: item.accessCount ?? '',
        owner: item.ownerEmailPrefix ?? '',
      });
    }
    const total = Number(response.data?.total ?? results.length);
    if (!list.length || results.length >= total) break;
  }
  return results;
}

async function getPreviewFields({ aeolus, utils, region, appId, datasetId }) {
  const base = aeolus.aeolousApiBaseUrl(region);
  const baseHeaders = await aeolus.getAeolusHeaders(region);
  const headers = aeolusHeaders(baseHeaders, appId);
  const url = new URL(`${base}/dataFactory/previewDimMetList`);
  url.searchParams.set('appId', String(appId));
  url.searchParams.set('dataSetId', String(datasetId));
  const response = await utils.httpGet(url.toString(), headers);
  if (!(response.code === 'aeolus/ok' || response.code === 0 || response.code === '0' || response.code == null)) {
    throw new Error(response.msg || response.message || `previewDimMetList failed: ${response.code}`);
  }
  if (Array.isArray(response.data)) return response.data;
  return response.data?.dimMetList ?? response.data?.list ?? [];
}

async function mapLimit(items, concurrency, fn) {
  const out = new Array(items.length);
  let index = 0;
  async function worker() {
    for (;;) {
      const i = index;
      index += 1;
      if (i >= items.length) return;
      out[i] = await fn(items[i], i);
    }
  }
  await Promise.all(Array.from({ length: Math.min(concurrency, items.length) }, worker));
  return out;
}

function csvEscape(value) {
  if (value == null) return '';
  const s = typeof value === 'object' ? JSON.stringify(value) : String(value);
  return /[",\n\r]/.test(s) ? `"${s.replaceAll('"', '""')}"` : s;
}

function fieldRole(field) {
  const value = Number(field.roleType ?? field.role ?? field.type);
  if (value === 0 || value === 1) return 'dimension';
  if (value === 2) return 'metric';
  const mapType = Number(field.mapType);
  if (mapType === 0) return 'dimension';
  if (mapType === 1) return 'metric';
  return '';
}

function toCsv(rows) {
  const headers = [
    'source', 'region', 'appId', 'datasetId', 'datasetName', 'groupName', 'accessCount',
    'datahubNodeId', 'datahubPath', 'fieldId', 'fieldName', 'role', 'mapType', 'dataType',
    'expr', 'fullExpr', 'descr', 'heat', 'fieldSource', 'owner', 'error',
  ];
  return [
    headers.join(','),
    ...rows.map((row) => headers.map((h) => csvEscape(row[h])).join(',')),
  ].join('\n');
}

async function main() {
  const args = parseArgs(process.argv.slice(2));
  if (args.help) {
    process.stdout.write(usage());
    return;
  }
  const region = args.region;
  const appId = toInt(args['app-id'], 'app-id');
  const datasetId = toInt(args['dataset-id'], 'dataset-id');
  const limit = toInt(args.limit, 'limit');
  const concurrency = toInt(args.concurrency, 'concurrency') ?? 4;
  const { aeolus, utils } = await loadBytedcli();

  let datasets = [];
  if (args['dataset-file']) datasets.push(...loadDatasetFile(args['dataset-file']));
  if (datasetId) {
    if (!appId) throw new Error('--app-id is required with --dataset-id');
    datasets.push({ source: 'single', appId, datasetId, datasetName: args['dataset-name'] ?? '' });
  }
  if (args['all-app-datasets']) {
    if (!appId) throw new Error('--app-id is required with --all-app-datasets');
    datasets.push(...await listAppDatasets({ aeolus, utils, region, appId }));
  }
  datasets = datasets.filter((d) => Number.isFinite(Number(d.appId)) && Number.isFinite(Number(d.datasetId)));
  const seen = new Set();
  datasets = datasets.filter((d) => {
    const key = `${d.appId}:${d.datasetId}`;
    if (seen.has(key)) return false;
    seen.add(key);
    return true;
  });
  if (limit) datasets = datasets.slice(0, limit);
  if (!datasets.length) throw new Error(`No datasets found.\n${usage()}`);

  process.stderr.write(`Fetching field heat for ${datasets.length} dataset(s), concurrency=${concurrency}\n`);
  const chunks = await mapLimit(datasets, concurrency, async (dataset, idx) => {
    process.stderr.write(`[${idx + 1}/${datasets.length}] ${dataset.appId}/${dataset.datasetId} ${dataset.datasetName ?? ''}\n`);
    try {
      const fields = await getPreviewFields({ aeolus, utils, region, appId: dataset.appId, datasetId: dataset.datasetId });
      return fields.map((field) => ({
        source: dataset.source ?? '',
        region,
        appId: dataset.appId,
        datasetId: dataset.datasetId,
        datasetName: dataset.datasetName ?? '',
        groupName: dataset.groupName ?? '',
        accessCount: dataset.accessCount ?? '',
        datahubNodeId: dataset.datahubNodeId ?? '',
        datahubPath: dataset.datahubPath ?? '',
        fieldId: field.id ?? field.dimMetId ?? '',
        fieldName: field.name ?? field.alias ?? '',
        role: fieldRole(field),
        mapType: field.mapType ?? '',
        dataType: field.dataTypeName ?? field.defaultDataTypeName ?? field.dataType ?? '',
        expr: field.expr ?? '',
        fullExpr: field.fullExpr ?? '',
        descr: field.descr ?? field.description ?? '',
        heat: field.heat ?? 0,
        fieldSource: field.fieldSource ?? '',
        owner: dataset.owner ?? '',
        error: '',
      }));
    } catch (error) {
      return [{
        source: dataset.source ?? '',
        region,
        appId: dataset.appId,
        datasetId: dataset.datasetId,
        datasetName: dataset.datasetName ?? '',
        groupName: dataset.groupName ?? '',
        accessCount: dataset.accessCount ?? '',
        datahubNodeId: dataset.datahubNodeId ?? '',
        datahubPath: dataset.datahubPath ?? '',
        owner: dataset.owner ?? '',
        error: error.message ?? String(error),
      }];
    }
  });
  const csv = toCsv(chunks.flat());
  if (args.out) writeFileSync(args.out, `${csv}\n`);
  else process.stdout.write(`${csv}\n`);
}

main().catch((error) => {
  process.stderr.write(`${error.message ?? String(error)}\n`);
  process.exit(1);
});
