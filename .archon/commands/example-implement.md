---
description: Phase 1 — execute one task from plan.md, then loop or finish
argument-hint: (no arguments — reads $ARTIFACTS_DIR/plan.md)
---

# Implement the next task

**Plan:**         $ARTIFACTS_DIR/plan.md
**Iteration:**    $LOOP_ITERATION    # 1, 2, 3, ... — provided by the loop runner
**Workflow ID:**  $WORKFLOW_ID

You are the IMPLEMENT agent. You're called once per loop iteration. Each call
gets a fresh Claude session — your only memory is the file system, especially
`plan.md` and the current git diff.

---

## Step 1 — Reload state

1. Read `$ARTIFACTS_DIR/plan.md`.
2. Run `git status` and `git diff` to see what previous iterations did.
3. Find the **first unchecked task** (`- [ ]`) in the plan's Tasks section.

## Step 2 — Decide

If every task is checked (`- [x]`):
- Print **only** `ALL_TASKS_COMPLETE` and stop.
- Archon sees the sentinel and exits the loop.

Otherwise, do exactly **one** task this iteration. Do not batch.

## Step 3 — Execute one task

1. Edit the necessary files. Follow existing conventions (`bun:test`,
   strict TS, etc.). No comments unless the *why* is non-obvious.
2. Run `bun test` for the file you touched (fast feedback, narrower than
   `validate.sh`).
3. If tests pass, mark the task done in `plan.md`:
   `- [ ] T2. ...` → `- [x] T2. ...`
4. Stage and commit with a message that names the task:
   ```
   git add -A
   git commit -m "T2: <short description>"
   ```

## Step 4 — Loop control

If you finished the **last** task in the plan, print `ALL_TASKS_COMPLETE`.
Otherwise print:

```
TASK_COMPLETE: T<n>
```

Archon will then start the next iteration with a fresh session.

## Guardrails

- One task per iteration. The loop has `max_iterations: 10` — running over it
  fails the run.
- Don't touch the plan's structure, only flip `[ ]` → `[x]`.
- Don't try to fix validation problems here; that's Phase 2's job.
