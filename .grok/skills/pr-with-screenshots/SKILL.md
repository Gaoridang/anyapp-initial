---
name: pr-with-screenshots
description: >
  Creates a GitHub pull request that summarizes the work and embeds before/after
  screenshot evidence plus UITest notes. Use when opening a PR with UI evidence,
  finishing the feature pipeline, or when the user runs /pr-with-screenshots.
compatibility: Requires gh CLI auth and push access.
metadata:
  short-description: "PR + screenshot evidence"
---

# PR with screenshots

## Role

**Only** publish a pull request with accurate summary and evidence. Does not implement features or re-litigate design. May push the feature branch if needed.

## When to use

- Implementation done
- `/post-change-review` GATE is PASS or PASS_WITH_WARNINGS
- Before/after screenshots promoted for UI work (see Preconditions)
- User asks to open a PR with shots or `/pr-with-screenshots`

## When not to use

- Review GATE is FAIL
- Missing after screenshots for UI changes (run capture first)
- User only wanted a local summary

## Preconditions (stop if unmet)

1. Clean intent: branch contains the work; not on a bare detached surprise state without explanation
2. `post-change-review` passed (or user explicitly overrides—record override)
3. **If UI changed:**
   - `screenshots/*_before_*.png` exist for the scoped screen-ids
   - `screenshots/*_after_*.png` exist for the same screen-ids
   - `screenshots/manifest.md` mentions both phases
4. `gh` works against `origin`

## Forbidden

- Force-push to `main`/`master`
- Force-push unless user explicitly requested
- Committing secrets
- Implementing new features inside the PR skill
- Skipping screenshots on UI PRs

## Procedure

```text
PR Progress:
- [ ] 1. Verify review gate + screenshots
- [ ] 2. Branch name + push
- [ ] 3. Diff summary vs base
- [ ] 4. Draft PR body from template
- [ ] 5. gh pr create
- [ ] 6. Return PR URL
```

### Git safety

Follow repo commit rules:

- Status, diff, log before commit
- User-requested commit only when needed for push
- Never update git config
- No force-push to default branch

### Push + create

```powershell
git status -sb
git push -u origin HEAD
gh pr create --title "<title>" --body "<body>"
# or --fill only if body already prepared carefully
```

Use HEREDOC/here-string equivalent for body; include screenshot markdown paths that render on GitHub (files must be in the branch).

If screenshots are large binary files: ensure they are committed on the branch **or** linked via artifact URLs from Actions. Prefer committed promoted PNGs under `screenshots/` for PR rendering.

## PR body

Use [references/pr-body-template.md](references/pr-body-template.md). Fill every section; use `N/A` only when truly not applicable.

## Output (required)

```markdown
## PR created
- url: …
- base: …
- head: …
- screenshots_included: yes|no
- review_gate: …
```

## Done when

- `gh pr create` succeeded (or existing PR updated if user asked to update)
- PR body includes scope, plan summary, shots, UITest notes, test plan

## Handoff

- Pipeline complete
- Optional: request human review; monitor CI on the PR
