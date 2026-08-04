---
name: explore-directions
description: >
  Explores multiple implementation directions with read-only subagents and
  compares tradeoffs without editing code. Use after Scope Lock, when choosing
  an approach, for design options, or when the user runs /explore-directions.
metadata:
  short-description: "Read-only option exploration"
---

# Explore directions

## Role

**Only** produce 2–3 implementation options inside the Scope Lock. Does not freeze the plan, write product code, or capture screenshots.

## When to use

- Scope Lock exists (from `/lock-task-scope`)
- User wants options, tradeoffs, or `/explore-directions`

## When not to use

- Scope is still vague → send back to `/lock-task-scope`
- Plan already confirmed and user only wants implementation
- Security/PR/screenshot tasks

## Preconditions

- A **Scope Lock** is available in the conversation
- If missing: run or request `/lock-task-scope` first and **stop**

## Forbidden

- Editing, creating, or deleting project source files
- Committing, pushing, or opening PRs
- "Just implementing the obvious one" mid-exploration
- Expanding beyond Scope Lock In-scope items

## Procedure

```text
Explore Progress:
- [ ] 1. Load Scope Lock; reject out-of-scope ideas
- [ ] 2. Spawn 2–3 read-only explorers (parallel when possible)
- [ ] 3. Score options (fit, risk, touch size, UI crash/overflow)
- [ ] 4. Emit comparison table + provisional recommendation
- [ ] 5. Stop (no implementation)
```

### Explorer setup

Use subagents with **read-only** capability when available (`explore` / read-only mode).

Suggested angles (adapt to task; keep ≤3):

| Agent | Angle |
|-------|--------|
| A | Minimal diff / smallest touch budget |
| B | Clarity & maintainability within scope |
| C | Platform-idiomatic SwiftUI / testability (if UI) |

Each agent must return:

- Approach summary (5–10 lines)
- Files likely touched
- Risks (crash, overflow, data, scope creep)
- UITest / screenshot impact (if UI)
- Effort: S / M / L
- Scope fit: full | partial | violates

### Scoring (main agent)

Prefer options that:

1. Stay inside Scope Lock
2. Minimize adjacent crash surface
3. Keep UITest/screenshot updates proportional
4. Avoid new dependencies unless In scope

## Output template (required)

```markdown
## Direction exploration
- Scope goal: …
- Options considered: N

| Option | Summary | Touch | UI risk | Tests/shots | Effort | Scope fit |
|--------|---------|-------|---------|-------------|--------|-----------|
| A | … | … | … | … | S/M/L | full/partial |
| B | … | … | … | … | S/M/L | … |
| C | … | … | … | … | S/M/L | … |

### Provisional recommendation
- Option: …
- Why: …
- Residual risks: …

### Rejected / deferred
- …
```

## Done when

- Comparison table + provisional recommendation exist
- **Zero** product code changes from this skill

## Handoff

→ `/confirm-work-plan` (orchestrator freezes one option)  
Do not start coding until Confirmed Plan exists.
