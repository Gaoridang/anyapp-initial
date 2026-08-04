# UI adjacent crash + overflow checklist

Use when the diff touches SwiftUI/UIKit views, navigation, lists, sheets, or shared UI components.

## Fan-out

- [ ] List changed View/UI files
- [ ] Grep for shared components/modifiers used elsewhere
- [ ] List navigation entry points (tab, link, sheet, deep link)
- [ ] Parent / child / sibling screens in the same flow

## Crash risks

- [ ] Force unwraps / `as!` / IUO in changed paths
- [ ] `ForEach` identity stability
- [ ] Index use after delete/filter
- [ ] Optional model / SwiftData objects assumed non-nil in UI
- [ ] Double present / dismiss races
- [ ] Main-actor UI updates from background work

## Overflow / layout

- [ ] Primary CTA `isHittable` risk (toolbar, bottom bar)
- [ ] Long text truncation without intentional lineLimit strategy
- [ ] Fixed frames that clip Dynamic Type
- [ ] Overlapping ZStack content
- [ ] List rows with unconstrained horizontal growth
- [ ] Safe area ignores without reason

## State matrix

For each primary screen in scope:

| State | Considered | Notes |
|-------|------------|-------|
| empty | Y/N | |
| populated | Y/N | |
| loading | Y/N | |
| error | Y/N | |

## Tests / shots

- [ ] Smoke UITests still valid
- [ ] Screenshot scenarios cover new screen-ids/states
- [ ] After capture planned for same screen-ids as before

## Severity guide

| Level | Examples |
|-------|----------|
| blocker | Likely crash; secret; scope violation; smoke red |
| warn | Possible overflow on long strings; missing after-shot |
| pass | No issues found on axes in scope |
