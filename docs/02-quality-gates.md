# 02 · 验收：pstack 怎么回答"写出来就能用吗"

评论区的核心疑问是：产出太多，人审不过来。pstack 的回答不是"模型够强"，而是**把验收本身做成可执行的资产**，人只审证据和决策，不逐行审代码。

## 四道闸

```mermaid
flowchart LR
  A[改动] --> B[verify-&lt;app&gt; skill<br/>像用户一样驱动真实应用]
  B --> C[feature map<br/>每个功能的入口+可观察终态]
  C --> D[swarm 验证<br/>没写代码的 agent 重跑关卡]
  D --> E[decisions.tsv<br/>人早上审计决策]
```

### 1. 验证 skill（`create-verification-skill`）

为每个仓库生成一个项目内 skill `verify-<app>`，读者是"从没见过这个应用、任务做到一半的 agent"。固定六节：

| 节 | 要求 |
| --- | --- |
| Launch | 从空数据目录启动到**可用**（不是进程活着），含迁移和种子数据；含 teardown |
| Doctor | 一个只读检查："这个实例值得驱动吗？"版本对、端口是我们的、鉴权有效 |
| Drive | 用仓库里真实的选择器/命令，优先 ARIA 标签、data 属性、提示符，不用坐标 |
| Evidence | 走真实用户路径；记录动作和结果状态；核对副作用（写了文件、插了行）；dry-run 要观察它到底跳过了什么 |
| Cleanup | 只杀自己启动的；证据在清理后必须仍在 |
| Helpers | 附带的脚本可执行，调用方式写在 skill 正文里 |

最关键的一条：**生成的 skill 必须端到端真跑一遍才算交付**，"没执行过的 skill 只是草稿"。

### 2. Feature map

`verify-<app>/features/README.md` + 每个功能一个文件，四个固定 H2：`Sub-features` / `How to get to it (user POV)` / `Driving it with <harness>` / `Gotchas`。

规则：种子数据不满足前置条件时，旅程报失败、原因写进 Gotchas，**绝不为了通过而削弱旅程**；只驱动了一个方便入口的证明是不完整的。

### 3. 维护循环（`maintain-verification-skill`）

feature map 在应用变化那一刻就开始腐烂。周期性跑一遍：
1. 索引卫生；
2. **源码波**：每个功能文件一个只读子 agent 并行读源码，找文档漂移；
3. 合并；
4. **实机波**：协调员亲自驱动每个功能（即使源码看起来没问题也必须跑）；
5. 分诊：描述错 → 改文档；能用但驱动不了 → 修 harness；真坏了 → 产品缺陷，报告给人，**不在这个 PR 里掩盖**；
6. 结果只有三种：`clean` / `changed`（一个 PR）/ `blocked`。

### 4. Swarm 验证 + 决策日志

- Autopilot 里每个 PR 一个 owner，但"owner 不按自己的结论合并"。一群**没写过这段代码**的验证者在 code-ready 的 SHA 上重跑关卡、实机证明、审 diff。
- 只因"能演示的问题"阻塞：head 上跑失败，或 PR 让文档变错。base 本来就有的问题一行带过。
- `show-me-your-work` 的 TSV：`ts / phase / decision / why / evidence / result`，证据是指针（SHA、`file:line`、截图路径）不是段落。早上让另一家模型先读日志，列出"值得你注意"的部分。

## 科研场景能用吗（评论区的追问）

能，换掉"驱动"层即可：feature map 的单元从"功能"变成"分析结论"，Drive 是重跑分析脚本，Evidence 是检验统计假设的输出（正态性、方差齐性、多重比较校正），Gotchas 写"哪种数据形态下这个方法不成立"。再配一个 `/interrogate` 式的对抗评审：让另一家模型专门尝试推翻统计方法的选择，只保留能用代码复现的发现。pstack 里的 `benchmark-checklist` 和 `principle-explain-the-number` 就是这个思路在性能数字上的版本。
