# pstack-architecture-lab

研究 Lauren Tan (poteto) 的 [pstack](https://github.com/cursor/plugins/tree/main/pstack) 架构，并把它拆成一套可以搬进自己仓库的多 agent 脚手架。

起因是一篇小红书帖子（MORE AI「土豆姐姐 Grok Bot 小课堂」）：协调员 agent 管任务、派子 agent；Grok Bot 这类带连接器的工具是外循环，Cursor Projects 是内循环；评论区追问"人怎么验收"，答案指向 pstack 的 `create-verification-skill`、`maintain-verification-skill` 和 feature map。

## 研究对象

| 项 | 值 |
| --- | --- |
| 上游 | `cursor/plugins` 仓库的 `pstack/` 目录 |
| 固定版本 | commit `67f6abcbeaa4b549c30f7fd7074424b3f747dcab`（2026-12-12），pstack `0.15.51` |
| 许可 | MIT, Copyright (c) 2026 Lauren Tan |
| 规模 | 60 个 skill（其中 24 个 principle；上游 README 写的是 23，以实际文件为准），22 个 playbook，2 个 agent，1 个自动化包（benny） |

上游代码不提交进本仓库。运行 `scripts/sync-upstream.sh` 拉到 `upstream/pstack/`（已 gitignore），版本固定在上面的 commit。

## 目录

```
docs/
  01-architecture.md        分层架构图：mode → playbook → workflow skill → principle → agent
  02-quality-gates.md       验收怎么做：verification skill、feature map、swarm 验证、决策日志
  03-coordinator-loops.md   帖子里的"协调员 / 内循环 / 外循环"对应到 pstack 哪些文件
  04-build-your-own.md      从"几个 agent 挤在一个仓库"到自己的 agent 系统，分阶段做法
  05-integration.md         整套机制一页说清；截图里哪些开源、能否整合、推荐架构
  inventory.md              由脚本生成的全部 skill 清单
  notes/                    上游 playbook / skill 精读笔记，每条论断带 文件:行号
scripts/
  sync-upstream.sh          按固定 commit 稀疏拉取 pstack
  inventory.py              生成 docs/inventory.md
  check-template.sh         校验 template/ 里每个 skill 的 frontmatter 和链接
  check-notes.py            校验 docs/notes/ 的每条论断都有能解析的上游引用
template/                   可直接复制进你自己仓库的脚手架（Claude Code 目录结构）
```

## 开始

```bash
./scripts/sync-upstream.sh          # 拉上游
python3 scripts/inventory.py        # 重新生成清单
./scripts/check-template.sh         # 校验模板
python3 scripts/check-notes.py      # 校验笔记引用
```

建议阅读顺序：`docs/01` → 上游 `skills/poteto-mode/SKILL.md` 和 `worker.md` → `docs/02` → 上游 `skills/create-verification-skill/` → `docs/03` → 上游 `automations/benny/` → `docs/04`。只想要结论的话，直接读 `docs/05`。
