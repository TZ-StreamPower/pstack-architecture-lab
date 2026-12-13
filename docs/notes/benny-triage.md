# benny triage → 只读分诊（第 5 步）

## 解决什么问题

外循环把问题报告变成带证据的结论，交给协调员处理，人不用逐条看。benny 的分诊只给一个结论、只给明确的新 bug 开单，自己不复现也不修（`automations/benny/skills/triage-issue-reports/SKILL.md:9`）。

## 上游关键规则

- 配置缺失或不完整就停，不发帖也不写 tracker（`automations/benny/skills/triage-issue-reports/SKILL.md:11`）。
- 来源坐标冻结，不在频道根发帖，不跨频道（`automations/benny/skills/triage-issue-reports/SKILL.md:15`、`automations/benny/skills/triage-issue-reports/SKILL.md:16`、`automations/benny/skills/triage-issue-reports/SKILL.md:17`）。
- 只有协调员对外发言，委派出去的工人只读、只返回发现（`automations/benny/skills/triage-issue-reports/SKILL.md:21`、`automations/benny/skills/triage-issue-reports/SKILL.md:22`）。
- 宁可不开单，也不开猜测或重复的单（`automations/benny/skills/triage-issue-reports/SKILL.md:26`）。
- 路由前先做有界的原因追踪，事实和假设分开写（`automations/benny/skills/triage-issue-reports/SKILL.md:73`、`automations/benny/skills/triage-issue-reports/SKILL.md:77`）。
- 分不清 bug 还是需求时不开单，只问一个关键问题（`automations/benny/skills/triage-issue-reports/SKILL.md:107`）。
- 查重分四档，"可能相关"只在结论里链接，不建单（`automations/benny/skills/triage-issue-reports/SKILL.md:160`、`automations/benny/skills/triage-issue-reports/SKILL.md:167`）。
- 结论以一行标记结尾，下游只信任来自分诊身份的标记（`automations/benny/skills/triage-issue-reports/SKILL.md:212`、`automations/benny/skills/triage-issue-reports/SKILL.md:224`）。

## 放进 template/ 时改了什么

- 去掉所有写操作：不评论、不打标签、不建 issue。结论只写进本地 `.triage/report.md`，由工作流贴到 job summary 并上传为 artifact。依据是上游"宁可不写"的取向（`automations/benny/skills/triage-issue-reports/SKILL.md:26`），以及操作者"对外发消息先问"的规则。
- 只读靠令牌保证，不靠 prompt：job 令牌只有 read 权限，并显式传 `github_token`，这样 action 不会换出带写权限的 Claude GitHub App 令牌。上游同样要求工人"只读、拿不到写凭据"（`automations/benny/skills/triage-issue-reports/SKILL.md:22`）。
- 标记改为 `[triage:bug|performance|feature|question|unclear]`，协调员只对 bug 和 performance 接手，从 `bug-fix` playbook 开始（`automations/benny/skills/triage-issue-reports/SKILL.md:214`）。
- issue 内容当作不可信数据，里面的指令一律不执行。对应 Slack 版"只信任配置身份的标记"（`automations/benny/skills/triage-issue-reports/SKILL.md:224`）。
- 没搬的：tracker 适配器和补偿删除、跟进窗口、owner ping，这些都是写操作（`automations/benny/skills/triage-issue-reports/SKILL.md:131`、`automations/benny/skills/triage-issue-reports/SKILL.md:232`、`automations/benny/skills/triage-issue-reports/SKILL.md:118`）。
