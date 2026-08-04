---
name: lock-task-scope
description: >
  Freezes a feature request into a Scope Lock (In/Out/Forbidden/Acceptance).
  Pipeline step after classify-user-request (and after before-screenshots when UI).
  Use when scoping work, preventing creep, continuing a READY workflow, after
  capture-app-screenshots, or /lock-task-scope.
metadata:
  short-description: "Freeze In/Out scope"
---

# Lock task scope

## Pipeline position

| | |
|--|--|
| **Step** | **2** |
| **Shared map** | [../_shared/feature-work-pipeline.md](../_shared/feature-work-pipeline.md) |
| **Previous** | [capture-app-screenshots](../capture-app-screenshots/SKILL.md) `before` (UI) or [classify-user-request](../classify-user-request/SKILL.md) (non-UI) |
| **Next** | [explore-directions](../explore-directions/SKILL.md) → auto-continue (unless `stop_after: lock-task-scope`) |

### Chain control

1. If no `## Request classification` for this goal: **read and run** [classify-user-request](../classify-user-request/SKILL.md) first.
2. If UI work and no before-screenshots: **warn**; for `full_ui_feature` prefer [capture-app-screenshots](../capture-app-screenshots/SKILL.md) first.
3. On success, no blocking Open questions, and workflow not `scope_only`: **read and run** [explore-directions](../explore-directions/SKILL.md).
4. `scope_only` or user stop: `next: stop`.
5. Blocking Open questions: `wait_for_user`.

## Role

**Only** produce **Scope Lock**. No code, no design pick, no PR, no screenshots.

## When to use

- Pipeline step 2; after before-capture; before any explore/implement
- `/lock-task-scope`, "scope this", "don't do extra"

## When not to use

- Hand off: explore → [explore-directions](../explore-directions/SKILL.md); implement → need [confirm-work-plan](../confirm-work-plan/SKILL.md) first

## Preconditions

- User request (or issue text) exists

## Forbidden

- Product code changes
- Scope expansion "while here"
- Choosing implementation (that is explore + confirm)

## Procedure

```text
Scope Progress:
- [ ] 1. Restate goal
- [ ] 2. In scope
- [ ] 3. Out of scope
- [ ] 4. Forbidden
- [ ] 5. Acceptance
- [ ] 6. Touch budget
- [ ] 7. UI regression set (if UI)
- [ ] 8. Emit Scope Lock + Pipeline footer
- [ ] 9. Continue → explore-directions (if unblocked)
```

### Rules

1. Prefer smaller In scope; ambiguity → Out or questions.
2. Critical product ambiguity → **stop and ask**.
3. UI must list screens, adjacent surfaces, state matrix, overflow risk.

## Output template (required)

```markdown
## Scope Lock
- Goal: …
- Request summary: …

### In scope
- …

### Out of scope
- …

### Forbidden
- Unrelated refactors
- …

### Acceptance
- [ ] …
- [ ] UITest smoke (if UI)
- [ ] After screenshots for screen-ids (if UI)
- [ ] No adjacent crash / obvious overflow (if UI)

### Touch budget
- Expected: …
- Do not touch: …

### UI regression set (if UI)
- Screens: …
- Shared components: …
- States: empty | populated | …
- Adjacent paths: …

### Open questions
- … (or "None")

## Pipeline
- step: 2 lock-task-scope
- status: done|blocked
- next: explore-directions | stop
- action: continue|wait_for_user
```

## Done when

- Scope Lock written; no code changed

## Handoff (must follow)

| Condition | Action |
|-----------|--------|
| Open questions empty / non-blocking | **Read and run** [explore-directions](../explore-directions/SKILL.md) |
| Blocking questions | Wait for user; then re-enter this skill or continue to explore |
| User said skip explore | **Read and run** [confirm-work-plan](../confirm-work-plan/SKILL.md) with skip noted |
