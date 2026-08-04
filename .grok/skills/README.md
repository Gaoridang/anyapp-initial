# anyapp-initial project skills

Single-role skills that **cross-link** and **auto-continue**. **Step 0** classifies the user request and selects a workflow.

## Mandatory intake

1. [classify-user-request](classify-user-request/SKILL.md) → `## Request classification`
2. Only if `status: READY` → open `entry_skill`
3. Enforced by root [`AGENTS.md`](../../AGENTS.md)

Shared map: [_shared/feature-work-pipeline.md](_shared/feature-work-pipeline.md)  
Workflow catalog: [classify-user-request/references/workflows.md](classify-user-request/references/workflows.md)

## Default full UI chain

```text
0 classify-user-request
1 capture-app-screenshots (before)
2 lock-task-scope
3 explore-directions
4 confirm-work-plan
5 implement
6 post-change-review
7 capture-app-screenshots (after)
8 pr-with-screenshots
```

| Step | Skill | Next on success (typical) |
|------|--------|---------------------------|
| 0 | [classify-user-request](classify-user-request/SKILL.md) | workflow.entry_skill |
| 1 | [capture-app-screenshots](capture-app-screenshots/SKILL.md) `before` | lock-task-scope |
| 2 | [lock-task-scope](lock-task-scope/SKILL.md) | explore-directions |
| 3 | [explore-directions](explore-directions/SKILL.md) | confirm-work-plan |
| 4 | [confirm-work-plan](confirm-work-plan/SKILL.md) | implement → post-change-review |
| 5 | implement | post-change-review |
| 6 | [post-change-review](post-change-review/SKILL.md) | capture after or PR |
| 7 | [capture-app-screenshots](capture-app-screenshots/SKILL.md) `after` | pr-with-screenshots |
| 8 | [pr-with-screenshots](pr-with-screenshots/SKILL.md) | stop |

## Chain behavior

- On success: **Read and run** next `SKILL.md` (unless user pauses).
- On missing upstream: jump **backward** (often to classify or the producer skill).
- Footer on each step: `## Pipeline` with `step` / `status` / `next` / `action`.

## Authoring standard

1. One skill = one role  
2. `description` = what + when + pipeline triggers + `/slash`  
3. Lean body + `references/` one level deep  
4. Sibling links in **Pipeline position** + **Handoff**  
5. Stable artifact headings (`## Request classification`, `## Scope Lock`, …)  
6. Paths use `/`  

## Related repo docs

- [AGENTS.md](../../AGENTS.md)
- [docs/ui-test-screenshots.md](../../docs/ui-test-screenshots.md)
- [screenshots/manifest.md](../../screenshots/manifest.md)
