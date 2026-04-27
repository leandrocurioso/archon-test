# archon-test — Archon v0.3.9 workflow example

A minimal project that shows the full Archon workflow:

```
plan → implement → validate → review → PR
```

The actual "app" (`src/greet.ts`) is trivial on purpose. Everything interesting
lives in `.archon/`.

## Layout

```
archon-test/
├── src/greet.ts                    # tiny example module — the thing being changed
├── tests/greet.test.ts             # unit test, run by validate.sh
├── validate.sh                     # deterministic gate: typecheck + tests + lint
├── package.json                    # bun project manifest
└── .archon/
    ├── workflows/
    │   └── example-piv-pr.yaml     # the DAG that wires the 5 phases together
    └── commands/                   # one markdown prompt per AI node
        ├── example-plan.md
        ├── example-implement.md
        ├── example-validate.md
        ├── example-review.md
        └── example-create-pr.md
```

## How an Archon run works (mental model)

1. You run `archon workflow run example-piv-pr "add a shout mode to greet"`
   (or ask the agent in chat: `Use the example-piv-pr workflow to ...`).
2. Archon picks `.archon/workflows/example-piv-pr.yaml` and creates an isolated
   git worktree on a branch like `archon/task-shout-mode`.
3. It walks the DAG node by node. Each node is one of:
   - **AI node** (`command:` → a markdown prompt in `.archon/commands/`): a fresh
     Claude session runs the prompt with full tool access.
   - **Bash node** (`bash:`): a deterministic shell command — no AI involved.
   - **Loop node** (`loop:`): repeats until a sentinel (`ALL_TASKS_COMPLETE`,
     `APPROVED`, ...) is emitted, or `max_iterations` is hit.
4. Artifacts (plan, validation report, review notes) land in `$ARTIFACTS_DIR`,
   which downstream nodes read. That's how state flows between fresh sessions.
5. The final node opens a PR and you get a link back.

The whole thing is fire-and-forget — you can close your terminal and the run
continues in the background. Watch progress in the Archon Web UI or `archon run watch`.

## Trying it out

Prereqs: Archon CLI installed (`curl -fsSL https://archon.diy/install | bash`),
Claude Code, `gh` CLI authenticated, and Bun.

```bash
# 1. Install deps for the toy project
bun install

# 2. Confirm the workflow file is discovered
archon workflow list | grep example-piv-pr

# 3. Run it. The argument becomes $ARGUMENTS in the plan command.
archon workflow run example-piv-pr "Add a shout(name) function that returns the greeting in uppercase"

# 4. Watch it
archon workflow status    # or open the Web UI with `archon serve`
```

When it finishes you'll get a PR URL with the implementation, validation log,
and review comments attached.

## Where to look next

- **`.archon/workflows/example-piv-pr.yaml`** — read top to bottom. The comments
  walk through every node type and option Archon supports.
- **`.archon/commands/example-plan.md`** — shows the prompt-as-code pattern:
  YAML frontmatter declares the contract, the body is the system prompt.
- **`validate.sh`** — the deterministic gate. Real projects put typecheck,
  tests, lint, and any custom checks here. Exit non-zero = workflow stops.

## Customising for your real project

1. Copy `.archon/` into your repo.
2. Rename the workflow (`name:` field) to something like `myproj-feature`.
3. Edit each command's prompt to match your codebase's conventions
   (test framework, validation script, PR template, branch naming).
4. Update `validate.sh` to call your real test/lint commands.
5. Commit `.archon/` — your whole team now runs the same process.
