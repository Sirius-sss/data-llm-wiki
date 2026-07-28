# Aeolus Field Usage Log Diff - 2026-07-26

## 摘要

- Source sheet：[https://bytedance.sg.larkoffice.com/sheets/JFGNs72HJhISUbtPcfzlejHhgDf?sheet=7e3951](https://bytedance.sg.larkoffice.com/sheets/JFGNs72HJhISUbtPcfzlejHhgDf?sheet=7e3951)
- Snapshot `p_date`：`2026-07-26`；窗口 `2026-01-28` 至 `2026-07-26`。
- 原始字段行：`2925`；生成 / 更新字段页：`1682`。
- 新建页面：`0`；更新已有页面：`1682`；core/other 路径移动：`392`。
- 元数据非精确匹配字段行：`3`。

## 页面分类统计

| Type | Core pages | Other pages |
| --- | ---: | ---: |
| dimension | 78 | 7 |
| metric | 556 | 1041 |

## 元数据非精确匹配

| Dataset | Field | Metadata match | Suggested handling |
| --- | --- | --- | --- |
| [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md) | `travel_bpm_dollar_cost_without_promote` | missing -> `travel_bpm_dollar_cost_without_promote` | 按日志字段名保留，后续需补 Aeolus 元数据 |
| [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md) | `Adload(Excluding Pesudo Ads)` | alias -> `Adload(Excluding Pseudo Ads)` | 使用 alias 元数据补口径 |
| [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md) | `Inner Flow Req PV Rate` | alias -> `Inner Flow Req PV Rate(For恶劣影响面)` | 使用 alias 元数据补口径 |

## Core / Other 移动候选已执行

| Type | Field | Old path | New path | Reason |
| --- | --- | --- | --- | --- |
| dimension | `auto_search_type` | `wiki/search/dimensions/other/auto-search-type.md` | `wiki/search/dimensions/core/auto-search-type.md` | log-based core/other classification |
| dimension | `Auto_Specific` | `wiki/search/dimensions/other/auto-specific.md` | `wiki/search/dimensions/core/auto-specific.md` | log-based core/other classification |
| dimension | `Cate Group` | `wiki/search/dimensions/other/cate-group.md` | `wiki/search/dimensions/core/cate-group.md` | log-based core/other classification |
| dimension | `ent_search_type` | `wiki/search/dimensions/other/ent-search-type.md` | `wiki/search/dimensions/core/ent-search-type.md` | log-based core/other classification |
| dimension | `gaming_search_type` | `wiki/search/dimensions/other/gaming-search-type.md` | `wiki/search/dimensions/core/gaming-search-type.md` | log-based core/other classification |
| dimension | `If Monetize` | `wiki/search/dimensions/other/if-monetize.md` | `wiki/search/dimensions/core/if-monetize.md` | log-based core/other classification |
| dimension | `Ind_Cate_Manual(Merged)` | `wiki/search/dimensions/other/ind-cate-manual-merged.md` | `wiki/search/dimensions/core/ind-cate-manual-merged.md` | log-based core/other classification |
| dimension | `Ind_Cate_Manual(电商开国)` | `wiki/search/dimensions/other/ind-cate-manual-ecom-open-country.md` | `wiki/search/dimensions/core/ind-cate-manual-u7535-u5546-u5f00-u56fd.md` | log-based core/other classification |
| dimension | `Ind_Cate_Manual(电商未开国)` | `wiki/search/dimensions/other/ind-cate-manual-ecom-closed-country.md` | `wiki/search/dimensions/core/ind-cate-manual-u7535-u5546-u672a-u5f00-u56fd.md` | log-based core/other classification |
| dimension | `Ind_CateInd_Rank` | `wiki/search/dimensions/other/ind-cateind-rank.md` | `wiki/search/dimensions/core/ind-cateind-rank.md` | log-based core/other classification |
| dimension | `Ind_Group_Manual(Merged)` | `wiki/search/dimensions/other/ind-group-manual-merged.md` | `wiki/search/dimensions/core/ind-group-manual-merged.md` | log-based core/other classification |
| dimension | `is_inner(必选)` | `wiki/search/dimensions/core/is-inner-required.md` | `wiki/search/dimensions/other/is-inner-required.md` | log-based core/other classification |
| dimension | `Is Monetized Query` | `wiki/search/dimensions/other/is-monetized-query.md` | `wiki/search/dimensions/core/is-monetized-query.md` | log-based core/other classification |
| dimension | `lvl2_cate_name` | `wiki/search/dimensions/other/lvl2-cate-name.md` | `wiki/search/dimensions/core/lvl2-cate-name.md` | log-based core/other classification |
| dimension | `lvl3_cate_name` | `wiki/search/dimensions/other/lvl3-cate-name.md` | `wiki/search/dimensions/core/lvl3-cate-name.md` | log-based core/other classification |
| dimension | `Region` | `wiki/search/dimensions/other/region.md` | `wiki/search/dimensions/core/region.md` | log-based core/other classification |
| dimension | `travel_search_type` | `wiki/search/dimensions/other/travel-search-type.md` | `wiki/search/dimensions/core/travel-search-type.md` | log-based core/other classification |
| dimension | `Travel_Specific` | `wiki/search/dimensions/other/travel-specific.md` | `wiki/search/dimensions/core/travel-specific.md` | log-based core/other classification |
| metric | `1.5-Row PAC Adload` | `wiki/search/metrics/other/1-5-row-pac-adload.md` | `wiki/search/metrics/core/1-5-row-pac-adload.md` | log-based core/other classification |
| metric | `1-Row PAC Adload` | `wiki/search/metrics/other/1-row-pac-adload.md` | `wiki/search/metrics/core/1-row-pac-adload.md` | log-based core/other classification |
| metric | `10+CPM1` | `wiki/search/metrics/core/10-cpm1.md` | `wiki/search/metrics/other/10-plus-cpm1.md` | log-based core/other classification |
| metric | `10+CPM1(去除promote)` | `wiki/search/metrics/other/10-cpm1-exclude-promote.md` | `wiki/search/metrics/other/10-plus-cpm1-exclude-promote.md` | log-based core/other classification |
| metric | `10+Penetration` | `wiki/search/metrics/other/10-penetration.md` | `wiki/search/metrics/other/10-plus-penetration.md` | log-based core/other classification |
| metric | `10+Penetration(去除promote)` | `wiki/search/metrics/other/10-penetration-exclude-promote.md` | `wiki/search/metrics/other/10-plus-penetration-exclude-promote.md` | log-based core/other classification |
| metric | `10+PVR` | `wiki/search/metrics/other/10-pvr.md` | `wiki/search/metrics/other/10-plus-pvr.md` | log-based core/other classification |
| metric | `10+PVR(去除promote)` | `wiki/search/metrics/other/10-pvr-exclude-promote.md` | `wiki/search/metrics/other/10-plus-pvr-exclude-promote.md` | log-based core/other classification |
| metric | `2_2_double_goods_collect_show_pv` | `wiki/search/metrics/other/2-2-double-goods-collect-show-pv.md` | `wiki/search/metrics/core/2-2-double-goods-collect-show-pv.md` | log-based core/other classification |
| metric | `2.2-Row PAC Adload` | `wiki/search/metrics/other/2-2-row-pac-adload.md` | `wiki/search/metrics/core/2-2-row-pac-adload.md` | log-based core/other classification |
| metric | `2.2-Row PAC Doc PVR` | `wiki/search/metrics/other/2-2-row-pac-doc-pvr.md` | `wiki/search/metrics/core/2-2-row-pac-doc-pvr.md` | log-based core/other classification |
| metric | `2_and_2_2_double_goods_collect_ad_show_cnt_without_pseudo_ads` | `wiki/search/metrics/other/2-and-2-2-double-goods-collect-ad-show-cnt-without-pseudo-ads.md` | `wiki/search/metrics/core/2-and-2-2-double-goods-collect-ad-show-cnt-without-pseudo-ads.md` | log-based core/other classification |
| metric | `2_and_2_2_double_goods_collect_show_num` | `wiki/search/metrics/other/2-and-2-2-double-goods-collect-show-num.md` | `wiki/search/metrics/core/2-and-2-2-double-goods-collect-show-num.md` | log-based core/other classification |
| metric | `5-10位CPM1` | `wiki/search/metrics/core/5-10-positioncpm1.md` | `wiki/search/metrics/other/5-10-u4f4d-cpm1.md` | log-based core/other classification |
| metric | `5-10位CPM1(去除promote)` | `wiki/search/metrics/other/5-10-positioncpm1-exclude-promote.md` | `wiki/search/metrics/other/5-10-u4f4d-cpm1-exclude-promote.md` | log-based core/other classification |
| metric | `5-10位Penetration` | `wiki/search/metrics/other/5-10-positionpenetration.md` | `wiki/search/metrics/other/5-10-u4f4d-penetration.md` | log-based core/other classification |
| metric | `5-10位Penetration(去除promote)` | `wiki/search/metrics/other/5-10-positionpenetration-exclude-promote.md` | `wiki/search/metrics/other/5-10-u4f4d-penetration-exclude-promote.md` | log-based core/other classification |
| metric | `5-10位PVR` | `wiki/search/metrics/other/5-10-positionpvr.md` | `wiki/search/metrics/other/5-10-u4f4d-pvr.md` | log-based core/other classification |
| metric | `5-10位PVR(去除promote)` | `wiki/search/metrics/other/5-10-positionpvr-exclude-promote.md` | `wiki/search/metrics/other/5-10-u4f4d-pvr-exclude-promote.md` | log-based core/other classification |
| metric | `Ad Show PV (Excluding Promote)` | `wiki/search/metrics/other/ad-show-pv-excluding-promote.md` | `wiki/search/metrics/core/ad-show-pv-excluding-promote.md` | log-based core/other classification |
| metric | `Ad Show PV (Excluding Pseudo Ads)` | `wiki/search/metrics/other/ad-show-pv-excluding-pseudo-ads.md` | `wiki/search/metrics/core/ad-show-pv-excluding-pseudo-ads.md` | log-based core/other classification |
| metric | `Ad Show PV (Excluding Unpaid Pseudo Ads)` | `wiki/search/metrics/other/ad-show-pv-excluding-unpaid-pseudo-ads.md` | `wiki/search/metrics/core/ad-show-pv-excluding-unpaid-pseudo-ads.md` | log-based core/other classification |
| metric | `ad_show_pv_without_pseudo_ads` | `wiki/search/metrics/other/ad-show-pv-without-pseudo-ads.md` | `wiki/search/metrics/core/ad-show-pv-without-pseudo-ads.md` | log-based core/other classification |
| metric | `ad_show_pv_without_pseudo_pac_shop_card` | `wiki/search/metrics/other/ad-show-pv-without-pseudo-pac-shop-card.md` | `wiki/search/metrics/core/ad-show-pv-without-pseudo-pac-shop-card.md` | log-based core/other classification |
| metric | `agg_pos_0_pac_ads_show_cnt_without_pseudo_ads` | `wiki/search/metrics/other/agg-pos-0-pac-ads-show-cnt-without-pseudo-ads.md` | `wiki/search/metrics/core/agg-pos-0-pac-ads-show-cnt-without-pseudo-ads.md` | log-based core/other classification |
| metric | `agg_pos_1_pac_ads_show_cnt_without_pseudo_ads` | `wiki/search/metrics/other/agg-pos-1-pac-ads-show-cnt-without-pseudo-ads.md` | `wiki/search/metrics/core/agg-pos-1-pac-ads-show-cnt-without-pseudo-ads.md` | log-based core/other classification |
| metric | `agg_pos_2_pac_ads_show_cnt_without_pseudo_ads` | `wiki/search/metrics/other/agg-pos-2-pac-ads-show-cnt-without-pseudo-ads.md` | `wiki/search/metrics/core/agg-pos-2-pac-ads-show-cnt-without-pseudo-ads.md` | log-based core/other classification |
| metric | `agg_pos_3_pac_ads_show_cnt_without_pseudo_ads` | `wiki/search/metrics/other/agg-pos-3-pac-ads-show-cnt-without-pseudo-ads.md` | `wiki/search/metrics/core/agg-pos-3-pac-ads-show-cnt-without-pseudo-ads.md` | log-based core/other classification |
| metric | `all_goods_collect_show_pv` | `wiki/search/metrics/other/all-goods-collect-show-pv.md` | `wiki/search/metrics/core/all-goods-collect-show-pv.md` | log-based core/other classification |
| metric | `App Ads Send Count` | `wiki/search/metrics/core/app-ads-send-count.md` | `wiki/search/metrics/other/app-ads-send-count.md` | log-based core/other classification |
| metric | `app_gaming_bpm_dollar_grant_cost_without_promote` | `wiki/search/metrics/core/app-gaming-bpm-dollar-grant-cost-without-promote.md` | `wiki/search/metrics/other/app-gaming-bpm-dollar-grant-cost-without-promote.md` | log-based core/other classification |
| metric | `ASN(未去重)` | `wiki/search/metrics/core/asn-u672a-dedup.md` | `wiki/search/metrics/core/asn-undedup.md` | log-based core/other classification |
| metric | `Auto Dollar Cost` | `wiki/search/metrics/core/auto-dollar-cost.md` | `wiki/search/metrics/other/auto-dollar-cost.md` | log-based core/other classification |
| metric | `Brand Traffic Auto CPM1` | `wiki/search/metrics/core/brand-traffic-auto-cpm1.md` | `wiki/search/metrics/other/brand-traffic-auto-cpm1.md` | log-based core/other classification |
| metric | `Brand Traffic Auto Dollar Cost Pen%` | `wiki/search/metrics/other/brand-traffic-auto-dollar-cost-pen.md` | `wiki/search/metrics/other/brand-traffic-auto-dollar-cost-pen-pct.md` | log-based core/other classification |
| metric | `Brand Traffic Travel Dollar Cost Pen%` | `wiki/search/metrics/other/brand-traffic-travel-dollar-cost-pen.md` | `wiki/search/metrics/other/brand-traffic-travel-dollar-cost-pen-pct.md` | log-based core/other classification |
| metric | `C&S Auto- ASP CPM1` | `wiki/search/metrics/other/c-s-auto-asp-cpm1.md` | `wiki/search/metrics/other/c-and-s-auto-asp-cpm1.md` | log-based core/other classification |
| metric | `C&S Auto CPM1` | `wiki/search/metrics/core/c-s-auto-cpm1.md` | `wiki/search/metrics/other/c-and-s-auto-cpm1.md` | log-based core/other classification |
| metric | `C&S Auto Dollar Cost` | `wiki/search/metrics/core/c-s-auto-dollar-cost.md` | `wiki/search/metrics/other/c-and-s-auto-dollar-cost.md` | log-based core/other classification |
| metric | `C&S Auto Dollar Cost- ASP` | `wiki/search/metrics/other/c-s-auto-dollar-cost-asp.md` | `wiki/search/metrics/other/c-and-s-auto-dollar-cost-asp.md` | log-based core/other classification |
| metric | `C&S Auto Dollar Cost- ASP Pen%` | `wiki/search/metrics/other/c-s-auto-dollar-cost-asp-pen.md` | `wiki/search/metrics/other/c-and-s-auto-dollar-cost-asp-pen-pct.md` | log-based core/other classification |
| metric | `C&S Auto Dollar Cost Pen%` | `wiki/search/metrics/other/c-s-auto-dollar-cost-pen.md` | `wiki/search/metrics/other/c-and-s-auto-dollar-cost-pen-pct.md` | log-based core/other classification |
| metric | `C&S Auto Dollar Cost- Search Campaign` | `wiki/search/metrics/other/c-s-auto-dollar-cost-search-campaign.md` | `wiki/search/metrics/other/c-and-s-auto-dollar-cost-search-campaign.md` | log-based core/other classification |
| metric | `C&S Auto Dollar Cost- Search Campaign Pen%` | `wiki/search/metrics/other/c-s-auto-dollar-cost-search-campaign-pen.md` | `wiki/search/metrics/other/c-and-s-auto-dollar-cost-search-campaign-pen-pct.md` | log-based core/other classification |
| metric | `C&S Auto- Search Campaign CPM1` | `wiki/search/metrics/other/c-s-auto-search-campaign-cpm1.md` | `wiki/search/metrics/other/c-and-s-auto-search-campaign-cpm1.md` | log-based core/other classification |
| metric | `C&S Travel- ASP CPM1` | `wiki/search/metrics/other/c-s-travel-asp-cpm1.md` | `wiki/search/metrics/other/c-and-s-travel-asp-cpm1.md` | log-based core/other classification |
| metric | `C&S Travel CPM1` | `wiki/search/metrics/other/c-s-travel-cpm1.md` | `wiki/search/metrics/other/c-and-s-travel-cpm1.md` | log-based core/other classification |
| metric | `C&S Travel Dollar Cost` | `wiki/search/metrics/core/c-s-travel-dollar-cost.md` | `wiki/search/metrics/other/c-and-s-travel-dollar-cost.md` | log-based core/other classification |
| metric | `C&S Travel Dollar Cost- ASP` | `wiki/search/metrics/other/c-s-travel-dollar-cost-asp.md` | `wiki/search/metrics/other/c-and-s-travel-dollar-cost-asp.md` | log-based core/other classification |
| metric | `C&S Travel Dollar Cost- ASP Pen%` | `wiki/search/metrics/other/c-s-travel-dollar-cost-asp-pen.md` | `wiki/search/metrics/other/c-and-s-travel-dollar-cost-asp-pen-pct.md` | log-based core/other classification |
| metric | `C&S Travel Dollar Cost Pen%` | `wiki/search/metrics/other/c-s-travel-dollar-cost-pen.md` | `wiki/search/metrics/other/c-and-s-travel-dollar-cost-pen-pct.md` | log-based core/other classification |
| metric | `C&S Travel Dollar Cost- Search Campaign` | `wiki/search/metrics/other/c-s-travel-dollar-cost-search-campaign.md` | `wiki/search/metrics/other/c-and-s-travel-dollar-cost-search-campaign.md` | log-based core/other classification |
| metric | `C&S Travel Dollar Cost- Search Campaign Pen%` | `wiki/search/metrics/other/c-s-travel-dollar-cost-search-campaign-pen.md` | `wiki/search/metrics/other/c-and-s-travel-dollar-cost-search-campaign-pen-pct.md` | log-based core/other classification |
| metric | `C&S Travel- Search Campaign CPM1` | `wiki/search/metrics/other/c-s-travel-search-campaign-cpm1.md` | `wiki/search/metrics/other/c-and-s-travel-search-campaign-cpm1.md` | log-based core/other classification |
| metric | `CPM2 (Excluding Unpaid Pseudo Ads)` | `wiki/search/metrics/other/cpm2-excluding-unpaid-pseudo-ads.md` | `wiki/search/metrics/core/cpm2-excluding-unpaid-pseudo-ads.md` | log-based core/other classification |
| metric | `CTR (Excluding Pseudo Ads)` | `wiki/search/metrics/other/ctr-excluding-pseudo-ads.md` | `wiki/search/metrics/core/ctr-excluding-pseudo-ads.md` | log-based core/other classification |
| metric | `Daily Search PV` | `wiki/search/metrics/core/daily-search-pv.md` | `wiki/search/metrics/other/daily-search-pv.md` | log-based core/other classification |
| metric | `Dollar Grant Cost` | `wiki/search/metrics/other/dollar-grant-cost.md` | `wiki/search/metrics/core/dollar-grant-cost.md` | log-based core/other classification |
| metric | `double_goods_collect_ad_show_cnt_without_pseudo_ads` | `wiki/search/metrics/other/double-goods-collect-ad-show-cnt-without-pseudo-ads.md` | `wiki/search/metrics/core/double-goods-collect-ad-show-cnt-without-pseudo-ads.md` | log-based core/other classification |
| metric | `double_goods_collect_show_num` | `wiki/search/metrics/other/double-goods-collect-show-num.md` | `wiki/search/metrics/core/double-goods-collect-show-num.md` | log-based core/other classification |
| metric | `double_goods_collect_show_pv` | `wiki/search/metrics/other/double-goods-collect-show-pv.md` | `wiki/search/metrics/core/double-goods-collect-show-pv.md` | log-based core/other classification |
| metric | `duplicate_ad_id_ads_show_pv_ratio` | `wiki/search/metrics/core/duplicate-ad-id-ads-show-pv-ratio.md` | `wiki/search/metrics/other/duplicate-ad-id-ads-show-pv-ratio.md` | log-based core/other classification |
| metric | `duplicate_cover_sim_id_ads_show_pv_ratio` | `wiki/search/metrics/core/duplicate-cover-sim-id-ads-show-pv-ratio.md` | `wiki/search/metrics/other/duplicate-cover-sim-id-ads-show-pv-ratio.md` | log-based core/other classification |
| metric | `duplicate_creative_id_ads_show_pv_ratio` | `wiki/search/metrics/core/duplicate-creative-id-ads-show-pv-ratio.md` | `wiki/search/metrics/other/duplicate-creative-id-ads-show-pv-ratio.md` | log-based core/other classification |
| metric | `duplicate_creative_video_material_id_ads_show_pv_ratio` | `wiki/search/metrics/core/duplicate-creative-video-material-id-ads-show-pv-ratio.md` | `wiki/search/metrics/other/duplicate-creative-video-material-id-ads-show-pv-ratio.md` | log-based core/other classification |
| metric | `duplicate_dup_id_ads_show_pv_ratio` | `wiki/search/metrics/core/duplicate-dup-id-ads-show-pv-ratio.md` | `wiki/search/metrics/other/duplicate-dup-id-ads-show-pv-ratio.md` | log-based core/other classification |
| metric | `duplicate_room_id_ads_show_pv_ratio` | `wiki/search/metrics/core/duplicate-room-id-ads-show-pv-ratio.md` | `wiki/search/metrics/other/duplicate-room-id-ads-show-pv-ratio.md` | log-based core/other classification |
| metric | `duplicate_spu_id_ads_show_pv_ratio` | `wiki/search/metrics/core/duplicate-spu-id-ads-show-pv-ratio.md` | `wiki/search/metrics/other/duplicate-spu-id-ads-show-pv-ratio.md` | log-based core/other classification |
| metric | `Ecom Adload Softad` | `wiki/search/metrics/core/ecom-adload-softad.md` | `wiki/search/metrics/other/ecom-adload-softad.md` | log-based core/other classification |
| metric | `Ecom Intent & First Position Revenue Penetration` | `wiki/search/metrics/other/ecom-intent-first-position-revenue-penetration.md` | `wiki/search/metrics/other/ecom-intent-and-first-position-revenue-penetration.md` | log-based core/other classification |
| metric | `Ecom Intent & First Position Shop Ads Revenue Ratio` | `wiki/search/metrics/other/ecom-intent-first-position-shop-ads-revenue-ratio.md` | `wiki/search/metrics/other/ecom-intent-and-first-position-shop-ads-revenue-ratio.md` | log-based core/other classification |
| metric | `edu_bpm_dollar_cost_without_promote` | `wiki/search/metrics/other/edu-bpm-dollar-cost-without-promote.md` | `wiki/search/metrics/core/edu-bpm-dollar-cost-without-promote.md` | log-based core/other classification |
| metric | `edu_show_without_promote` | `wiki/search/metrics/other/edu-show-without-promote.md` | `wiki/search/metrics/core/edu-show-without-promote.md` | log-based core/other classification |
| metric | `ent_bpm_dollar_grant_cost_without_promote` | `wiki/search/metrics/core/ent-bpm-dollar-grant-cost-without-promote.md` | `wiki/search/metrics/other/ent-bpm-dollar-grant-cost-without-promote.md` | log-based core/other classification |
| metric | `enter_inner_flow_pv` | `wiki/search/metrics/other/enter-inner-flow-pv.md` | `wiki/search/metrics/core/enter-inner-flow-pv.md` | log-based core/other classification |
| metric | `Enter Inner-flow Rate` | `wiki/search/metrics/other/enter-inner-flow-rate.md` | `wiki/search/metrics/core/enter-inner-flow-rate.md` | log-based core/other classification |
| metric | `Enter Inner-flow Search PV` | `wiki/search/metrics/other/enter-inner-flow-search-pv.md` | `wiki/search/metrics/core/enter-inner-flow-search-pv.md` | log-based core/other classification |
| metric | `finserv_bpm_dollar_cost_without_promote` | `wiki/search/metrics/other/finserv-bpm-dollar-cost-without-promote.md` | `wiki/search/metrics/core/finserv-bpm-dollar-cost-without-promote.md` | log-based core/other classification |
| metric | `finserv_show_without_promote` | `wiki/search/metrics/other/finserv-show-without-promote.md` | `wiki/search/metrics/core/finserv-show-without-promote.md` | log-based core/other classification |
| metric | `fintech_bpm_dollar_cost_without_promote` | `wiki/search/metrics/other/fintech-bpm-dollar-cost-without-promote.md` | `wiki/search/metrics/core/fintech-bpm-dollar-cost-without-promote.md` | log-based core/other classification |
| metric | `First Position 2&2.2-Row PAC Ad PVR` | `wiki/search/metrics/other/first-position-2-2-2-row-pac-ad-pvr.md` | `wiki/search/metrics/other/first-position-2-and-2-2-row-pac-ad-pvr.md` | log-based core/other classification |
| metric | `First Position 2&2.2-Row PAC Adload` | `wiki/search/metrics/other/first-position-2-2-2-row-pac-adload.md` | `wiki/search/metrics/other/first-position-2-and-2-2-row-pac-adload.md` | log-based core/other classification |
| metric | `First Position Ad Show PV` | `wiki/search/metrics/other/first-position-ad-show-pv.md` | `wiki/search/metrics/core/first-position-ad-show-pv.md` | log-based core/other classification |
| metric | `First Position CPM1` | `wiki/search/metrics/other/first-position-cpm1.md` | `wiki/search/metrics/core/first-position-cpm1.md` | log-based core/other classification |
| metric | `首位CPM1(去除promote)` | `wiki/search/metrics/core/first-positioncpm1-exclude-promote.md` | `wiki/search/metrics/core/first-position-cpm1-exclude-promote.md` | log-based core/other classification |
| metric | `First Position LSA Dollar Revenue` | `wiki/search/metrics/other/first-position-lsa-dollar-revenue.md` | `wiki/search/metrics/core/first-position-lsa-dollar-revenue.md` | log-based core/other classification |
| metric | `First Positino Non-Shop Ad Show PV` | `wiki/search/metrics/other/first-positino-non-shop-ad-show-pv.md` | `wiki/search/metrics/core/first-position-non-shop-ad-show-pv.md` | log-based core/other classification |
| metric | `First Positino Non-Shop Ad Show PV Inner Flow` | `wiki/search/metrics/core/first-positino-non-shop-ad-show-pv-inner-flow.md` | `wiki/search/metrics/other/first-position-non-shop-ad-show-pv-inner-flow.md` | log-based core/other classification |
| metric | `First Positino Non-Shop Ad Show PV Outer Flow` | `wiki/search/metrics/other/first-positino-non-shop-ad-show-pv-outer-flow.md` | `wiki/search/metrics/other/first-position-non-shop-ad-show-pv-outer-flow.md` | log-based core/other classification |
| metric | `First Position Non-Shop Dollar Revenue` | `wiki/search/metrics/core/first-position-non-shop-dollar-revenue.md` | `wiki/search/metrics/other/first-position-non-shop-dollar-revenue.md` | log-based core/other classification |
| metric | `First Position Non-Shop PVR Inner Flow` | `wiki/search/metrics/core/first-position-non-shop-pvr-inner-flow.md` | `wiki/search/metrics/other/first-position-non-shop-pvr-inner-flow.md` | log-based core/other classification |
| metric | `First Position Non-Shop Revenue Penetration` | `wiki/search/metrics/core/first-position-non-shop-revenue-penetration.md` | `wiki/search/metrics/other/first-position-non-shop-revenue-penetration.md` | log-based core/other classification |
| metric | `First Position Outer Flow PVR(without Promote)` | `wiki/search/metrics/other/first-position-outer-flow-pvr-without-promote.md` | `wiki/search/metrics/core/first-position-outer-flow-pvr-without-promote.md` | log-based core/other classification |
| metric | `首位Penetration` | `wiki/search/metrics/core/first-positionpenetration.md` | `wiki/search/metrics/other/first-position-penetration.md` | log-based core/other classification |
| metric | `首位Penetration(去除promote)` | `wiki/search/metrics/core/first-positionpenetration-exclude-promote.md` | `wiki/search/metrics/other/first-position-penetration-exclude-promote.md` | log-based core/other classification |
| metric | `First Position PSA Dollar Revenue` | `wiki/search/metrics/other/first-position-psa-dollar-revenue.md` | `wiki/search/metrics/core/first-position-psa-dollar-revenue.md` | log-based core/other classification |
| metric | `首位PVR(去除promote)` | `wiki/search/metrics/core/first-positionpvr-exclude-promote.md` | `wiki/search/metrics/core/first-position-pvr-exclude-promote.md` | log-based core/other classification |
| metric | `首位PVR(去除Pseduo & Pac )` | `wiki/search/metrics/core/first-positionpvr-exclude-pseudo-pac.md` | `wiki/search/metrics/core/first-position-pvr-exclude-pseduo-and-pac.md` | log-based core/other classification |
| metric | `First Position PVR (Excluding Pseudo Ads) Inner Flow` | `wiki/search/metrics/core/first-position-pvr-excluding-pseudo-ads-inner-flow.md` | `wiki/search/metrics/other/first-position-pvr-excluding-pseudo-ads-inner-flow.md` | log-based core/other classification |
| metric | `First Position PVR Inner Flow` | `wiki/search/metrics/core/first-position-pvr-inner-flow.md` | `wiki/search/metrics/other/first-position-pvr-inner-flow.md` | log-based core/other classification |
| metric | `First Position PVR Outer Flow` | `wiki/search/metrics/core/first-position-pvr-outer-flow.md` | `wiki/search/metrics/other/first-position-pvr-outer-flow.md` | log-based core/other classification |
| metric | `首位PVR(不含品牌)` | `wiki/search/metrics/other/first-positionpvr-exclude-brand.md` | `wiki/search/metrics/other/first-position-pvr-u4e0d-u542b-u54c1-u724c.md` | log-based core/other classification |
| metric | `首位PVR(不含品牌不含promote)` | `wiki/search/metrics/other/first-positionpvr-exclude-brand-exclude-promote.md` | `wiki/search/metrics/other/first-position-pvr-u4e0d-u542b-u54c1-u724c-u4e0d-u542b-promote.md` | log-based core/other classification |
| metric | `First Position Revenue Penetration` | `wiki/search/metrics/core/first-position-revenue-penetration.md` | `wiki/search/metrics/other/first-position-revenue-penetration.md` | log-based core/other classification |
| metric | `First Position Shop Ads CPM1` | `wiki/search/metrics/other/first-position-shop-ads-cpm1.md` | `wiki/search/metrics/core/first-position-shop-ads-cpm1.md` | log-based core/other classification |
| metric | `First Position Shop Ads CPM1 Inner Flow` | `wiki/search/metrics/core/first-position-shop-ads-cpm1-inner-flow.md` | `wiki/search/metrics/other/first-position-shop-ads-cpm1-inner-flow.md` | log-based core/other classification |
| metric | `First Position Shop Ads CTR` | `wiki/search/metrics/other/first-position-shop-ads-ctr.md` | `wiki/search/metrics/core/first-position-shop-ads-ctr.md` | log-based core/other classification |
| metric | `First Position Shop Ads CVR` | `wiki/search/metrics/other/first-position-shop-ads-cvr.md` | `wiki/search/metrics/core/first-position-shop-ads-cvr.md` | log-based core/other classification |
| metric | `First Position Shop Ads Revenue Penetration` | `wiki/search/metrics/core/first-position-shop-ads-revenue-penetration.md` | `wiki/search/metrics/other/first-position-shop-ads-revenue-penetration.md` | log-based core/other classification |
| metric | `First Position Shop Ads Show` | `wiki/search/metrics/other/first-position-shop-ads-show.md` | `wiki/search/metrics/core/first-position-shop-ads-show.md` | log-based core/other classification |
| metric | `First Position Shop Ads Show(Excluding Pseudo Ads)` | `wiki/search/metrics/other/first-position-shop-ads-show-excluding-pseudo-ads.md` | `wiki/search/metrics/core/first-position-shop-ads-show-excluding-pseudo-ads.md` | log-based core/other classification |
| metric | `First Position Shop Ads Show PV` | `wiki/search/metrics/other/first-position-shop-ads-show-pv.md` | `wiki/search/metrics/core/first-position-shop-ads-show-pv.md` | log-based core/other classification |
| metric | `First Position VSA Dollar Revenue` | `wiki/search/metrics/other/first-position-vsa-dollar-revenue.md` | `wiki/search/metrics/core/first-position-vsa-dollar-revenue.md` | log-based core/other classification |
| metric | `format_12_agg_pos_0_pac_ads_show_cnt_without_pseudo_ads` | `wiki/search/metrics/other/format-12-agg-pos-0-pac-ads-show-cnt-without-pseudo-ads.md` | `wiki/search/metrics/core/format-12-agg-pos-0-pac-ads-show-cnt-without-pseudo-ads.md` | log-based core/other classification |
| metric | `format_13_agg_pos_0_pac_ads_show_cnt_without_pseudo_ads` | `wiki/search/metrics/other/format-13-agg-pos-0-pac-ads-show-cnt-without-pseudo-ads.md` | `wiki/search/metrics/core/format-13-agg-pos-0-pac-ads-show-cnt-without-pseudo-ads.md` | log-based core/other classification |
| metric | `format_5_agg_pos_0_pac_ads_show_cnt_without_pseudo_ads` | `wiki/search/metrics/other/format-5-agg-pos-0-pac-ads-show-cnt-without-pseudo-ads.md` | `wiki/search/metrics/core/format-5-agg-pos-0-pac-ads-show-cnt-without-pseudo-ads.md` | log-based core/other classification |
| metric | `g_pos_0_ad_show_pv_without_promote` | `wiki/search/metrics/other/g-pos-0-ad-show-pv-without-promote.md` | `wiki/search/metrics/core/g-pos-0-ad-show-pv-without-promote.md` | log-based core/other classification |
| metric | `g_pos_0_ad_show_pv_without_pseudo_ads` | `wiki/search/metrics/other/g-pos-0-ad-show-pv-without-pseudo-ads.md` | `wiki/search/metrics/core/g-pos-0-ad-show-pv-without-pseudo-ads.md` | log-based core/other classification |
| metric | `g_pos_0_ad_show_valid_pv_without_pseudo_ads` | `wiki/search/metrics/other/g-pos-0-ad-show-valid-pv-without-pseudo-ads.md` | `wiki/search/metrics/core/g-pos-0-ad-show-valid-pv-without-pseudo-ads.md` | log-based core/other classification |
| metric | `g_pos_0_dollar_cost_without_promote` | `wiki/search/metrics/other/g-pos-0-dollar-cost-without-promote.md` | `wiki/search/metrics/core/g-pos-0-dollar-cost-without-promote.md` | log-based core/other classification |
| metric | `g_pos_0_inner_ad_show_valid_pv` | `wiki/search/metrics/core/g-pos-0-inner-ad-show-valid-pv.md` | `wiki/search/metrics/other/g-pos-0-inner-ad-show-valid-pv.md` | log-based core/other classification |
| metric | `g_pos_0_inner_ad_show_valid_pv_without_promote` | `wiki/search/metrics/core/g-pos-0-inner-ad-show-valid-pv-without-promote.md` | `wiki/search/metrics/other/g-pos-0-inner-ad-show-valid-pv-without-promote.md` | log-based core/other classification |
| metric | `g_pos_0_inner_ad_show_valid_pv_without_pseudo_ads` | `wiki/search/metrics/core/g-pos-0-inner-ad-show-valid-pv-without-pseudo-ads.md` | `wiki/search/metrics/other/g-pos-0-inner-ad-show-valid-pv-without-pseudo-ads.md` | log-based core/other classification |
| metric | `g_pos_0_outer_shop_ads_show_valid_pv` | `wiki/search/metrics/other/g-pos-0-outer-shop-ads-show-valid-pv.md` | `wiki/search/metrics/core/g-pos-0-outer-shop-ads-show-valid-pv.md` | log-based core/other classification |
| metric | `g_pos_0_outer_shop_ads_show_valid_pv_without_pseudo_ads` | `wiki/search/metrics/other/g-pos-0-outer-shop-ads-show-valid-pv-without-pseudo-ads.md` | `wiki/search/metrics/core/g-pos-0-outer-shop-ads-show-valid-pv-without-pseudo-ads.md` | log-based core/other classification |
| metric | `g_pos_0_pseudo_ads_show_count_no_lift1` | `wiki/search/metrics/core/g-pos-0-pseudo-ads-show-count-no-lift1.md` | `wiki/search/metrics/other/g-pos-0-pseudo-ads-show-count-no-lift1.md` | log-based core/other classification |
| metric | `g_pos_0_shop_ads_show_valid_pv_without_pseudo_ads` | `wiki/search/metrics/other/g-pos-0-shop-ads-show-valid-pv-without-pseudo-ads.md` | `wiki/search/metrics/core/g-pos-0-shop-ads-show-valid-pv-without-pseudo-ads.md` | log-based core/other classification |
| metric | `g_pos_0_to_3_ad_show_pv_without_pseudo_ads` | `wiki/search/metrics/other/g-pos-0-to-3-ad-show-pv-without-pseudo-ads.md` | `wiki/search/metrics/core/g-pos-0-to-3-ad-show-pv-without-pseudo-ads.md` | log-based core/other classification |
| metric | `g_pos_0_to_3_ad_show_valid_pv_without_pseudo_ads` | `wiki/search/metrics/other/g-pos-0-to-3-ad-show-valid-pv-without-pseudo-ads.md` | `wiki/search/metrics/core/g-pos-0-to-3-ad-show-valid-pv-without-pseudo-ads.md` | log-based core/other classification |
| metric | `g_pos_0_to_3_dollar_cost` | `wiki/search/metrics/other/g-pos-0-to-3-dollar-cost.md` | `wiki/search/metrics/core/g-pos-0-to-3-dollar-cost.md` | log-based core/other classification |
| metric | `g_pos_0_to_3_inner_shop_ads_show_valid_pv` | `wiki/search/metrics/core/g-pos-0-to-3-inner-shop-ads-show-valid-pv.md` | `wiki/search/metrics/other/g-pos-0-to-3-inner-shop-ads-show-valid-pv.md` | log-based core/other classification |
| metric | `g_pos_0_to_3_pseudo_ads_show_count_no_lift1` | `wiki/search/metrics/core/g-pos-0-to-3-pseudo-ads-show-count-no-lift1.md` | `wiki/search/metrics/other/g-pos-0-to-3-pseudo-ads-show-count-no-lift1.md` | log-based core/other classification |
| metric | `g_pos_0_to_3_shop_psa_bpm_dollar_grant_cost` | `wiki/search/metrics/other/g-pos-0-to-3-shop-psa-bpm-dollar-grant-cost.md` | `wiki/search/metrics/core/g-pos-0-to-3-shop-psa-bpm-dollar-grant-cost.md` | log-based core/other classification |
| metric | `g_pos_0_to_5_ad_send_count` | `wiki/search/metrics/core/g-pos-0-to-5-ad-send-count.md` | `wiki/search/metrics/other/g-pos-0-to-5-ad-send-count.md` | log-based core/other classification |
| metric | `g_pos_0_to_5_ad_show_pv_without_pseudo_ads` | `wiki/search/metrics/other/g-pos-0-to-5-ad-show-pv-without-pseudo-ads.md` | `wiki/search/metrics/core/g-pos-0-to-5-ad-show-pv-without-pseudo-ads.md` | log-based core/other classification |
| metric | `g_pos_0_to_5_inner_shop_ads_show_valid_pv_without_pseudo_ads` | `wiki/search/metrics/core/g-pos-0-to-5-inner-shop-ads-show-valid-pv-without-pseudo-ads.md` | `wiki/search/metrics/other/g-pos-0-to-5-inner-shop-ads-show-valid-pv-without-pseudo-ads.md` | log-based core/other classification |
| metric | `g_pos_0_to_5_pseudo_ads_show_count_no_lift1` | `wiki/search/metrics/core/g-pos-0-to-5-pseudo-ads-show-count-no-lift1.md` | `wiki/search/metrics/other/g-pos-0-to-5-pseudo-ads-show-count-no-lift1.md` | log-based core/other classification |
| metric | `g_pos_0_to_5_shop_ads_show_count` | `wiki/search/metrics/other/g-pos-0-to-5-shop-ads-show-count.md` | `wiki/search/metrics/core/g-pos-0-to-5-shop-ads-show-count.md` | log-based core/other classification |
| metric | `g_pos_0_to_5_shop_ads_show_valid_pv_without_pseudo_ads` | `wiki/search/metrics/other/g-pos-0-to-5-shop-ads-show-valid-pv-without-pseudo-ads.md` | `wiki/search/metrics/core/g-pos-0-to-5-shop-ads-show-valid-pv-without-pseudo-ads.md` | log-based core/other classification |
| metric | `g_pos_0_to_5_shop_soft_ads_show_count` | `wiki/search/metrics/other/g-pos-0-to-5-shop-soft-ads-show-count.md` | `wiki/search/metrics/core/g-pos-0-to-5-shop-soft-ads-show-count.md` | log-based core/other classification |
| metric | `g_pos_1_dollar_cost` | `wiki/search/metrics/other/g-pos-1-dollar-cost.md` | `wiki/search/metrics/core/g-pos-1-dollar-cost.md` | log-based core/other classification |
| metric | `g_pos_2_dollar_cost` | `wiki/search/metrics/other/g-pos-2-dollar-cost.md` | `wiki/search/metrics/core/g-pos-2-dollar-cost.md` | log-based core/other classification |
| metric | `g_pos_3_dollar_cost` | `wiki/search/metrics/other/g-pos-3-dollar-cost.md` | `wiki/search/metrics/core/g-pos-3-dollar-cost.md` | log-based core/other classification |
| metric | `g_pos_4_dollar_cost` | `wiki/search/metrics/other/g-pos-4-dollar-cost.md` | `wiki/search/metrics/core/g-pos-4-dollar-cost.md` | log-based core/other classification |
| metric | `g_pos_5_dollar_cost` | `wiki/search/metrics/other/g-pos-5-dollar-cost.md` | `wiki/search/metrics/core/g-pos-5-dollar-cost.md` | log-based core/other classification |
| metric | `goods_collect_ad_show_cnt_without_pseudo_ads` | `wiki/search/metrics/other/goods-collect-ad-show-cnt-without-pseudo-ads.md` | `wiki/search/metrics/core/goods-collect-ad-show-cnt-without-pseudo-ads.md` | log-based core/other classification |
| metric | `goods_collect_show_num` | `wiki/search/metrics/other/goods-collect-show-num.md` | `wiki/search/metrics/core/goods-collect-show-num.md` | log-based core/other classification |
| metric | `goods_collect_show_pv` | `wiki/search/metrics/other/goods-collect-show-pv.md` | `wiki/search/metrics/core/goods-collect-show-pv.md` | log-based core/other classification |
| metric | `Has Ecom Intent Adload` | `wiki/search/metrics/core/has-ecom-intent-adload.md` | `wiki/search/metrics/other/has-ecom-intent-adload.md` | log-based core/other classification |
| metric | `Has Ecom Intent Adload(Top1)` | `wiki/search/metrics/core/has-ecom-intent-adload-top1.md` | `wiki/search/metrics/other/has-ecom-intent-adload-top1.md` | log-based core/other classification |
| metric | `Has Ecom Intent Adload(Top4)` | `wiki/search/metrics/core/has-ecom-intent-adload-top4.md` | `wiki/search/metrics/other/has-ecom-intent-adload-top4.md` | log-based core/other classification |
| metric | `Inner 4+ Adload(User side)` | `wiki/search/metrics/core/inner-4-adload-user-side.md` | `wiki/search/metrics/other/inner-4-plus-adload-user-side.md` | log-based core/other classification |
| metric | `inner_bpm_dollar_credit_cost` | `wiki/search/metrics/core/inner-bpm-dollar-credit-cost.md` | `wiki/search/metrics/other/inner-bpm-dollar-credit-cost.md` | log-based core/other classification |
| metric | `inner_bpm_dollar_prepay_cost` | `wiki/search/metrics/core/inner-bpm-dollar-prepay-cost.md` | `wiki/search/metrics/other/inner-bpm-dollar-prepay-cost.md` | log-based core/other classification |
| metric | `inner_bpm_dollar_rebate_cost` | `wiki/search/metrics/core/inner-bpm-dollar-rebate-cost.md` | `wiki/search/metrics/other/inner-bpm-dollar-rebate-cost.md` | log-based core/other classification |
| metric | `Inner Flow Enter Rate` | `wiki/search/metrics/other/inner-flow-enter-rate.md` | `wiki/search/metrics/core/inner-flow-enter-rate.md` | log-based core/other classification |
| metric | `Inner Flow Req PV Rate(For恶劣影响面)` | `wiki/search/metrics/core/inner-flow-req-pv-rate-forsevere-impact.md` | `wiki/search/metrics/other/inner-flow-req-pv-rate-for-severe-impact.md` | log-based core/other classification |
| metric | `Inner Grant Cost` | `wiki/search/metrics/other/inner-grant-cost.md` | `wiki/search/metrics/core/inner-grant-cost.md` | log-based core/other classification |
| metric | `Inner IPPV` | `wiki/search/metrics/core/inner-ippv.md` | `wiki/search/metrics/other/inner-ippv.md` | log-based core/other classification |
| metric | `Inner PVR(without Promote)` | `wiki/search/metrics/other/inner-pvr-without-promote.md` | `wiki/search/metrics/core/inner-pvr-without-promote.md` | log-based core/other classification |
| metric | `Inner Result Show Count` | `wiki/search/metrics/other/inner-result-show-count.md` | `wiki/search/metrics/core/inner-result-show-count.md` | log-based core/other classification |
| metric | `Inner Top4 Adload(User side)` | `wiki/search/metrics/core/inner-top4-adload-user-side.md` | `wiki/search/metrics/other/inner-top4-adload-user-side.md` | log-based core/other classification |
| metric | `IPPV(未去重)` | `wiki/search/metrics/core/ippv-u672a-dedup.md` | `wiki/search/metrics/other/ippv-undedup.md` | log-based core/other classification |
| metric | `Lead Ads Send Count` | `wiki/search/metrics/core/lead-ads-send-count.md` | `wiki/search/metrics/other/lead-ads-send-count.md` | log-based core/other classification |
| metric | `Lead & Service CPM1(without promote)` | `wiki/search/metrics/other/lead-service-cpm1-without-promote.md` | `wiki/search/metrics/other/lead-and-service-cpm1-without-promote.md` | log-based core/other classification |
| metric | `Lead & Service PVR(without promote)` | `wiki/search/metrics/core/lead-service-pvr-without-promote.md` | `wiki/search/metrics/core/lead-and-service-pvr-without-promote.md` | log-based core/other classification |
| metric | `Lead & Services Dollar Revenue (without promote)` | `wiki/search/metrics/other/lead-services-dollar-revenue-without-promote.md` | `wiki/search/metrics/other/lead-and-services-dollar-revenue-without-promote.md` | log-based core/other classification |
| metric | `lead_services_bpm_dollar_cost_without_promote` | `wiki/search/metrics/core/lead-services-bpm-dollar-cost-without-promote.md` | `wiki/search/metrics/other/lead-services-bpm-dollar-cost-without-promote.md` | log-based core/other classification |
| metric | `lead_services_bpm_dollar_grant_cost_without_promote` | `wiki/search/metrics/core/lead-services-bpm-dollar-grant-cost-without-promote.md` | `wiki/search/metrics/other/lead-services-bpm-dollar-grant-cost-without-promote.md` | log-based core/other classification |
| metric | `lead_services_convert_count_without_promote` | `wiki/search/metrics/core/lead-services-convert-count-without-promote.md` | `wiki/search/metrics/other/lead-services-convert-count-without-promote.md` | log-based core/other classification |
| metric | `lead_services_show_without_promote` | `wiki/search/metrics/core/lead-services-show-without-promote.md` | `wiki/search/metrics/other/lead-services-show-without-promote.md` | log-based core/other classification |
| metric | `lead_unauto_bpm_dollar_cost_without_promote` | `wiki/search/metrics/core/lead-unauto-bpm-dollar-cost-without-promote.md` | `wiki/search/metrics/other/lead-unauto-bpm-dollar-cost-without-promote.md` | log-based core/other classification |
| metric | `lead_unauto_bpm_dollar_grant_cost_without_promote` | `wiki/search/metrics/core/lead-unauto-bpm-dollar-grant-cost-without-promote.md` | `wiki/search/metrics/other/lead-unauto-bpm-dollar-grant-cost-without-promote.md` | log-based core/other classification |
| metric | `lead_unauto_convert_count_without_promote` | `wiki/search/metrics/core/lead-unauto-convert-count-without-promote.md` | `wiki/search/metrics/other/lead-unauto-convert-count-without-promote.md` | log-based core/other classification |
| metric | `lead_unauto_show_valid_pv_without_promote` | `wiki/search/metrics/core/lead-unauto-show-valid-pv-without-promote.md` | `wiki/search/metrics/other/lead-unauto-show-valid-pv-without-promote.md` | log-based core/other classification |
| metric | `live_ecom_content_show_cnt` | `wiki/search/metrics/other/live-ecom-content-show-cnt.md` | `wiki/search/metrics/core/live-ecom-content-show-cnt.md` | log-based core/other classification |
| metric | `live_pac_ecom_content_show_cnt` | `wiki/search/metrics/other/live-pac-ecom-content-show-cnt.md` | `wiki/search/metrics/core/live-pac-ecom-content-show-cnt.md` | log-based core/other classification |
| metric | `live_pac_ecom_content_show_pv` | `wiki/search/metrics/other/live-pac-ecom-content-show-pv.md` | `wiki/search/metrics/core/live-pac-ecom-content-show-pv.md` | log-based core/other classification |
| metric | `live_pac_normal_loose_gmv` | `wiki/search/metrics/other/live-pac-normal-loose-gmv.md` | `wiki/search/metrics/core/live-pac-normal-loose-gmv.md` | log-based core/other classification |
| metric | `Local Service Adload` | `wiki/search/metrics/core/local-service-adload.md` | `wiki/search/metrics/other/local-service-adload.md` | log-based core/other classification |
| metric | `Local Service Adload(Top1)` | `wiki/search/metrics/core/local-service-adload-top1.md` | `wiki/search/metrics/other/local-service-adload-top1.md` | log-based core/other classification |
| metric | `Local Service Adload(Top4)` | `wiki/search/metrics/core/local-service-adload-top4.md` | `wiki/search/metrics/other/local-service-adload-top4.md` | log-based core/other classification |
| metric | `LSA Dollar Revenue` | `wiki/search/metrics/other/lsa-dollar-revenue.md` | `wiki/search/metrics/core/lsa-dollar-revenue.md` | log-based core/other classification |
| metric | `lsa_pac_ads_gmv_without_pseudo_ads` | `wiki/search/metrics/other/lsa-pac-ads-gmv-without-pseudo-ads.md` | `wiki/search/metrics/core/lsa-pac-ads-gmv-without-pseudo-ads.md` | log-based core/other classification |
| metric | `lsa_pac_ads_show_cnt_without_pseudo_ads` | `wiki/search/metrics/other/lsa-pac-ads-show-cnt-without-pseudo-ads.md` | `wiki/search/metrics/core/lsa-pac-ads-show-cnt-without-pseudo-ads.md` | log-based core/other classification |
| metric | `lsa_pac_ads_show_pv_without_pseudo_ads` | `wiki/search/metrics/other/lsa-pac-ads-show-pv-without-pseudo-ads.md` | `wiki/search/metrics/core/lsa-pac-ads-show-pv-without-pseudo-ads.md` | log-based core/other classification |
| metric | `Non-Shop Ads PVR` | `wiki/search/metrics/other/non-shop-ads-pvr.md` | `wiki/search/metrics/core/non-shop-ads-pvr.md` | log-based core/other classification |
| metric | `Non-Shop Ads Show PV` | `wiki/search/metrics/other/non-shop-ads-show-pv.md` | `wiki/search/metrics/core/non-shop-ads-show-pv.md` | log-based core/other classification |
| metric | `normal_loose_goods_sku_order_cnt` | `wiki/search/metrics/core/normal-loose-goods-sku-order-cnt.md` | `wiki/search/metrics/other/normal-loose-goods-sku-order-cnt.md` | log-based core/other classification |
| metric | `normal_loose_live_sku_order_cnt` | `wiki/search/metrics/core/normal-loose-live-sku-order-cnt.md` | `wiki/search/metrics/other/normal-loose-live-sku-order-cnt.md` | log-based core/other classification |
| metric | `normal_loose_order_line_cnt` | `wiki/search/metrics/core/normal-loose-order-line-cnt.md` | `wiki/search/metrics/other/normal-loose-order-line-cnt.md` | log-based core/other classification |
| metric | `normal_loose_sku_order_cnt` | `wiki/search/metrics/core/normal-loose-sku-order-cnt.md` | `wiki/search/metrics/other/normal-loose-sku-order-cnt.md` | log-based core/other classification |
| metric | `normal_loose_video_sku_order_cnt` | `wiki/search/metrics/core/normal-loose-video-sku-order-cnt.md` | `wiki/search/metrics/other/normal-loose-video-sku-order-cnt.md` | log-based core/other classification |
| metric | `OLE Carousel 10+Position Adload` | `wiki/search/metrics/other/ole-carousel-10-position-adload.md` | `wiki/search/metrics/other/ole-carousel-10-plus-position-adload.md` | log-based core/other classification |
| metric | `OLE Carousel 10+Position CPM1` | `wiki/search/metrics/other/ole-carousel-10-position-cpm1.md` | `wiki/search/metrics/other/ole-carousel-10-plus-position-cpm1.md` | log-based core/other classification |
| metric | `OLE Carousel 10+Position PVR` | `wiki/search/metrics/other/ole-carousel-10-position-pvr.md` | `wiki/search/metrics/other/ole-carousel-10-plus-position-pvr.md` | log-based core/other classification |
| metric | `OLE Catalog 10+Position Adload` | `wiki/search/metrics/other/ole-catalog-10-position-adload.md` | `wiki/search/metrics/other/ole-catalog-10-plus-position-adload.md` | log-based core/other classification |
| metric | `OLE Catalog 10+Position CPM1` | `wiki/search/metrics/other/ole-catalog-10-position-cpm1.md` | `wiki/search/metrics/other/ole-catalog-10-plus-position-cpm1.md` | log-based core/other classification |
| metric | `OLE Catalog 10+Position PVR` | `wiki/search/metrics/other/ole-catalog-10-position-pvr.md` | `wiki/search/metrics/other/ole-catalog-10-plus-position-pvr.md` | log-based core/other classification |
| metric | `ole_convert_count_without_promote` | `wiki/search/metrics/core/ole-convert-count-without-promote.md` | `wiki/search/metrics/other/ole-convert-count-without-promote.md` | log-based core/other classification |
| metric | `OLE First Position Adload` | `wiki/search/metrics/core/ole-first-position-adload.md` | `wiki/search/metrics/other/ole-first-position-adload.md` | log-based core/other classification |
| metric | `OLE First Position CPM1` | `wiki/search/metrics/core/ole-first-position-cpm1.md` | `wiki/search/metrics/other/ole-first-position-cpm1.md` | log-based core/other classification |
| metric | `OLE Non Catalog 10+Position Adload` | `wiki/search/metrics/other/ole-non-catalog-10-position-adload.md` | `wiki/search/metrics/other/ole-non-catalog-10-plus-position-adload.md` | log-based core/other classification |
| metric | `OLE Non Catalog 10+Position CPM1` | `wiki/search/metrics/other/ole-non-catalog-10-position-cpm1.md` | `wiki/search/metrics/other/ole-non-catalog-10-plus-position-cpm1.md` | log-based core/other classification |
| metric | `OLE Non Catalog 10+Position PVR` | `wiki/search/metrics/other/ole-non-catalog-10-position-pvr.md` | `wiki/search/metrics/other/ole-non-catalog-10-plus-position-pvr.md` | log-based core/other classification |
| metric | `OLE Video 10+Position Adload` | `wiki/search/metrics/other/ole-video-10-position-adload.md` | `wiki/search/metrics/other/ole-video-10-plus-position-adload.md` | log-based core/other classification |
| metric | `OLE Video 10+Position CPM1` | `wiki/search/metrics/other/ole-video-10-position-cpm1.md` | `wiki/search/metrics/other/ole-video-10-plus-position-cpm1.md` | log-based core/other classification |
| metric | `OLE Video 10+Position PVR` | `wiki/search/metrics/other/ole-video-10-position-pvr.md` | `wiki/search/metrics/other/ole-video-10-plus-position-pvr.md` | log-based core/other classification |
| metric | `Others Auto Dollar Cost Pen%` | `wiki/search/metrics/other/others-auto-dollar-cost-pen.md` | `wiki/search/metrics/other/others-auto-dollar-cost-pen-pct.md` | log-based core/other classification |
| metric | `Others Travel Dollar Cost Pen%` | `wiki/search/metrics/other/others-travel-dollar-cost-pen.md` | `wiki/search/metrics/other/others-travel-dollar-cost-pen-pct.md` | log-based core/other classification |
| metric | `Out Flow PVR` | `wiki/search/metrics/other/out-flow-pvr.md` | `wiki/search/metrics/core/out-flow-pvr.md` | log-based core/other classification |
| metric | `Out Flow PVR(without Promote)` | `wiki/search/metrics/other/out-flow-pvr-without-promote.md` | `wiki/search/metrics/core/out-flow-pvr-without-promote.md` | log-based core/other classification |
| metric | `Outer IPPV` | `wiki/search/metrics/core/outer-ippv.md` | `wiki/search/metrics/other/outer-ippv.md` | log-based core/other classification |
| metric | `PAC Ad PVR` | `wiki/search/metrics/other/pac-ad-pvr.md` | `wiki/search/metrics/core/pac-ad-pvr.md` | log-based core/other classification |
| metric | `pac_ads_gmv_without_pseudo_ads` | `wiki/search/metrics/other/pac-ads-gmv-without-pseudo-ads.md` | `wiki/search/metrics/core/pac-ads-gmv-without-pseudo-ads.md` | log-based core/other classification |
| metric | `PAC Doc PVR` | `wiki/search/metrics/other/pac-doc-pvr.md` | `wiki/search/metrics/core/pac-doc-pvr.md` | log-based core/other classification |
| metric | `pos_0_to_5_ecom_content_show_cnt` | `wiki/search/metrics/other/pos-0-to-5-ecom-content-show-cnt.md` | `wiki/search/metrics/core/pos-0-to-5-ecom-content-show-cnt.md` | log-based core/other classification |
| metric | `第2位CPM1` | `wiki/search/metrics/core/position-2-positioncpm1.md` | `wiki/search/metrics/other/position-2-cpm1.md` | log-based core/other classification |
| metric | `第2位CPM1(去除promote)` | `wiki/search/metrics/other/position-2-positioncpm1-exclude-promote.md` | `wiki/search/metrics/other/position-2-cpm1-exclude-promote.md` | log-based core/other classification |
| metric | `第2位Penetration` | `wiki/search/metrics/other/position-2-positionpenetration.md` | `wiki/search/metrics/other/position-2-penetration.md` | log-based core/other classification |
| metric | `第2位Penetration(去除promote)` | `wiki/search/metrics/other/position-2-positionpenetration-exclude-promote.md` | `wiki/search/metrics/other/position-2-penetration-exclude-promote.md` | log-based core/other classification |
| metric | `第2位PVR` | `wiki/search/metrics/other/position-2-positionpvr.md` | `wiki/search/metrics/other/position-2-pvr.md` | log-based core/other classification |
| metric | `第2位PVR(去除promote)` | `wiki/search/metrics/other/position-2-positionpvr-exclude-promote.md` | `wiki/search/metrics/other/position-2-pvr-exclude-promote.md` | log-based core/other classification |
| metric | `第3位CPM1` | `wiki/search/metrics/core/position-3-positioncpm1.md` | `wiki/search/metrics/other/position-3-cpm1.md` | log-based core/other classification |
| metric | `第3位CPM1(去除promote)` | `wiki/search/metrics/other/position-3-positioncpm1-exclude-promote.md` | `wiki/search/metrics/other/position-3-cpm1-exclude-promote.md` | log-based core/other classification |
| metric | `第3位Penetration` | `wiki/search/metrics/other/position-3-positionpenetration.md` | `wiki/search/metrics/other/position-3-penetration.md` | log-based core/other classification |
| metric | `第3位Penetration(去除promote)` | `wiki/search/metrics/other/position-3-positionpenetration-exclude-promote.md` | `wiki/search/metrics/other/position-3-penetration-exclude-promote.md` | log-based core/other classification |
| metric | `第3位PVR` | `wiki/search/metrics/other/position-3-positionpvr.md` | `wiki/search/metrics/other/position-3-pvr.md` | log-based core/other classification |
| metric | `第3位PVR(去除promote)` | `wiki/search/metrics/other/position-3-positionpvr-exclude-promote.md` | `wiki/search/metrics/other/position-3-pvr-exclude-promote.md` | log-based core/other classification |
| metric | `第4位CPM1` | `wiki/search/metrics/core/position-4-positioncpm1.md` | `wiki/search/metrics/other/position-4-cpm1.md` | log-based core/other classification |
| metric | `第4位CPM1(去除promote)` | `wiki/search/metrics/other/position-4-positioncpm1-exclude-promote.md` | `wiki/search/metrics/other/position-4-cpm1-exclude-promote.md` | log-based core/other classification |
| metric | `第4位Penetration` | `wiki/search/metrics/other/position-4-positionpenetration.md` | `wiki/search/metrics/other/position-4-penetration.md` | log-based core/other classification |
| metric | `第4位Penetration(去除promote)` | `wiki/search/metrics/other/position-4-positionpenetration-exclude-promote.md` | `wiki/search/metrics/other/position-4-penetration-exclude-promote.md` | log-based core/other classification |
| metric | `第4位PVR` | `wiki/search/metrics/other/position-4-positionpvr.md` | `wiki/search/metrics/other/position-4-pvr.md` | log-based core/other classification |
| metric | `第4位PVR(去除promote)` | `wiki/search/metrics/other/position-4-positionpvr-exclude-promote.md` | `wiki/search/metrics/other/position-4-pvr-exclude-promote.md` | log-based core/other classification |
| metric | `product_card_pac_ecom_content_show_cnt` | `wiki/search/metrics/other/product-card-pac-ecom-content-show-cnt.md` | `wiki/search/metrics/core/product-card-pac-ecom-content-show-cnt.md` | log-based core/other classification |
| metric | `product_card_pac_ecom_content_show_pv` | `wiki/search/metrics/other/product-card-pac-ecom-content-show-pv.md` | `wiki/search/metrics/core/product-card-pac-ecom-content-show-pv.md` | log-based core/other classification |
| metric | `product_card_pac_normal_loose_gmv` | `wiki/search/metrics/other/product-card-pac-normal-loose-gmv.md` | `wiki/search/metrics/core/product-card-pac-normal-loose-gmv.md` | log-based core/other classification |
| metric | `promote_send_count` | `wiki/search/metrics/core/promote-send-count.md` | `wiki/search/metrics/other/promote-send-count.md` | log-based core/other classification |
| metric | `PSA Dollar Revenue` | `wiki/search/metrics/other/psa-dollar-revenue.md` | `wiki/search/metrics/core/psa-dollar-revenue.md` | log-based core/other classification |
| metric | `psa_pac_ads_gmv_without_pseudo_ads` | `wiki/search/metrics/other/psa-pac-ads-gmv-without-pseudo-ads.md` | `wiki/search/metrics/core/psa-pac-ads-gmv-without-pseudo-ads.md` | log-based core/other classification |
| metric | `psa_pac_ads_show_cnt_without_pseudo_ads` | `wiki/search/metrics/other/psa-pac-ads-show-cnt-without-pseudo-ads.md` | `wiki/search/metrics/core/psa-pac-ads-show-cnt-without-pseudo-ads.md` | log-based core/other classification |
| metric | `psa_pac_ads_show_pv_without_pseudo_ads` | `wiki/search/metrics/other/psa-pac-ads-show-pv-without-pseudo-ads.md` | `wiki/search/metrics/core/psa-pac-ads-show-pv-without-pseudo-ads.md` | log-based core/other classification |
| metric | `PSA Send` | `wiki/search/metrics/other/psa-send.md` | `wiki/search/metrics/core/psa-send.md` | log-based core/other classification |
| metric | `Pseudo Ads Click` | `wiki/search/metrics/other/pseudo-ads-click.md` | `wiki/search/metrics/core/pseudo-ads-click.md` | log-based core/other classification |
| metric | `Pseudo Ads Conversions` | `wiki/search/metrics/other/pseudo-ads-conversions.md` | `wiki/search/metrics/core/pseudo-ads-conversions.md` | log-based core/other classification |
| metric | `Pseudo Ads Dollar Revenue` | `wiki/search/metrics/other/pseudo-ads-dollar-revenue.md` | `wiki/search/metrics/core/pseudo-ads-dollar-revenue.md` | log-based core/other classification |
| metric | `Pseudo Ads Show` | `wiki/search/metrics/other/pseudo-ads-show.md` | `wiki/search/metrics/core/pseudo-ads-show.md` | log-based core/other classification |
| metric | `PVR(Excluding Pseduo Ads & PAC Ads)` | `wiki/search/metrics/core/pvr-excluding-pseduo-ads-pac-ads.md` | `wiki/search/metrics/core/pvr-excluding-pseduo-ads-and-pac-ads.md` | log-based core/other classification |
| metric | `rit` | `wiki/search/metrics/core/rit.md` | `wiki/search/metrics/other/rit.md` | log-based core/other classification |
| metric | `ROI2 Disturbance Down Show Pen%` | `wiki/search/metrics/other/roi2-disturbance-down-show-pen.md` | `wiki/search/metrics/other/roi2-disturbance-down-show-pen-pct.md` | log-based core/other classification |
| metric | `ROI2 Disturbance Down Show PV Pen%` | `wiki/search/metrics/other/roi2-disturbance-down-show-pv-pen.md` | `wiki/search/metrics/other/roi2-disturbance-down-show-pv-pen-pct.md` | log-based core/other classification |
| metric | `ROI2 Disturbance Show Pen%` | `wiki/search/metrics/other/roi2-disturbance-show-pen.md` | `wiki/search/metrics/other/roi2-disturbance-show-pen-pct.md` | log-based core/other classification |
| metric | `ROI2 Disturbance Show PV Pen%` | `wiki/search/metrics/other/roi2-disturbance-show-pv-pen.md` | `wiki/search/metrics/other/roi2-disturbance-show-pv-pen-pct.md` | log-based core/other classification |
| metric | `ROI2 Disturbance Unchanged Show Pen%` | `wiki/search/metrics/other/roi2-disturbance-unchanged-show-pen.md` | `wiki/search/metrics/other/roi2-disturbance-unchanged-show-pen-pct.md` | log-based core/other classification |
| metric | `ROI2 Disturbance Unchanged Show PV Pen%` | `wiki/search/metrics/other/roi2-disturbance-unchanged-show-pv-pen.md` | `wiki/search/metrics/other/roi2-disturbance-unchanged-show-pv-pen-pct.md` | log-based core/other classification |
| metric | `roi2_disturbance_up_show` | `wiki/search/metrics/other/roi2-disturbance-up-show.md` | `wiki/search/metrics/core/roi2-disturbance-up-show.md` | log-based core/other classification |
| metric | `ROI2 Disturbance Up Show Pen%` | `wiki/search/metrics/core/roi2-disturbance-up-show-pen.md` | `wiki/search/metrics/core/roi2-disturbance-up-show-pen-pct.md` | log-based core/other classification |
| metric | `ROI2 Disturbance UP Show PV Pen%` | `wiki/search/metrics/other/roi2-disturbance-up-show-pv-pen.md` | `wiki/search/metrics/other/roi2-disturbance-up-show-pv-pen-pct.md` | log-based core/other classification |
| metric | `search_fyp_ecom_card_ads_dollar_revenue` | `wiki/search/metrics/other/search-fyp-ecom-card-ads-dollar-revenue.md` | `wiki/search/metrics/core/search-fyp-ecom-card-ads-dollar-revenue.md` | log-based core/other classification |
| metric | `search_fyp_ecom_card_normal_loose_gmv` | `wiki/search/metrics/other/search-fyp-ecom-card-normal-loose-gmv.md` | `wiki/search/metrics/core/search-fyp-ecom-card-normal-loose-gmv.md` | log-based core/other classification |
| metric | `search_fyp_non_cart_ads_dollar_revenue` | `wiki/search/metrics/other/search-fyp-non-cart-ads-dollar-revenue.md` | `wiki/search/metrics/core/search-fyp-non-cart-ads-dollar-revenue.md` | log-based core/other classification |
| metric | `search_fyp_non_cart_normal_loose_gmv` | `wiki/search/metrics/other/search-fyp-non-cart-normal-loose-gmv.md` | `wiki/search/metrics/core/search-fyp-non-cart-normal-loose-gmv.md` | log-based core/other classification |
| metric | `search_fyp_recom_words_ads_dollar_revenue` | `wiki/search/metrics/other/search-fyp-recom-words-ads-dollar-revenue.md` | `wiki/search/metrics/core/search-fyp-recom-words-ads-dollar-revenue.md` | log-based core/other classification |
| metric | `search_fyp_recom_words_normal_loose_gmv` | `wiki/search/metrics/other/search-fyp-recom-words-normal-loose-gmv.md` | `wiki/search/metrics/core/search-fyp-recom-words-normal-loose-gmv.md` | log-based core/other classification |
| metric | `Search Result Show Count` | `wiki/search/metrics/other/search-result-show-count.md` | `wiki/search/metrics/core/search-result-show-count.md` | log-based core/other classification |
| metric | `search_result_show_num` | `wiki/search/metrics/other/search-result-show-num.md` | `wiki/search/metrics/core/search-result-show-num.md` | log-based core/other classification |
| metric | `Second Position 2&2.2-Row PAC Ad PVR` | `wiki/search/metrics/other/second-position-2-2-2-row-pac-ad-pvr.md` | `wiki/search/metrics/other/second-position-2-and-2-2-row-pac-ad-pvr.md` | log-based core/other classification |
| metric | `Second Position 2&2.2-Row PAC Adload` | `wiki/search/metrics/other/second-position-2-2-2-row-pac-adload.md` | `wiki/search/metrics/other/second-position-2-and-2-2-row-pac-adload.md` | log-based core/other classification |
| metric | `Shop Adload(Excluding Pseudo Ads)` | `wiki/search/metrics/other/shop-adload-excluding-pseudo-ads.md` | `wiki/search/metrics/core/shop-adload-excluding-pseudo-ads.md` | log-based core/other classification |
| metric | `Shop Adload(lift1)` | `wiki/search/metrics/core/shop-adload-lift1.md` | `wiki/search/metrics/other/shop-adload-lift1.md` | log-based core/other classification |
| metric | `Shop Adload(normal ads+ lift1)` | `wiki/search/metrics/core/shop-adload-normal-ads-lift1.md` | `wiki/search/metrics/other/shop-adload-normal-ads-plus-lift1.md` | log-based core/other classification |
| metric | `Shop Adload(roi1 +normal ads+ lift1)` | `wiki/search/metrics/core/shop-adload-roi1-normal-ads-lift1.md` | `wiki/search/metrics/other/shop-adload-roi1-plus-normal-ads-plus-lift1.md` | log-based core/other classification |
| metric | `Shop Ads Click` | `wiki/search/metrics/other/shop-ads-click.md` | `wiki/search/metrics/core/shop-ads-click.md` | log-based core/other classification |
| metric | `Shop Ads Conversion` | `wiki/search/metrics/other/shop-ads-conversion.md` | `wiki/search/metrics/core/shop-ads-conversion.md` | log-based core/other classification |
| metric | `Shop Ads CTR` | `wiki/search/metrics/other/shop-ads-ctr.md` | `wiki/search/metrics/core/shop-ads-ctr.md` | log-based core/other classification |
| metric | `Shop Ads Revenue Penetration` | `wiki/search/metrics/other/shop-ads-revenue-penetration.md` | `wiki/search/metrics/core/shop-ads-revenue-penetration.md` | log-based core/other classification |
| metric | `Shop Ads Send` | `wiki/search/metrics/other/shop-ads-send.md` | `wiki/search/metrics/core/shop-ads-send.md` | log-based core/other classification |
| metric | `shop_ads_show_count` | `wiki/search/metrics/other/shop-ads-show-count.md` | `wiki/search/metrics/core/shop-ads-show-count.md` | log-based core/other classification |
| metric | `Shop Ads Show(Exclude Pseudo)` | `wiki/search/metrics/core/shop-ads-show-exclude-pseudo.md` | `wiki/search/metrics/other/shop-ads-show-exclude-pseudo.md` | log-based core/other classification |
| metric | `Shop Ads SSR` | `wiki/search/metrics/other/shop-ads-ssr.md` | `wiki/search/metrics/core/shop-ads-ssr.md` | log-based core/other classification |
| metric | `shop_card_ads_dollar_grant_cost` | `wiki/search/metrics/other/shop-card-ads-dollar-grant-cost.md` | `wiki/search/metrics/core/shop-card-ads-dollar-grant-cost.md` | log-based core/other classification |
| ... | ... | ... | ... | 另有 92 条移动，详见生成摘要 JSON。 |
