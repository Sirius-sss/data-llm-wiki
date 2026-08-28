# Legacy Tracking-Sheet Mode

Use this mode only when the user explicitly requests the legacy development-test tracking format or target.

## Target

```text
https://bytedance.larkoffice.com/wiki/S39kwSX9JiD9qTkyYPCcoJNYnOe?sheet=3d0931
```

If the user explicitly supplies a different legacy target or row, use that target. Do not infer a target from the ambient browser.

## Evidence And Fields

Read the workbook headers and nearby rows before drafting. The legacy template normally uses:

| Column | Header | Fill rule |
| - | - | - |
| A | 方向 | Short business direction. |
| B | Agent | Agent name, usually `codex` when supported by evidence. |
| C | 开发DE | Known development owner; otherwise blank. |
| D | prd | Requirement or PRD title/link. |
| E | PRD澄清后的文档 | Accepted checklist title/link. |
| F | 方案文档 | Accepted Tech Design title/link. |
| G | 对话次数（开始-checklist;checklist-techdesign） | Two labeled lines: `开始-checklist：<n>` and `checklist-techdesign：<n>`. |
| H | 实际交付内容 | One concise sentence describing delivered artifacts. |
| I | 需求状态 | Existing table vocabulary, normally `完成` or `进行中`. |
| J | 代码可用度 | Existing row style, or blank when unsupported. |
| K | 问题 | Concise numbered items, one per line. |
| L | 优化(TODO) | Concise numbered items, one per line. |

Count only dialogue rounds that materially changed an accepted checklist or Tech Design, resolved a blocking decision, or supplied required evidence/authorization. Do not count status checks, satisfaction messages, or unrelated detours.

## Review, Write, Verify

1. Inspect workbook info and nearby rows before choosing the target row.
2. Show the exact target URL, sheet, row number, cell values, and any dialogue-count assumptions.
3. Stop and wait for explicit user approval. Do not write in the draft turn.
4. After approval, write only the confirmed cells and preserve unrelated content.
5. Read the row back and verify the key values match the approved draft.

Do not modify `wiki/`, `WIKI-LOG.md`, or `AGENTS.md` from this mode.
