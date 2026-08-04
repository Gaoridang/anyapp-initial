# anyapp-initial project skills

Single-role skills that **cross-link** so the agent can chain the full feature flow without the user re-invoking every step.

## Chain behavior

1. Each skill has **Pipeline position** (previous / next / step number).
2. On success, the skill says **Read and run** the next `SKILL.md` (auto-continue).
3. On missing upstream artifacts, it jumps **backward** to the prior skill.
4. Shared map: [_shared/feature-work-pipeline.md](_shared/feature-work-pipeline.md)
5. Every skill ends with a `## Pipeline` footer (`step`, `status`, `next`, `action`).

```text
capture (before) → lock-task-scope → explore-directions → confirm-work-plan
  → implement → post-change-review → capture (after) → pr-with-screenshots
```

| Step | Skill | Next on success |
|------|--------|-----------------|
| 1 | [capture-app-screenshots](capture-app-screenshots/SKILL.md) `before` | lock-task-scope |
| 2 | [lock-task-scope](lock-task-scope/SKILL.md) | explore-directions |
| 3 | [explore-directions](explore-directions/SKILL.md) | confirm-work-plan |
| 4 | [confirm-work-plan](confirm-work-plan/SKILL.md) | implement → post-change-review |
| 5 | implement (not a skill) | post-change-review |
| 6 | [post-change-review](post-change-review/SKILL.md) | capture after (UI) or PR |
| 7 | [capture-app-screenshots](capture-app-screenshots/SKILL.md) `after` | pr-with-screenshots |
| 8 | [pr-with-screenshots](pr-with-screenshots/SKILL.md) | stop |

Pause when: user says stop, GATE FAIL/BLOCKED, CI fail, or blocking questions.

## Authoring standard (robust SKILL.md)

1. **One skill = one verb/role**
2. **`description`** — what + when + pipeline triggers + `/slash`
3. **Lean body** + **progressive disclosure** (`references/`, one level deep)
4. **Freedom ∝ fragility**
5. **Gates** — Preconditions / Forbidden / Done / Handoff with file links to siblings
6. **Checklists + output templates** named so the next skill can find them (`## Scope Lock`, etc.)
7. **Paths use `/`**
8. **Cross-links** — relative links to sibling `SKILL.md` and `_shared/feature-work-pipeline.md`

## Related repo docs

- [docs/ui-test-screenshots.md](../../docs/ui-test-screenshots.md)
- [screenshots/manifest.md](../../screenshots/manifest.md)
