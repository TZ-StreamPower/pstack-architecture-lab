# eval：给 skill / prompt 改动做盲测

## 解决什么问题

改了一个 skill 或 prompt，怎么知道它真的更好、而不是看起来更好。eval 把它当实验：计划、盲化、运行、综合；机械修复不做完整 eval，只用能改变合并决定的对照（`skills/poteto-mode/playbooks/eval.md:3`）。

## 关键规则

- 候选能看到的目录、文件、prompt 里不能出现 eval、test、judge、rubric、benchmark、arena 等词（`skills/poteto-mode/playbooks/eval.md:7`）。
- 候选 prompt 像真实用户请求，只说目标不说元信息；不要让候选自报用了哪些 skill，从代码形状判断（`skills/poteto-mode/playbooks/eval.md:8`、`skills/poteto-mode/playbooks/eval.md:9`）。
- 不告诉候选还有别的候选；评委只按脱敏标签看输出，不看模型名（`skills/poteto-mode/playbooks/eval.md:11`、`skills/poteto-mode/playbooks/eval.md:12`）。
- 两个变体由一个评委一次性在同一刻度上打分；成对评判要交换 A/B 顺序跑两遍，并检查赢家是否只是更长（`skills/poteto-mode/playbooks/eval.md:13`）。
- 预注册：运行前冻结变体、任务、检查、排除规则和晋级阈值；对照组是未修改版本，在相同 (task, model) 格子上比较（`skills/poteto-mode/playbooks/eval.md:17`）。
- 可能误触发时加负对照任务；多部分改动做消融，防止死条款搭便车（`skills/poteto-mode/playbooks/eval.md:17`）。
- 先定义确定性的行为检查，只有主观维度才写 3–6 条 rubric（`skills/poteto-mode/playbooks/eval.md:17`）。
- 先跑一次基线排除天花板或地板效应再扩大（`skills/poteto-mode/playbooks/eval.md:19`）。
- 方差可能翻转结论时每格至少 2 次独立试验，噪声内的差距判为不确定（`skills/poteto-mode/playbooks/eval.md:20`）。
- 先确定性打分；确定性检查已决定结果就不用评委；评委来自其他厂商（`skills/poteto-mode/playbooks/eval.md:21`）。
- 从 transcript 而不是自述核对：实验组确实打开了变体，对照组没读到兄弟变体；只读本工作区的 transcript（`skills/poteto-mode/playbooks/eval.md:22`）。Claude Code 下 transcript 在 `~/.claude/projects/<slug>/<session>.jsonl`（`docs/harness/claude-code.md:57`）。
- 有掉队时先报意向性分析总数，再报按协议子集（`skills/poteto-mode/playbooks/eval.md:22`）。
- 协调员自己读完每份输出并和评委比较（`skills/poteto-mode/playbooks/eval.md:23`）。

## 哪些值得放进 template/

- 值得（阶段 5 之后）：一个精简版 eval playbook，用于验证"把纠正写进 worker.md"之后 agent 行为真的变了——冻结任务、对照组、确定性检查三条就够（`skills/poteto-mode/playbooks/eval.md:17`）。
- 暂不放：多厂商评委、A/B 换序、消融。试点阶段改动小，按上游自己的说法不值得完整 eval（`skills/poteto-mode/playbooks/eval.md:3`）。
