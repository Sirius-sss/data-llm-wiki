# pipeline-painting

`pipeline-painting` 用来绘制数据生产血缘图，输出以 Mermaid `flowchart TD` 为主。

它聚焦一件事：把已经核实的数据资产链路画清楚。适用于独立画图，也适用于 pipeline wiki page 的 `## 血缘图` 部分。

核心约束：

- 只画真实资产，不画 CTE、临时步骤、看板或 report portal。
- 只画已核实 lineage，未核到的关系写 caveat。
- 固定 `flowchart TD`，实线 `-->`，不使用虚线。
- 已有 wiki page 的节点用 Mermaid `click` 链接；没有页面不造链接。
- 外部平台链接放图下说明，不塞入 DAG。
- 机房同步只画一个同步承载资产节点，节点写明 `3机房 + 同步任务`；不要按机房、分区或同步任务拆节点。
- 颜色只分三类：只有新增数据资产用淡蓝色，存量且本需求修改的资产用橙色，其他资产用灰色。
