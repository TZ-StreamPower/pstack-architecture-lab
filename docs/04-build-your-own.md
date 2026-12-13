# 04 · 从"几个 agent 挤在一个仓库"到自己的 agent 系统

起点：你已经让几个 agent 同时在一个仓库里协作。常见症状是它们改同一个文件、互相覆盖分支、各自对"完成"的理解不同、你每天花大量时间逐个检查。下面按顺序做，每一阶段结束都有一个能判真假的检查。

pstack 自己的建议是：**从小处开始**。不需要第一天就搭 60 个 skill。正常写 prompt，观察 agent 在哪里失败，同一种失败出现第二次时才加一个 skill 或一个检查。

## 阶段 0 · 先消除共享状态（半天）

原则：`principle-separate-before-serializing-shared-state`——先消除共享，再考虑加锁。

- 每个 agent 一个 git worktree、一个分支：`template/scripts/agent-worktree.sh <agent> <task>`。
- 仓库已有 `AGENTS.md` / `CLAUDE.md` 时，把模板内容追加进去，不覆盖；原有规则优先。
- 端口、数据目录、缓存目录按 agent 名区分（`PORT=$((4000 + n))`、`DATA_DIR=/tmp/app-$AGENT`）。
- 合并只走 PR，不允许 agent 直接推主干。

检查：两个 agent 同时跑完整测试套件，互不干扰。

## 阶段 1 · 写工人契约（1 小时）

复制 `template/.claude/skills/my-mode/worker.md`，改成你的规则。它只回答四件事：标准是什么、什么时候可以不问直接做、什么时候必须停、交付物长什么样。

再让**每一个** kickoff 的第一行都是 `Read <绝对路径>/worker.md before anything else.`。这一行让规则递归传给孙 agent，是 pstack 里最便宜也最有效的设计。

检查：随机抽一个子 agent 的 PR，格式和停止条件都符合契约。

## 阶段 2 · 搭验收层（1–2 天，最值得投入）

没有这一层，后面的并行只是更快地产生未经检查的代码。

1. 装 pstack（Claude Code：`/plugin marketplace add cursor/plugins` → `/plugin install pstack@cursor-plugins`），对你的仓库跑 `/pstack:create-verification-skill`。它会生成 `.claude/skills/verify-<app>/` 和 3–5 个功能的 feature map，并**真跑一遍**。
2. 不想装插件就从 `template/.claude/skills/verify-app/` 手写骨架，六节都填上真实命令。
3. 在 `AGENTS.md` 写死："声称完成之前，必须用 verify-app 驱动受影响的功能，并附上证据路径。"

检查：故意引入一个 UI bug，新开一个 agent 只给"验证 X 功能"，它能用 verify skill 抓到。

试点实测（[literature-management-agent](pilots/literature-management-agent.md)）：去掉文献库搜索里的标题字段，62 个单元测试全绿，只有 verify skill 抓到。如果仓库里有私有数据，验收要在合成数据 + 断网的临时实例上跑。

## 阶段 3 · 协调员 + 工人（1 天）

复制 `template/.claude/skills/my-mode/`。协调员 skill 只做三件事：

1. 把任务匹配到 playbook（先只写两个：`feature`、`bug-fix`），步骤原文复制进 todo list；
2. 派活：每个工人一个 worktree，kickoff = 契约行 + 目标 + 任务 + 文件指针 + 完成条件；
3. 收活：自己审 diff、自己写总结，**不转述工人的总结**；再派一个没写代码的 agent 去验证。

你现在多个 agent 并行的方式，就变成"一个协调员对话 + 它派出的工人"，你只和协调员说话。

检查：给协调员一个含 3 个独立子任务的需求，它产出 3 个互不冲突、各自带验证证据的 PR。

## 阶段 4 · 可审计（2 小时）

- `template/scripts/log-decision.sh` 写 `.audit/<task>.tsv`，每个分叉、每个验证结果、每次回退记一行。
- 回来时让另一家模型先读日志，列出值得你注意的行。你审决策，不重读整晚。

检查：一个长任务结束后，只看 TSV 就能回答"为什么这么做、证据在哪"。

## 阶段 5 · 把纠正变成结构（持续）

每次你纠正 agent，问一句：这能变成架构、类型、lint、测试吗？按这个顺序选最高的一级，最后才写进文档。在 `AGENTS.md` 维护"规则 → 谁来强制"的表（模板里已有）。没有强制者的规则再次被违反，就是重复错误，要升级。

pstack 对应工具：`/correct`（挖历史里的错误类别并编码）、`/reflect`（把一次会话的教训写进 skill）、`/no-prose`（删掉没用的 agent 文档）、`/automate-me`（从你的历史记录里生成你自己的 `<你>-mode`）。

## 阶段 6 · 外循环（可选）

等内循环可信了，再让任务自己进来：一个只读分诊 agent 定时看 issue / Slack / 邮件，产出带证据的结论和标记；协调员按标记接手。照抄 benny 的安全规则：坐标冻结、只有协调员对外发言、失败即关闭、只开 draft PR。

在 Claude Code 里可以用定时任务或 GitHub Actions 触发；在 Cursor 里用 Automations。

模板里的只读版本：`template/.claude/skills/triage/` + `template/.github/workflows/triage.yml`。只写报告和标记，不写 GitHub；只读由令牌权限保证。说明见 [notes/benny-triage](notes/benny-triage.md)。

## 模型分工（参考 pstack 默认值，按你可用的改）

| 角色 | 默认 | 说明 |
| --- | --- | --- |
| 代码、判断、写作 | Opus 5.5 xhigh | 主力 |
| 机械改动、验证工人 | Opus 5.5 high | 便宜、量大 |
| 评审 panel | Fable 5.2 / Opus 5.5 / Gemini 4 Neon 各一席 | 第二意见要换厂商 |
| 最强模型 | 仅在点名或主力同一 brief 失败两次后 | 难度本身不是理由 |

把这张表写进一个规则文件（pstack 在 Claude Code 里写到 `~/.claude/rules/pstack-models.md`），skill 里只引用角色名，不写死模型。

## 最小可行版本

如果只能做一件事：**阶段 0 + 阶段 2**。隔离让并行安全，验收让并行有意义。
