# Aeolus Dataset Evidence: TTSA Adgap&Start Position

- dataset_id: `1292403`
- app_id: `801258`
- region: `sg`
- captured_at: `2026-07-10`
- captured_by: `Codex`
- commands:
  - `bytedcli --json aeolus dataset-fields -r sg 1292403`
  - `bytedcli --json aeolus dataset-model-info -r sg --app-id 801258 --dataset-id 1292403`

## Key observed facts

- Dataset name: `TTSA Adgap&Start Position`
- Owning group: `Search Ads DE`
- Owner email prefix: `liuhaotian.leeyx`
- Required partition filter from model info: `p_date = ${date}`
- Backing base table from model info: `ad_dwa.dwa_search_traffic_adgap_di_utc0`

## Exposed dimensions relevant to this PRD

- `p_date`
- `zone`
- `search_tab`
- `search_new_source`
- `country_code`
- `rit`
- `g_pos`
- `adgap`
- `start_position`
- `tag`
- `is_contain_pseudo`
- `product_card_start_position`
- `video_start_position`
- `live_start_position`
- `shop_card_start_position`
- `Adgap Or Start Position(必选)`
- `ecom_intent_cate`

## Exposed metrics relevant to this PRD

- `show_count`
- `search_pv`
- `dollar_cost`
- `detection_uv`
- `avgstartpos`

## Important gap for this PRD

- Current dataset evidence exposes `ecom_intent_cate`.
- Current dataset evidence does **not** expose a clear life-service intent field.
- This means the PRD's `Is Life Service Intent` requirement is not yet satisfied by the current dataset schema snapshot.

## Notes

- This file is a raw evidence note, not the canonical usage guide.
- The canonical compiled page for this dataset should live under `wiki/datasets/`.
