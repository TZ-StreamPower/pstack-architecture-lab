# 试点：literature-management-agent

把 `template/` 装进操作者的真实仓库，按 `docs/04` 阶段 0–2 跑了一遍。改动在该仓库的 PR #1（分支 `pilot/agent-scaffold`），没有改业务代码。决策日志在该仓库本地的 `.audit/pilot.tsv`（不提交）。

## 仓库特点

- Python 标准库 + 原生 JS 前端，本地回环服务（`research_workspace/server.py`），数据来自个人 Zotero 库。
- 已有一份严格的 `AGENTS.md`：测试只用虚构数据、不碰个人库、Git 操作需要所有者授权、`.gitignore` 是白名单。
- 62 个单元测试，Windows 优先（`.bat`、`.ps1`）。

## 每个阶段的结果

| 阶段 | 做法 | 检查 | 结果 |
| --- | --- | --- | --- |
| 0 隔离 | `agent-worktree.sh` 建两个 worktree，同时跑测试 + `verify.py all` | 互不干扰 | 通过：两边 62 个测试全绿、三个功能 PASS，端口各自随机 |
| 1 契约 | `worker.md` 加上：仓库 `AGENTS.md` 优先、只在本地提交、白名单检查 | 规则不和仓库原有规则冲突 | 通过；原 `AGENTS.md` 只追加一节 |
| 2 验收 | `verify-app` 填成真实命令：合成数据起真实服务，Playwright 驱动文献库 UI，API 驱动矩阵编辑和证据修订 | 埋 bug，新验证 agent 能抓到 | 通过：去掉搜索里的 `p.title`，单元测试仍全绿；只被告知"验证 library"的验证 agent 报 ISSUES（0 条 vs 1 条）并指出 `app.js:677` |

## 学到的，已改回 template/

1. **失败时也要留截图。** 第一次抓到 bug 时没有截图，因为截图排在失败的断言之后。改成在 `finally` 里截图。
2. **一条命令跑完 verify。** `verify.py` 把启动、自检、驱动、清理串起来，验证者没法跳过某一节。
3. **自检要验身份，不是验端口。** 用健康接口返回的 PID 和数据路径指纹确认是本次启动的实例。
4. **私有数据的仓库用合成数据 + 断网启动。** 在临时目录里种虚构数据，服务进程里让对外请求直接失败。
5. **仓库原有规则优先，追加而不覆盖。** 原仓库要求 Git 操作经所有者授权，所以工人只在本地提交，由协调员统一请求推送。
6. **白名单 `.gitignore` 会悄悄吞掉新文件。** 工人交付前要看 `git status`。

## 还没验证的

- 阶段 1 的检查"随机抽一个子 agent 的 PR 符合契约"：试点里只有一个验证 agent，没有产出 PR 的工人。
- 阶段 3 协调员 + 多工人并行还没在这个仓库跑过。
- `verify-app` 没覆盖原生 Zotero、PDF 提取、Crossref/OpenAlex、Copilot，这些仍需所有者手动验。
- 在 Windows 上的运行情况：脚本在 Linux 上验证过，Bash 脚本在 Windows 需要 Git Bash。
