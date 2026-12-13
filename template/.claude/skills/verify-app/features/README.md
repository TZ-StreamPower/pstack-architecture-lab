# Feature map

The maintained source for verifying user-facing behavior. Read this index before driving the app, then use the matching feature file as the recipe.

## Feature entry contract

Each feature file starts with an H1 title and one paragraph describing the user-visible behavior, then exactly these H2 sections in order:

1. `Sub-features` — short IDs, one line each.
2. `How to get to it (user POV)` — every user entry point.
3. `Driving it with <harness>` — starts with `Preconditions:`, then bullets pairing each user action with an exact command and observable result.
4. `Gotchas` — traps that waste or invalidate a run.

If seed data lacks a precondition, the journey reports a failure and the reason goes in `Gotchas`. Never weaken a journey to make it pass. A proof that drives one convenient entry point is incomplete when this map lists others.

## Features

- TODO: one line per feature, linking to `./<feature-id>.md`.
