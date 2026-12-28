# Claude Opus 5.5 — Wave 1 implementation review

**Verdict: PASS — no genuine Wave 1 blockers.** One trust gap in print and one HTML/accessibility defect should be fixed before or alongside release; both are small. Neither contradicts the final evidence, but the evidence also does not cover them.

## Evidence confirmed

- Parse: `app.R`, `helpers.R` and `test-wave1-trust.R` all PARSE OK.
- Tests: 3 files, 0 failed, 0 warnings, 0 skipped, 4,235 passed.
- Rendered checks: 371 checks, 0 failures. Contrast minima: text/line 4.548, text/surface 6.53, accent/surface 3.04, body 11.79.
- Print: both PDFs are one A4 page.

## Should-fix findings

### F1 — Medium, trust: printed review omitted data-as-of and scope labels

The print footer had no `DATA_AS_OF`, no “bundled snapshot, not a live feed”, no unique-match/club-match-row scope and no pointer to the correction log. The PDF is the artifact most likely to leave the app without context, so the snapshot label was missing exactly where it matters. No test checked it.

**Requested fix:** add `DATA_AS_OF` and the unique-match/club-match-row scope to the source line, and re-check the one-page fit.

### F2 — Medium, accessibility/HTML validity: hand-built tables had caption last and no column scope

Affected tables: `h2h_table`, `five_table`, `demand_table`. Each placed `tags$caption` after `tbody` and omitted `scope="col"`. HTML requires the caption to be the first child of the table. The shared `accessible_table` helper and correction log already did this correctly.

**Requested fix:** move captions before `thead` and add `scope = "col"` to column headers.

## Low / optional later

- **F3 — Trust consistency:** derive hard-coded rounds, game counts and the 194-player figure so they do not go stale after a refresh. The overview KPI fixes its heavy-loss threshold at 40 while the Quarters slider changes; the label says 40+, so this is honest but potentially confusing.
- **F4 — Share edge case:** cross-origin framing returns the iframe's own URL rather than the outer page. The current same-origin static host passes; note this if hosting topology changes.
- **F5 — Share edge case:** restore ordering is correct by inspection but relies on Shiny flush order. Final state and invalid fallbacks are browser-tested; there is no `testServer` test for `share_outer_query`.
- **F6 — Accessibility:** the copy-status live region is created only after a copy, which some screen readers may not announce. A persistent empty live container would be more robust.
- **F7 — Test robustness:** source-grep tests are brittle, though `testServer` and rendered checks mitigate this.
- **F8 — Contrast margin:** the minimum text/line ratio is 4.548:1, just above 4.5. The unit loop would catch regressions. Raw accent is used only for large text or non-text indicators at their appropriate target.

## Verified correct

- All 18 clubs are present; no Richmond-only banner remains.
- Trust wording distinguishes 414 club-match rows from 207 unique matches; no forecasts or invented dates.
- Overview cards are native buttons.
- All eight plots have reactive alt text and keyboard-reachable chart table alternatives.
- Share values are whitelisted or bounded; existing `?club=` links still work.
- Mobile and A4 print checks pass.
- No private data, paid pilot, commit, push or deployment is involved.
## Final delta confirmation — DELTA PASS

No Wave 1 blockers remain.

- **F1 fixed:** print footer now carries scope and data-as-of, including 207 unique matches, 414 club-match rows and the correction-log pointer. `pdftotext` confirms the line and `pdfinfo` confirms one A4 page per club.
- **F2 fixed:** h2h, five-seasons and benchmarks tables now have captions first and `scope="col"` on every header. Print table headers are scoped too.
- **F3 mostly fixed:** rounds, games per club and the U23 count are computed. The overview KPI still uses a fixed -40 threshold and its label says so; this is optional, not a blocker.
- **F6 fixed:** persistent status region with `aria-live` and `aria-atomic`.
- **Evidence:** 4,256 WebR passes with zero failures/warnings; 398 rendered checks with zero failures.
- F4 (cross-origin copy URL), F5 (no testServer test of share restore) and F7 (source-grep tests) remain optional later items.
