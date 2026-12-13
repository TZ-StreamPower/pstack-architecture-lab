# figure-it-out：没有现成 playbook 时先设计一个

## 解决什么问题

大迁移、多部分改动、或人离开后回来审的工作，没有合适的 playbook。先交付"工作流本身"再写代码，并留下人能审计的决策轨迹（`skills/figure-it-out/SKILL.md:9`）。poteto-mode 把大型、跨模块、无人值守或无匹配的任务都路由到这里（`skills/poteto-mode/SKILL.md:108`）。

## 关键规则

- 第一个 todo 是读 poteto-mode 的 Principles 一节（`skills/figure-it-out/SKILL.md:13`）。
- 开跑前必须说清：可证伪的完成谓词、量化范围、严格程度（偏高；严格指关卡和产物，不是"更努力"）（`skills/figure-it-out/SKILL.md:19`、`skills/figure-it-out/SKILL.md:20`、`skills/figure-it-out/SKILL.md:21`）。
- 可逆工作直接推进，但多小时的长跑留一个检查点（`skills/figure-it-out/SKILL.md:23`）。
- 拆成能独立落地的原子单元，风险最大的未知先做，脚手架和验证先于功能（`skills/figure-it-out/SKILL.md:27`）。
- 先搭验证 harness，并从改动前的状态抓基线，让检查读作"旧值 vs 新值"（`skills/figure-it-out/SKILL.md:29`）。
- 单向门的设计决策走 architect（内含 arena），已定型的机械工作不走（`skills/figure-it-out/SKILL.md:30`）。
- 只沿接缝并行，每个工人自己的 worktree，不过度扇出（`skills/figure-it-out/SKILL.md:31`）。
- 每个单元是一次实验：假设、最小改动、在真实产物上对谓词测量、前进就留、否则回退（`skills/figure-it-out/SKILL.md:38`）。
- 通过得太容易时先怀疑观察方法（`skills/figure-it-out/SKILL.md:40`）。
- 工人钻关卡空子就重置并加固契约；关卡本身错了就单独提一个改动修关卡（`skills/figure-it-out/SKILL.md:41`）。
- 裁决只有 VERIFIED / NOT VERIFIED / INCONCLUSIVE，不确定不等于通过（`skills/figure-it-out/SKILL.md:42`）。
- 决策日志随步骤逐行写，不攒到最后；通常要把日志提交进 PR（`skills/figure-it-out/SKILL.md:34`、`skills/figure-it-out/SKILL.md:46`）。
- 收尾时在真实产品上对 Phase A 的谓词检查整体，反复出现的纠正编码成关卡、lint、检查或脚本（`skills/figure-it-out/SKILL.md:50`）。

## 哪些值得放进 template/

- 值得：作为 `my-mode` 里"无匹配 playbook"分支的内容，现在那里只写了"3–6 步计划"，可以换成 Frame → Design → Loop → Log → Verify 五段（`skills/figure-it-out/SKILL.md:15`、`skills/figure-it-out/SKILL.md:48`）。
- 值得：INCONCLUSIVE 作为第三种裁决。模板目前用 `PASS / ISSUES / BLOCKED`，缺"跑了但说明不了问题"这一档（`skills/figure-it-out/SKILL.md:42`）。
- 值得："先抓基线再改"写进 `bug-fix` playbook（`skills/figure-it-out/SKILL.md:29`）。
