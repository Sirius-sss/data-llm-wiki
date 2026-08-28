# Latest Baseline Snapshot

Captured at: 2026-08-27 22:01-22:02 +08:00

Purpose: rerun G3 from online latest code / DDL / dataset field state before producing local development artifacts.

Commands:

```bash
bytedcli --json dorado task code --task-id 304619354 --region sg
bytedcli --json coral hive table ddl --region sg --db-name ad_dm --table-name dm_search_traffic_intent_metrics_di_utc0
bytedcli --json coral hive table ddl --region sg --db-name ad_dwa --table-name dwa_search_traffic_ad_metrics_di_utc0
bytedcli --json aeolus dataset-fields --region sg 1284482
```

Files:

- `dorado_task_304619354.latest.sql`
- `ad_dm.dm_search_traffic_intent_metrics_di_utc0.latest.ddl.sql`
- `ad_dwa.dwa_search_traffic_ad_metrics_di_utc0.latest.ddl.sql`
- `aeolus_dataset_1284482.latest.fields.json`
- `search_intent_dataset_new_sg.relevant.metrics.yml`

Latest baseline findings:

- The latest Dorado SQL still does not select `outer_ad_show_valid_pv_without_pseudo_ads` or `g_pos_0_to_3_outer_ad_show_valid_pv_without_pseudo_ads`.
- The latest `ad_dm.dm_search_traffic_intent_metrics_di_utc0` DDL still does not contain these two exact fields.
- The latest `ad_dwa.dwa_search_traffic_ad_metrics_di_utc0` DDL still does not contain these two exact fields.
- The latest Aeolus dataset fields include `Search PV`, `g_pos_0_outer_ad_show_valid_pv_without_pseudo_ads`, `First Position PVR (Excluding Pseudo Ads) Outer Flow`, and `Top4 Positions PVR Outer Flow`, but do not include the two PRD target metrics.

