# Bug fix

1. Reproduce the exact symptom through the real user path, twice. Save the evidence. No repro → stop and report what was tried.
2. Check for an existing PR or commit that may fix it. If one exists, verify it instead of writing a competing fix.
3. Trace the symptom back to the first place the system went wrong. Fix it there. A guard is a fix only when the state it handles is legitimate.
4. When a cheap local test path exists, write the failing test first.
5. A fresh verifier reruns the repro on the fixed head and smoke-tests neighbouring features from the feature map.
6. Open the PR with before-and-after evidence. Log the verdict row.
