---
name: post-change-review
description: >
  Reviews the diff for scope drift, security, UI adjacent crash, and overflow
  using code analysis and UITest/CI signals. Pipeline step after implement and
  before after-screenshots/PR. Use after coding, review_only workflow from
  classify-user-request, before PR, or /post-change-review.
metadata:
  short-description: "Scope, security, UI crash/overflow"
---

# Post-change review

## Pipeline position

| | |
|--|--|
| **Step** | **6** |
| **Shared map** | [../_shared/feature-work-pipeline.md](../_shared/feature-work-pipeline.md) |
| **Previous** | Implement (after [confirm-work-plan](../confirm-work-plan/SKILL.md) OPEN) |
| **Next (UI)** | [capture-app-screenshots](../capture-app-screenshots/SKILL.md) `phase=after` → then PR |
| **Next (non-UI)** | [pr-with-screenshots](../pr-with-screenshots/SKILL.md) (shots N/A) |

### Chain control

1. Prefer `## Request classification` (e.g. `review_only` vs full chain). If missing, classify lightly or proceed with reduced confidence.
2. No meaningful diff → stop.
3. GATE **FAIL** → fix → **re-run this skill** (no after-capture / PR).
4. GATE **PASS** or **PASS_WITH_WARNINGS**:
   - `review_only` stop_after → `next: stop` unless user asks for PR
   - UI full chain → [capture-app-screenshots](../capture-app-screenshots/SKILL.md) `phase=after`
   - non-UI → [pr-with-screenshots](../pr-with-screenshots/SKILL.md)
5. Do not open PR from this skill.

## Role

**Only** review + GATE report. Optional fix suggestions; apply fixes only if user wants now, then re-GATE.

## When to use

- Pipeline step 6; after implement; before after-shots/PR; `/post-change-review`

## When not to use

- No changes; pure capture/scope tasks

## Preconditions

- Diff vs base available
- Prefer Scope Lock + Confirmed Plan in chat

## Forbidden

- Opening PRs
- Large unrelated refactors
- Claiming CI green without evidence when UI changed
- Skipping UI adjacent section when UI files changed

## Procedure

```text
Review Progress:
- [ ] 1. Collect diff
- [ ] 2. Scope
- [ ] 3. Security
- [ ] 4. UI adjacent (if UI) — references/ui-adjacent-checklist.md
- [ ] 5. CI/UITest signals
- [ ] 6. Emit report + GATE + Pipeline
- [ ] 7. Continue next skill if PASS*
```

### Diff commands

```powershell
git status -sb
git diff
git diff --cached
git log --oneline origin/main..HEAD
git diff origin/main...HEAD
```

### Axes (summary)

- **Scope:** Out/Forbidden in diff → blocker
- **Security:** secrets, PII logs, ATS, over-broad permissions → blocker if real
- **UI:** fan-out, state matrix, crash/overflow — [references/ui-adjacent-checklist.md](references/ui-adjacent-checklist.md)
- **CI:** `gh run list` (no local xcodebuild); failed smoke on head → blocker

### Role boundaries

| Concern | Here | Elsewhere |
|---------|------|-----------|
| Security / scope / UI crash-overflow | yes | |
| Full verify loop | no | `/check-work` |
| Maintainability deep dive | no | `/code-review` |

## Output template (required)

```markdown
## Post-change review
- base: …
- head: …
- UI change: yes|no

### Scope
- verdict: pass|warn|blocker
- notes: …

### Security
- verdict: pass|warn|blocker
- notes: …

### UI adjacent crash / overflow
- verdict: pass|warn|blocker|n/a
- surfaces: …
- states considered: …
- notes: …

### CI / UITest
- verdict: pass|warn|blocker|n/a
- evidence: …

### GATE
- status: PASS | PASS_WITH_WARNINGS | FAIL
- blockers: …
- warnings: …

## Pipeline
- step: 6 post-change-review
- status: done|failed
- next: capture-app-screenshots | pr-with-screenshots | implement | stop
- action: continue|fix_then_retry|wait_for_user
```

## Done when

- Report + GATE emitted

## Handoff (must follow)

| GATE | Action |
|------|--------|
| FAIL | Fix → re-run **this** skill |
| PASS* + UI | **Read and run** [capture-app-screenshots](../capture-app-screenshots/SKILL.md) `phase=after` |
| PASS* + non-UI | **Read and run** [pr-with-screenshots](../pr-with-screenshots/SKILL.md) |
