---
name: explore-directions
description: >
  Explores 2–3 implementation directions with read-only subagents; no code edits.
  Pipeline step after lock-task-scope and before confirm-work-plan. Use after Scope
  Lock, for design options, continuing the feature pipeline, or /explore-directions.
metadata:
  short-description: "Read-only option exploration"
---

# Explore directions

## Pipeline position

| | |
|--|--|
| **Step** | **3** |
| **Shared map** | [../_shared/feature-work-pipeline.md](../_shared/feature-work-pipeline.md) |
| **Previous** | [lock-task-scope](../lock-task-scope/SKILL.md) — requires `## Scope Lock` |
| **Next** | [confirm-work-plan](../confirm-work-plan/SKILL.md) → auto-continue |

### Chain control

1. No Scope Lock in conversation → **do not invent scope**. **Read and run** [lock-task-scope](../lock-task-scope/SKILL.md) first, then return here.
2. On success: **read and run** [confirm-work-plan](../confirm-work-plan/SKILL.md) unless user asked only for options.
3. Never implement from this skill.

## Role

**Only** compare options inside Scope Lock. No plan freeze, no product code, no screenshots.

## When to use

- Pipeline step 3; user wants tradeoffs; `/explore-directions`

## When not to use

- Vague request → [lock-task-scope](../lock-task-scope/SKILL.md)
- Coding → only after [confirm-work-plan](../confirm-work-plan/SKILL.md) OPEN

## Preconditions

- `## Scope Lock` present (from previous skill or chat)

## Forbidden

- Edit/delete source; commit; push; PR
- Implementing the "obvious" option mid-explore
- Leaving Scope Lock

## Procedure

```text
Explore Progress:
- [ ] 1. Load Scope Lock
- [ ] 2. 2–3 read-only explorers (parallel if possible)
- [ ] 3. Score options
- [ ] 4. Emit comparison + provisional recommendation
- [ ] 5. Pipeline footer → confirm-work-plan
```

### Explorers (≤3)

| Agent | Angle |
|-------|--------|
| A | Minimal diff |
| B | Clarity within scope |
| C | SwiftUI/testability (if UI) |

Each returns: summary, files, risks, UITest/shot impact, effort S/M/L, scope fit.

### Scoring

Prefer: in-scope → low crash surface → proportional tests/shots → no new deps unless In scope.

## Output template (required)

```markdown
## Direction exploration
- Scope goal: …
- Options considered: N

| Option | Summary | Touch | UI risk | Tests/shots | Effort | Scope fit |
|--------|---------|-------|---------|-------------|--------|-----------|
| A | … | … | … | … | S/M/L | full/partial |
| B | … | … | … | … | S/M/L | … |

### Provisional recommendation
- Option: …
- Why: …
- Residual risks: …

### Rejected / deferred
- …

## Pipeline
- step: 3 explore-directions
- status: done|blocked
- next: confirm-work-plan | lock-task-scope | stop
- action: continue|wait_for_user
```

## Done when

- Table + provisional recommendation; **zero** product code changes

## Handoff (must follow)

| Condition | Action |
|-----------|--------|
| Success | **Read and run** [confirm-work-plan](../confirm-work-plan/SKILL.md) |
| Missing Scope Lock | **Read and run** [lock-task-scope](../lock-task-scope/SKILL.md) |
| User: options only | `next: stop` |
