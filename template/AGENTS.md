# Agent rules

Non-trivial work starts with `/my-mode`. Every agent reads `.claude/skills/my-mode/worker.md` first.

- One agent, one worktree, one branch (`scripts/agent-worktree.sh`). Never commit to `main` directly.
- A user-facing change is done only with `verify-app` evidence under `.audit/evidence/`.
- Unattended runs log decisions to `.audit/<task>.tsv` (`scripts/log-decision.sh`).

## Rule table

Every rule names what enforces it. A rule with no enforcer that gets broken twice moves up a level: architecture, then types, then a lint or CI check whose error names the fix, then a test. Prose is last.

| Rule | Enforced by |
| --- | --- |
| Agents never push to `main` | Branch protection |
| One worktree per agent | `scripts/agent-worktree.sh` refuses a reused branch or path and invalid names |
| Verification never touches real data | `verify-app` launch seeds a scratch root and blocks network |
| Verification drives this run's instance | `verify-app` doctor compares PID and data identity |
| Triage never writes to GitHub | `.github/workflows/triage.yml` job token is read-only; no app token is minted |
| TODO | TODO |
