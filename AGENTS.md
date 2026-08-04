# AGENTS.md — anyapp-initial

Instructions for coding agents working in this repository.

## Environment

- Agent host is often **Windows** (no local Xcode / `xcodebuild` / Simulator).
- iOS build, UITest, and screenshots run on **macOS GitHub Actions** via Fastlane.
- See `docs/ui-test-screenshots.md` and `screenshots/manifest.md`.

## Mandatory: classify before acting

**Before** implementing, scoping, exploring, reviewing, capturing screenshots, or opening a PR:

1. **Read and follow** `.grok/skills/classify-user-request/SKILL.md` (or invoke `/classify-user-request`).
2. Emit a complete `## Request classification` block.
3. Only when `status: READY`, continue to `workflow.entry_skill`.
4. If `status: NEED_CLARIFICATION`, ask the listed questions and **do not** start other pipeline skills yet.

Exceptions (still prefer a one-line classification in the reply):

- User only greets or asks a meta question about the agent itself with no repo task.
- A valid `## Request classification` for the **same** goal already exists in this conversation and the user has not changed intent.

Re-run classification when the user changes the goal (“취소하고 다른 거”, “PR만”, “버그 아니고 기능”).

## Skill workflow

Project skills live under `.grok/skills/`. Shared chain map:

- `.grok/skills/_shared/feature-work-pipeline.md`
- `.grok/skills/README.md`

Default full UI feature chain:

```text
classify-user-request
  → capture-app-screenshots (before)
  → lock-task-scope
  → explore-directions
  → confirm-work-plan
  → implement (Confirmed Plan only)
  → post-change-review
  → capture-app-screenshots (after)
  → pr-with-screenshots
```

Rules:

- **One skill = one role.** Do not merge capture / implement / review / PR in a single ad-hoc pass.
- After a skill succeeds, **auto-continue** to the next skill named in its Handoff unless the user pauses or a gate blocks.
- If a precondition is missing, **jump backward** to the skill that produces it (often re-classify if intent is wrong).
- Every skill step should end with a `## Pipeline` footer when using pipeline skills.

## UI changes

- Treat visual/layout/navigation work as **UI**: before/after screenshots + UITest smoke via CI.
- Post-change review must cover **adjacent crash** and **overflow** (see `post-change-review` skill).
- Never assume local Simulator on Windows.

## Git / PR

- Follow normal safety: no force-push to default branch, no secrets in commits, no git config changes.
- Prefer PR evidence under `screenshots/` with naming rules in `screenshots/manifest.md`.
- **UI PRs:** put **inline before/after screenshots at the top** of the PR body using
  `https://raw.githubusercontent.com/<owner>/<repo>/<head-branch>/screenshots/<file>.png`.
  Relative paths like `![](screenshots/…)` do **not** render in PR descriptions.
  Reviewers must be able to judge the UI without opening Files changed — see
  `.grok/skills/pr-with-screenshots/SKILL.md`.

## Do not

- Start coding from a vague request without classification + scope/plan when the workflow requires them.
- Skip `post-change-review` before PR on feature/bugfix workflows.
- Use legacy TestFlight workflow patterns from other repos; this project’s CI is defined here only.
