---
name: confirm-work-plan
description: >
  Freezes Scope Lock + exploration into a Confirmed Plan and opens or blocks the
  implementation gate. Pipeline step after explore-directions and before coding.
  Use when finalizing approach, continuing a READY workflow from classify-user-request,
  or /confirm-work-plan.
metadata:
  short-description: "Freeze plan; gate implement"
---

# Confirm work plan

## Pipeline position

| | |
|--|--|
| **Step** | **4** |
| **Shared map** | [../_shared/feature-work-pipeline.md](../_shared/feature-work-pipeline.md) |
| **Previous** | [explore-directions](../explore-directions/SKILL.md) (or user skip) |
| **Next** | **Implement** (not a skill), then [post-change-review](../post-change-review/SKILL.md) |

### Chain control

1. No classification for this goal → [classify-user-request](../classify-user-request/SKILL.md).
2. Missing Scope Lock → [lock-task-scope](../lock-task-scope/SKILL.md).
3. Missing exploration and user did not skip → [explore-directions](../explore-directions/SKILL.md).
4. GATE `OPEN` and user did not pause: **implement** only the Confirmed Plan, then **read and run** [post-change-review](../post-change-review/SKILL.md).
5. GATE `BLOCKED`: `wait_for_user` — no coding.

## Role

**Only** emit **Confirmed Plan** + IMPLEMENTATION GATE. This skill's body does not write feature code; after OPEN, the **same agent** implements as the next pipeline micro-step (labeled implement), then must enter post-change-review.

## When to use

- Pipeline step 4; before non-trivial coding; `/confirm-work-plan`

## When not to use

- No scope/options yet — go backward in chain

## Preconditions

1. `## Scope Lock`
2. `## Direction exploration` **or** explicit user skip (record in plan)
3. Else: stop and run the missing prior skill

## Forbidden

- Coding inside the "confirm" reasoning before GATE OPEN is written
- Widening scope
- Approving Out/Forbidden options

## Procedure

```text
Confirm Progress:
- [ ] 1. Re-read Scope Lock
- [ ] 2. Pick option (or in-scope hybrid)
- [ ] 3. Steps + file list
- [ ] 4. DoD (CI/UITest/shots/review/PR)
- [ ] 5. User approval flags
- [ ] 6. Emit Confirmed Plan + GATE
- [ ] 7. If OPEN → implement → post-change-review
```

### Decision rules

- Use provisional recommendation only if full scope fit
- Prefer smaller touch when equal quality
- Close product calls → ask user before OPEN

### User approval required when

- New dependency, multi-tab IA, data migration, prior Open questions

## Output template (required)

```markdown
## Confirmed Plan
- Chosen option: …
- Rationale: …
- Explicitly not doing: …

### Steps
1. …
2. …

### Files (expected)
- path — add/edit

### Verification / DoD
- [ ] Behavior: …
- [ ] Scope respected
- [ ] UITest smoke if UI
- [ ] Screenshot scenarios if needed
- [ ] post-change-review pass
- [ ] after screenshots for: <ids>
- [ ] PR with evidence

### Risks
- …

### IMPLEMENTATION GATE
- status: OPEN | BLOCKED
- reason: …

## Pipeline
- step: 4 confirm-work-plan
- status: done|blocked
- next: implement | explore-directions | lock-task-scope | stop
- action: continue|wait_for_user
```

## Done when

- Confirmed Plan + gate emitted

## Handoff (must follow)

| GATE | Action |
|------|--------|
| OPEN | Implement **only** this plan → then **read and run** [post-change-review](../post-change-review/SKILL.md) |
| BLOCKED | Wait; do not implement |
| User pauses after plan | `next: stop` until they say proceed |

### Implement micro-step (between skills)

- Not a separate skill file
- Touch only files in Confirmed Plan
- No drive-by refactors
- When behavior matches DoD: enter [post-change-review](../post-change-review/SKILL.md) without waiting for a second user message (unless user asked to review plan first)
