# 05 · 整套多 agent 协作机制，以及截图里的工具能不能整合

核实日期：2026-12-13。产品类信息（套餐、可用性）变化快，用之前再查一次。

## 一句话

**外循环把事情找进来，协调员把事情拆开派出去，工人在隔离环境里干活，验收层证明活干对了，人只看证据和决策。** Lauren Tan 说的 Cursor Projects、Grok Bot、pstack 分别占了其中的协调员、外循环、验收这三块。

```mermaid
flowchart TB
  subgraph OUT[外循环：常驻、带连接器]
    S[Slack / 邮件 / 日历 / issue / CI] --> T[分诊 agent<br/>只读，产出带证据的结论 + 标记]
  end
  subgraph IN[内循环：一个 Project = 一块工作]
    C[协调员<br/>维护任务清单，不写代码] --> W1[工人 A<br/>独立 worktree]
    C --> W2[工人 B<br/>独立 worktree]
    C --> W3[工人 C<br/>独立 worktree]
  end
  subgraph Q[验收层]
    V[验证 agent<br/>没写过这段代码] --> E[证据：截图、日志、feature map 逐项结果]
  end
  T -->|按标记交接| C
  W1 & W2 & W3 --> V
  E --> C
  C --> H[人：审证据和决策日志，决定合并]
```

四个角色各自的要点：

| 角色 | 做什么 | 关键约束 | 帖子里的说法 |
| --- | --- | --- | --- |
| 外循环 | 常驻监听外部来源，把噪声变成"可行动的问题" | 只读；只有它对外发言；坐标（频道、线程）开始时冻结；不确定就判 unclear | "Grok Bot 盯 Slack 和邮件，带着例行任务一直守着" |
| 协调员 | 看全局、拆任务、派工、收活 | 自己不动手；同一类问题放一个 Project，先看多份报告找共同根因 | "协调员很擅长分派任务，自己并不动手" |
| 工人 | 实际改代码 | 一人一个 worktree + 分支；kickoff 第一行读工人契约；交付物有固定格式 | "再派出子智能体把事情做完" |
| 验收 | 像用户一样驱动真实应用，留证据 | 验证者不能是写代码的那个；feature map 不许为了通过而削弱 | 评论区："人怎么验收？" → pstack |

为什么不是"每个任务开一个对话"：帖子第 8 点说得对，独立对话互不相通，会重复劳动、丢主线、看不到更高一层的共同问题。协调员的价值在于它同时看到 30 份报告。

细节见 [01 架构](01-architecture.md)、[02 验收](02-quality-gates.md)、[03 协调员与内外循环](03-coordinator-loops.md)。

## 截图里的东西，哪些是开源的

| 名字 | 是什么 | 开源？ | 你能直接用吗 |
| --- | --- | --- | --- |
| **pstack** | Lauren Tan 的 skill 集合：协调员 mode、工人契约、22 个 playbook、验收 skill（`create-verification-skill`、`maintain-verification-skill`、feature map）、benny 外循环自动化 | **是**，MIT，在 [`cursor/plugins`](https://github.com/cursor/plugins/tree/main/pstack) 的 `pstack/` 下 | 能。**官方支持 Claude Code**：`/plugin marketplace add cursor/plugins` 后安装，命令带 `pstack:` 前缀（上游 `README.md:21-30`） |
| **Cursor Projects** | Cursor 的协调员功能：你和协调员对话，它在云端 VM 上派子 agent | 否，商业功能。2026-09-10 上线 | 要 Cursor 付费套餐（Premium 及以上 / Teams / Enterprise），云 agent 按模型 API 价计费 |
| **Grok Bot** | SpaceXAI 的常驻工作助手，带连接器，能盯 Slack、邮件、日历 | 否，商业产品。2026-08 开始 beta | 首发只开给 SuperGrok Heavy、Cursor Ultra、Cursor Teams Premium |
| **benny**（pstack 里） | 外循环的开源参考实现：Slack 分诊 + 复现修复两个自动化 | 是（pstack 一部分） | **只能在 Cursor Automations 里跑**。Claude Code 适配器明确写了 Automations 步骤会被跳过（上游 `docs/harness/claude-code.md:61-65`）。可以照它的规则自己搭 |
| 评论区"小六儿"的流水线 | 个人搭的 idea → ready to build → build → CI → 签发 看板 | 未公开 | 不能，只能参考思路 |
| pstack-claude | 社区把 pstack 移植到 Claude Code / Codex 的版本 | 是，非官方 | 官方已支持 Claude Code，没必要用 |

结论：**真正开源、能拿来用的只有 pstack（含 benny 的设计）。** Cursor Projects 和 Grok Bot 是闭源产品，"整合"它们的意思只能是"买它们"，或者用别的东西扮演同样的角色。

## 能不能整合起来用

能，而且你现在用的环境已经具备每一个角色，不需要 Cursor 或 Grok：

| 角色 | 帖子里用的 | 在你的环境里用 | 状态 |
| --- | --- | --- | --- |
| 外循环 | Grok Bot + 连接器 | ① claude.ai 项目里的定时任务 + 连接器（Gmail、日历、Slack 等，按需接入）；② 仓库里 `template/.github/workflows/triage.yml` + `triage` skill（只读分诊 GitHub issue） | ② 模板已有，未在真实仓库启用 |
| 协调员 | Cursor Projects | ① claude.ai 项目的项目对话：你和协调员说话，它为每块工作开一个线程；② 或 Claude Code 里的 `my-mode` skill（`template/.claude/skills/my-mode/`） | ① 你正在用；② 模板已有 |
| 工人 | Projects 的子 agent | 项目里的各个线程，或 Claude Code 子 agent（`template/.claude/agents/worker.md`）+ `agent-worktree.sh` | 隔离在试点里验证过 |
| 验收 | pstack verify skill | `/pstack:create-verification-skill` 生成，或用 `template/.claude/skills/verify-app/` | 在 literature-management-agent 试点里抓到了单元测试漏掉的 bug |
| 审计 | pstack `show-me-your-work` | `template/scripts/log-decision.sh` → `.audit/<task>.tsv` | 已有 |
| 模型分工 | `/setup-pstack` | `/pstack:setup-pstack` 写到 `~/.claude/rules/pstack-models.md` | 未做 |

## 推荐给你的整合架构

以 literature-management-agent 为第一个真实目标，按顺序做，每一步都能单独停下来：

1. **验收层先落地（已完成大半）。** 试点里的 `verify.py` 已经能用合成数据起服务、驱动文献库 UI、留截图。剩下：把 PR #1 合进去，在 `AGENTS.md` 写死"声称完成前必须跑 verify 并附证据路径"。
2. **协调员 = 这个 claude.ai 项目的项目对话。** 一个需求或一类问题开一个线程；线程里的工人第一步读 `worker.md`，在自己的 worktree 干活，交付 PR + verify 证据；再开一个不写代码的线程只做验证。你只和项目对话说话、只审证据。
3. **外循环先做只读版。** 在 literature-management-agent 启用 `triage.yml`（定时 + 只读令牌），它只产出分诊报告和标记，不写 GitHub。协调员读报告，挑 `bug` 类开线程。跑一两周确认分诊质量后，再考虑接邮件或 Slack 连接器。
4. **每周跑一次 `/pstack:maintain-verification-skill`。** feature map 会随代码腐烂，这一步防止验收层变成摆设。
5. **控成本。** 评论区有人说 Cursor 额度一天就没了。并行 5 个子 agent 大约是 5 倍 token。先限定并行数（2–3 个），验证工人用便宜一档的模型，最强模型只在主力同一任务失败两次后才用。

不建议：一开始就照搬 pstack 全部 60 个 skill，或者一开始就让外循环有写权限。pstack 自己的建议也是从小处开始，同一种失败出现第二次才加 skill。

## 评论区的另一个问题：科研场景

验收思路同样适用，只是"驱动应用"换成"重跑分析并检验统计假设"，见 [02 验收](02-quality-gates.md) 最后一节。

## 来源

- pstack 上游：`cursor/plugins` 的 `pstack/`，本仓库固定在 commit `67f6abc`（v0.15.51），用 `scripts/sync-upstream.sh` 拉取后可核对上文引用的行号
- [Cursor Projects 文档](https://docs.grok.com/build/agents-window/agent/projects.md)、[eesel：Cursor Projects 介绍](https://www.eesel.ai/blog/cursor-projects)
- [The Next Web：SpaceXAI 发布 Grok Bot](https://thenextweb.com/news/spacexai-grok-bot-ai-agents-cursor)
- [flaviocopes：A deep dive into pstack](https://flaviocopes.com/pstack.md)
