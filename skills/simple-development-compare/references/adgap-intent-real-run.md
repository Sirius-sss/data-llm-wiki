# 实战拆解：adgap intent SQL 对比

## 这份 reference 记录什么

这不是模板，而是一次已经在仓库里留下真实产物的执行记录。目的只有一个：下次再用 `simple-development-compare` 时，不要重复摸索文件落点、证据顺序和产物命名。

## 场景

- 需求：`adgap看板上新增pv粒度指标，支持是否电商意图和是否生服意图的维度筛选`
- 本次 release target：`ad_dwa.dwa_search_traffic_adgap_di_utc0`
- 真实产物日期：`2026-07-14` 到 `2026-07-15`

## 本次留下的真实产物

- `raw/prds/adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md`
- `raw/references/adgap-pv-mingap-intent-filters-tech-design-draft-SV8Hd8hPWokjwlxgKUrld1dOgeE.md`
- `raw/references/adgap-pv-mingap-intent-filters-platform-check-2026-07-14.md`
- `raw/code/dwm-log-cons-query-intents-di-intent-fields-NeGn6Qw89.sql`
- `raw/code/dim-search-session-info-di-utc0-intent-join-xe0CbL2C.sql`
- `raw/code/dwa-search-traffic-adgap-di-utc0-intent-draft-zkWTwT3r.sql`
- `raw/code/dwa_search_traffic_adgap_di_utc0_v20_2026-07-15.sql`
- `raw/code/new_dwa_search_traffic_adgap_di_utc0.sql`

## 真实步骤

1. 先锁定唯一 release target。
   - 这次真正要改的是 `ad_dwa.dwa_search_traffic_adgap_di_utc0`。
   - 上游表不是 release target，只在判断字段来源时补最小必要证据。

2. 先把需求和调查材料落到 `raw/`，不要直接改 SQL。
   - PRD 先落到 `raw/prds/`。
   - 半成品 tech design 和平台核查记录先落到 `raw/references/`。
   - 这样后面每个 SQL 判断都有证据回链，不会把 PRD 口径误写成已上线事实。

3. 补最小必要的上游 SQL 证据，而不是把整条链路全抓下来。
   - `raw/code/dwm-log-cons-query-intents-di-intent-fields-NeGn6Qw89.sql`：确认 `is_ecom_intent` / `is_local_service_intent` 的源头口径。
   - `raw/code/dim-search-session-info-di-utc0-intent-join-xe0CbL2C.sql`：确认 session 维表实际透传了哪些 intent 字段。
   - `raw/code/dwa-search-traffic-adgap-di-utc0-intent-draft-zkWTwT3r.sql`：确认 target 表当前草稿 SQL 里已经出现了哪些 intent 维度，以及没有 `pv_min_gap` / `mingap` token。

4. 再拉 target 表的现网全量 SQL，并按固定命名保存原始版本。
   - 实际文件：`raw/code/dwa_search_traffic_adgap_di_utc0_v20_2026-07-15.sql`
   - 这个文件头里已经写了 `source_task_id`、`source_table`、`source_region`、`base_version`、`fetched_at`。
   - 这里的重点不是“能不能改”，而是先把可回退的原始版本固定住。

5. 在独立 working copy 上写 proposed SQL，不要直接覆盖原始版本。
   - 实际文件：`raw/code/new_dwa_search_traffic_adgap_di_utc0.sql`
   - 这次保存下来的 working version 实际落的是：
   - 用 `IF(ecom_intent_cate IS NOT NULL, 1, 0)` 生成 `is_ecom_intent`
   - 从 `dim_search_session_info_di_utc0` 透传 `is_local_service_poi_strong_intent`
   - 保留 target 表原有多段 `UNION ALL` 结构，避免只改一段导致列不齐

6. 明确保留双文件状态，等用户决定是否进入 diff。
   - `..._v20_2026-07-15.sql` 是原始版本。
   - `new_dwa_search_traffic_adgap_di_utc0.sql` 是工作版本。
   - 在用户没明确说“要 diff”之前，这两个文件必须同时保留。

7. 如果用户明确要 diff，才切换模式。
   - 不再新建第三份文件。
   - 直接复用并修改已经保存好的原始版本文件。
   - 对用户只返回：`请进行审查`。

## 这次实际暴露出的判断点

- 需求文案写的是新加 intent 筛选，但平台的 `published schema`、`draft SQL`、`PRD` 三者并不一致。
- `dim_search_session_info_di_utc0` 的 published schema 没有 bool 型 `is_ecom_intent`。
- `dwa_search_traffic_adgap_di_utc0` 的 published schema 也还没有两个 bool intent 字段。
- 当前 draft SQL 已经出现 intent bool 线索，但 `pv_min_gap` / `mingap` 依然没在 SQL 里落地。
- 结论不是“以后都这样改”，而是：这类 skill 不能只看 PRD，也不能只看一份 draft SQL，必须先把原始版本和字段来源钉死。
