# Capture commands (Windows)

## Trigger

```powershell
gh workflow run ui-screenshots.yml `
  -f phase=before `
  -f run_smoke=false `
  -f device="iPhone 16 Pro"
```

## Watch + download

```powershell
gh run list --workflow=ui-screenshots.yml --limit 5
gh run watch <RUN_ID>
gh run download <RUN_ID> -n app-screenshots -D .tmp-shots
gh run download <RUN_ID> -n fastlane-test-output -D .tmp-test-output
```

## Promote

```powershell
.\scripts\promote-screenshots.ps1 -SourceDir .tmp-shots -Phase before
.\scripts\promote-screenshots.ps1 -SourceDir .tmp-shots -Phase after
```

## Clean temp (optional)

```powershell
Remove-Item -Recurse -Force .tmp-shots, .tmp-test-output -ErrorAction SilentlyContinue
```
