---
name: pr-with-screenshots
description: >
  Opens a GitHub PR with before/after screenshots rendered inline (absolute raw
  URLs), so reviewers can judge UI without digging through the code diff. Final
  pipeline step after after-screenshots or post-change-review. Use for pr_only,
  end of full_* workflows, finishing the feature pipeline, or /pr-with-screenshots.
compatibility: Requires gh or GitHub API auth and push access.
metadata:
  short-description: "PR with inline screenshot evidence"
---

# PR with screenshots

## Goal

Reviewers should **see the UI change in the PR description** (before/after images
inline). They must **not** be forced to open “Files changed” just to understand
what the UI looks like.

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

**Only** create/update the PR with **visible** screenshot evidence + short summary.  
No feature implementation; no design re-litigation.

## When to use

- Pipeline step 8; user wants PR with shots; `/pr-with-screenshots`

## When not to use

- FAIL review; missing UI shots — go backward in chain

## Preconditions (stop if unmet)

1. Branch has the work **and is pushed** (screenshots must be on the remote head)
2. [post-change-review](../post-change-review/SKILL.md) PASS or PASS_WITH_WARNINGS (or recorded override)
3. **If UI:** matching `screenshots/*_before_*` and `*_after_*` committed + pushed + manifest entries
4. `gh` or GitHub API auth to `origin`

## Forbidden

- Force-push to default branch; force-push without explicit ask
- Committing secrets
- New feature work inside this skill
- UI PR without screenshots
- **Relative image paths in the PR body** (`![](screenshots/…)`) — GitHub will not show them
- PR body that only says “see Files changed” for UI review

## Image URL rule (required)

After screenshots are **pushed** to `HEAD_BRANCH`:

```text
https://raw.githubusercontent.com/<owner>/<repo>/<HEAD_BRANCH>/screenshots/<file>.png
```

Resolve owner/repo/branch:

```powershell
$branch = git branch --show-current
# origin https://github.com/OWNER/REPO.git → OWNER, REPO
```

Embed with HTML so width is controlled:

```html
<img src="https://raw.githubusercontent.com/OWNER/REPO/BRANCH/screenshots/FILE.png" width="280" alt="label" />
```

Markdown absolute form is OK too:

```markdown
![home empty before](https://raw.githubusercontent.com/OWNER/REPO/BRANCH/screenshots/FILE.png)
```

## Procedure

```text
PR Progress:
- [ ] 1. Verify review gate + local before/after PNGs
- [ ] 2. Push branch (images must be on remote before body is written)
- [ ] 3. Build absolute raw URLs for every before/after pair
- [ ] 4. Write body from references/pr-body-template.md
       — Screenshots section FIRST
       — Summary short; no long file dumps
- [ ] 5. Create or update PR (gh pr create / gh pr edit / GitHub API)
- [ ] 6. Self-check: open PR URL mentally — images must be absolute raw links
- [ ] 7. Pipeline footer
```

### Git safety

- status / diff / log before commit; no git config changes; no force to main

### Create / update

```powershell
git status -sb
git push -u origin HEAD

# Body file must contain absolute raw.githubusercontent.com image URLs
gh pr create --title "<title>" --body-file pr-body.md
# or update existing:
gh pr edit <N> --body-file pr-body.md
```

Template: [references/pr-body-template.md](references/pr-body-template.md).

### Body structure (order matters)

1. **Screenshots (review these first)** — table with before | after images  
2. Short summary (product language)  
3. Reviewer checklist (what to look at in the images)  
4. Scope / CI / risks / checklist (brief)

## Output (required)

```markdown
## PR created
- url: …
- base: …
- head: …
- screenshots_included: yes|no
- screenshots_inline: yes|no   # absolute raw URLs, not relative paths
- review_gate: …

## Pipeline
- step: 8 pr-with-screenshots
- status: done|blocked|failed
- next: stop
- action: continue|wait_for_user|fix_then_retry
```

## Done when

- PR exists with **inline-renderable** before/after images (absolute raw URLs)
- Screenshots section is at the **top** of the body
- Scope, CI notes, and test plan present (short)

## Handoff (must follow)

| Result | Action |
|--------|--------|
| success | Pipeline **complete** — give PR URL; human reviews images first |
| missing after shots | [capture-app-screenshots](../capture-app-screenshots/SKILL.md) `phase=after` |
| review not passed | [post-change-review](../post-change-review/SKILL.md) |
| images not inline | **fix body** (absolute URLs) and update PR — do not stop with relative paths |
