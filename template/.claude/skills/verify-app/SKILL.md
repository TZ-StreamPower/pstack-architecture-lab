---
name: verify-app
description: Drive this repo's app the way a user does and capture proof that a feature works. Use before claiming any user-facing change is done, and as the verifier's recipe.
---

# Verify the app

Replace every `TODO` with a real command from this repo, then run the whole skill once end to end. A skill that was never executed is a draft. (Or generate this file with pstack's `/create-verification-skill`.)

Wrap Launch, Doctor, Drive and Cleanup in one script (`scripts/verify.py <features>` or similar) that prints one `PASS` / `ISSUES` / `BLOCKED` line per feature with its evidence path and exits non-zero unless all pass. A verifier that runs one command cannot skip a section.

## Launch

- Start: `TODO` (for example `PORT=$PORT DATA_DIR=/tmp/app-$AGENT npm run dev`).
- Ready when: `TODO` (a log line or a URL that serves a usable page, not just an open port). Launch must work from an empty data dir, including migrations and seed data.
- Data: if the repo holds private data (a personal library, real accounts, a production database), launch on invented seed data in a fresh scratch dir outside the repo's own data folder, and make outgoing network calls fail inside the server process. Then no verification run can read or leak real data.
- Ports: pick a free port per run (bind port 0), so parallel verifiers never collide.
- Teardown: kill only the PID this run started.

## Doctor

One read-only check, run before the first drive and after any surprise: `TODO` (process up, expected build revision, port owned by this run, auth valid).

Prove the instance is yours by identity, not by an open port: compare a health endpoint's PID and data-path fingerprint with the ones this run started. Otherwise stop with `BLOCKED`.

## Drive

- Harness: `TODO` (Playwright for web, a tmux/PTY session for CLI, curl for an API).
- Prefer ARIA roles and names, data attributes, prompt strings, route paths. Never coordinates or tab order.
- Per-feature recipes live in `features/`. Read `features/README.md` first.

## Evidence

- Exercise the real user path. No test-only endpoints or internal setters.
- Capture the action and the resulting state. Check side effects (rows, files, messages) with a second, read-only view.
- Save to `.audit/evidence/<feature-id>/<timestamp>/`. Write the step log after every step, not at the end.
- Capture screenshots and artifacts in a `finally` block, before any assertion can stop the run. A failing run needs the picture most.

## Cleanup

Remove instances and scratch data this run created. Evidence must still exist afterwards. Check it.

## Not covered

List what this skill cannot drive (external services, hardware, the owner's real data) so a PASS is never read as covering it. `TODO`
