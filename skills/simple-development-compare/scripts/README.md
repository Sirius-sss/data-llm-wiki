# Scripts

这个目录给 `simple-development-compare` 的后续自动化留位。

当前没有直接落脚本，原因很简单：这个 skill 的关键分叉是“用户是否明确要求 diff”，而且目标表、源版本、输出文件名都依赖当次上下文。现在就脚本化，最容易把原始 SQL 覆盖错。

如果后续这个流程稳定下来，优先考虑补下面两类脚本：

- `fetch_online_sql.*`：按 task / table / version 拉取现网 SQL，并写成 `raw/code/<table>_v<version>_<date>.sql`。
- `verify_saved_pair.*`：检查原始 SQL 和 `new_` SQL 是否同时存在，文件头的 source metadata 是否齐全。
