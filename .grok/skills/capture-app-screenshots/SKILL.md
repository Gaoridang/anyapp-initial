---
name: capture-app-screenshots
description: >
  Captures iOS app UI screenshots via GitHub Actions Fastlane UITests, downloads
  the artifact on Windows, and promotes PNGs into screenshots/ with naming rules.
  Use when taking before/after screenshots, UI evidence for a PR, running the
  screenshot pipeline, or when the user runs /capture-app-screenshots.
compatibility: Requires gh CLI auth, git remote access, Windows host OK (no local Xcode).
metadata:
  short-description: "CI screenshots → screenshots/"
---

# Capture app screenshots

## Role

**Only** obtain UI screenshots and store them under `screenshots/` with the project naming rules. Does not implement features, review code, or open PRs.

## When to use

- `phase=before` at the start of a UI-related change
- `phase=after` after implementation + review, before PR
- User asks for screenshot evidence, before/after captures, or `/capture-app-screenshots`

## When not to use

- Code changes, scope locking, design exploration, security review, PR creation
- Local `xcodebuild` / Simulator (not available on Windows agent hosts)

## Preconditions (stop if missing)

1. Repo root is `anyapp-initial` (or this skill's project) with:
   - `.github/workflows/ui-screenshots.yml`
   - `fastlane/Fastfile` lanes `ui_screenshots` / `ui_smoke`
   - `scripts/promote-screenshots.ps1`
2. `gh` authenticated to the remote that will run Actions
3. Current work is pushed far enough that CI can check out the intended commit  
   (if unpushed local-only changes must appear in shots: commit + push first, or stop and ask)

If Fastlane/UITest infra is missing: **stop**. Say infrastructure must be added first; do not invent a local Xcode path.

## Forbidden

- Running `xcodebuild`, `xcrun simctl`, or assuming a local Mac
- Editing app feature code "while capturing"
- Creating a PR or changing git history beyond what's needed to run CI
- Inventing screenshot files (placeholders without a real CI run) unless the user explicitly allows a dry-run note

## Inputs

| Input | Required | Values |
|-------|----------|--------|
| `phase` | yes | `before` \| `after` \| `raw` |
| `device` | no | default `iPhone 16` |
| `run_smoke` | no | default `true` for UI-sensitive work |
| `ref` | no | branch/SHA CI should use (default: current remote branch) |

## Procedure

Copy and track:

```text
Capture Progress:
- [ ] 1. Resolve phase + target ref
- [ ] 2. Ensure ref is on remote
- [ ] 3. workflow_dispatch ui-screenshots
- [ ] 4. Wait for run success (or report failure with logs)
- [ ] 5. Download artifact app-screenshots
- [ ] 6. promote-screenshots.ps1
- [ ] 7. Verify screenshots/ + manifest.md
- [ ] 8. Report paths + handoff
```

### 1. Resolve phase and ref

- Ask only if `phase` is ambiguous.
- Prefer the branch that contains the code state being documented.

### 2. Ensure remote has the commit

```powershell
git status -sb
git log -1 --oneline
# If shots must include local commits: commit (user rules) then:
git push -u origin HEAD
```

Do not force-push.

### 3. Trigger CI

```powershell
gh workflow run ui-screenshots.yml -f phase=<PHASE> -f run_smoke=true -f device="iPhone 16"
```

### 4. Wait for completion

```powershell
gh run list --workflow=ui-screenshots.yml --limit 5
gh run watch <RUN_ID>
```

On failure: download `fastlane-test-output` if present, summarize the error, **stop** (do not promote partial junk as success).

### 5. Download artifact

```powershell
gh run download <RUN_ID> -n app-screenshots -D .tmp-shots
```

Expect raw names like `home_empty.png`, `home_populated.png`, plus optional `ci-manifest.yml`.

### 6. Promote into `screenshots/`

```powershell
.\scripts\promote-screenshots.ps1 -SourceDir .tmp-shots -Phase <PHASE>
```

Naming rule (also in `screenshots/manifest.md`):

```text
{yyyyMMdd-HHmm}_{phase}_{screen-id}_{state}.png
```

### 7. Verify

- At least one new `screenshots/*_{phase}_*.png`
- `screenshots/manifest.md` gained an entry for this run
- List final paths in the response

### 8. Handoff

| phase | Next |
|-------|------|
| `before` | `/lock-task-scope` (then explore → confirm → implement) |
| `after` | `/pr-with-screenshots` (only if `/post-change-review` passed) |

## Output (required)

```markdown
## Screenshot capture result
- phase: before|after|raw
- git_sha: …
- run_url: …
- promoted:
  - screenshots/….png
- manifest: screenshots/manifest.md (section …)
- smoke: pass|fail|skipped
```

## Done when

- CI finished (or hard-failed with report)
- On success: promoted files exist and match naming rules
- No feature code was modified by this skill

## References

- Project flow: [docs/ui-test-screenshots.md](../../../docs/ui-test-screenshots.md)
- Naming: [screenshots/manifest.md](../../../screenshots/manifest.md)
- Command cheat sheet: [references/commands.md](references/commands.md)
