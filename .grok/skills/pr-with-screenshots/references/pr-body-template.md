# PR body template (visual-first)

**Reviewers should understand the change from screenshots first.**  
Code details are secondary — put them below the fold.

## Critical: images must render in the GitHub PR UI

Relative paths like `![](screenshots/foo.png)` **do not render** in PR descriptions.  
Always embed with **absolute raw URLs** on the **PR head branch** (after screenshots are pushed):

```text
https://raw.githubusercontent.com/<owner>/<repo>/<head-branch>/screenshots/<filename>.png
```

Build the URL from:

```powershell
$remote = git remote get-url origin
# parse owner/repo from $remote
$branch = git branch --show-current
$base = "https://raw.githubusercontent.com/$owner/$repo/$branch/screenshots"
```

Optional width (HTML is allowed in PR bodies):

```html
<img src="https://raw.githubusercontent.com/.../file.png" width="320" alt="home empty before" />
```

---

## Template (copy and fill)

```markdown
## Screenshots (review these first)

Visual review is the primary review path for UI PRs. Diff is secondary.

| Screen | State | Before | After |
|--------|-------|--------|-------|
| home | empty | <img src="https://raw.githubusercontent.com/OWNER/REPO/HEAD_BRANCH/screenshots/BEFORE_EMPTY.png" width="280" alt="home empty before" /> | <img src="https://raw.githubusercontent.com/OWNER/REPO/HEAD_BRANCH/screenshots/AFTER_EMPTY.png" width="280" alt="home empty after" /> |
| home | populated | <img src="https://raw.githubusercontent.com/OWNER/REPO/HEAD_BRANCH/screenshots/BEFORE_POP.png" width="280" alt="home populated before" /> | <img src="https://raw.githubusercontent.com/OWNER/REPO/HEAD_BRANCH/screenshots/AFTER_POP.png" width="280" alt="home populated after" /> |

<details>
<summary>Side-by-side (same images, larger)</summary>

### home · empty
| Before | After |
|--------|-------|
| <img src="…/BEFORE_EMPTY.png" width="360" /> | <img src="…/AFTER_EMPTY.png" width="360" /> |

### home · populated
| Before | After |
|--------|-------|
| <img src="…/BEFORE_POP.png" width="360" /> | <img src="…/AFTER_POP.png" width="360" /> |

</details>

Manifest: [`screenshots/manifest.md`](../blob/HEAD_BRANCH/screenshots/manifest.md)  
CI after run: &lt;url&gt;

---

## Summary
- What changed for the user (1–4 bullets). Prefer product language, not file lists.

## What to look at (reviewer checklist)
- [ ] Empty state looks correct
- [ ] Populated state looks correct
- [ ] No obvious overflow / cut-off text
- [ ] Primary actions still visible (add / toggle / delete as applicable)

## Scope
### In
- 

### Out
- 

## UITest / CI
- Smoke: pass/fail/link
- Screenshot workflow (before): &lt;url&gt;
- Screenshot workflow (after): &lt;url&gt;

## Review notes (short)
- Security: …
- UI adjacent crash / overflow: …
- Residual risk: …

## Test plan
- [ ] Before/after screenshots match scoped screens
- [ ] CI screenshot job green
- [ ] Optional smoke

## Checklist
- [ ] Screenshots section is **first** and uses **absolute raw URLs**
- [ ] Images open inline in the PR conversation view (not only as file paths)
- [ ] post-change-review PASS*
- [ ] No secrets in diff
```

## Forbidden in PR body

- Relative image paths only (`screenshots/…`, `./…`)
- “See Files changed” as the only way to review UI
- Linking to local disk paths
- PR without at least one before/after pair for UI work
