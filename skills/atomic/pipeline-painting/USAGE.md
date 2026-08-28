# pipeline-painting 使用说明

## 快速调用

当用户说：

- “帮我画这条数据链路的血缘图”
- “用 Mermaid 画一下这个 pipeline”
- “把这个 dataset 的上游表链路画出来”
- “pipeline template 里的血缘图怎么画”

使用 `pipeline-painting`。

## 最小输入

- 目标资产：最下游 dataset / table。
- 已核实上游：表、view、topic、HDFS path、同步承载资产等；ETL / sync task 只作为证据或图下说明，不作为节点。
- 已核实关系：SQL direct read、producer output、dataset source、同步关系。
- 链接范围：是否有本地 wiki business，例如 `search`。

## 输出模板

输出应包含：

1. `图的边界`：本图覆盖 `<source>` 到 `<target>` 的已核实生产血缘；未核到的 transitive / 调度关系不画边。
2. `Mermaid`：使用 `flowchart TD`，只画真实资产和实线 lineage。
3. `图下说明`：主链路、旁路输入、同步承载节点、caveat。
4. `相关链接`：wiki 节点链接和外部平台链接；外部平台链接不放进 DAG。

## 注意

如果用户只是要一个独立血缘图，不要自动创建 wiki 页面；如果用户是在 pipeline ingest 中生成页面，则按 `pipeline-template.md` 的页面边界写入。
