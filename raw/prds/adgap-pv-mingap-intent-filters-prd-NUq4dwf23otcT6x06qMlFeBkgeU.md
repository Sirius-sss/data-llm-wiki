---
source_url: "https://bytedance.sg.larkoffice.com/docx/NUq4dwf23otcT6x06qMlFeBkgeU"
source_platform: "lark-doc"
source_type: "prd"
document_id: "NUq4dwf23otcT6x06qMlFeBkgeU"
revision_id: 130
imported_at: "2026-07-16 15:29:50 +0800"
import_reason: "User requested re-read and re-import into raw/prds; revalidated against latest Lark doc revision 130 with no content change."
---

<title>adgap看板上新增pv粒度指标，支持是否电商意图和是否生服意图的维度筛选</title>

# Background | 需求背景

## 基础信息

- **相关方**：

  - PM: @杨曼捷 @郭志鹏
  - DS: 不涉及
  - RD: 不涉及
- **需求优先级**：P0
- **数据使用方式及频率**：

  - 看板：adgap离线看板
  - 频率：日常分析高频使用，策略优化依赖该数据
- **预期交付时间**：7月
- **若无法预期交付，会导致的看数影响是**：

  - 无法按pv粒度分析广告间隔分布，影响用户体验优化和广告策略制定
  - 无法区分电商意图和生服意图的pv分布差异，难以做针对性优化

## 项目介绍【Required】

- adgap离线看板是分析广告间隔（ad gap）的核心看板，日常策略优化和用户体验监测高度依赖。
- 目前看板缺少pv粒度的mingap分布指标，无法从pv视角分析广告间隔分布情况。
- 同时缺少电商意图和生服意图的维度筛选，无法区分不同意图用户的gap分布差异，难以做针对性的策略优化。

## 预期收益

- 支持从pv粒度分析广告间隔分布，更精准地评估用户体验
- 支持按电商意图和生服意图筛选，区分不同意图用户的gap分布差异
- 为广告间隔策略优化提供数据支撑，平衡用户体验和商业收入

# Request Detail | 需求详情

## 前置依赖

无。

## 交付细节

在 adgap 离线看板中新增 pv 粒度的 mingap 分布指标，并支持是否电商意图、是否生服意图两个维度筛选。

## 数据口径

- **目标看板**：adgap离线看板
- **看板链接**：https://ttads-datahub-lark.tiktok-row.net/native/portal/19?id=2419

# Dimensions | 维度【Required】

| Type | Name                               | Description | Data Source                             | 计算逻辑                              |
| ---- | ---------------------------------- | ----------- | --------------------------------------- | --------------------------------- |
| 新增   | p_date                             | 日期（天粒度）     | ad_dwd.dwd_overseas_search_stats_hourly | 日期字段                              |
| 新增   | country_code                       | 国家/地区       | ad_dwd.dwd_overseas_search_stats_hourly | 国家代码                              |
| 新增   | app_code                           | 区分tiktok和小端 |                                         |                                   |
| 新增   | Search Channel/ Search Tag         | 内外流         | ad_dwd.dwd_overseas_search_stats_hourly | 综搜内流/综搜外流（通过rit计算）                |
| 新增   | is_ecom_intent                     | 是否电商意图      | ad_dim.dim_search_session_info_di_utc0  | 是/否（参考现有电商意图口径）                   |
| 新增   | is_local_service_poi_strong_intent | 是否生服意图      | ad_dim.dim_search_session_info_di_utc0  | 是/否（参考现有生服意图口径）                   |
| 新增   | pv_min_gap                         | PV最小gap值    |                                         | 无广、首条广告、0、1、2、3、4、5、6、7、8、9、10、…… |

# Metrics | 指标【Required】

| Type | Name | Description | Data Source | Remark |
|-|-|-|-|-|
| 新增 | search_pv | PV数 | ad_dwd.dwd_overseas_search_stats_hourly | count(distinct search_id) |
