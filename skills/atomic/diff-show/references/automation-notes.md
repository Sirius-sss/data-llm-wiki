# Automation Notes

This reference records possible future automation for `diff-show`. It is not an instruction to create scripts now.

当前没有直接落脚本，原因很简单：这个 skill 的关键分叉是“用户要对比两个文件，还是一个文件的新旧版本”，而且 artifact 类型、表名、输出目录、文件名都依赖当次上下文。现在就脚本化，最容易把版本文件转换错。

如果后续这个流程稳定下来，优先考虑补下面两类脚本：

- `prepare_online_artifacts.*`：按比较模式、语言和 topic，把 before/after 内容写入 `search_diff_show` 工作区的 `code/<language>/<topic>/`。
- `verify_file_pair.*`：检查两个输入文件是否同时存在、是否为文本、内容是否不同，并输出 `git diff --no-index`。
- `create_online_diff_mr.*`：在 `search_diff_show` 工作区中创建 per-run base/review branch、提交 `code/` artifact、push，并创建 Draft MR。

Do not create automation case files here. If a future run changes the generic workflow, update `memory/generic-case.md` instead.
