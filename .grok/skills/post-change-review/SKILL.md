---
name: post-change-review
description: >
  Reviews implemented changes for scope drift, security issues, UI adjacent
  crash risk, and overflow/layout problems using diff analysis plus UITest/CI
  signals. Use after implementation, before after-screenshots/PR, for security
  or UI crash review, or when the user runs /post-change-review.
metadata:
  short-description: "Scope, security, UI crash/overflow"
---

# Post-change review

## Role

**Only** review the current change set and produce a pass/fail gate report. Does not implement features, take screenshots, or open PRs. May suggest minimal fixes; applying fixes is a separate implementation turn unless the user asks to fix now.

## When to use

- Implementation against a Confirmed Plan is done (or user asks for a review)
- Before `/capture-app-screenshots` with `phase=after`
- Before `/pr-with-screenshots`
- User asks for security / crash / overflow review or `/post-change-review`

## When not to use

- No code changes to review
- Pure screenshot or scope-lock tasks

## Preconditions

- Git diff available (`git diff`, staged, and/or commits on branch vs base)
- Scope Lock and/or Confirmed Plan available when this work used the pipeline; if missing, review against the user request only and note reduced confidence

## Forbidden

- Opening PRs
- Large refactors under the guise of review
- Claiming CI green without checking runs/logs when UI was changed
- Skipping the UI adjacent section when UI files changed

## Procedure

```text
Review Progress:
- [ ] 1. Collect diff vs base branch
- [ ] 2. Scope axis
- [ ] 3. Security axis
- [ ] 4. UI adjacent crash + overflow (if UI)
- [ ] 5. CI/UITest signals (if UI or tests changed)
- [ ] 6. Optional: point to /check-work or /code-review (do not merge their roles)
- [ ] 7. Emit report + GATE
```

### 1. Collect diff

```powershell
git status -sb
git diff
git diff --cached
git log --oneline origin/main..HEAD
git diff origin/main...HEAD
```

(Adjust base if default branch differs.)

### 2. Scope axis

- Every changed file maps to Confirmed Plan / In scope?
- Forbidden/Out items introduced? → **blocker**

### 3. Security axis

Check for:

- Secrets, API keys, certificates, `.p8` / passwords in diff
- Logging of PII/tokens
- Insecure URL loads / ATS exceptions without justification
- Over-broad permissions or keychain misuse

Any confirmed secret in repo → **blocker**

### 4. UI adjacent crash + overflow (required if UI)

Read [references/ui-adjacent-checklist.md](references/ui-adjacent-checklist.md) and complete it.

Minimum:

- Fan-out: shared components, navigation entry points, parent/child screens
- State matrix: empty / loading / error / populated as applicable
- Force unwraps, unsafe casts, unstable `ForEach` ids, index-after-delete
- Overflow: clipping, non-hittable primary actions, frame issues in changed views
- UITest coverage still matches new behavior?

### 5. CI / UITest

On Windows, do not run xcodebuild. Use:

```powershell
gh run list --workflow=ui-screenshots.yml --limit 5
# or latest PR checks when applicable
```

If UI changed and no recent smoke/screenshot run exists: **warn** (recommend after-capture with `run_smoke=true`). Failed smoke on the implementation commit → **blocker**.

### 6. Role boundaries

| Concern | This skill | Other |
|---------|------------|--------|
| Security / scope / UI crash-overflow | **yes** | |
| Full build-test verification loop | no | `/check-work` |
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
- allowed next: capture-after | fix-then-rereview | pr (only if PASS*)
```

## Done when

- Report + GATE emitted
- No unrelated code changes made by the review itself

## Handoff

| GATE | Next |
|------|------|
| FAIL | Fix implementation; re-run this skill |
| PASS / PASS_WITH_WARNINGS | `/capture-app-screenshots` phase=after (if UI), then `/pr-with-screenshots` |
