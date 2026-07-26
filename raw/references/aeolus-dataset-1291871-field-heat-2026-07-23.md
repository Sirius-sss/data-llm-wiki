# Aeolus Dataset 1291871 Field Heat Export

- Source dataset: `https://aeolus-sg.tiktok-row.net/aeolus-open/pages/dataManage/detail/1291871?activeFieldTableMode=struct&appId=801258`
- Region: `sg`
- App ID: `801258`
- Dataset ID: `1291871`
- Dataset name: `Search Core Metrics(by country)`
- Import time: `2026-07-23 15:30 Asia/Shanghai`
- Import reason: preserve Aeolus dataset field metadata and field heat as raw evidence for later wiki ingest or field review.
- Export script: `scripts/export_aeolus_field_heat.mjs`
- Output CSV: `raw/references/aeolus-dataset-1291871-field-heat-2026-07-23.csv`

## Validation

- Records: 67 fields, excluding header.
- Dimensions: 25.
- Metrics: 42.
- Export errors: 0.
- Heat source: Aeolus `dataFactory/previewDimMetList`; Aeolus dataManage frontend labels `heat` as recent-30-day field query count. The API response itself only exposes numeric `heat` and no window metadata; the real frontend request does not carry a day/window parameter.

## Notes

- This is an `import only` raw evidence file. It does not create or update any `wiki/<business>/...` canonical page.
- The same CSV was written to the user-provided Lark sheet carrier for review.
