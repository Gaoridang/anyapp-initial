# Feature work pipeline (shared)

Single-role skills chained in order. The agent is the orchestrator: after a skill **Done when** succeeds, **read and follow the next skill's SKILL.md** in the same turn unless the user pauses or a gate is BLOCKED/FAIL.

## Step 0 is mandatory

**Always** start with [classify-user-request](../classify-user-request/SKILL.md) unless a valid `## Request classification` for the same goal already exists (see root `AGENTS.md`).

Classification picks a `workflow_id` and `entry_skill`. Do not assume full UI pipeline for every message.

## Full chain (full_ui_feature)

```text
0 classify-user-request                      [.grok/skills/classify-user-request/SKILL.md]
1 capture-app-screenshots (phase=before)     [.grok/skills/capture-app-screenshots/SKILL.md]
2 lock-task-scope                            [.grok/skills/lock-task-scope/SKILL.md]
3 explore-directions                         [.grok/skills/explore-directions/SKILL.md]
4 confirm-work-plan                          [.grok/skills/confirm-work-plan/SKILL.md]
5 [implement]                                (not a skill — only Confirmed Plan)
6 post-change-review                         [.grok/skills/post-change-review/SKILL.md]
7 capture-app-screenshots (phase=after)      [.grok/skills/capture-app-screenshots/SKILL.md]
8 pr-with-screenshots                        [.grok/skills/pr-with-screenshots/SKILL.md]
```

Non-UI (`full_non_ui_feature`): skip steps 1 and 7; still do 0→2→3→4→5→6→8.

Workflow catalog: [../classify-user-request/references/workflows.md](../classify-user-request/references/workflows.md).

## Chain rules

1. **Do not skip forward** past a failed precondition. Jump **backward** to the missing skill, finish it, then resume.
2. **Do not merge roles.** Finish the current skill's output template, then open the next SKILL.md.
3. **Auto-continue** when gate is success/OPEN/PASS* and the user did not say "stop here" / "wait".
4. **Pause** on: clarifying questions, OPEN questions, GATE FAIL/BLOCKED, CI failure, missing `gh` auth.
5. Every skill response ends with:

```markdown
## Pipeline
- step: <n> <skill-name>
- status: done | blocked | failed
- next: <skill-name or implement or stop>
- action: continue | wait_for_user | fix_then_retry
```

## Entry points

| User intent | First action |
|-------------|--------------|
| Anything in-repo work | **0 classify-user-request** |
| After READY + full UI | 1 capture before |
| After READY + non-UI feature | 2 lock-task-scope |
| After READY + review only | 6 post-change-review |
| After READY + PR only | 8 pr-with-screenshots |
| After READY + capture only | 1 or 7 with phase |

Do **not** jump to steps 2–8 without step 0 unless classification already exists for this goal.

## Artifact handoff (what next skill expects)

| From | Artifact name in chat |
|------|------------------------|
| classify-user-request | `## Request classification` |
| capture before/after | `## Screenshot capture result` |
| lock-task-scope | `## Scope Lock` |
| explore-directions | `## Direction exploration` |
| confirm-work-plan | `## Confirmed Plan` + IMPLEMENTATION GATE |
| implement | git diff / commits |
| post-change-review | `## Post-change review` + GATE |
| pr-with-screenshots | `## PR created` |
