# 03 · 协调员、内循环、外循环

帖子里 Lauren Tan 的说法，对应到 pstack 的文件：

| 帖子里的话 | pstack 里的实现 |
| --- | --- |
| "我不是坐在那儿开 2,500 个对话" | 一个协调员线程（Cursor Project）+ `poteto-mode` 的 Subagents 规则 |
| 协调员分派任务，自己不动手 | `poteto-mode` 是给接收命令的那个对话用的；所有实际改动交给 `poteto-agent` |
| 把上下文送进去，让它们干活 | kickoff 只写目标 + 任务 + 文件指针，不内联上下文；第一行读 `worker.md` |
| Grok Bot 盯 Slack 和邮件（外循环） | `automations/benny/`：triage 自动化 + reproduce-and-fix 自动化 |
| 发现缺陷就送到 Cursor 项目（内循环） | benny 只产出带证据的分诊结论和 draft PR；Project 里的协调员接手 |
| 30 个问题一下子来，协调员能理清 | `swarm`（切片并行 + 聚合）和 `autopilot-full / autopilot-stack` |
| 每个任务单独派 agent 会丢掉主线 | 同一类问题建一个 Project；先看多份报告找共同根因（`principle-fix-root-causes`、`principle-attack-the-premise`） |

## 外循环：benny 的结构

两个自动化，在同一个 Slack 频道里协作，通过**线程里的标记**交接，而不是互相调用：

```mermaid
sequenceDiagram
  participant R as 报告人
  participant T as triage 自动化
  participant X as tracker
  participant F as reproduce&fix 自动化
  participant H as 人
  R->>T: 频道新帖
  T->>T: 冻结 channel_id + thread_ts
  T->>X: 查重 / 只为明确的新 bug 建单
  T->>R: 线程内唯一一条结论 [benny:bug] / [benny:performance] / [benny:other]
  F->>F: 等待可信身份发出的标记
  F->>F: 已有 PR → 只验证，不重写
  F->>F: 真实 UI 复现两次 + 截图/录像 + 只读状态核对
  F->>H: 修前修后都有证据才开 draft PR
```

值得抄的安全设计：

- **坐标冻结**：源频道和根线程时间戳在开始时存成不可变值，每次发帖前重新校验父帖还在。
- **只有协调员能对外发消息**：子 agent 只读、拿不到 Slack 凭据；每个子 prompt 显式禁止所有 Slack 写操作，做不到隔离就不派。
- **每一级都能停线**：分诊可以判定"预期行为"，复现可以失败，修复者可以判断风险太高。每一种"停"都是有用输出。
- **失败即关闭**（fail closed）：配置、tracker、控制适配器、feature map 缺任何一个，直接停。
- **只开 draft PR，绝不合并或部署。**

## 内循环：协调员怎么不迷路

- 每块工作一个 Project（功能、迁移、性能、技术债），可并行多个。
- 协调员先用数据和原型回答开放问题，再来问人（`principle-never-block-on-the-human`）。
- 长跑用 `/loop` 给一个**能判真假的完成条件**，不是时长。"跑 4 小时"会换来 4 小时的动作而不是结果。
- 需要停时走 `pause-safely`：结束或回退当前步骤、提交 WIP、写续跑说明；新对话用 `session-pickup` 接手。
