<title>开发文档 - Search Traffic Local Service Adload & PVR Codex 对话</title>

Online Tech Design: [Tech Design - Search Ads Traffic Metrics 生服意图 adload & PVR 指标补齐](https://bytedance.larkoffice.com/wiki/Wlc5wjRWriRRSKkhfRWc4qJ0nQh)

PRD: [NCMD TTSA DataRequest PRD - traffic 看板新增生服意图 adload 和 pvr 指标](https://bytedance.larkoffice.com/wiki/NVVOwCZCxiMwrUkQeslcEdTjnSb)

Created: 2026-07-28

Status: 本地 Codex 工作文档。线上 Tech Design 是正式落地文档，本文件只维护当前对话的开发判断、证据边界和待确认项。

# 相关页面边界

后续针对本需求给开发建议时，默认只读取和引用下面这些页面 / 证据。除非用户显式扩展边界，不再广泛扫描 wiki，避免把无关上下文带进判断。

| 类型 | 页面 / 资产 | 使用边界 |
| - | - | - |
| 线上 Tech Design | https://bytedance.larkoffice.com/wiki/Wlc5wjRWriRRSKkhfRWc4qJ0nQh | 只读。用于查看用户最新人工修改和格式，不默认写入。 |
| PRD | https://bytedance.larkoffice.com/wiki/NVVOwCZCxiMwrUkQeslcEdTjnSb | 只读。用于核对 9 个正式交付指标和业务公式。 |
| Dataset wiki | [wiki/search/datasets/search-ads-traffic-metrics.md](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/datasets/search-ads-traffic-metrics.md) | 只读。用于确认 Search Ads Traffic Metrics 的 source nodes、join keys、下游看板。 |
| Traffic 主表 wiki | [wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md) | 只读。用于确认主表开发链接、多机房同步、DECC / schema 注意事项。 |
| Ecom metrics 表 wiki | [wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md) | 只读。用于确认 ecom source node、Toko / ecom_content_show_pv 分支是否需要补字段。 |
| 主表 SQL 证据 | [raw/code/tech-design-search-traffic-local-service-adload-pvr-proposal.sql](/Users/bytedance/Desktop/data-llm-wiki/raw/code/tech-design-search-traffic-local-service-adload-pvr-proposal.sql) | 只读。用于核对现有字段命名、request-level PV 计算方式。 |
| Dataset 字段接口 | `bytedcli --site i18n-tt aeolus dataset-fields -r sg 1276137 --json` | 只读。用于核对 `Search PV`、`Outer Search PV`、`Inner Search PV`、PVR 等 dataset 公式。 |

# 当前需求范围

PRD 正式 Metrics 表要求新增 9 个 `local_service_*` 指标：3 个 adload 指标和 6 个 PVR 指标。不把 `non_local_service_*` 纳入本次默认开发范围。

本需求的相关链路限定为：

```text
ad_dim.dim_search_session_info_di_utc0
  -> ad_dwa.dwa_search_traffic_metrics_di_utc0
  -> Search Ads Traffic Metrics dataset 1276137
  -> Search Ads Traffic Metrics DataHub 看板

ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0
  -> Search Ads Traffic Metrics dataset 1276137

ad_dm.dm_search_delivery_ads_metrics_utc0_di_view
  -> Search Ads Traffic Metrics dataset 1276137
```

# 取名和开发判断

## 开发过程记录

| 时间 | 动作 | 结果 / 结论 |
| - | - | - |
| 2026-07-28 | 线上 Tech Design 只读核对 PV 相关字段命名 | 确认用户希望按 dataset 公式和底表现有字段风格人工取名；线上文档不由 Codex 修改。 |
| 2026-07-28 | 建立本地开发文档和证据边界 | 后续本需求默认只参考本文“相关页面边界”列出的页面 / 证据，除非用户显式扩展。 |
| 2026-07-28 | 核对 `Search PV` / `Outer Search PV` dataset 公式 | `Search PV` 不是简单 `search_pv`；`Outer Search PV` 对 `toko_mall` 使用 `ecom_content_show_pv`，严格对齐时可能需要 ecom 分支字段。 |
| 2026-07-28 | 判断当前需求是否会使用 `toko_mall` 分支 | 会。PRD 的 PVR 指标数据源包含 `dwa_search_traffic_ecom_metrics_di_utc0`，且 TOP1 / TOP4 分母使用 `Outer Search PV` 或 `Search PV`；dataset join keys 又把 `app_id in (573733,921108)` 映射成 `toko_mall`，所以未显式排除 Toko 时必须按会覆盖 Toko/ecom 分支处理。 |
| 2026-07-29 | 同步用户在线上 Tech Design 的人工修改 | 当前方案已收敛为：纯广告 adload 分子通过 Fabric view `ad_dm.dm_search_delivery_ads_metrics_utc0_di_view` 新增预过滤字段；traffic 主表补 Search Result Show 分母和 request-level PV 原子字段；ecom metrics 表补 `toko_mall` 分支的 `is_local_service_poi_strong_intent_ecom_content_show_pv`；dataset 层只新增 9 个最终 ratio 指标。 |
| 2026-07-29 | 修正 `Dataset 新增指标` 的真实 Aeolus 公式 | 线上 `Calculation Logic` 不应再写 `sum([旧字段])(is_local_service_poi_strong_intent = 1)`，而应直接引用新增的 `is_local_service_poi_strong_intent_*` 预过滤字段，并在 PVR 分母中按现有 `Search PV` / `Outer Search PV` 公式展开 inner / outer / `toko_mall` 分支。 |

## 1. `Search PV` 不是简单 `search_pv`

Dataset 里的 `Search PV` 公式是：

```sql
sum(if([Search Tab]='inner_flow_video',[Inner Search PV],[Outer Search PV]))
```

其中 `Outer Search PV` 公式是：

```sql
case
  when search_tab='inner_flow_video' then 0
  when search_tab='toko_mall' then ecom_content_show_pv
  else search_pv
end
```

结论：如果 PRD 的分母要严格按 `Search PV(is_local_service_poi_strong_intent = 1)` 对齐，不能只在 `ad_dwa.dwa_search_traffic_metrics_di_utc0` 加一个 `is_local_service_poi_strong_intent_search_pv` 就结束。要么在 dataset 层确认过滤维度能安全作用到 `Search PV` 的所有 source node；要么同时补主 traffic 分支和 ecom / Toko 分支所需字段。

## 2. 当前需求会使用 `toko_mall` 分支吗？

结论：会，除非业务明确在看板 / dataset 指标里排除 Toko / `app_id in (573733,921108)` / `search_tab='toko_mall'`。

依据：

- PRD 的 PVR 指标数据源写到了 `ad_dwa.dwa_search_traffic_metrics_di_utc0` 和 `ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0`，不是只用主 traffic 表。
- `Search Ads Traffic Metrics` dataset 的 join keys 已把 `app_id in (573733,921108)` 的两侧 `search_tab` 统一映射成 `toko_mall`，并通过 `is_standalone_toko` 参与 join。
- dataset 的 `Outer Search PV` 公式对 `search_tab='toko_mall'` 特判为 `ecom_content_show_pv`；`Search PV` 又是 `Inner Search PV` 和 `Outer Search PV` 的组合。
- 本次 6 个 PVR 指标的分母使用 `Search PV` 或 `Outer Search PV`，因此在未排除 Toko 的情况下会落到 `ecom_content_show_pv` 分支。

开发含义：如果要严格对齐现有 `Search PV / Outer Search PV` 口径，就需要评估 `ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0` 是否新增 `is_local_service_poi_strong_intent_ecom_content_show_pv`，或者在 dataset 层通过维度过滤证明 `is_local_service_poi_strong_intent` 能安全作用到 ecom source node。只改 `dwa_search_traffic_metrics_di_utc0` 会漏掉 Toko 分支。

## 3. 空字段命名建议

| 线上 PV 小节中的空位 / 口径 | 建议字段名 | 层级 | 依据 |
| - | - | - | - |
| `sum([show_valid_pv])(is_local_service_poi_strong_intent = 1)` | `is_local_service_poi_strong_intent_ad_show_pv` | traffic 主表物理字段 | 主表现有通用广告 PV 叫 `ad_show_pv`，同类位次字段叫 `g_pos_0_ad_show_pv`、`g_pos_0_to_3_ad_show_pv`；新增过滤字段应使用 `<filter>_<existing_atomic_field>`。 |
| `Search PV` 分母中 traffic 分支 | `is_local_service_poi_strong_intent_search_pv` | traffic 主表物理字段 | 主表已有 `search_pv`，新增生服过滤字段直接加前缀。 |
| `Inner Search PV` 分支 | `is_local_service_poi_strong_intent_inner_search_pv` | traffic 主表物理字段 | 主表已有 `inner_search_pv`，新增生服过滤字段直接加前缀。 |
| `Outer Search PV` 的 Toko 分支 | `is_local_service_poi_strong_intent_ecom_content_show_pv` | ecom metrics 表物理字段，是否新增待确认 | Dataset 现有 `Outer Search PV` 对 `toko_mall` 使用 `ecom_content_show_pv`，如果要严格生服过滤，需要对应的生服 ecom_content_show_pv。 |
| 完整生服 `Outer Search PV` | `local_service_outer_search_pv` | dataset 计算字段 | `Outer Search PV` 是 dataset 计算口径，不建议把完整逻辑硬塞成主表物理字段。 |
| 完整生服 `Search PV` | `local_service_search_pv` | dataset 计算字段 | 对齐现有 `Search PV` 的内外流组合公式，用于 PVR 分母。 |
| `sum(if([Search Tab]='inner_flow_video',[Inner Ad Show PV],[ad_show_pv_without_pseudo_ads]))(is_local_service_poi_strong_intent = 1)` 中 inner 分支 | `is_local_service_poi_strong_intent_inner_ad_show_pv` | traffic 主表物理字段 | 主表已有 `inner_ad_show_pv`。 |
| 同上 outer without pseudo 分支 | `is_local_service_poi_strong_intent_ad_show_pv_without_pseudo_ads` | traffic 主表物理字段 | 主表已有 `ad_show_pv_without_pseudo_ads`。 |
| `sum([g_pos_0_ad_show_pv])(is_local_service_poi_strong_intent = 1)` | `is_local_service_poi_strong_intent_g_pos_0_ad_show_pv` | traffic 主表物理字段 | 主表已有 `g_pos_0_ad_show_pv`。 |
| `sum([g_pos_0_ad_show_pv_without_pseudo_ads])(is_local_service_poi_strong_intent = 1)` | `is_local_service_poi_strong_intent_g_pos_0_ad_show_pv_without_pseudo_ads` | traffic 主表物理字段 | 主表已有 `g_pos_0_ad_show_pv_without_pseudo_ads`。 |
| `sum([g_pos_0_to_3_ad_show_pv])(is_local_service_poi_strong_intent = 1)` | `is_local_service_poi_strong_intent_g_pos_0_to_3_ad_show_pv` | traffic 主表物理字段 | 主表已有 `g_pos_0_to_3_ad_show_pv`。 |
| `sum([g_pos_0_to_3_ad_show_pv_without_pseudo_ads])(is_local_service_poi_strong_intent = 1)` | `is_local_service_poi_strong_intent_g_pos_0_to_3_ad_show_pv_without_pseudo_ads` | traffic 主表物理字段 | 主表已有 `g_pos_0_to_3_ad_show_pv_without_pseudo_ads`。 |

## 4. `show_valid_pv` vs `ad_show_pv` 的当前结论

当前需求如果严格参考 `Search Ads Traffic Metrics` 主表已有通用字段命名，通用广告 PV 更应沿用 `ad_show_pv` 系列，而不是新造 `ad_show_valid_pv`。

原因：在该主表 / dataset 中，通用广告 request-level PV 已存在 `ad_show_pv`、`inner_ad_show_pv`、`g_pos_0_ad_show_pv`、`g_pos_0_to_3_ad_show_pv`；而 `*_show_valid_pv` 主要出现在 shop / OLE 等特定广告形态，例如 `shop_ads_show_valid_pv`、`g_pos_0_shop_ads_show_valid_pv`、`ole_ads_show_valid_pv`。

所以本需求新增字段优先采用：

```text
is_local_service_poi_strong_intent_ad_show_pv
is_local_service_poi_strong_intent_inner_ad_show_pv
is_local_service_poi_strong_intent_ad_show_pv_without_pseudo_ads
is_local_service_poi_strong_intent_g_pos_0_ad_show_pv
is_local_service_poi_strong_intent_g_pos_0_ad_show_pv_without_pseudo_ads
is_local_service_poi_strong_intent_g_pos_0_to_3_ad_show_pv
is_local_service_poi_strong_intent_g_pos_0_to_3_ad_show_pv_without_pseudo_ads
```

## 5. 2026-07-29 线上人工修改后的开发方案

用户在线上 Tech Design 已将方案从“dataset 维度过滤旧字段”调整为“新增生服意图预过滤原子字段 + dataset 计算最终 ratio”。本地后续开发建议以该方案为准。

| 开发载体 | 新增 / 透传字段 | 用途 |
| - | - | - |
| `ad_dm.dm_search_delivery_ads_metrics_utc0_di_view` | `is_local_service_poi_strong_intent_show_count_without_pseudo_ads`、`is_local_service_poi_strong_intent_show_num`、`is_local_service_poi_strong_intent_show_num_without_pseudo_ads`、`is_local_service_poi_strong_intent` | Fabric 纯广告 adload 分子字段和生服维度透传。 |
| `ad_dwa.dwa_search_traffic_metrics_di_utc0` | `is_local_service_poi_strong_intent_search_result_show_cnt`、`is_local_service_poi_strong_intent_search_result_show_num`、`is_local_service_poi_strong_intent_show_valid_pv`、`is_local_service_poi_strong_intent_inner_search_pv`、`is_local_service_poi_strong_intent_search_pv`、`is_local_service_poi_strong_intent_inner_ad_show_pv`、`is_local_service_poi_strong_intent_ad_show_pv_without_pseudo_ads`、`is_local_service_poi_strong_intent_g_pos_0_ad_show_pv`、`is_local_service_poi_strong_intent_g_pos_0_ad_show_pv_without_pseudo_ads`、`is_local_service_poi_strong_intent_g_pos_0_to_3_ad_show_pv`、`is_local_service_poi_strong_intent_g_pos_0_to_3_ad_show_pv_without_pseudo_ads` | Search Result Show 分母、普通 PVR 分子、inner / outer Search PV 分母、首位 / top4 PVR 分子。 |
| `ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0` | `is_local_service_poi_strong_intent_ecom_content_show_pv` | 对齐 dataset `Outer Search PV` 中 `search_tab='toko_mall'` 使用 `ecom_content_show_pv` 的分支，避免生服 PVR 分母漏 Toko。 |
| Search Ads Traffic Metrics dataset `1276137` | 9 个 `local_service_*` 指标 | 只在 dataset 层计算最终 adload / PVR ratio；不新增 `non_local_service_*`。 |

## 6. Dataset 新增指标公式（线上待写入 Calculation Logic）

下面公式是“真正放到 dataset 计算逻辑里”的版本：不再对旧字段写 `(is_local_service_poi_strong_intent = 1)` 过滤，而是直接使用新增后的预过滤字段。

| Dataset 指标 | Calculation Logic |
| - | - |
| `local_service_adload (Excluding Pseudo Ads)` | `sum([is_local_service_poi_strong_intent_show_count_without_pseudo_ads]) / sum([is_local_service_poi_strong_intent_search_result_show_cnt])` |
| `local_service_adload(去重)` | `sum([is_local_service_poi_strong_intent_show_num]) / sum([is_local_service_poi_strong_intent_search_result_show_num])` |
| `local_service_adload(去重excluding pseudo ads)` | `sum([is_local_service_poi_strong_intent_show_num_without_pseudo_ads]) / sum([is_local_service_poi_strong_intent_search_result_show_num])` |
| `local_service_PVR` | `sum([is_local_service_poi_strong_intent_show_valid_pv]) / sum(if((search_tab in ('tiktok_general','musically_general','tiktok_video','musically_video','tiktok_mall','tiktok_ecom','musically_live','tiktok_live','tiktok_product_detail','tiktok_product','tiktok_store','tiktok_store_tab','tiktok_mall_photo_search','tiktok_mall_live_tab','tiktok_showcase','tiktok_fashion','tiktok_flash_sale','tiktok_brand_diskon') or search_tab like 'tiktok_ecom_%'), if([Search Tab]='inner_flow_video',[is_local_service_poi_strong_intent_inner_search_pv], if([Search Tab]='toko_mall',[is_local_service_poi_strong_intent_ecom_content_show_pv],[is_local_service_poi_strong_intent_search_pv])), 0))` |
| `local_service_PVR (Excluding Pseudo Ads)` | `sum(if([Search Tab]='inner_flow_video',[is_local_service_poi_strong_intent_inner_ad_show_pv],[is_local_service_poi_strong_intent_ad_show_pv_without_pseudo_ads])) / sum(if([Search Tab]='inner_flow_video',[is_local_service_poi_strong_intent_inner_search_pv], if([Search Tab]='toko_mall',[is_local_service_poi_strong_intent_ecom_content_show_pv],[is_local_service_poi_strong_intent_search_pv])))` |
| `local_service_top1_PVR` | `sum([is_local_service_poi_strong_intent_g_pos_0_ad_show_pv]) / sum(if([Search Tab]='inner_flow_video',0, if([Search Tab]='toko_mall',[is_local_service_poi_strong_intent_ecom_content_show_pv],[is_local_service_poi_strong_intent_search_pv])))` |
| `local_service_top1_PVR(Excluding Pseudo Ads)` | `sum([is_local_service_poi_strong_intent_g_pos_0_ad_show_pv_without_pseudo_ads]) / sum(if([Search Tab]='inner_flow_video',0, if([Search Tab]='toko_mall',[is_local_service_poi_strong_intent_ecom_content_show_pv],[is_local_service_poi_strong_intent_search_pv])))` |
| `local_service_top4_PVR` | `sum([is_local_service_poi_strong_intent_g_pos_0_to_3_ad_show_pv]) / sum(if([Search Tab]='inner_flow_video',[is_local_service_poi_strong_intent_inner_search_pv], if([Search Tab]='toko_mall',[is_local_service_poi_strong_intent_ecom_content_show_pv],[is_local_service_poi_strong_intent_search_pv])))` |
| `local_service_top4_PVR(Excluding Pseudo Ads)` | `sum([is_local_service_poi_strong_intent_g_pos_0_to_3_ad_show_pv_without_pseudo_ads]) / sum(if([Search Tab]='inner_flow_video',[is_local_service_poi_strong_intent_inner_search_pv], if([Search Tab]='toko_mall',[is_local_service_poi_strong_intent_ecom_content_show_pv],[is_local_service_poi_strong_intent_search_pv])))` |

公式依据：现有 Aeolus 字段中 `Search PV = sum(if([Search Tab]='inner_flow_video',[Inner Search PV],[Outer Search PV]))`；`Outer Search PV = case when search_tab='inner_flow_video' then 0 when search_tab='toko_mall' then ecom_content_show_pv else search_pv end`；首位 PVR 沿用现有 `sum([g_pos_0_ad_show_pv]) / sum([Outer Search PV])`；Top4 PVR 沿用现有 `sum([g_pos_0_to_3_ad_show_pv]) / [Search PV]`。

# 待确认项

1. 已确认当前线上方案严格对齐 dataset 现有 `Search PV` / `Outer Search PV` 的 Toko / ecom 分支，因此需要在 `ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0` 新增 `is_local_service_poi_strong_intent_ecom_content_show_pv`。
2. 线上 Tech Design 中 TOP1 PVR 分母有的写 `Outer Search PV`，TOP4 有的写 `Search PV`。需要用户确认这是 PRD 原意，还是只是草稿中待统一的口径。
3. 不再推荐最终 ratio 通过 dataset 维度过滤旧字段实现；当前推荐为新增预过滤原子字段后在 dataset 层计算 9 个 ratio。仍需在 Aeolus 发布前验证字段跨 source join 后不出现 null 放大或重复放大。
