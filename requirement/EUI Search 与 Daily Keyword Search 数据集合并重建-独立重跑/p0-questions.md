# EUI Search 与 Daily Keyword Search 数据集合并重建-独立重跑 P0 Questions

## Round 1 - G1 方案确认

状态：已关闭

用户确认：
- 存量资产迭代：确认用现有 query daily 表和 TTSA Daily Query Dataset 承接，不默认新建 Hive 表或 Dataset。
- 隐私阈值：`search_uv > 1000` 对应敏感指标遮蔽用途。
- 字段口径：`search_cnt` 复用现有 `search_pv`，`search_uv` 做去重，具体去重字段以现有链路可用字段为准。
- 回溯范围：本需求先不回溯。

关闭依据：用户在后续消息中逐项确认 4 个 G1 待确认项。

## Round 2 - G2 Tech Design 输入门禁

状态：已关闭

用户补齐：
- 线上 Tech Design 文档链接：`https://bytedance.larkoffice.com/wiki/FbeuwVBRIiSzfIkI0F3cab2knec`。
- 写入授权：允许更新该线上 Tech Design。
- 正式作者：`@lizhuorui.7716`；线上文档使用作者 open_id `ou_5fd5176823da8e31ef63b16c7a38e5de`。
- reviewer/owner：若证据无法确认则写 `TBD`。
- 业务方向：`search`。

关闭依据：用户在当前消息中补齐 G2 输入；线上 Tech Design 已写入 revision `114`，本地 G2 工作文档已通过 `tech_design_check.py --require-online-link`。reviewer/owner、DECC / sourceRegionInfos、DWI / l200d 中间层和 `search_uv` 去重字段作为 G2 WARN 项进入 G3/G4 继续补证。
