# Automation Notes

This reference records possible future automation for `diff-show`. It is not an instruction to create scripts now.

当前没有直接落脚本，原因很简单：这个 skill 的关键分叉是“用户是否明确要求 review”，而且 artifact 类型、版本号、输出目录、文件名都依赖当次上下文。现在就脚本化，最容易把版本文件转换错。

如果后续这个流程稳定下来，优先考虑补下面两类脚本：

- `prepare_diff_anchor.*`：按 file1 / file2 和输出目录创建 `diff_<file1-name>_<file2-name>`，内容等于 file1。
- `verify_file_pair.*`：检查两个输入文件是否同时存在、是否为文本、内容是否不同。
- `stage_native_review.*`：创建只包含 diff anchor 的 baseline commit，然后用 Codex 可见编辑方式把 anchor 从 file1 内容改成 file2 内容。

Do not create automation case files here. If a future run changes the generic workflow, update `memory/generic-case.md` instead.
