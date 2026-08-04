# Screenshot manifest

Promoted screenshots for PR evidence and before/after review.

## Naming rule

```text
{yyyyMMdd-HHmm}_{phase}_{screen-id}_{state}.png
```

| Field | Values |
|-------|--------|
| `phase` | `before` \| `after` \| `raw` |
| `screen-id` | e.g. `home` |
| `state` | e.g. `empty`, `populated` |

## How to produce (Windows)

```powershell
# 1) Trigger CI (requires gh auth + push access)
gh workflow run ui-screenshots.yml -f phase=before -f run_smoke=true

# 2) Wait for the run, then download artifact
gh run list --workflow=ui-screenshots.yml --limit 1
gh run download <RUN_ID> -n app-screenshots -D .tmp-shots

# 3) Promote into screenshots/ with naming rules
.\scripts\promote-screenshots.ps1 -SourceDir .tmp-shots -Phase before
```

## Entries

_(New entries are appended by `scripts/promote-screenshots.ps1`.)_
## 20260804-1711 (before)

- phase: `before`
- timestamp: `20260804-1711`
- git_sha: `9dd1ed6946fa00cb579d4e21cd717e2bbb4e7b23`
- device: `iPhone 16`
- ci_run_url: https://github.com/Gaoridang/anyapp-initial/actions/runs/30887594632
- source_dir: `C:\Users\USER\Desktop\test\anyapp-initial\.tmp-shots`

| raw | promoted | screen_id | state |
|-----|----------|-----------|-------|
| `home_empty.png` | `20260804-1711_before_home_empty.png` | home | empty |
| `home_populated.png` | `20260804-1711_before_home_populated.png` | home | populated |

## 20260804-1727 (after)

- phase: `after`
- timestamp: `20260804-1727`
- git_sha: `7d5a4d4fa41400ca258ef0db052e3ed3588f9368`
- device: `iPhone 16`
- ci_run_url: https://github.com/Gaoridang/anyapp-initial/actions/runs/30891073761
- source_dir: `C:\Users\USER\Desktop\test\anyapp-initial\.tmp-shots-after`

| raw | promoted | screen_id | state |
|-----|----------|-----------|-------|
| `home_empty.png` | `20260804-1727_after_home_empty.png` | home | empty |
| `home_populated.png` | `20260804-1727_after_home_populated.png` | home | populated |

