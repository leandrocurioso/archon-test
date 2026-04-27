---
description: Phase 4 — push the branch and open a pull request
argument-hint: (no arguments)
---

# Create the pull request

**Plan:**   $ARTIFACTS_DIR/plan.md
**Review:** $ARTIFACTS_DIR/review.md
**Branch:** $WORKFLOW_BRANCH    # e.g. archon/task-shout-mode

You are the PR agent. By the time you run, code is committed, validation has
passed, and a review exists. Your only job is to publish.

---

## Step 1 — Sanity check

1. `git status` — working tree must be clean (everything committed).
2. `git log --oneline $(git merge-base HEAD origin/main)..HEAD` — confirm there
   are commits to push.
3. `gh auth status` — Archon's setup wizard already configured `gh`; this just
   confirms.

If anything is off, **stop** and print `PR_BLOCKED: <reason>`. Don't try to
auto-fix git state.

## Step 2 — Push

```
git push -u origin "$WORKFLOW_BRANCH"
```

## Step 3 — Open the PR

Use `gh pr create` with the title and body taken from the plan + review.

Title: short, imperative, derived from the plan's first heading (e.g.
`Add shout() mode to greet`).

Body — use this template via heredoc:

```markdown
## Summary
<2–3 bullets, taken from plan.md "Goal">

## Plan
<paste plan.md verbatim under a collapsed details block>

## Validation
- `./validate.sh` exit 0 (typecheck + tests).
- See `$ARTIFACTS_DIR/validation.log`.

## Self-review
<paste review.md "Findings" section. If there were BLOCKERs, list what
was decided about them.>

🤖 Generated with [Archon](https://archon.diy)
```

Mark the PR ready (not draft) **only** if the review verdict is `APPROVE`.
Otherwise open it as draft.

## Step 4 — Report

Print only:

```
PR_CREATED: <pr-url>
```

Archon captures that line and shows it in the run summary, the Web UI, and
whichever platform kicked off the workflow (CLI, Slack, Telegram, GitHub).
