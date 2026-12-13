---
name: verify-app
description: Drive this repo's app the way a user does and capture proof that a feature works. Use before claiming any user-facing change is done, and as the verifier's recipe.
---

# Verify the app

Replace every `TODO` with a real command from this repo, then run the whole skill once end to end. A skill that was never executed is a draft. (Or generate this file with pstack's `/create-verification-skill`.)

## Launch

- Start: `TODO` (for example `PORT=$PORT DATA_DIR=/tmp/app-$AGENT npm run dev`).
- Ready when: `TODO` (a log line or a URL that serves a usable page, not just an open port). Launch must work from an empty data dir, including migrations and seed data.
- Teardown: kill only the PID this run started.

## Doctor

One read-only check, run before the first drive and after any surprise: `TODO` (process up, expected build revision, port owned by this run, auth valid).

## Drive

- Harness: `TODO` (Playwright for web, a tmux/PTY session for CLI, curl for an API).
- Prefer ARIA roles and names, data attributes, prompt strings, route paths. Never coordinates or tab order.
- Per-feature recipes live in `features/`. Read `features/README.md` first.

## Evidence

- Exercise the real user path. No test-only endpoints or internal setters.
- Capture the action and the resulting state. Check side effects (rows, files, messages) with a second, read-only view.
- Save to `.audit/evidence/<feature-id>/<timestamp>/`.

## Cleanup

Remove instances and scratch data this run created. Evidence must still exist afterwards. Check it.
