---
name: pr-with-screenshots
description: >
  Opens a GitHub PR with summary and before/after screenshot evidence plus UITest
  notes. Final pipeline step after after-screenshots (UI) or post-change-review
  (non-UI). Use for pr_only or end of full_* workflows from classify-user-request,
  finishing the feature pipeline, or /pr-with-screenshots.
compatibility: Requires gh CLI auth and push access.
metadata:
  short-description: "PR + screenshot evidence"
---

# PR with screenshots

## Pipeline position

| | |
|--|--|
| **Step** | **8** (terminal) |
| **Shared map** | [../_shared/feature-work-pipeline.md](../_shared/feature-work-pipeline.md) |
| **Previous (UI)** | [capture-app-screenshots](../capture-app-screenshots/SKILL.md) `phase=after` |
| **Previous (non-UI)** | [post-change-review](../post-change-review/SKILL.md) |
| **Next** | none — pipeline complete |

### Chain control

1. No classification and intent unclear → [classify-user-request](../classify-user-request/SKILL.md).
2. Review GATE not PASS* → [post-change-review](../post-change-review/SKILL.md).
3. UI missing before/after shots → [capture-app-screenshots](../capture-app-screenshots/SKILL.md) for missing phase, then return here.
4. On PR success: `next: stop`.

## Role

**Only** create/update the PR with evidence. No feature implementation; no re-litigating design.

## When to use

- Pipeline step 8; user wants PR with shots; `/pr-with-screenshots`

## When not to use

- FAIL review; missing UI shots — go backward in chain

## Preconditions (stop if unmet)

1. Branch has the work
2. [post-change-review](../post-change-review/SKILL.md) PASS or PASS_WITH_WARNINGS (or recorded override)
3. **If UI:** matching `screenshots/*_before_*` and `*_after_*` + manifest entries
4. `gh` auth to `origin`

## Forbidden

- Force-push to default branch; force-push without explicit ask
- Committing secrets
- New feature work inside this skill
- UI PR without screenshots

## Procedure

```text
PR Progress:
- [ ] 1. Verify review gate + screenshots (or jump back)
- [ ] 2. Push branch
- [ ] 3. Diff summary
- [ ] 4. Body from references/pr-body-template.md
- [ ] 5. gh pr create
- [ ] 6. Pipeline footer (complete)
```

### Git safety

- status / diff / log before commit; no git config changes; no force to main

### Create

```powershell
git status -sb
git push -u origin HEAD
gh pr create --title "<title>" --body "<body>"
```

Prefer committed files under `screenshots/` so GitHub renders images. Body template: [references/pr-body-template.md](references/pr-body-template.md).

## Output (required)

```markdown
## PR created
- url: …
- base: …
- head: …
- screenshots_included: yes|no
- review_gate: …

## Pipeline
- step: 8 pr-with-screenshots
- status: done|blocked|failed
- next: stop
- action: continue|wait_for_user|fix_then_retry
```

## Done when

- PR created/updated with scope, plan, shots, UITest notes, test plan

## Handoff (must follow)

| Result | Action |
|--------|--------|
| success | Pipeline **complete** — summarize URL; optional human review |
| missing after shots | [capture-app-screenshots](../capture-app-screenshots/SKILL.md) `phase=after` |
| review not passed | [post-change-review](../post-change-review/SKILL.md) |
