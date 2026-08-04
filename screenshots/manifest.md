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
