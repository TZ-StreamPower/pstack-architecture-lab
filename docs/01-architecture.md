# 01 · pstack 分层架构

pstack 几乎全是 Markdown。代码只有几处"杠杆"：`watch-pr`（盯 PR 状态的 TS CLI）、`worktree-audit.sh`、`show-me-your-work/scripts/log.sh`、`statechart` 渲染器。架构的核心是**一个入口 skill 把任务路由到 playbook，playbook 的每一步再调用别的 skill 和原则**。

```mermaid
flowchart TD
  U[操作者: /poteto-mode + 任务] --> M[poteto-mode/SKILL.md<br/>入口 + 路由 + 自主权规则]
  M -->|匹配任务| P[playbooks/*.md ×22<br/>bug-fix, feature, perf, autopilot...]
  M -->|大型/无人值守/无匹配| F[figure-it-out]
  P -->|步骤触发| W[workflow skills<br/>architect · swarm · arena · interrogate · tdd · blast-radius]
  P -->|写作| WR[unslop · technical-writing · no-comments]
  W --> PR[principle-* ×24<br/>按需读取的"叶子"]
  M -->|派活| A[agents/poteto-agent.md]
  A -->|第一行永远读| WK[worker.md<br/>工人契约]
  P --> V[verification 层<br/>verify-&lt;app&gt; skill + feature map]
  CFG[setup-pstack → pstack-models 规则<br/>按角色选模型] -.-> A
  CFG -.-> W
  AUTO[automations/benny<br/>triage → reproduce&fix] -->|外循环喂任务| M
  H[docs/harness/claude-code.md<br/>名字映射表] -.-> M
```

## 六层，各自解决什么

| 层 | 文件 | 解决的问题 | 值得抄的设计 |
| --- | --- | --- | --- |
| 入口 / 模式 | `skills/poteto-mode/SKILL.md`（110 行） | 一个命令进入"严谨模式" | 它很短。只放触发条件和路由，细节下沉到 playbook 和 principle。`disable-model-invocation: true`，只能手动触发 |
| Playbook | `skills/poteto-mode/playbooks/*.md` | 不同任务类型的固定步骤 | 第一步就把 playbook 步骤**原文复制进 todo list**，进度可见、不会跳步 |
| Workflow skill | `swarm` `arena` `interrogate` `architect` | 并行与对抗 | swarm = 切片或赛跑 + 聚合；arena = N 份同题取最好；interrogate = 让别家模型攻击 diff，只保留能跑出来的发现 |
| Principle | `principle-*`（23 个） | 判断标准 | 入口里只放一行"何时适用"的索引，用到才读全文——这是 **Guard the Context Window** 本身的实践 |
| Agent 契约 | `agents/poteto-agent.md` + `worker.md`（11 行） | 子 agent 漂移 | 所有被启动的 agent，kickoff 第一行固定为 `Read <path>/worker.md before anything else.`；规则递归传给孙 agent |
| 配置 / 适配 | `setup-pstack`、`docs/harness/claude-code.md` | 跨模型、跨 harness | 模型按**角色**配置（代码、判断、swarm 工人、评审 panel），不写死在 skill 里；harness 差异用一张映射表解决，不复制两套 skill |

## 几个关键机制

**1. 渐进加载。** 60 个 skill 不会同时进上下文。入口列索引，playbook 点名，principle 用到才读。你自己的系统也应如此：`AGENTS.md` 保持短，细节放到按需读取的文件里。

**2. 工人契约 `worker.md`。** 核心条款：
- kickoff 给出的验收标准就是全部标准，工人不得自加关卡；
- 没给标准时，"不比 base 差 + 自身测试通过"；
- 不向人提问，可逆的选择直接做、事后说明；只有部署、删数据、强推共享分支、对外发消息才停；
- PR 格式固定（`type(scope): subject`，正文 ≤40 行，固定小标题）。

**3. 自主权分级。** 可逆操作直接做；不可逆操作（force-push、部署、删数据、对客户发消息）永远暂停。"我去睡了 / 跑到完"是会话级覆盖。

**4. 默认用新 agent。** 修复轮、重试、下一个队列项都交给**全新**子 agent，附原始 brief 和上一个的报告；只有状态昂贵难迁移（未提交改动、正在跑的进程）时才复用。

**5. 第二意见 = 换厂商。** "A second opinion is the same prompt on another vendor's model." 评审 panel 默认三家模型各一席。

**6. 把教训编码进结构。** `/correct` 的优先级：架构让错误不可能 > 类型 > 报错里写明修法的 lint/CI > 测试 > 文档。人工 review 不在列表里。

## 统计（由 `scripts/inventory.py` 生成，详见 `inventory.md`）

- 入口 / 交互类 skill：poteto-mode、poteto-help、how、why、recall、ketchup、teach …
- 并行类：swarm、arena、interrogate
- 验收类：create/maintain-verification-skill、create/maintain-formal-verification-skill、benchmark-checklist、blast-radius、tdd
- 自我进化类：automate-me、reflect、correct、no-prose
- 原则：24 个 `principle-*`
