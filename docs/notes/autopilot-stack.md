# autopilot-stack：只验证、不合并

## 解决什么问题

操作者想自己决定合并，但仍希望 agent 把一组 PR 推到"已验证、CI 绿"。它就是 autopilot-full 去掉合并（`skills/poteto-mode/playbooks/autopilot-stack.md:3`）。

## 关键规则

- 用"停在已验证"替代第 5 步；交接之后没有操作者同意谁都不推送（`skills/poteto-mode/playbooks/autopilot-stack.md:5`）。
- 每次巡检的 prompt 都点名本文件，让每个 tick 都看到"不合并"规则（`skills/poteto-mode/playbooks/autopilot-stack.md:5`）。
- 只有真的依赖另一个 PR 时才叠栈，这是 full 第 3 步"不叠栈"的唯一例外（`skills/poteto-mode/playbooks/autopilot-stack.md:6`）。
- 叠栈时每个 PR rebase 到父 PR 的分支，栈根 rebase 到主干；restack 后 `git patch-id` 不变的 PR 保留原裁决（`skills/poteto-mode/playbooks/autopilot-stack.md:6`）。
- patch-id 规则的细节在 shipping：只差测试、文档、lint 配置时，若构建产物除噪声外一致，lane 结果可以沿用（`skills/poteto-mode/playbooks/shipping.md:7`）。
- 回复列每个 PR 及其裁决，而不是合并了什么（`skills/poteto-mode/playbooks/autopilot-stack.md:8`）。

## 哪些值得放进 template/

- 值得："裁决绑定补丁而不是提交，用 `git patch-id` 判断裁决是否还有效"放进 `my-mode`，这是 rebase 后少重跑验证的便宜办法（`skills/poteto-mode/playbooks/autopilot-stack.md:6`）。
- 值得：作为第三个 playbook 的候选，因为操作者目前多 agent 同仓，合并权留给人更稳（`skills/poteto-mode/playbooks/autopilot-stack.md:5`）。
