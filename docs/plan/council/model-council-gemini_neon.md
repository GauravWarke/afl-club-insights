# Gemini Neon — Wave 1 implementation review

**Overall verdict: PASS. No genuine Wave 1 blockers.**

The supplied source satisfies the Wave 1 scope and is corroborated by final evidence:

- All three R files parse cleanly.
- 4,235 testthat assertions pass with zero failures, warnings and skips.
- 371 Playwright checks pass with zero failures across desktop and mobile, all seven sections, all eight chart alternatives, keyboard cards, share links, full-screen, empty rounds and print.
- All 18 rendered club palettes meet the targeted contrast checks.
- Both PDFs render cleanly on one A4 page with a white background and legible dark text.

## Non-blocking findings

### 1. Low — print h2 accent border is invisible for white-accent clubs

`@media print` used `border-bottom: 2pt solid var(--acc)`. Seven clubs use white as `--acc`; the rule disappears on the white print background. This is visible by comparing the Collingwood and Richmond PDFs. The matrix only checked body colours, so it did not flag the issue.

**Suggested fix:** use a fixed dark print border.

### 2. Low — printed review omits the bundled-snapshot caveat

`.rt-scope` is hidden in print and the print footer omitted `DATA_AS_OF`. The caveat was present on screen and in `07 Straight talk`, but not in the artifact most likely to circulate independently.

**Suggested fix:** append `DATA_AS_OF` and the round/match scope to the print footer.

### 3. Low — `trend_data()` does not guard NULL `input$player`

`NULL %in% x` yields `logical(0)` and can throw `argument is of length zero` inside `if (...)`. The failure did not occur in the supplied tests because selectize initialises a value and the tests set one.

**Suggested fix:** use `if (!isTruthy(input$player) || !(input$player %in% young_c()$player_name))`.

### 4. Low — inconsistent `scope="col"` on non-chart tables

`h2h_table`, `five_table`, `demand_table` and print tables omitted `scope="col"`, while chart alternatives and the correction log included it. The browser matrix only checked the eight chart alternatives.

**Suggested fix:** add `scope = "col"` to the standalone screen and print tables.

### 5. Info — hard-coded league U23 count and static missing `--acc-text`

The 194-player count was hard-coded rather than derived from `nrow(young)`. Separately, static `:root` omits `--acc-text` until `club_css` renders, creating a brief unstyled-variable window. Neither caused a supplied test failure.

## Test coverage gaps

- No end-to-end bare legacy `?club=Collingwood` check or apostrophe/punctuation player-name browser check.
- Keyboard tests cover Enter on the three desktop Richmond cards, but not Space activation or keyboard toggling of native details/summary.
- Empty-state browser coverage is strongest for Quarters; Players and zero-meeting Head-to-head states are not separately exercised.
- The full seven-section/eight-chart/mobile/print matrix runs on Richmond and Collingwood; all 18 clubs receive palette and R-level coverage.

These are non-blocking evidence-breadth improvements, not evidence of a Wave 1 failure.
## Final delta confirmation — DELTA PASS

All earlier findings are addressed and verified:

1. **Print rules:** `.rt-print h2` now uses `border-bottom:2pt solid #111`. Both final PDFs render cleanly on one A4 page.
2. **Print provenance:** the footer includes full competition/season/round/club/unique-match/club-match-row scope, `DATA_AS_OF`, and the `07 Straight talk` correction-log pointer.
3. **Table structure:** `h2h_table`, `five_table` and `demand_table` now place caption first and apply `scope="col"` to every header; print tables are scoped too.
4. **Empty/NULL player safety:** trend and scatter reactive/plot/alt paths guard `input$player` with `isTruthy`.
5. **Computed labels and live region:** `DATA_GAMES_PER_CLUB` and `DATA_U23_PLAYERS` replace hard-coded counts, and `#share_status` provides a persistent polite live region.

Final evidence confirmed: all three files PARSE OK; 4,256 WebR passes with zero failures/warnings/skips; 398 rendered checks with zero failures and all 18-club contrast minima preserved.

**No remaining Wave 1 blockers.**
