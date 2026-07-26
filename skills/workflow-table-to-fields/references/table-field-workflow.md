# Table Field Workflow Notes

## Coral URL Parsing

For a Coral DataMap URL like:

```text
https://dataleap-sg.tiktok-row.net/coral/datamap/detail?...&qualifiedName=HiveTable%3A%2F%2F%2Fad_search%2Fdwa_query_intent_tag_lang%406
```

Decode `qualifiedName` to:

```text
HiveTable:///ad_search/dwa_query_intent_tag_lang@6
```

Use `ad_search` as the database and `dwa_query_intent_tag_lang` as the table. Infer `region=sg` from `dataleap-sg` only when the user context does not contradict it.

## Primary Commands

```bash
bytedcli --site i18n-tt --json coral hive table get \
  --region {{region}} \
  --db-name {{database}} \
  --table-name {{table}} \
  > /tmp/{{table}}-coral.json
```

Optional DDL cross-check:

```bash
bytedcli --site i18n-tt --json coral hive table ddl \
  --region {{region}} \
  --db-name {{database}} \
  --table-name {{table}}
```

## JSON Paths

- Table identity and table-level usage: `data.attributes`.
- Ordinary fields: `data.attributes.fields[].attributes`.
- Partition fields: `data.attributes.partitionKeys[].attributes`.
- Table-level usage examples: `totalQueryCount`, `queryCount30Days`, `adhocQueryCount30Days`, `viewCount30Days`, `viewUserCount30Days`, `frequencyLevel`.
- Field-level usage examples: `queryCount30Days`, `queryCount7Days`, `queryCount60Days`, `queryCount90Days`, `inSelectCount`, `inFilterCount`, `inGroupByCount`, `frequencyLevel`.

## Feishu Append Pattern

If the user gives a wiki URL, unwrap it first:

```bash
lark-cli drive +inspect --as user --url "{{wiki_url}}"
```

If it unwraps to `type: sheet`, use `data.token` as `--spreadsheet-token`:

```bash
lark-cli sheets +workbook-info --as user --spreadsheet-token "{{spreadsheet_token}}"
lark-cli sheets +csv-get --as user --spreadsheet-token "{{spreadsheet_token}}" --sheet-id "{{sheet_id}}" --range "A1:AF200"
lark-cli sheets +csv-put --as user --spreadsheet-token "{{spreadsheet_token}}" --sheet-id "{{sheet_id}}" --start-cell "A{{start_row}}" --csv - < /tmp/{{table}}-fields.csv
```

Use stdin for CSV payloads; do not write temporary payloads into the repository.

## Caveats

- Coral field heat is a set of usage signals, not a single canonical score.
- `comment` and `aiComment` are descriptive metadata, not proof of production calculation logic.
- Full field edit history is not returned by `coral hive table get`; do not claim it unless another endpoint is found.
