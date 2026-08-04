# Feature work pipeline (shared)

Single-role skills chained in order. The agent is the orchestrator: after a skill **Done when** succeeds, **read and follow the next skill's SKILL.md** in the same turn unless the user pauses or a gate is BLOCKED/FAIL.

## Full chain

```text
1 capture-app-screenshots (phase=before)     [.grok/skills/capture-app-screenshots/SKILL.md]
2 lock-task-scope                            [.grok/skills/lock-task-scope/SKILL.md]
3 explore-directions                         [.grok/skills/explore-directions/SKILL.md]
4 confirm-work-plan                          [.grok/skills/confirm-work-plan/SKILL.md]
5 [implement]                                (not a skill — only Confirmed Plan)
6 post-change-review                         [.grok/skills/post-change-review/SKILL.md]
7 capture-app-screenshots (phase=after)      [.grok/skills/capture-app-screenshots/SKILL.md]
8 pr-with-screenshots                        [.grok/skills/pr-with-screenshots/SKILL.md]
```

Non-UI (no visual change): skip steps 1 and 7; still do 2→3→4→5→6→8. Note skips in outputs.

## Chain rules

1. **Do not skip forward** past a failed precondition. Jump **backward** to the missing skill, finish it, then resume.
2. **Do not merge roles.** Finish the current skill's output template, then open the next SKILL.md.
3. **Auto-continue** when gate is success/OPEN/PASS* and the user did not say "stop here" / "wait".
4. **Pause** on: user questions, OPEN questions, GATE FAIL/BLOCKED, CI failure, missing `gh` auth.
5. Every skill response ends with:

```markdown
## Pipeline
- step: <n> <skill-name>
- status: done | blocked | failed
- next: <skill-name or implement or stop>
- action: continue | wait_for_user | fix_then_retry
```

## Entry points

| User intent | Start at |
|-------------|----------|
| Full feature / "파이프라인" / "처음부터" | 1 (UI) or 2 (non-UI) |
| Scope only | 2 |
| Options only | 3 (requires Scope Lock) |
| Lock plan / start coding | 4 |
| Review my diff | 6 |
| Screenshots only | 1 or 7 with phase |
| Open PR | 8 (requires prior gates) |

## Artifact handoff (what next skill expects)

| From | Artifact name in chat |
|------|------------------------|
| capture before/after | `## Screenshot capture result` |
| lock-task-scope | `## Scope Lock` |
| explore-directions | `## Direction exploration` |
| confirm-work-plan | `## Confirmed Plan` + IMPLEMENTATION GATE |
| implement | git diff / commits |
| post-change-review | `## Post-change review` + GATE |
| pr-with-screenshots | `## PR created` |
