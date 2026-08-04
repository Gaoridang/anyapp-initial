# PR body template

```markdown
## Summary
<!-- What changed and why (2–6 bullets). -->

## Scope
### In
- 

### Out
- 

## Plan
<!-- Confirmed option name + key steps. -->

## Screenshots
| Screen | State | Before | After |
|--------|-------|--------|-------|
| home | empty | ![](screenshots/<before_file>) | ![](screenshots/<after_file>) |
| home | populated | ![](screenshots/<before_file>) | ![](screenshots/<after_file>) |

Manifest: `screenshots/manifest.md`

## UITest / CI
- Smoke: pass/fail/link
- Screenshot workflow run: <url>
- Notes:

## Review notes
- Security: …
- UI adjacent crash / overflow: …
- Residual risk: …

## Test plan
- [ ] CI UI smoke green
- [ ] Manual: …
- [ ] Before/after screenshots match scoped screens

## Checklist
- [ ] Scope Lock respected
- [ ] post-change-review PASS
- [ ] No secrets in diff
```
