# Feature

1. Name the data shape the feature adds or changes, before any code.
2. Find the feature in `verify-app/features/`. Missing → add its file first, with the observable end state that proves it works.
3. Split into units that each end in a check. Units that touch disjoint files run in parallel workers.
4. Each worker builds its unit in its own worktree and runs its own tests.
5. A fresh verifier drives every entry point the feature map lists for this feature and captures evidence.
6. Open one PR per unit per `worker.md`. Log the verdict row.
