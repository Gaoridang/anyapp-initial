---
name: capture-app-screenshots
description: >
  Captures iOS app UI screenshots via GitHub Actions Fastlane UITests, downloads
  the artifact on Windows, and promotes PNGs into screenshots/ with naming rules.
  Pipeline step after classify-user-request for before-shots, and after
  post-change-review for after-shots. Use when taking before/after screenshots,
  UI evidence, continuing a READY full_ui_feature workflow, or /capture-app-screenshots.
compatibility: Requires gh CLI auth, git remote access, Windows host OK (no local Xcode).
metadata:
  short-description: "CI screenshots → screenshots/"
---

# Capture app screenshots

## Pipeline position

| | |
|--|--|
| **Steps** | **1** (`phase=before`) and **7** (`phase=after`) |
| **Shared map** | [../_shared/feature-work-pipeline.md](../_shared/feature-work-pipeline.md) |
| **Previous (before)** | [classify-user-request](../classify-user-request/SKILL.md) (or READY workflow entry) |
| **Next (before)** | [lock-task-scope](../lock-task-scope/SKILL.md) → auto-continue |
| **Previous (after)** | [post-change-review](../post-change-review/SKILL.md) (GATE PASS*) |
| **Next (after)** | [pr-with-screenshots](../pr-with-screenshots/SKILL.md) → auto-continue |

### Chain control

1. Prefer a `## Request classification` with READY workflow that includes this step. If missing and the user only asked for shots, still run — but note classification skipped.
2. After **Done when** succeeds: emit output + `## Pipeline` footer; **read and run** the next skill unless user said stop.
3. If `phase` is ambiguous: start of UI work → `before`; after review → `after`.
4. After-shots without PASS* review: **stop** → [post-change-review](../post-change-review/SKILL.md).

## Role

**Only** obtain UI screenshots and store them under `screenshots/`. Does not implement, review, or open PRs.

## When to use

- Pipeline step 1 or 7
- User asks for screenshot evidence or `/capture-app-screenshots`

## When not to use

- Scope / explore / confirm / review / PR (hand off to those skills)
- Local `xcodebuild` / Simulator on Windows

## Preconditions (stop if missing)

1. Infra present: `.github/workflows/ui-screenshots.yml`, `fastlane/Fastfile`, `scripts/promote-screenshots.ps1`
2. `gh` authenticated
3. Intended commit on remote (push first if shots must include local commits)
4. **`phase=after` only:** [post-change-review](../post-change-review/SKILL.md) GATE is PASS or PASS_WITH_WARNINGS (or user override recorded)

Missing infra: **stop** — do not invent local Xcode.

## Forbidden

- `xcodebuild` / `simctl` / local Mac assumptions
- Feature code edits while capturing
- PR creation
- Fake screenshot files without CI (unless user allows dry-run note)

## Inputs

| Input | Required | Values |
|-------|----------|--------|
| `phase` | yes | `before` \| `after` \| `raw` |
| `device` | no | default `iPhone 16 Pro` |
| `run_smoke` | no | default `true` for UI work |

## Procedure

```text
Capture Progress:
- [ ] 1. Resolve phase + ref (+ chain position)
- [ ] 2. Ensure ref on remote
- [ ] 3. workflow_dispatch ui-screenshots
- [ ] 4. Wait for run (or fail with logs)
- [ ] 5. Download app-screenshots
- [ ] 6. promote-screenshots.ps1
- [ ] 7. Verify screenshots/ + manifest.md
- [ ] 8. Output + Pipeline footer + continue next skill
```

### Commands

```powershell
git status -sb
git push -u origin HEAD   # if needed; no force-push
gh workflow run ui-screenshots.yml -f phase=<PHASE> -f run_smoke=false -f device="iPhone 16 Pro"
gh run list --workflow=ui-screenshots.yml --limit 5
gh run watch <RUN_ID>
gh run download <RUN_ID> -n app-screenshots -D .tmp-shots
.\scripts\promote-screenshots.ps1 -SourceDir .tmp-shots -Phase <PHASE>
```

Naming: `{yyyyMMdd-HHmm}_{phase}_{screen-id}_{state}.png` — see `screenshots/manifest.md`.

More commands: [references/commands.md](references/commands.md).

## Output (required)

```markdown
## Screenshot capture result
- phase: before|after|raw
- git_sha: …
- run_url: …
- promoted:
  - screenshots/….png
- manifest: screenshots/manifest.md
- smoke: pass|fail|skipped

## Pipeline
- step: 1|7 capture-app-screenshots
- status: done|failed|blocked
- next: lock-task-scope | pr-with-screenshots | stop
- action: continue|wait_for_user|fix_then_retry
```

## Done when

- CI finished or hard-failed with report
- On success: promoted files + naming rules OK
- No feature code modified

## Handoff (must follow)

| Result | Action |
|--------|--------|
| success + `before` | **Read and run** [lock-task-scope](../lock-task-scope/SKILL.md) |
| success + `after` | **Read and run** [pr-with-screenshots](../pr-with-screenshots/SKILL.md) |
| failed | `action: fix_then_retry` — do not advance |

## References

- [docs/ui-test-screenshots.md](../../../docs/ui-test-screenshots.md)
- [screenshots/manifest.md](../../../screenshots/manifest.md)
- [references/commands.md](references/commands.md)
- [../_shared/feature-work-pipeline.md](../_shared/feature-work-pipeline.md)
