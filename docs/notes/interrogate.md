# interrogate：对抗评审，只留跑出来的发现

## 解决什么问题

普通代码评审会产生大量"可能有风险"的意见，人分不清哪些是真的。interrogate 让多个对手去攻破改动，只有被一次运行证明的发现才保留；只报告，不修（`skills/interrogate/SKILL.md:9`）。

## 关键规则

- 范围默认是分支相对 base 的 merge-base 到工作区的 diff；先用自己的话复述意图，意图不清就问用户（`skills/interrogate/SKILL.md:13`）。
- 复用 arena 的 Phase A 第 3、4 步和 Phase B，但读 `interrogate reviewers` 一行；未提交改动复制进每个 worktree（`skills/interrogate/SKILL.md:17`）。
- 给对手的 brief：每个发现都要用对真实代码的运行证明（失败测试、复现脚本、命令输出），写清命令、实际输出、意图要求的输出；没跑过的不报，包括风格、命名、结构和"以后才会出问题"的风险；零发现是合法结果（`skills/interrogate/SKILL.md:19`）。
- 协调员重跑每个发现的命令，输出显示失败且失败违背意图才保留；同根因的合并（`skills/interrogate/SKILL.md:23`）。
- 跳过 arena 的评判、选底座和嫁接；所有验证过的发现都保留，不选某一个对手的列表（`skills/interrogate/SKILL.md:25`）。
- 输出：意图、每个验证过的发现（命令、输出、如何违背意图、谁发现的）、每个对手被丢弃的数量和原因（`skills/interrogate/SKILL.md:29`、`skills/interrogate/SKILL.md:30`、`skills/interrogate/SKILL.md:31`）。

## 哪些值得放进 template/

- 值得：把"没跑过的不报、零发现合法"写进验证者的 brief。模板的验证者现在只要求 `PASS / ISSUES / BLOCKED` + 证据，没禁止推测性意见（`skills/interrogate/SKILL.md:19`）。
- 值得：协调员对每条 ISSUES 自己重跑一次命令再采信，对应模板"不转述工人总结"的原则（`skills/interrogate/SKILL.md:23`）。
- 暂不放：多厂商对手。先在试点里用单一模型跑通，再看是否需要第二家（`skills/interrogate/SKILL.md:17`）。
