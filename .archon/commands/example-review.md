---
description: Phase 3 — review the diff against the plan, write review.md
argument-hint: (no arguments)
---

# Code review

**Plan:**           $ARTIFACTS_DIR/plan.md
**Validation log:** $ARTIFACTS_DIR/validation.log
**Output:**         $ARTIFACTS_DIR/review.md

You are the REVIEW agent. You read; you do not edit. Editing happens in a
later workflow node if the user requests follow-up. Keeping review and
fix-up separate keeps the review honest.

---

## Step 1 — Read the diff

```
git diff $(git merge-base HEAD origin/main)..HEAD
```

Plus:
- `$ARTIFACTS_DIR/plan.md` — what was promised.
- `$ARTIFACTS_DIR/validation.log` — what was verified.

## Step 2 — Score against the rubric

For each item, mark **OK / ISSUE / SKIP** with one sentence of evidence:

1. **Plan adherence** — did every checked task land? Anything outside scope?
2. **Tests** — does the new behaviour have a test that would fail without
   the implementation? Edge cases covered?
3. **Error handling** — only at boundaries (user input, IO). No fallbacks
   for impossible conditions.
4. **Comments** — are remaining comments load-bearing (a *why*) or noise?
5. **Naming / API** — does the public surface match repo conventions?
6. **Dead code / leftovers** — TODOs, commented-out code, unused imports.

## Step 3 — Write review.md

Write `$ARTIFACTS_DIR/review.md`:

```markdown
# Review: <plan title>

**Verdict:** APPROVE | REQUEST_CHANGES | BLOCK

## Summary
<2–3 sentences>

## Findings
### [BLOCKER] <title>
File: `src/foo.ts:42`
<what's wrong, what should change>

### [SUGGESTION] <title>
...

## Out-of-scope follow-ups
- <things worth a separate PR>
```

Use **BLOCKER** sparingly — only for correctness, security, or plan deviation.
Use **SUGGESTION** for style / refactor opinions.

## Final output

Print only:

```
REVIEW_READY: $ARTIFACTS_DIR/review.md
VERDICT: <APPROVE|REQUEST_CHANGES|BLOCK>
```
