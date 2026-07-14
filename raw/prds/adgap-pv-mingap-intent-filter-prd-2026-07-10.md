# adgap看板上新增pv粒度指标，支持是否电商意图和是否生服意图的维度筛选

- source: https://bytedance.sg.larkoffice.com/docx/NUq4dwf23otcT6x06qMlFeBkgeU
- imported_at: 2026-07-10
- imported_by: Codex
- import_reason: 用户要求将本次新需求 PRD 先导入 kdb-wiki，且原文应落到 `raw/prds/`，暂不更新 wiki

# Background | 需求背景

## 基础信息

- **相关方**：

  - PM: 杨曼捷, 郭志鹏
  - DS: 不涉及
  - RD: 不涉及
- **需求优先级**：P00
- **数据使用方式及频率**：

  - 看板：[adgap离线看板](https://ttads-datahub-lark.tiktok-row.net/native/portal/19?id=2419&sheetId=574971&dataset-query-id=699654010)
  - 频率：日常分析高频使用，策略优化依赖该数据
- **预期交付时间**：7.15
- **若无法预期交付，会导致的看数影响是**：

  - 无法按pv粒度分析广告间隔分布，影响用户体验优化和广告策略制定
  - 无法区分电商意图和生服意图的pv分布差异，难以做针对性优化

## 项目介绍【Required】

- [adgap离线看板](https://ttads-datahub-lark.tiktok-row.net/native/portal/19?id=2419&sheetId=574971&dataset-query-id=699654010) 是分析广告间隔（ad gap）的核心看板，日常策略优化和用户体验监测高度依赖。
- 目前看板缺少 pv 粒度的 mingap 分布指标，无法从 pv 视角分析广告间隔分布情况。
- 同时缺少电商意图和生服意图的维度筛选，无法区分不同意图用户的 gap 分布差异，难以做针对性的策略优化。

## 预期收益

- 支持从 pv 粒度分析广告间隔分布，更精准地评估用户体验
- 支持按电商意图和生服意图筛选，区分不同意图用户的 gap 分布差异
- 为广告间隔策略优化提供数据支撑，平衡用户体验和商业收入

# Request Detail | 需求详情

## 前置依赖

无。

## 交付细节

在 adgap 离线看板中新增 pv 粒度的 mingap 分布指标，并支持是否电商意图、是否生服意图两个维度筛选。

## 数据口径

- **目标看板**：adgap离线看板
- **看板链接**：https://ttads-datahub-lark.tiktok-row.net/native/portal/19?id=2419
- **数据集链接**：https://aeolus-sg.tiktok-row.net/aeolus/pages/dataManage/detail/1292403?appId=801258&dashboardId=517587&inline=false&isDefault=1&reportQuerySchemaKey=bac8c8b8-42f5-4765-be9d-bd69378ff54c&waitForDataReady=0

# Dimensions | 维度【Required】

| Type | Name | Description | Data Source | 计算逻辑 |
| - | - | - | - | - |
| 新增 | Is E-commerce Intent | 是否电商意图 | adgap离线看板 | 是/否，参考现有电商意图口径 |
| 新增 | Is Life Service Intent | 是否生服意图 | adgap离线看板 | 是/否，参考现有生活服务意图口径 |

# Metrics | 指标【Required】

| Type | Name | Description | Data Source | Remark |
| - | - | - | - | - |
| 新增 | PV MinGap Distribution | pv mingap 分布（pv粒度） | adgap离线看板 | pv口径：每个pv下最小的gap作为Mingap，展示不同gap值对应的pv分布 |

## PRD 中给出的关键 SQL 线索

### pv 粒度 SQL 涉及的核心表

- `origin_log.dwm_ablog_uid_vid_df_view`
- `ad_dwd.dwd_overseas_search_stats_hourly`
- `dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d`

### adgap 粒度 SQL 额外涉及的核心表

- `ad_dim.dim_search_session_info_di_utc0`

## 需求中最关键的新增点

- 在现有 adgap 数据集 / 看板上补一类 **pv 粒度** 的 mingap 分布指标
- 新增两个筛选维度：
  - `Is E-commerce Intent`
  - `Is Life Service Intent`
- PRD 已经给出较完整的 SQL 草案，可直接作为后续核对数据集字段、底表、Dorado 任务和血缘的入口材料
