# P02 Handoff - G2 Tech Design

## Status

`NEEDS_HUMAN`

## Artifact

- `开发文档-intent-pseudo-outer-pvr-codex.md`
- `p0-questions.md`

## Summary

G2 已启动并完成本地 pre-draft 证据记录。根据 `g2-tech-design` entry gate，正式 reviewer-facing Tech Design 必须写入线上 Feishu/Lark 文档；当前缺少 `online_doc_target`、`write_permission`、`author`、`reviewer_or_owner`，因此不能继续起草或写入正式 Tech Design。

## workflow_input_request

from: g2-tech-design
needed_input: online_doc_target, write_permission, author, reviewer_or_owner
reason: G2 的完成路径必须创建或更新线上 Feishu/Lark Tech Design；缺少目标文档、写入授权和署名 / review 信息时，不能起草评审正文或执行线上写入。
expected_artifact: 用户提供 Tech Design 链接或创建位置、明确授权线上写入、作者身份、reviewer/owner 身份。
blocks_drafting: true

question_payload:

| Slot | Question |
| - | - |
| online_doc_target | 请提供要更新的 Feishu/Lark Tech Design 链接，或给出要创建 Tech Design 的知识库 / 文件夹位置。 |
| write_permission | 是否明确授权我创建或更新线上 Tech Design 文档？ |
| author | Tech Design 的 Author 应写谁？ |
| reviewer_or_owner | Tech Design 的 reviewer / owner 应写谁？ |

## Key Evidence

- PRD: `NCMD TTSA DataRequest PRD- intent看板新增剔除pseudo ads的外流pvr指标`
- Sheet: `EUeBspnNqhLPyitLPYGm2F5YyDd` / `bpbE4v`
- Dataset: `Search Intent Dataset New SG`, Aeolus dataset ID `1284482`, App ID `801258`, region `sg`
- Target table: `ad_dm.dm_search_traffic_intent_metrics_di_utc0`
- Confirmed route: add / expose `outer_ad_show_valid_pv_without_pseudo_ads` and `g_pos_0_to_3_outer_ad_show_valid_pv_without_pseudo_ads`, then create dataset metrics.

