# 交接：pstack-architecture-lab

你是这个仓库的新协调员。先读完本文件，再读 `README.md` 和 `docs/04-build-your-own.md`，然后开始工作。

## 目标

研究 Lauren Tan（poteto）的 pstack 架构，并把它落地成操作者自己的多 agent 系统。操作者现在已经有几个 agent 同时在同一个仓库里协作，接下来要搭自己的 agent：协调员派活，工人在隔离的 worktree 里干活，交付前必须有验收证据。

## 现状（截至 2026-12-13）

- 上游：`cursor/plugins` 仓库的 `pstack/` 目录，固定在 commit `67f6abcbeaa4b549c30f7fd7074424b3f747dcab`（pstack v0.15.51，MIT）。用 `scripts/sync-upstream.sh` 拉到 `upstream/`，该目录已 gitignore，不提交。
- 已完成：
  - `docs/01`–`04`：架构、验收、协调员与内外循环、搭建指南（中文）
  - `docs/inventory.md`：由 `scripts/inventory.py` 生成，不要手改
  - `template/`：协调员 skill `my-mode`、工人契约 `worker.md`、`feature` 和 `bug-fix` 两个 playbook、`verify-app` 骨架、`AGENTS.md` 规则表、`agent-worktree.sh`、`log-decision.sh`
  - CI：`.github/workflows/check.yml`
  - `docs/notes/`：autopilot-full、autopilot-stack、figure-it-out、interrogate、arena、eval 六篇精读笔记，由 `scripts/check-notes.py` 校验引用
- 已验证（实际运行过）：同步脚本、清单的生成和 `--check`、`check-template.sh`；`agent-worktree.sh` 能建 worktree，会拒绝重复分支和非法名字；`log-decision.sh` 会转义公式字符。
- 已验证：GitHub Actions 的 `check` 在 main@f3a2d4e 上跑绿。
- 未验证：`template/` 还没在真实项目里用过；`verify-app` 里全是 `TODO`。
- 已知事实：上游 README 写的是 23 个 principle，实际文件和 `poteto-mode` 的索引都是 24 个，以文件为准。

## 下一步（按顺序，每步结束有检查）

1. **CI 跑绿。** 第一次推送后看 Actions 结果，有失败就修。检查：`check` 工作流通过。
2. **精读上游并补研究笔记。** 读还没深入的部分（playbook 在上游 `skills/poteto-mode/playbooks/` 下）：`playbooks/autopilot-full.md`、`autopilot-stack.md`、`figure-it-out`、`interrogate`、`arena`、`eval`。每读一个，在 `docs/` 下补一篇短笔记，写清它解决什么问题、关键规则、哪些值得放进 `template/`。检查：每篇笔记里的论断都能指到上游的 `文件:行号`。
3. **找一个操作者的真实仓库做试点。** 先问操作者用哪个仓库（他目前有几个 agent 在同一个仓库里协作）。把 `template/` 复制进去，按 `docs/04` 的阶段 0–2 做：先隔离，再写工人契约，再把 `verify-app` 填成真实命令并端到端跑一遍。检查：故意引入一个 bug，新开的验证 agent 能用 `verify-app` 抓到，并留下证据。
4. **把试点里学到的改回 `template/`。** 用 PR，一类改动一个 commit。
5. **可选：外循环。** 参照 `automations/benny`，用定时任务或 GitHub Actions 做一个只读的分诊 agent。

## 规则

- 可逆的操作直接做，事后说明。不可逆的操作先停下来问操作者：force-push 共享分支、删除数据、部署、对外发消息。
- 上游代码不要提交进本仓库。改动上游版本时，同时更新 `sync-upstream.sh` 里的 `PINNED` 和 `README`，再重新生成清单。
- 声称完成之前，先跑 `./scripts/check-template.sh`、`python3 scripts/inventory.py --check` 和 `python3 scripts/check-notes.py`。
- 长任务的决策写进 `.audit/<task>.tsv`（用 `template/scripts/log-decision.sh`）。
- 文档用中文，给 agent 读的 skill 和 prompt 用英文。
