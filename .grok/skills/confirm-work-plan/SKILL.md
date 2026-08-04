---
name: confirm-work-plan
description: >
  Orchestrator reviews Scope Lock and exploration options, freezes a Confirmed
  Plan, and gates implementation. Use after explore-directions, before coding,
  when finalizing an approach, or when the user runs /confirm-work-plan.
metadata:
  short-description: "Freeze plan; gate implement"
---

# Confirm work plan

## Role

**Only** synthesize Scope Lock + exploration into a **Confirmed Plan** and grant or deny the implementation gate. Does not implement the plan (except trivial clarifying doc notes if the user asks). Does not open PRs or take screenshots.

## When to use

- Exploration output exists
- User asks to pick an approach, lock the plan, or `/confirm-work-plan`
- Before any non-trivial code change for the request

## When not to use

- No Scope Lock / no options yet
- Mid-implementation re-planning without user intent (pause and re-scope instead)

## Preconditions

1. **Scope Lock** present
2. **Direction exploration** present (or user explicitly skipped exploration and supplied a single approach—note that skip in the plan)
3. If either missing: **stop** and point to the prior skill

## Forbidden

- Implementing features in this skill turn
- Quietly widening scope
- Approving options that violate Scope Lock Forbidden/Out

## Procedure

```text
Confirm Progress:
- [ ] 1. Re-read Scope Lock; drop out-of-scope option pieces
- [ ] 2. Pick one option (or hybrid still inside scope)
- [ ] 3. Write step-by-step plan + file list
- [ ] 4. Define verification DoD (build/CI/UITest/shots)
- [ ] 5. UI DoD if UI: adjacent crash + overflow + UITest + after shots
- [ ] 6. Flag user approval needs (deps, UX, risk)
- [ ] 7. Emit Confirmed Plan + IMPLEMENTATION GATE
```

### Decision rules

- Default to the provisional recommendation **only if** it fully fits scope
- Prefer smaller touch budget when quality is equal
- If two options remain close and UX/product judgment is required: **ask the user** before gating

### User approval required when

- New third-party dependency
- Navigation/IA change affecting multiple tabs
- Data model migration
- Anything previously listed under Open questions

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
- path — change type (add/edit)

### Verification / DoD
- [ ] Behavior: …
- [ ] Scope: no Out/Forbidden changes
- [ ] UITest smoke (CI) if UI
- [ ] Screenshot scenarios updated if new screens/states
- [ ] post-change-review pass
- [ ] after screenshots for: <screen-id list>
- [ ] PR with before/after evidence

### Risks
- …

### IMPLEMENTATION GATE
- status: OPEN | BLOCKED
- reason: …
```

Only set `OPEN` when the plan is coherent and scope-safe.  
`BLOCKED` if waiting on user answers.

## Done when

- Confirmed Plan emitted with gate status
- No product implementation performed by this skill

## Handoff

- If `OPEN`: main agent implements **only** this plan (normal coding turn, not a skill)
- After implementation: `/post-change-review`
- Do not capture after-screenshots until review allows
