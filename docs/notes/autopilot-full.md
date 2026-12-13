# autopilot-full：多个 PR 从构建到合并的无人值守流程

## 解决什么问题

一次要推进多个 PR、人不在场时，谁对"能合并"负责。答案是拆成两层：协调员只出裁决，每个 PR 有一个 owner 从构建一路带到合并；没写过代码的 swarm 证明过的代码才能合并（`skills/poteto-mode/playbooks/autopilot-full.md:3`）。

## 关键规则

- 授权只覆盖队列里的条目；操作者点名留给自己的条目和队列外的 PR 只走到 merge-ready；"说一下计划"不等于开工（`skills/poteto-mode/playbooks/autopilot-full.md:7`）。
- 每个 PR 一个 owner：构建、开 PR、在真实产物上自证、盯 CI 到绿、在第 4、5 步放行后合并（`skills/poteto-mode/playbooks/autopilot-full.md:8`）。
- PR 早开让 CI 和 bot 并行跑；去 slop、去注释之后才算 code-ready，再 rebase 到当前主干并上报 head（`skills/poteto-mode/playbooks/autopilot-full.md:10`）。
- 假设 VM 会死：早推送、早开决策日志、每完成一个单元就推；派子 agent 的人登记其 id、状态和"超过多久算卡住"（`skills/poteto-mode/playbooks/autopilot-full.md:12`）。
- force-push 只推自己的分支，且 `--force-with-lease` 钉到自己上次推的 SHA；看到不是自己推的提交就停下上报（`skills/poteto-mode/playbooks/autopilot-full.md:12`）。
- owner 之间并行、都基于主干，不叠栈（`skills/poteto-mode/playbooks/autopilot-full.md:13`）。
- 完整 swarm 只在 code-ready head 跑一次；rebase、解冲突、小修只派一个验证者；纯文字改动不验证（`skills/poteto-mode/playbooks/autopilot-full.md:14`）。
- 没有真实界面上的 live 验证就不算干净的裁决（`skills/poteto-mode/playbooks/autopilot-full.md:14`）。
- 只为能展示的问题拦 PR：head 上失败的运行，或 PR 写错的文档；基线已有的问题不拦（`skills/poteto-mode/playbooks/autopilot-full.md:16`）。
- 绿 CI 本身永远不授权合并（`skills/poteto-mode/playbooks/autopilot-full.md:17`）。
- 合并前判断主干的变化会不会影响补丁，而不是每次主干动都 rebase；第三次被迫 rebase 时停下交给根协调员排序（`skills/poteto-mode/playbooks/autopilot-full.md:19`）。
- 放松关卡（加预算、加白名单）要验证者证明 + 协调员重新会签；被禁用或软失败的检查一律恢复；forge 强制的审批不能代签也不能绕过（`skills/poteto-mode/playbooks/autopilot-full.md:20`）。
- 操作者同意后每小时巡检：按副作用判断 agent 是否卡住，而不是看它的状态文字；卡住立刻替换（`skills/poteto-mode/playbooks/autopilot-full.md:22`）。
- 操作者叫停时所有 owner 零写入，报告位置并保留 brief（`skills/poteto-mode/playbooks/autopilot-full.md:23`）。

## 哪些值得放进 template/

- 值得：`--force-with-lease` 钉 SHA、遇到别人的推送就停——直接写进 `worker.md`（`skills/poteto-mode/playbooks/autopilot-full.md:12`）。
- 值得："绿 CI 不授权合并"和"放松关卡需要会签"写进 `my-mode` 的 Accepting work（`skills/poteto-mode/playbooks/autopilot-full.md:17`、`skills/poteto-mode/playbooks/autopilot-full.md:20`）。
- 值得：验证强度随改动大小递减（完整 / 单个验证者 / 不验证）（`skills/poteto-mode/playbooks/autopilot-full.md:14`）。
- 暂不放：每小时 `/loop` 巡检和 VM 死亡恢复，依赖 Cursor 云 agent，等试点出现长任务再说（`skills/poteto-mode/playbooks/autopilot-full.md:8`、`skills/poteto-mode/playbooks/autopilot-full.md:22`）。
