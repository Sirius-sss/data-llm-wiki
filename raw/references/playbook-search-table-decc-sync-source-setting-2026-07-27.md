# Playbook - Search 表 DECC 同步链路与源机房设置取证

- 来源：合并 `search-table-decc-sync-evidence-2026-07-27.md` 与 `search-table-decc-source-setting-evidence-2026-07-27.md`。
- 导入时间：2026-07-27。
- 合并时间：2026-07-28。
- 业务方向：search。
- 用途：给 Search 表页补 DECC / 同步信息时，统一说明取证流程、优先级和已核结果。

## 适用范围

本 playbook 只适用于已经在 wiki 表页中核到同步 / 传输 Global node、DES-HDFS outbound、cross-region node 或 replica local task 的 Search 表。当前已覆盖：

- `ad_dwa.dwa_search_traffic_metrics_di_utc0`
- `ad_dwa.dwa_search_traffic_adgap_di_utc0`
- `ad_dwa.dwa_search_traffic_ad_stats_di_utc0`
- `ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0`
- `ad_dwa.dwa_search_traffic_query_info_di_utc0`
- `ad_dim.dim_search_ad_info_df_utc0`

其余 `wiki/search/tables` 页面如果只核到主生产入口，或已搜索但未命中同步 / 传输 Global node，不应强写 DECC 结论。

## 核心规则

1. 先从目标表页或 Oceanus search 找到同步任务，例如 `des_hdfs_us_outbound_ad_dwa_dwa_search_traffic_metrics_di_utc0`。
2. 打开 / 查询同步任务的源机房设置。
3. 在每个源机房设置中读取：`机房选择`、`DES-HDFS Database`、`DES-HDFS Hive Table`、owner、Yarn 队列。
4. 通过 `dorado decc datas --endpoint-id <DES-HDFS Database> --decc-region <源区域> --target-region <目标区域>` 核 `DES-HDFS Hive Table` 对应的 data id。
5. 对 DES-HDFS outbound，表页中的 DECC 同步表名必须优先写源机房设置里的 `DES-HDFS Hive Table`。task code 注释中的 `DECC Link`、`DECC Channel Data ID`、`HIVE Table Name` 只能作为补充 code 证据。
6. 对 cross-region / remote view / replica copy 类型同步，如果 task code 和 outputs 未发现 `DECC Link`、`DECC Transfer Job ID` 或工单链接，只能写“已核但未发现”，不能构造 DES-HDFS 工单链接。
7. schema 字段新增工单和已有 DES-HDFS 同步表链接不是同一件事。字段新增仍需单独 DECC / schema 工单审批。

## 常用命令

```bash
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node local-task-id get --global-node-uid <global_node_uid>
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node get --node-id <global_node_uid>
bytedcli --json dorado task code --task-id <local_task_id> --region Singapore
bytedcli --json dorado task data-outputs --task-id <local_task_id> --region Singapore
```

DES-HDFS 源机房设置补核示例：

```bash
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node get --node-id NvjmwtsRf
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node get --node-id N7y6k0oGk
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node get --node-id N4Bv1f9mj
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node get --node-id Nx4LmB2aP

bytedcli --json dorado decc datas --endpoint-id 7008798765637370159 --region sg --decc-region US-TTP --target-region Singapore-Central
bytedcli --json dorado decc datas --endpoint-id 7224003337207841030 --region sg --decc-region EU-TTP2 --target-region Singapore-Central
bytedcli --json dorado decc datas --endpoint-id 7023588481016398085
```

## 已核结果

### `ad_dwa.dwa_search_traffic_metrics_di_utc0`

- 主 Global producer：[dwa_search_traffic_metrics_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/ch9djKZ1?project=global_1156)。
- US outbound Global node：[des_hdfs_us_outbound_ad_dwa_dwa_search_traffic_metrics_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/NvjmwtsRf?project=global_1156)，local task `304571016`。
- US 源机房设置：`DES-HDFS Database=7008798765637370159`，`DES-HDFS Hive Table=dwa_search_traffic_overall_metrics_di_utc0`，DECC data id `7569191967385534732`。
- US DECC 同步表链接：[dwa_search_traffic_overall_metrics_di_utc0 / data 7569191967385534732](https://decc.tiktok-row.net/v3/des-hdfs/data?dataId=7569191967385534732)。
- US task code 注释另有 `DECC Link=https://decc.tiktok-row.net/des_hdfs/data/7303372901829624070`、`DECC Transfer Job ID=7523062121882501382`、`HIVE Table Name=dwa_search_traffic_metrics_di_utc0`；这些只作补充 code 证据。
- EU outbound Global node：[des_hdfs_eu_outbound_ad_dwa_dwa_search_traffic_metrics_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/N7y6k0oGk?project=global_1156)，local task `304571044`。
- EU 源机房设置：`DES-HDFS Database=7224003337207841030`，`DES-HDFS Hive Table=dwa_search_traffic_overall_metrics_di_utc0`，DECC data id `7569204888463245580`。
- EU DECC 同步表链接：[dwa_search_traffic_overall_metrics_di_utc0 / data 7569204888463245580](https://decc.tiktok-row.net/v3/des-hdfs/data?dataId=7569204888463245580)。
- EU task code 注释另有 `DECC Link=https://decc.tiktok-row.net/des_hdfs/data/7303402539876385030`、`DECC Transfer Job ID=7523100383263293701`、`HIVE Table Name=dwa_search_traffic_metrics_di_utc0`；这些只作补充 code 证据。

### `ad_dwa.dwa_search_traffic_adgap_di_utc0`

- US outbound Global node：[des_hdfs_us_outbound_ad_dwa_dwa_search_traffic_adgap_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/N4Bv1f9mj?project=global_1156)，local task `304571270`。
- US 源机房设置：`DES-HDFS Database=7008798765637370159`，`DES-HDFS Hive Table=dwa_search_traffic_adgap_di_utc0`，DECC data id `7308671517221536005`。
- US DECC 同步表链接：[dwa_search_traffic_adgap_di_utc0 / data 7308671517221536005](https://decc.tiktok-row.net/v3/des-hdfs/data?dataId=7308671517221536005)。
- US task code 注释另有 `DECC Transfer Job ID=7523124233824829752`、`Channel ID=7008798765637370159`。
- EU outbound Global node：[des_hdfs_eu_outbound_ad_dwa_dwa_search_traffic_adgap_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Nx4LmB2aP?project=global_1156)，local task `304570265`。
- EU 源机房设置：`DES-HDFS Database=7224003337207841030`，`DES-HDFS Hive Table=dwa_search_traffic_adgap_di_utc0`，DECC data id `7308673720997069061`。
- EU DECC 同步表链接：[dwa_search_traffic_adgap_di_utc0 / data 7308673720997069061](https://decc.tiktok-row.net/v3/des-hdfs/data?dataId=7308673720997069061)。
- EU task code 注释另有 `DECC Transfer Job ID=7522789413428986117`、`Channel ID=7224003337207841030`。

### `ad_dwa.dwa_search_traffic_ad_stats_di_utc0`

- Cross-region Global node：[dwa_search_traffic_ad_stats_di_utc0_cross_region](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/N4dGfBi8d?project=global_1156)，local task `304618522`。
- 已读取 local task code / data outputs，outputs 写入 `ad_dwa.dwa_search_traffic_ad_stats_di_utc0` 的 SG 分区；task code 中未发现 `DECC Link`、`DECC Transfer Job ID` 或工单链接。
- Norway 相关 Global node：[dwa_search_traffic_ad_stats_di_utc0_cross_region_Norway](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Nuni63xjj?project=global_1156) 可读取 node 信息；未通过 local mapping 反查到 local task id，node code 显示为 remote view / direct transfer 相关逻辑，未发现 DECC Link。

### `ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0`

- Cross-region Global node：[dwa_search_traffic_ecom_metrics_di_utc0_cross_region](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Naeu8LtLo?project=global_1156)，local task `304585900`。
- 已读取 local task code / data outputs，outputs 写入 SG 分区；task code 中未发现 `DECC Link`、`DECC Transfer Job ID` 或工单链接。

### `ad_dwa.dwa_search_traffic_query_info_di_utc0`

- Cross-region Global node：[dwa_search_traffic_query_info_di_utc0_cross_region](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/N34noa7fQ?project=global_1156)，local task `304610044`。
- 已读取 cross-region local task code / data outputs，outputs 写入 SG 分区；task code 中未发现 `DECC Link`、`DECC Transfer Job ID` 或工单链接。
- VA replica local task `305126859` 已读到 `copy overwrite ... from primary ... to (VA)` 逻辑；这是 replica copy，不是 DES-HDFS outbound，task code 中未发现 DECC Link。

### `ad_dim.dim_search_ad_info_df_utc0`

- Cross-region Global node：[dim_search_ad_info_df_utc0_cross_region](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/N65w8G78Q?project=global_1156)。
- Oceanus Global metadata 返回 `sourceRegionInfos`：DECC Endpoint ID `7023588481016398085`，Endpoint Name `ad_dim`，DECC Data Name `dim_search_ad_info_df_utc0`，DECC Data ID `7577607094116073784`，DECC Transfer Job ID 为空。
- `dorado decc datas --endpoint-id 7023588481016398085` 返回数据列表中包含 `dim_search_ad_info_df_utc0` / `7577607094116073784`。
- Regional task code 对 EU-TTP2 local task `100091290`、US-TTP local task `103079386` 读取时返回 `AUTH_REQUIRED`，因此本次没有直接读取到 regional task code。

## 写表页时的推荐表述

- DES-HDFS outbound：写源机房设置核到的 `DES-HDFS Database`、`DES-HDFS Hive Table` 和对应 DECC data link；task code 注释链接只放补充说明。
- Cross-region / remote view / replica copy：写同步任务链接和“已读 code / outputs，未发现 DECC Link / Transfer Job ID”。
- 字段新增：另写 DECC / schema 字段新增工单；不要把同步表 data link 当成字段新增审批工单。

## Caveat

- 本 playbook 只沉淀同步 / DECC 补核摘要，不替代表 DDL、producer SQL 或完整调度 lineage。
- `DECC Transfer Job ID` 为空或 task code 未出现 DECC 注释时，只能写为已核但未发现，不能写成已存在工单。
- DES-HDFS outbound 的最终同步表名以源机房设置中的 `DES-HDFS Hive Table` 为准。
