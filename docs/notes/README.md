# 上游精读笔记

每篇笔记对应上游一个 playbook 或 skill。所有引用都写成 `文件:行号`，路径相对 `upstream/pstack/`（先跑 `scripts/sync-upstream.sh`），版本固定在 README 里的 commit。`scripts/check-notes.py` 会校验每条论断都带引用、引用的文件和行号真实存在。

注意：HANDOFF 里写的 `playbooks/autopilot-full.md` 实际路径是 `skills/poteto-mode/playbooks/autopilot-full.md`（`skills/poteto-mode/SKILL.md:108`）。

| 笔记 | 上游 | 一句话 |
| --- | --- | --- |
| [autopilot-full](autopilot-full.md) | `skills/poteto-mode/playbooks/autopilot-full.md:3` | 协调员只管裁决，每个 PR 一个 owner 从构建带到合并 |
| [autopilot-stack](autopilot-stack.md) | `skills/poteto-mode/playbooks/autopilot-stack.md:3` | 同上但停在"已验证"，不合并 |
| [figure-it-out](figure-it-out.md) | `skills/figure-it-out/SKILL.md:9` | 没有 playbook 时先设计一个可审计的 playbook |
| [interrogate](interrogate.md) | `skills/interrogate/SKILL.md:9` | 对抗评审，只保留跑出来的发现 |
| [arena](arena.md) | `skills/arena/SKILL.md:3` | N 个候选并行，选底座再嫁接 |
| [eval](eval.md) | `skills/poteto-mode/playbooks/eval.md:3` | 给 skill/prompt 改动做盲测实验 |
| [benny-triage](benny-triage.md) | `automations/benny/skills/triage-issue-reports/SKILL.md:9` | 外循环分诊；落到 template 时改成只读 |
