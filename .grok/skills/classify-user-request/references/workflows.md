# Workflow definitions

Used by `classify-user-request`. Each workflow lists ordered steps. Skills auto-continue unless `stop_after` is set.

## full_ui_feature

```text
0 classify-user-request (done)
1 capture-app-screenshots phase=before
2 lock-task-scope
3 explore-directions
4 confirm-work-plan
5 implement
6 post-change-review
7 capture-app-screenshots phase=after
8 pr-with-screenshots
```

## full_non_ui_feature

```text
0 classify-user-request (done)
2 lock-task-scope
3 explore-directions
4 confirm-work-plan
5 implement
6 post-change-review
8 pr-with-screenshots
```

Skips: 1, 7 (screenshots).

## ui_quick_fix

Small UI bug; still requires review + after evidence if visuals change.

```text
0 classify
2 lock-task-scope          # tight scope; explore may be abbreviated if user said skip
3 explore-directions       # skip only if user said "탐색 생략" → note in plan
4 confirm-work-plan
5 implement
6 post-change-review
7 capture-app-screenshots phase=after
8 pr-with-screenshots      # before shots: capture before if none exist
```

If no before shots exist and PR needs them: insert step 1 before 8 (or before 2 if starting fresh).

## capture_before / capture_after

```text
0 classify
1 or 7 capture-app-screenshots (phase)
→ stop
```

## review_only

```text
0 classify
6 post-change-review
→ stop (unless user then asks for PR)
```

## pr_only

```text
0 classify
8 pr-with-screenshots
```

`pr-with-screenshots` may bounce to review or capture if preconditions fail.

## scope_only

```text
0 classify
2 lock-task-scope
→ stop
```

## explore_only

```text
0 classify
2 lock-task-scope (if no Scope Lock)
3 explore-directions
→ stop
```

## infra

```text
0 classify
2 lock-task-scope
3 explore-directions
4 confirm-work-plan
5 implement
6 post-change-review
8 pr-with-screenshots   # screenshots usually N/A
```

## docs_only

```text
0 classify
5 implement (docs/skills only)
→ stop or pr_only if user wants PR
```

## answer_only

```text
0 classify
→ answer; stop
```
