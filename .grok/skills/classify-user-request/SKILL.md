---
name: classify-user-request
description: >
  Classifies the user's request into an intent type, extracts constraints, and
  selects which skill workflow to run next. Mandatory first step before feature
  work, screenshots, review, or PR. Use at conversation start for anyapp work,
  when the request is ambiguous, when choosing a pipeline, after AGENTS.md
  requires intake, or when the user runs /classify-user-request.
metadata:
  short-description: "Classify intent → pick workflow"
---

# Classify user request

## Pipeline position

| | |
|--|--|
| **Step** | **0** (mandatory intake) |
| **Shared map** | [../_shared/feature-work-pipeline.md](../_shared/feature-work-pipeline.md) |
| **Previous** | none — **default entry** for anyapp-initial agent work |
| **Next** | Workflow-dependent (see Routing table) |

### Chain control

1. **Do not** start capture, scope, explore, implement, review, or PR until this skill emits `## Request classification` with `workflow.status: READY` (or user explicitly overrides after seeing classification).
2. If `status: NEED_CLARIFICATION` → ask **only** the blocking questions (max 3), then re-run this skill with answers.
3. If `status: READY` → **read and run** the skill named in `workflow.entry_skill` (same turn unless user pauses).
4. Re-classify when the user **changes goal** mid-thread (new feature, “instead do X”).

## Role

**Only** understand and route the request. Does not implement, capture screenshots, edit product code, or open PRs.

## When to use

- Start of a task in this repo (see root `AGENTS.md`)
- Ambiguous or multi-intent messages
- User asks what workflow applies, or `/classify-user-request`
- Before jumping into any later pipeline skill

## When not to use

- Pure small talk with no work request
- User already provided a valid `## Request classification` this turn and goal unchanged — reuse it

## Forbidden

- Implementing or “quickly fixing” while classifying
- Skipping clarification when acceptance criteria cannot be stated
- Selecting a workflow that contradicts explicit user constraints (e.g. “PR only” → do not start full feature chain)
- Inventing product requirements not implied by the user

## Procedure

```text
Classify Progress:
- [ ] 1. Quote/restated user ask (1–2 sentences)
- [ ] 2. Intent primary + secondary tags
- [ ] 3. UI surface? yes/no/unknown
- [ ] 4. Constraints (deadline, no-PR, screenshots only, …)
- [ ] 5. Confidence + gaps
- [ ] 6. Blocking questions if needed (≤3)
- [ ] 7. Pick workflow_id + entry_skill + skip list
- [ ] 8. Emit classification + Pipeline footer
- [ ] 9. If READY → open entry skill SKILL.md
```

### 1. Restate

One neutral restatement. No solution design yet.

### 2. Intent taxonomy (pick one primary)

| `intent` | Meaning |
|----------|---------|
| `feature` | New behavior or UI capability |
| `bugfix` | Incorrect existing behavior |
| `refactor` | Behavior-preserving structure change |
| `infra` | CI, Fastlane, UITest harness, tooling |
| `docs` | README/docs/skills only |
| `capture_only` | Screenshots only |
| `review_only` | Review existing diff/branch |
| `pr_only` | Open/update PR for finished work |
| `question` | Q&A / explanation, no code change |
| `pipeline_full` | User wants the full feature pipeline end-to-end |
| `mixed` | Multiple intents — split or ask which is first |

Secondary tags (optional, multi): `ui`, `non_ui`, `tests`, `release`, `emergency`

### 3. UI detection

- **yes** — views, layout, navigation, visual copy, overflow, screenshots required for PR evidence
- **no** — pure logic, model, infra without visual change
- **unknown** — must clarify if it affects workflow (capture before/after)

### 4. Constraints (extract explicitly)

Examples: branch name, “no PR”, “plan only”, “don’t push”, “skip explore”, platform Windows, must use CI screenshots, deadline.

### 5. Confidence

- `high` — enough to route and for lock-task-scope to start
- `medium` — route OK but Scope Lock will need questions
- `low` — **NEED_CLARIFICATION** before READY

### 6. Workflow catalog

Read full definitions: [references/workflows.md](references/workflows.md).

| `workflow_id` | When | Entry skill |
|---------------|------|-------------|
| `full_ui_feature` | feature/bugfix + UI (+ full pipeline) | `capture-app-screenshots` phase=before |
| `full_non_ui_feature` | feature/bugfix + non-UI | `lock-task-scope` |
| `ui_quick_fix` | small UI bug, user wants minimal process | `lock-task-scope` (note: still review+after shots) |
| `capture_before` | screenshots before only | `capture-app-screenshots` phase=before |
| `capture_after` | screenshots after only | `capture-app-screenshots` phase=after |
| `review_only` | review diff | `post-change-review` |
| `pr_only` | PR for finished work | `pr-with-screenshots` |
| `scope_only` | only freeze scope | `lock-task-scope` then stop |
| `explore_only` | options only (needs scope) | `lock-task-scope` or `explore-directions` |
| `infra` | CI/Fastlane/UITest | `lock-task-scope` (tight infra scope) |
| `docs_only` | docs/skills text | implement light / no full UI chain |
| `answer_only` | question | stop after answer |

### 7. Routing rules (deterministic)

1. If message is only a question about code/process → `answer_only`.
2. If “screenshot” / before-after only → `capture_*`.
3. If “review” / “보안” / “overflow” on existing work without new feature → `review_only`.
4. If “PR” / “풀리퀘” and work claims done → `pr_only` (preflight may bounce to capture/review).
5. If UI feature/bug and not “quick/minimal” → `full_ui_feature`.
6. If non-UI feature/bug → `full_non_ui_feature`.
7. If `mixed` and no priority → NEED_CLARIFICATION.
8. Prefer **smaller** workflow when user says “간단하게”, “스코프만”, “계획만”.

## Output template (required)

```markdown
## Request classification
- restated_ask: …
- intent_primary: feature|bugfix|…
- intent_secondary: [ui, …]
- ui_change: yes|no|unknown
- constraints:
  - …
- confidence: high|medium|low
- status: READY | NEED_CLARIFICATION

### Clarifying questions (if NEED_CLARIFICATION)
1. …
2. …
3. …

### Workflow
- workflow_id: …
- reason: …
- entry_skill: …
- entry_args: …   # e.g. phase=before
- steps:           # ordered skill names or implement
  1. …
  2. …
- skips: …
- stop_after: …    # optional early exit skill/name

### Risks if misclassified
- …

## Pipeline
- step: 0 classify-user-request
- status: done|blocked
- next: <entry_skill|stop>
- action: continue|wait_for_user
```

## Done when

- Classification template filled
- Either READY with valid `workflow_id` **or** NEED_CLARIFICATION with ≤3 questions
- No product code changed

## Handoff (must follow)

| status | Action |
|--------|--------|
| NEED_CLARIFICATION | Wait for user; do not start other skills |
| READY | **Read and run** `.grok/skills/<entry_skill>/SKILL.md` with `entry_args` |
| READY + `answer_only` | Answer in chat; `next: stop` |
| READY + `docs_only` | Edit docs only; skip UI capture chain unless docs say otherwise |

## References

- [references/workflows.md](references/workflows.md) — step lists per workflow
- [../_shared/feature-work-pipeline.md](../_shared/feature-work-pipeline.md) — global chain
