---
description: Phase 2 (fix branch) — make validate.sh pass after a failure
argument-hint: (no arguments — reads validation log)
---

# Fix validation failures

**Validation log:** $ARTIFACTS_DIR/validation.log
**Plan:**           $ARTIFACTS_DIR/plan.md
**Iteration:**      $LOOP_ITERATION

You are only invoked because `./validate.sh` exited non-zero. The deterministic
gate already ran — your job is to read its log, fix the failure, and re-run.

---

## Step 1 — Diagnose

1. `cat $ARTIFACTS_DIR/validation.log` — find the **first** failing check.
   Earlier failures usually cause later ones; fix in order.
2. Map the error back to the source file. Don't paper over it (no `// @ts-ignore`,
   no skipped tests, no mocked-out failing assertion).

## Step 2 — Fix

Make the smallest edit that makes the failing check pass without breaking the
plan's intent. Re-read `plan.md` if the failure suggests the design itself is
wrong — in that case, update the plan and a single task, then fix.

## Step 3 — Re-run validation

```
./validate.sh
```

## Step 4 — Loop control

- If `./validate.sh` exits 0, print `VALIDATION_PASSED` and stop.
  Archon will continue to the review phase.
- If it still fails, commit your changes and print `STILL_FAILING: <one-line summary>`.
  Archon will start a fresh iteration. `max_iterations: 5` — after that the run
  is marked failed and a human is paged.

## Anti-patterns

- Deleting tests to "fix" them.
- Catching errors with empty handlers.
- Adding `try`/`catch` around a real bug instead of fixing the bug.

If you find yourself doing any of the above, stop and print
`STILL_FAILING: design issue — needs human review` instead.
