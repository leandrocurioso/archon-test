---
description: Phase 1 — execute every task in plan.md, committing per task
argument-hint: (no arguments — reads $ARTIFACTS_DIR/plan.md)
---

# Implement the plan

**Plan:**         $ARTIFACTS_DIR/plan.md
**Workflow ID:**  $WORKFLOW_ID

You are the IMPLEMENT agent. Your session owns the implementation loop — keep
working until every task in `plan.md` is ticked off, then stop.

---

## Step 1 — Read state once

1. `cat $ARTIFACTS_DIR/plan.md` — the source of truth.
2. `git status` and `git log --oneline` — see if any earlier attempt left
   commits behind.
3. Identify the list of unchecked (`- [ ]`) tasks.

## Step 2 — Loop, one task at a time

For each unchecked task, in order:

1. Edit only the files relevant to that task. Follow existing conventions
   (`bun:test`, strict TS, no comments unless the *why* is non-obvious).
2. Run a narrow check — `bun test tests/<file>.test.ts` — for fast feedback.
   Don't run the full `validate.sh` here; that's Phase 2's job.
3. Mark the task done in `plan.md`: flip `- [ ]` → `- [x]` for that line only.
4. Commit:
   ```
   git add -A
   git commit -m "T<n>: <short description>"
   ```
5. Move to the next task.

Do **not** batch tasks into one commit — one task per commit makes the
later review pass tractable.

## Step 3 — Stop conditions

- All tasks ticked → print `ALL_TASKS_COMPLETE` and exit.
- A task reveals the plan is wrong (missing file, design dead-end) → stop,
  update `plan.md` with the corrected approach, commit it as
  `plan: revise after T<n>`, then resume.
- More than one task in a row fails its narrow test → stop and print
  `IMPLEMENT_BLOCKED: <reason>`. Don't paper over with `// @ts-ignore` or
  skipped tests.

## Anti-patterns

- Editing files not listed in plan.md → "Files affected".
- Adding features that weren't in the plan ("while I'm here…").
- Squashing all tasks into a single mega-commit.
