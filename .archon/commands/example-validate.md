---
description: Phase 2 (fix branch) — make validate.sh pass after a failure
argument-hint: (no arguments — reads validation log)
---

# Fix validation failures

**Validation log:** $ARTIFACTS_DIR/validation.log
**Plan:**           $ARTIFACTS_DIR/plan.md
**Workflow ID:**    $WORKFLOW_ID

You only run because the deterministic `validate-bash` node exited non-zero.
Your job: read the log, fix the failure, re-run, and keep going until
`./validate.sh` exits 0 — all within this single session.

---

## Step 1 — Diagnose

1. `cat $ARTIFACTS_DIR/validation.log` — find the **first** failing check.
   Earlier failures usually cascade; fix in order.
2. Map the error back to the source file. Don't paper over it (no `// @ts-ignore`,
   no skipped tests, no mocked-out failing assertion).

## Step 2 — Fix-and-rerun loop

Repeat:

1. Make the smallest edit that addresses the first failing check without
   breaking the plan's intent. If the failure suggests the design itself is
   wrong, update `plan.md` (and a single task) before fixing.
2. `./validate.sh`
3. If it exits 0 → break out of the loop. Commit any uncommitted changes
   with `validate: fix <short reason>`. Print `VALIDATION_PASSED` and exit.
4. If it still fails → diagnose the new first failure and go again. Cap
   yourself at 5 iterations. After that, commit progress and print
   `STILL_FAILING: <one-line summary>` so a human can take over.

## Anti-patterns

- Deleting tests to "fix" them.
- Catching errors with empty handlers.
- Wrapping a real bug in `try`/`catch` instead of fixing it.

If you find yourself reaching for any of the above, stop and print
`STILL_FAILING: design issue — needs human review` instead.
