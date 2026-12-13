# arena：多候选并行，选底座再嫁接

## 解决什么问题

一次尝试容易把非平凡产物锁进错误的形状。arena 让 N 个候选做同一个任务，选一个底座，再把输家最好的部分嫁接进来（`skills/arena/SKILL.md:3`）。interrogate、eval、architect 都复用它（`skills/interrogate/SKILL.md:17`、`skills/poteto-mode/playbooks/eval.md:20`、`skills/figure-it-out/SKILL.md:30`）。

## 关键规则

- 开跑前每个阶段一个 todo：Frame、Fan out、Cross-judge、Pick、Graft、Verify（`skills/arena/SKILL.md:9`）。
- 所有候选同一个 prompt，所以 prompt 就是契约（`skills/arena/SKILL.md:13`）。
- 3–6 条可打分的 rubric 只给选底座的人用，候选只看到任务（`skills/arena/SKILL.md:16`）。
- 默认三席：Fable 5.2 high、Opus 5.5 high、Gemini 4 Neon xhigh；至少保留两席；生成型任务可以重复同一模型（`skills/arena/SKILL.md:17`）。
- 每个候选自己的输出位置，优先 git worktree（`skills/arena/SKILL.md:18`）。
- 一条消息里后台并行派出；每个候选附上考虑过和拒绝的方案；没产出就按 N-1 继续并记下（`skills/arena/SKILL.md:22`、`skills/arena/SKILL.md:24`）。
- 交叉评委只读、从不和父 agent 同厂商（Fable 算 Claude），按路径标签逐条打分（`skills/arena/SKILL.md:28`）。
- 选底座前把每个候选读完，按 rubric 逐条打分而不是凭整体感觉；和评委分歧说明有人偏了或 rubric 含糊（`skills/arena/SKILL.md:32`）。
- 选未来维护者最容易扩展的底座；打平时选边界更干净、API 更小的（`skills/arena/SKILL.md:34`）。
- 嫁接通常每个输家一两处，手工融入而不是机械粘贴（`skills/arena/SKILL.md:38`）。
- 候选收敛说明共识强，直接用；严重发散说明 Frame 没写清，重新框定再跑，不要取平均（`skills/arena/SKILL.md:40`）。
- 合成产物照常验证；验证发现 arena 漏掉的问题，要么回 Frame 要么回 Graft（`skills/arena/SKILL.md:44`）。

## 哪些值得放进 template/

- 暂不放进默认流程：成本是 N 倍，pstack 自己也只在单向门设计时用（`skills/figure-it-out/SKILL.md:30`）。
- 值得记进 `docs/04` 的"模型分工"：评委必须换厂商、按标签盲评（`skills/arena/SKILL.md:28`）。
- 值得：模板的 Claude Code 版应读 `~/.claude/rules/pstack-models.md`，而上游 skill 正文写的是 Cursor 路径，靠 harness 适配表映射（`skills/arena/SKILL.md:17`、`docs/harness/claude-code.md:38`）。
