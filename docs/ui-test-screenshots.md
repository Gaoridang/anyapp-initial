# UITest + screenshot infrastructure

Built fresh for `anyapp-initial`. Runs on **macOS CI only** (no local Xcode on Windows).

## Goals

1. Deterministic UI smoke (launch, add item, open row) without crash
2. Screenshot capture for `before` / `after` PR evidence
3. Lightweight overflow heuristics (`exists`, `isHittable`, frame inside app bounds)

## Layout

```text
anyapp/                     # app + accessibility ids + UITest launch args
anyappUITests/
  Support/                  # helpers
  Smoke/                    # crash / navigation smoke
  Screenshots/              # PNG capture scenarios
fastlane/
  Fastfile                  # ui_smoke, ui_screenshots, ui_verify
.github/workflows/
  ui-screenshots.yml
scripts/
  promote-screenshots.ps1   # Windows: artifact → screenshots/ naming
screenshots/
  manifest.md
```

## Launch arguments (app)

| Argument | Effect |
|----------|--------|
| `-ui-testing` | In-memory SwiftData store |
| `-ui-state-empty` | No seed items |
| `-ui-state-populated` | Seed 5 items |

## Fastlane lanes (macOS)

```bash
bundle install
bundle exec fastlane ui_smoke
SCREENSHOT_PHASE=before bundle exec fastlane ui_screenshots
# or
SCREENSHOT_PHASE=after bundle exec fastlane ui_verify
```

Environment:

| Var | Meaning |
|-----|---------|
| `SCAN_DEVICE` | Simulator name (default `iPhone 16`) |
| `SCREENSHOT_PHASE` | `before` \| `after` \| `raw` |
| `TEST_RUNNER_UI_SCREENSHOT_DIR` | Set by Fastfile; PNG output dir for tests |

## Accessibility identifiers

| ID | Control |
|----|---------|
| `home.root` | Root split view |
| `home.list` | Item list |
| `home.addButton` | Add item |
| `home.editButton` | Edit |
| `home.row` | List row |
| `home.detail` | Detail text |
| `home.detailPlaceholder` | Empty detail |

## Windows agent flow

See `screenshots/manifest.md`. Summary: `gh workflow run` → download `app-screenshots` → `promote-screenshots.ps1`.
