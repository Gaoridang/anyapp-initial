# anyapp-initial

Simple SwiftUI + SwiftData **Todo** app with **UITest smoke**, **screenshot capture**, and **GitHub Actions** automation.

### App features

- 할 일 추가 (텍스트 입력 + `+`)
- 완료 토글 (원형 체크)
- 스와이프/편집으로 삭제

> **Windows note:** There is no local Xcode/`xcodebuild` path. UI tests and screenshots run on **macOS CI** via Fastlane.

## Agents

- [AGENTS.md](AGENTS.md) — **classify user request first**, then run the skill workflow
- [.grok/skills/](.grok/skills/) — pipeline skills (`/classify-user-request`, …)

## Quick links

| Doc | Purpose |
|-----|---------|
| [docs/ui-test-screenshots.md](docs/ui-test-screenshots.md) | UITest + Fastlane + CI design |
| [screenshots/manifest.md](screenshots/manifest.md) | Naming rules + promote flow |
| [.grok/skills/README.md](.grok/skills/README.md) | Skill chain map |

## CI: screenshots

```powershell
gh workflow run ui-screenshots.yml -f phase=before -f run_smoke=true
# wait for completion...
gh run list --workflow=ui-screenshots.yml --limit 1
gh run download <RUN_ID> -n app-screenshots -D .tmp-shots
.\scripts\promote-screenshots.ps1 -SourceDir .tmp-shots -Phase before
```

## Fastlane lanes (macOS only)

```bash
bundle install
bundle exec fastlane ui_smoke
SCREENSHOT_PHASE=before bundle exec fastlane ui_screenshots
```

## Project layout

- `anyapp/` — app sources
- `anyappUITests/Smoke` — crash / navigation smoke
- `anyappUITests/Screenshots` — PNG capture scenarios
- `fastlane/` — `ui_smoke`, `ui_screenshots`, `ui_verify`
- `.github/workflows/ui-screenshots.yml` — `workflow_dispatch` runner
- `server/` — FastAPI Grok orchestrator (API key auth + `web_search`) — see [server/README.md](server/README.md)
