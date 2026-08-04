---
name: lock-task-scope
description: >
  Freezes a single feature request into an explicit Scope Lock (In / Out /
  Forbidden / Acceptance). Use before exploration or implementation, when the
  user wants scope control, to prevent scope creep, or runs /lock-task-scope.
metadata:
  short-description: "Freeze In/Out scope"
---

# Lock task scope

## Role

**Only** turn the user request into a written **Scope Lock**. Does not explore designs, edit code, capture screenshots, or open PRs.

## When to use

- Immediately after clarifying a feature/bug request (and after before-screenshots if UI work)
- User says "scope this", "don't do extra work", or `/lock-task-scope`
- Before `/explore-directions` or any implementation

## When not to use

- Implementation, multi-option design exploration, review, PR

## Preconditions

- A user request (or linked issue text) exists
- If UI change: prefer that before screenshots already exist; if missing, note residual risk but still lock scope if the user wants to proceed

## Forbidden

- Writing or modifying product code
- Expanding scope "while we're here"
- Choosing an implementation approach (that is `/explore-directions` + `/confirm-work-plan`)

## Procedure

```text
Scope Progress:
- [ ] 1. Restate goal in one sentence
- [ ] 2. List In scope (concrete deliverables)
- [ ] 3. List Out of scope
- [ ] 4. List Forbidden moves
- [ ] 5. Acceptance criteria
- [ ] 6. Touch budget (files/areas)
- [ ] 7. UI regression set (if UI)
- [ ] 8. Emit Scope Lock; stop for confirmation if ambiguous
```

### Rules

1. **Prefer smaller In scope.** Ambiguous items go to Out or to explicit questions.
2. If critical ambiguity blocks acceptance criteria: **stop and ask** (do not invent product decisions).
3. UI changes must include:
   - Screens/components touched
   - Adjacent surfaces that must not crash
   - State matrix for UITests/screenshots (`empty`, `populated`, … as applicable)
   - Overflow/clipping as acceptance risk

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
- Dependency adds (unless listed in In)
- …

### Acceptance
- [ ] …
- [ ] UITest smoke pass (if UI)
- [ ] Screenshots after for listed screen-ids (if UI)
- [ ] No adjacent crash / obvious overflow (if UI)

### Touch budget
- Expected areas/files: …
- Do not touch: …

### UI regression set (if UI)
- Screens: …
- Shared components: …
- States: empty | populated | …
- Adjacent paths: …

### Open questions
- … (or "None")
```

## Done when

- Scope Lock is written in the conversation (and optionally saved if the user asked)
- No code changed

## Handoff

→ `/explore-directions` with this Scope Lock as input  
(If user skips exploration: still require `/confirm-work-plan` before coding.)
