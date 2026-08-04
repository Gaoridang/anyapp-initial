# anyapp-initial project skills

Pipeline skills for feature work on Windows (no local Xcode). Each skill has **one role**.

## Authoring standard (robust SKILL.md)

Derived from Grok skills guide + Agent Skills progressive-disclosure practices:

1. **One skill = one verb/role** — never mix capture, implement, review, and PR.
2. **`description` is the router** — third person; *what* + *when* + trigger phrases + `/slash-name`.
3. **Lean body** — procedure, gates, templates; no tutorials Claude already knows. Prefer <200 lines; hard cap ~500.
4. **Progressive disclosure** — put long checklists/templates in `references/`; link one level deep only.
5. **Freedom matches fragility** — CI/git/PR = low freedom (exact commands); exploration = medium; pure judgment = high with output schema.
6. **Explicit gates** — Preconditions / Forbidden / Stop / Done when / Handoff.
7. **Checklists** — multi-step work gets a copy-paste progress checklist.
8. **Concrete outputs** — fixed markdown templates so the next skill can parse them.
9. **Repo paths with `/`** — never Windows backslashes in skill paths.
10. **Point to project docs** — screenshot infra lives in `docs/ui-test-screenshots.md` and `screenshots/manifest.md`; do not fork instructions.

## Pipeline order

```text
capture-app-screenshots (before)
  → lock-task-scope
  → explore-directions
  → confirm-work-plan
  → [implement per Confirmed Plan only]
  → post-change-review
  → capture-app-screenshots (after)
  → pr-with-screenshots
```

| Skill | Role |
|-------|------|
| `capture-app-screenshots` | CI UITest screenshots → `screenshots/` |
| `lock-task-scope` | Freeze In/Out scope |
| `explore-directions` | Read-only options (no code) |
| `confirm-work-plan` | Orchestrator freezes plan (gate) |
| `post-change-review` | Security + UI crash/overflow review |
| `pr-with-screenshots` | PR + evidence |

## Related repo docs

- [docs/ui-test-screenshots.md](../../docs/ui-test-screenshots.md)
- [screenshots/manifest.md](../../screenshots/manifest.md)
