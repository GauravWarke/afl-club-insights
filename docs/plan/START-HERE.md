# AFL Club Insights: master build plan for Waves 0–7

28 December 2026 | **Research complete. Free Showcase tested locally. Waves 2–7 are plans, not shipped features.**

## All waves at a glance

| Wave | Deliverable | Status and decision |
|---|---|---|
| 0 · Research | Source audit, competitor comparison and tier strategy | Complete. Preserve the existing all-club app. |
| 1 · Free Showcase | Trust labels, accessible chart tables, shared views and printable club reviews | Local checks passed. Release is not authorised. |
| 2 · Customer discovery | Interview record, file compatibility checks and rights register | Not started. Approve contacts and file exchanges first. Require 10 interviews across 5 or more clubs, 3 repeat requests and 2 authorised paid commitments. |
| 3 · Paid diagnostic | Three or four match reviews with PDF, permitted CSV and coach walkthrough | Blocked until Wave 2 passes and the exact pilot is approved. Track renewals, delivery time and costs. |
| 4 · Automation decision | One-page case for automating a recurring task | Require at least 3 paying teams, repeated use and viable economics. Keep manual delivery if software cannot reduce the measured workload. |
| 5 · Club Workspace | Private file checks, exception reports and controlled exports | Proposed. Approve hosting and budget; verify access separation and recovery with synthetic clubs first. |
| 6 · League distribution | Multi-club onboarding and permitted reporting | Proposed. Prove the club workflow and secure league, club and supplier permissions first. |
| 7 · Predictions Lab | Separate evaluation of forecasts against simple baselines | Deferred. Do not publish forecasts without suitable data, rights, validation and separate approval. |

[Detailed wave plans](#detailed-wave-plans) · [Wave 1 results](#implementation-report) · [Council review](#final-review) · [Strategy and technical design](#product-and-build-plan)

## Detailed wave plans

### Wave 0 — current research and decision record

**Original research scope:** public research, source/calculation review and this plan.  
**Excluded from the original research scope:** repository edits, installs, deployments, live tests or customer outreach.

**Exit:** the user approves one next workstream and its exact boundary. Approval of this document does not approve every later wave.

### Wave 1 — Free Showcase trust and usability

**Approved and tested locally:** trust corrections and rendered checks. The table below is the original acceptance plan, not a record that every target passed. Real screen-reader testing, CSV export validation and the five-user task study are not established by the local evidence. See the implementation report for tested scope.

| Work | Acceptance evidence | Stop/redirect |
|---|---|---|
| Correct unique-match inference wording and the score-involvement/inside-50 claim. | Regression expectations show 414 rows = 207 matches × 2; model/uncertainty wording agrees with the design; no causal “strongest driver” claim. | If the underlying data/rights scope does not permit the public presentation, restrict or remove the affected outputs as advised rather than hiding the problem. |
| Add data-as-of, competition/season/scope labels, source/correction log and useful empty states. | Every chart displays its own scope and denominator; stale/failed/missing/permission states are distinguishable. | No silent fallback to stale or Richmond-only data. |
| Make overview cards keyboard-operable and add chart alternatives, accessible names and download/table routes where rights allow. | Rendered keyboard and screen-reader checks pass; eight previously unlabelled plot calls have meaningful alternatives; normal-text contrast target is 4.5:1. | Do not claim WCAG conformance from source alone. Hold promotional release until material blockers are fixed. |
| Add stateful club/tab/filter sharing without rebuilding the app. | Shared links restore the intended club and relevant view/filter state; invalid state produces a useful default. | Preserve existing `?club=` compatibility. |
| Test mobile, loading, print and export. | Cold/warm load, device/browser, overflow, A4 pagination, CSV content and failure states are logged; long loaders provide status/retry or a lightweight public summary. | Fewer than 4/5 users completing the key share/export task after one iteration stops new feature work until delivery is fixed. |
| Preserve documented 18-club and club-pair regressions. | Existing documented 18-club/306-pair expectations are actually run and pass after approval; all 18 outputs remain present. | Earlier documentation of tests is not treated as an execution result. |

### Wave 2 — customer and rights discovery (approval pending)

**Approval required:** every outreach contact and any real file exchange. Synthetic/de-identified demonstrations may be approved in parallel with Wave 1; real paid processing may not.

1. Recruit qualified adult-grade opportunities across at least five independent clubs; do not count multiple friendly contacts at one club as five clubs.
2. Complete ten qualified interviews covering coach, budget holder and data custodian; show the current artifact rather than asking only hypothetical feature questions.
3. Screen incumbent supplier, current spend, volunteer time, export path, rights and the distinct unresolved question.
4. For each serious pilot opportunity, obtain approval for and inspect **two authorised real sample files per target data type**. Profile them against the capability matrix before a binding quote or paid commitment.
5. Confirm private-processing/derivative rights, supported panels, recipient, mapping/cleanup effort and stop conditions. Only then offer a fixed-scope quote and record the effort baseline.
6. Obtain at least three genuine repeat-use requests and two authorised paid commitments. Record the full 10-interview/5-club/3-repeat/2-commitment gate explicitly. Earlier interest or an unpaid trial does not count as a paid commitment.

**Stop/redirect:** after ten qualified interviews and the required sample/scope checks, fewer than two authorised paid commitments pauses paid build work. Missing rights, no repeatable file, or an incumbent that already solves the problem stops that opportunity. More interviews do not erase a failed gate; a changed segment/problem requires a new, explicit test.

### Wave 3 — rights-cleared concierge pilot

**Approval required:** the exact paid offer, customer, data processing and delivery method.

| Entry condition | Delivery | Exit evidence |
|---|---|---|
| Full Wave 2 demand gate passed: ten qualified interviews, at least five independent clubs, three repeat-use requests and two authorised paid commitments. For each pilot, two authorised real files per target type were checked before its binding quote/commitment; one usable authorised file is required per pilot match before processing; rights and recipient documented; sold panels supported or explicitly changed before agreement. | Fixed three- or four-match block, one mapping revision, A4/PDF and authorised CSV, one walkthrough, one revision round and a follow-up. | Paid commitment and delivery authority confirmed; repeat request/renewal evidence; setup/cleanup/analysis/QA/support minutes; value evidence; deletion/retention executed; unit economics include all attributed costs. |

**Stop conditions:** missing commercial/private-processing rights; unsupported player-period/age/exposure claims; repeated unresolved score reconciliation; incumbent report already answers the question; cleanup or support makes contribution unattractive; no repeat use; or buyer requests public examples/model training/league access outside scope.

### Wave 4 — automation business case

**Before starting automation**, require all of:

- at least three paying teams;
- repeated multi-match use, not one friendly demonstration;
- measured effort and viable economics after onboarding, cleanup, QA, support and other attributed costs;
- an identified, repeated bottleneck with evidence that software will remove it;
- repeatable source mappings and acceptable data-quality exceptions;
- at least one corroborated changed question/decision per renewing club;
- an owner for security, privacy, support and ongoing maintenance.

The output is a one-page automation case naming the single bottleneck, baseline minutes, expected change, risks and rollback. If bespoke cleanup, capture/video or analyst interpretation is the only valued component, do not build a portal to disguise that service cost.

### Wave 5 — Club Workspace

**Approval required:** architecture, hosting, budget, security tests and implementation.

1. Choose private batch, managed R, self-hosted container or another option using the hosting scorecard; record total cost and rejected alternatives.
2. Automate validated ingest, exception reporting and repeatable report QA before adding broad dashboards.
3. Pass tenant, role, export, retention, backup/restore, incident and accessibility tests with synthetic tenants before real data.
4. Migrate one authorised repeat-use workflow at a time with a manual fallback and measured support.
5. Keep the public and private data stores/builds separate and the public site free.

**Stop/rollback:** any cross-tenant exposure, unrecoverable data loss, unsupported rights, uncontrolled per-viewer costs or support burden returns the affected workflow to secure manual delivery.

### Wave 6 — League Distribution

**Approval required:** league/club/vendor permissions, procurement and pilot scope.

- Test onboarding and reporting with several clubs only after multiple teams have benefited and support/procurement appears repeatable.
- Keep permissions and software as separate tracks: conversations may have started earlier, but league software is not built until the club workflow is stable.
- Use common definitions only where capture methods are genuinely comparable. Protect small clubs and player identities.
- No blanket league player-level access, automatic benchmarks, exclusive-data assumption or public cross-club ranking.
- If an official supplier covers the same job, seek a complementary/partner role or choose another market rather than duplicating its feed.

### Wave 7 — Predictions Lab

No scheduled build. Reopen only with a distinct paying/user need, sustainable licensed pre-match inputs, pre-match cutoffs, chronological rolling-origin evaluation, simple/public benchmarks, calibration and prospective results. Even a promising forecast needs separate evidence that it improves a coaching/development decision.

## Current implementation status

The free site remains the starting point for all 18 clubs. The local build passed 4,256 R checks and 398 browser checks. All three reviewers passed the final changes. The full desktop and mobile walkthrough covered Richmond and Collingwood; calculations and colour checks covered all 18 clubs.

## Decision and next steps

| Work | Status | Next decision |
|---|---|---|
| Free Showcase | Trust, sharing, accessibility and print changes tested locally | Approve a commit and push to the working branch only. Merge and deployment need separate approval. |
| Club and coach diagnostics | Planned only | Approve discovery before outreach. Before Wave 3, require 10 qualified interviews across at least five independent clubs, three repeat-use requests and two authorised paid commitments. |
| Broader statistics and predictions | Deferred | Review data rights and validation separately. No forecasts are included. |

## Implementation report

**Date:** 2026-12-28  
**Status:** Local implementation and verification complete. Awaiting release approval.  
**Repository:** https://github.com/GauravWarke/afl-club-insights  
**Local branch:** `wave1/free-showcase-trust`  
**Base:** `origin/dev/all-club` at `f45c004`  
**Live site:** https://gauravwarke.github.io/afl-club-insights/ — unchanged

No commit, push, merge, deployment, club outreach, private-data processing, paid pilot or prediction work has been performed.

### Result

Wave 1 passes the local source, calculation and rendered checks. The existing all-club base is preserved; this is not a greenfield rebuild.

| Check | Final evidence | Result |
|---|---|---|
| R source parsing | WebR, R 4.6.0 | `app.R`, `helpers.R`, `test-wave1-trust.R`: PARSE OK |
| Testthat regression suite | `evidence/webr-tests-final-6.log` | 3 files, **4,256 passed**, 0 failed, 0 warnings, 0 skipped |
| Rendered browser matrix | `evidence/pw-wave1-matrix-final-9.log` | **398 checks**, 0 failures |
| Club palettes | `evidence/pw-contrast-final.json` | All 18 current rendered palettes checked |
| Print review | `evidence/print-collingwood-final.pdf`, `evidence/print-richmond-final.pdf` | One readable A4 page per club |
| Final source/bundle hashes | `SHA256SUMS.txt` | Local test bundles match the packaged source |

The browser matrix covers desktop and mobile, Richmond and Collingwood, all seven sections, 32 reactive chart-description checks, 32 chart-table checks, standalone-table caption order and scoped headers, keyboard card activation, all 12 share fields, invalid-link fallback, persistent clipboard status and success/failure, empty rounds, full-screen, print, overflow and all 18 club palettes. The WebR regression suite includes the 18-club and 306-ordered-pair calculation tests.

Final-run cold/warm timings were 27.9/25.9 seconds to usable Overview in the concurrent local test harness. These are test observations, not a production performance benchmark.

### Corrections delivered

1. **Trust and calculation wording**
   - 414 club-match rows are described as 207 unique matches seen from two club perspectives.
   - Mirrored rows are not treated as independent evidence.
   - The unsupported “strongest single link” territory headline is removed.
   - Inside-50 and score-involvement correlations are reported with an association-not-cause warning.

2. **Scope, provenance and corrections**
   - Persistent competition, season, all-club scope and bundled-snapshot labels.
   - No exact match date is invented because the CSVs have no match-date field.
   - A visible correction log distinguishes display/method changes from CSV changes.

3. **Keyboard and non-visual access**
   - Overview section cards are native buttons and work with Enter.
   - All eight charts have reactive descriptions and captioned data-table alternatives with scoped headers.
   - Meaningful accent indicators target at least 3:1; normal text targets at least 4.5:1.

4. **Stateful sharing and labels**
   - Club, section and filters are restored from the top-level URL, including inside the static iframe host.
   - Existing `?club=` links remain valid.
   - Invalid values fall back safely; clipboard success and failure appear in a persistent polite live region.
   - Rounds, games-per-club and U23 population labels are derived from the bundled data rather than hard-coded.

5. **Mobile, charts and print**
   - Mobile round labels and minimum-games labels are thinned to prevent collisions.
   - Club actions have clear space above the scope bar.
   - Quarter-chart callouts now sit on contrasting filled labels; legends wrap and axis titles remain visible.
   - Game-by-game x-axis ticks use at most seven separated breaks.
   - Empty selections explain what happened and how to widen the range.
   - Print uses a white, single-page A4 club review rather than the dark app surface. Section rules remain visible for white-accent clubs, and the standalone PDF keeps the snapshot/match scope.

### Contrast evidence

Lowest ratios recorded across all 18 rendered club palettes:

| Pairing | Minimum | Target |
|---|---:|---:|
| Accent text on surface | 6.532:1 | 4.5:1 |
| Accent text on background | 7.522:1 | 4.5:1 |
| Accent text on line | 4.548:1 | 4.5:1 |
| Meaningful accent on surface | 3.038:1 | 3:1 |
| Meaningful accent on background | 3.578:1 | 3:1 |
| Body text | 11.791:1 | 4.5:1 |
| Note text | 11.676:1 | 4.5:1 |

These are targeted checks, not a claim of complete WCAG conformance or assistive-technology certification.

### Visual evidence

`evidence/` contains desktop and mobile overviews, dedicated mobile chart and player-sidebar captures, restored-player sharing, and rendered A4 pages. Final visual inspection found no clipping, overlap, dark-print background, invisible white-club print rules, truncated legends, unreadable quarter callouts, colliding trend ticks or slider-label collisions in the inspected states. Viewport screenshots are distinguished from full chart/sidebar element captures.

### Implementation Model Council

See `council/`. GPT-6.2 Sol, Claude Opus 5.5 and Gemini Neon all returned **PASS** with no Wave 1 release blocker. Their small print, table-structure and empty-player findings were resolved inside Wave 1 and covered by the expanded final suite. The final review follows this report.

### Package contents

- `app/` — complete runnable app and unchanged bundled CSVs.
- `tests/` — existing regressions plus `test-wave1-trust.R`.
- `evidence/` — final logs, JSON, rendered images, A4 PDFs and the Playwright matrix.
- `council/` — implementation council reports and synthesis.
- `wave1-tracked.patch` — tracked diff against the supplied base.
- `SHA256SUMS.txt` — source and local bundle hashes.

Run from the package root with `shiny::runApp("app")`. With system R available, run `testthat::test_dir("tests/testthat")` from the package root.

### Boundaries and next gate

- The live site and repository remain untouched.
- Paid concierge, team-period, player-period, club workspace and league distribution work remain behind their approved evidence and commercial gates.
- Predictions Lab remains deferred.
- No automatic cross-club benchmarks, public customer examples, league player-level access or customer-data training are introduced.
- The two representative clubs receive the full rendered section matrix; all 18 clubs receive palette and calculation coverage. Broader assistive-technology testing remains a follow-up, not a claim made here.

**Approval required before commit, push, merge or deployment.**

## Final review

### Verdict

**GPT-6.2 Sol: PASS. Claude Opus 5.5: PASS. Gemini Neon: PASS.**

All three reviewers independently found **no Wave 1 release blocker** in the supplied source and final evidence. They confirmed the 4,235-pass WebR suite, the 371-check rendered matrix, all-club coverage, safe descriptive wording, 414 rows/207 unique matches, accessible chart alternatives, share-state validation and one-page A4 output.

### Agreement

The reviewers agreed that:

- The all-club Free Showcase base is preserved; this is not a Richmond-only or greenfield result.
- Club-match rows are not presented as independent matches or independent evidence.
- No exact match date, causal claim, forecast or complete WCAG-conformance claim is made.
- The eight chart alternatives and keyboard section cards are real rendered features, not just source strings.
- The two-club full browser matrix does not equal exhaustive all-club assistive-technology coverage.

### Findings resolved in the final source

| Finding | Raised by | Resolution |
|---|---|---|
| Printed review omitted snapshot and unique-match scope | Claude F1, Gemini 2 | Print footer now carries competition, season, rounds, clubs, unique matches, club-match rows, `DATA_AS_OF` and the correction-log location. |
| Three hand-built tables had captions last and no column scope | Claude F2, Gemini 4 | Captions are first; every column header has `scope="col"`; print table headers are scoped too. Browser checks now inspect these tables. |
| White print rules disappeared for white-accent clubs | Gemini 1 | Print section rules use fixed dark `#111`, including Collingwood. |
| `trend_data()` could fail on a zero-length player input | Gemini 3 | The reactive and plot guard now use `isTruthy`; empty-player alt text is also safe. |
| Copy feedback live region was created only after copying | Claude F6, GPT optional | A persistent `role="status" aria-live="polite"` container now exists before feedback. |
| Rounds, games and U23 population were hard-coded in prose/labels | Claude F3, Gemini 5 | They are derived from the bundled data and covered by current-data assertions. |

### Remaining non-blocking follow-ups

- Check focus handoff after an Overview card hides its activating button, plus Space activation and destination announcement with real assistive technology. Native Enter activation is tested.
- Test delayed clipboard responses after a filter change and the cross-origin framing case. The approved same-origin static host and steady-state clipboard behaviour are tested.
- Add end-to-end legacy `?club=` and apostrophe/punctuation player-name cases if broader share coverage is desired. Helper-level apostrophe coverage already exists.
- Consider a persistent initial `--acc-text` value to remove the brief pre-render CSS-variable window.
- Keep the final evidence scoped: full rendered section/chart coverage is for Richmond and Collingwood; all 18 clubs have rendered palette and R-level coverage. Contrast ratios alone are not WCAG certification.

### Council disposition

No blocker requires a redesign, new data, a paid-tier action or deployment. The small trust, HTML and empty-state findings were resolved inside the already-approved Free Showcase Wave 1 and sent back to all three reviewers as a focused delta.

**Final delta result: GPT-6.2 Sol — DELTA PASS; Claude Opus 5.5 — DELTA PASS; Gemini Neon — DELTA PASS.** All three confirmed 4,256 R passes, 398 rendered checks, the print/table/empty-player fixes and one-page A4 output. No remaining Wave 1 blocker was found. Final package test counts are recorded in `START-HERE.md`.

## Product and build plan

**Planning baseline, before Wave 1 implementation.** The evidence and action boundaries below describe the research stage only.

**Deep Research refinement:** 28 December 2026  
**Product:** [AFL Club Insights](https://gauravwarke.github.io/afl-club-insights/)  
**Purpose:** One consolidated product, competitor and build plan for expanding the existing all-club base into a tiered offer without losing the working free site.  
**Evidence boundary:** Public sources and the supplied/current project materials only. No private exports, licences, customer interviews, checkout, paid pilot or rendered app test has been completed.  
**Action boundary:** Planning only. No code, repository, deployment, live test or customer outreach is authorised or has been performed for this refinement.

### 1. Executive decision

**Build in tiers, but do not build three products at once and do not turn the current app into one paywall.**

1. **Free Showcase — retain and harden.** Keep the login-free, all-club experience. Fix credibility, freshness, accessibility and sharing before promotion.
2. **Club Review — Concierge — test manually.** Sell a fixed-scope, rights-cleared post-match interpretation, not a generic statistics PDF. Deliver only the panels the authorised file supports.
3. **Club Workspace — automate later.** Start only after at least three paying teams, repeated multi-match use, measured viable economics and one demonstrated bottleneck.
4. **League Distribution — channel later.** Permission and incumbent-supplier conversations may start now; league software, player-level access and cross-club benchmarks remain later and permission-dependent.
5. **Predictions Lab — parked.** Descriptive opponent context may improve a review, but a separate tipping or prediction product is not the next business.

The simple customer promise is:

> “Send the file your club is allowed to share. We will show which moments and development questions deserve attention, explain the evidence and missing data, and hand the coach a review they can use.”

This is different from promising more statistics. Powercoach already supplies automated quarter-break and post-game reviews, Premier Data sells weekly reports and season reviews, and iSports supplies coded games and vision workflows. The opportunity is **transparent interpretation over the club’s existing workflow**, not another capture app or PDF generator ([Powercoach pricing](https://powercoach.ai/pricing); [Premier Data reports](https://premierdata.com.au/product/2026-weekly-club-match-reports/); [iSports AFL](https://isports.net.au/afl-stats/)).

**No price is validated.** A$499–999 per team/season remains a sensitivity anchor for a future lower-touch offer, not a recommended list price or an interview opener. The concierge offer should use a setup fee plus a capped per-match or small-match-block scope, discovered through current-spend, budget and effort evidence.

#### What the Deep Research changed

| Evidence | Product decision |
|---|---|
| PlayHQ’s current AFL marketing says it tracks disposals, goals, behinds, tackles, marks, clearances and other metrics; its reporting page advertises PDF, Excel and CSV exports ([AFL page](https://get.playhq.com/find-your-sport/afl); [reporting](https://get.playhq.com/features/reporting)). | **Do not claim that every PlayHQ competition lacks possessions.** Replace PlayHQ-only/vendor-only product labels with a file-by-file capability check. The public pages prove advertised capability, not a universal export schema. |
| PlayHQ terms require a licence for commercial use of **PlayHQ content** ([terms](https://www.playhq.com/terms)). Separately, this plan proposes discussing any programmatic access with the provider before integration design; that precaution is not attributed to a terms clause. | Club possession is not proof of commercial derivative/export rights. Map independently captured club data, PlayHQ-hosted content and vendor-tagged data separately before a binding quote and private processing. |
| Indexed PlayHQ support documentation describes public versus approved-partner APIs and association involvement for credentials; direct support pages later redirected to a 404 ([API guidance](https://support.playhq.com/hc/en-au/articles/5692630887065-How-To-Use-PlayHQ-API-s)). | Treat these as historical/indexed documents, not a live integration contract. Start league/vendor rights conversations early; do not promise an API connection. |
| Premier Data lists Weekly Club Match Reports at **A$250 plus GST** on a 20-game basis and a Club Season Review at **A$750 plus GST** ([weekly reports](https://premierdata.com.au/product/2026-weekly-club-match-reports/)). | A generic weekly PDF cannot be the business. Sell a distinct coaching/development decision and a safer handoff. |
| Powercoach lists A$499/A$999/A$1,999 per team/season and includes automated post-game reporting in the A$999 tier ([pricing](https://powercoach.ai/pricing)). | Human work cannot be bundled as unlimited weekly analysis inside the same anchor. Cap matches and revisions; measure every minute. |
| Posit documents shinyapps.io migration waves beginning in 2027, with billable seats for every person viewing private Connect Cloud content ([migration](https://docs.posit.co/shinyapps.io/guide/migration/)). | Hosting is a commercial decision, not a final deployment detail. Do not default to either a managed platform or a cheap VM. |
| OAIC guidance makes privacy coverage fact-dependent, and its 2026 Children’s Online Privacy Code may affect covered services likely to be accessed by people under 18 from 10 December 2027 ([sporting clubs](https://www.oaic.gov.au/privacy/privacy-guidance-for-organisations-and-government-agencies/organisations/sporting-clubs); [Children’s Code](https://www.oaic.gov.au/news/media-centre/landmark-code-sets-new-standard-for-childrens-online-privacy)). | Exclude minors, health, GPS and raw vision from the first pilot as product policy. Obtain advice on actual applicability; Australian hosting is not automatically legally required. |
| AFL reported around 230 leagues, 2,600 clubs, 17,500 teams and 530,000 registered participants in 2023 ([AFL](https://play.afl/victoria/news/local-footy-week-celebrate-return-grassroots-game)). | This is market scale, **not demand**. No serviceable market, conversion rate or revenue forecast is claimed until clubs complete discovery. |

#### Non-negotiable product rules

- Preserve the working 18-club base; do not replace it with a greenfield redesign.
- Treat 414 team rows as 207 matches × two perspectives, not 414 independent matches.
- Put source, competition, season, match date, period, grain, denominator and missingness beside each result.
- Missing means **not supplied, not applicable, not exportable, not authorised or unusable**; never silently zero.
- Separate team-period, player-match, player-development and player-period panels unless the file truly links them.
- No silent downgrade: if a fuller review was sold and the file cannot support it, pause, agree a reduced scope/refund and record the exception.
- No automatic cross-club benchmarks, league player-level access, public examples or training on customer data.
- No prediction claim from retrospective R².

### 2. Product map and tier-specific UI/UX

#### One platform, different jobs

| Tier | Customer and job | Offer | Commercial status | Advance only when |
|---|---|---|---|---|
| **Free Showcase** | Fans and club staff exploring AFL clubs. “Show me what happened and explain the limits.” | Existing all-club selector, quarter diagnosis, under-23 view, five-season context, printable review, methods and rights-cleared exports. No private upload. | Free and login-free. | Public rights and trust checks pass; public data remains appropriate. |
| **Club Review — Concierge** | An adult community/state-league team with an authorised file, coach owner and a real review meeting. “Tell us what to inspect next.” | One onboarding, fixed number of matches, supported Team Period and/or Development Add-ons, PDF/CSV handoff and walkthrough. | **Test, not a launched service.** Setup plus capped per-match/block quote after qualification. | Rights, data, demand and delivery economics pass; repeat use is requested. |
| **Club Workspace** | A repeat customer that needs private history and lower-friction delivery. “Keep our authorised reviews in one place.” | Authenticated upload/review history, exception report, report QA, role-based exports, retention/deletion and support log. | Conditional; no platform selected or price set. | At least three paying teams, repeat multi-match use, measured viable economics and a proven bottleneck. |
| **League Distribution** | A league buying onboarding/reporting for several clubs. “Give clubs a consistent review without a new stats feed.” | Repeatable onboarding, club-scoped reports and league administration only where authorised. | Conditional channel, not another codebase. | Several clubs benefit; procurement/support repeat; league, club and vendor permissions align. |
| **Predictions Lab** | A separately demonstrated audience with lawful, sustainable pre-match inputs. | No current offer. | Parked. | Distinct need, rights, pre-match cutoffs, simple benchmarks and prospective evaluation. |

**Where “broader statistics” belongs:** richer descriptive statistics are not a third product by default. Add them only when they improve a Free Showcase explanation or an authorised Club Review question.

#### Free Showcase: pages and functions to retain or refine

| Section | Refined UI/UX | Metrics and behaviour | Gate/exclusion |
|---|---|---|---|
| **Overview** | Keep one club selector and club identity. Make the cards real navigation controls with visible focus and pressed states. Show competition, season, data-as-of and scope at the top. | Recent form, next/last opponent only where fixture data are current, top-line quarter and development findings. Do not imply an injury/GPS/pressure measure. | Public, rights-cleared data only. A stale feed produces a warning and last-known timestamp, not a silent “current” label. |
| **Results and opponents** | Separate “actual meetings” from “rounds lined up.” Keep club, season, venue and finals filters in one visible scope bar. | Scores, margin, quarter scores, win/loss, opponent, venue and sample count. Unique match IDs drive match counts. | Missing quarter values remain missing. No invented expected score. |
| **Quarters** | One scope label for every chart: competition, season, rounds, opponent set and completed periods. Provide a table/CSV equivalent. | Quarter for/against, differential, conversion and late-game change with sample size. | Do not mix a local threshold with a full-season peer without explaining it. Overtime is separate. |
| **Under-23 development** | Use stable player IDs, show age rule and exposure. Separate “selected in team” from “actually played” if those fields are available. | Recent appearances, per-game and per-exposure rates, role/position caveat and three-match context where samples allow. | DOB/exposure missing means no age/rate claim. Positions are team-sheet labels, not tracked locations. |
| **Match-stat benchmarks** | Keep the existing position-group view beside a visible sample and exposure definition. Compare a club with the league only when role groups and match coverage align. | Per-full-game contested possessions, pressure acts, tackles and disposals by position group, with player-game counts. | Match statistics only: never relabel these as GPS distance, sprint load or a physical-training target. |
| **Five-season history** | Keep long-context charts small and readable; show definition changes by season and distinguish club from competition changes. | Club-season record, scoring and metric trends with season sample sizes. | No direct AFL/AFLW or state-league comparison without a common definition. |
| **Straight talk** | Keep the existing limits and coach questions. Repeat the relevant limit beside charts and reports instead of hiding everything on this page. | State no-cause, no-forecast and no-GPS/vision limits; turn findings into questions for coaches rather than prescriptions. | This page does not cure an overconfident claim elsewhere. Update the wording whenever a capability changes. |
| **Club review/print** | Preserve the A4 handoff; add report date, data coverage, selected filters and sources. Avoid charts split across pages. | Results, quarters, up to six development players only if supported, five-season context and limitations. | “Printable” is not proof of accessibility until keyboard, contrast, reflow and pagination are tested. |
| **Methods and data** | Plain-language definitions, grain, formula, missing rule, source and correction log. Export only what the rights allow. | 414 team rows = 207 unique matches × 2; 194 U23 rows and 90 club-season rows currently cover all 18 clubs ([live app bundle](https://gauravwarke.github.io/afl-club-insights/app.json)). | No “414 independent team-games.” No unsupported “strongest driver” claim. |
| **Share and accessibility** | Preserve club, tab and relevant filters in a shareable view. Add explicit chart alternatives, useful empty states and keyboard-operable cards. | Eight current `renderPlot()` calls omit explicit `alt`; the rendered alternatives were not tested ([app source](https://github.com/GauravWarke/afl-club-insights/blob/main/app/app.R)). | 5/5 usability target; below target requires iteration/retest. Fewer than 4/5 after one iteration stops feature work. |

#### Club Review — Concierge: report and service UI

The concierge product is a **service with a structured report**, not a half-built portal. Its “interface” consists of an intake form, a data-quality exception sheet, an A4/PDF review, a rights-cleared CSV export and a short walkthrough.

| Report section | What the coach sees | Included only when | Never imply |
|---|---|---|---|
| **1. Scope and confidence** | Club, grade, opponent, match date, source, file received, period/scoring mode, coverage and missing fields. “Three findings to inspect” rather than a score of coach quality. | Always. | A complete file is not necessarily a complete season or a representative sample. |
| **2. Team Period Review** | Regulation-quarter margins and one or two late-game patterns; scoring conversion only where goal and behind components exist at that same grain. | Match ID, period and final/period scoring mode reconcile. Conversion also needs goals and behinds; period points alone cannot reconstruct them reliably. | A quarter pattern does not prove fitness, pressure, tactics or player causation. |
| **3. Development Add-on** | Adult U23 appearances and player-match trends, recent versus prior appearances where sample allows, exposure and role caveat. | Valid DOB or an authorised U23 cohort/age band matching the match/season, plus stable player ID and player-match statistics. Per-minute rates additionally need exposure. | Exact age is unknown without DOB; a cohort label can still be valid without exposing full DOB. Missing both means U23 is unknown. Adult eligibility is separate; a selected player is not automatically an appearance. |
| **4. Player-Period Add-on** | A player’s period involvement with explicit linkage and exposure. | Genuine player-period events/exposure exist and link to the same match and period. | Do not allocate a player’s match total across quarters using team scores or assume a named position equals location. |
| **5. Actions for the review meeting** | One to three questions for training or vision review, the supporting table and a coach note field. | Always, but limited to supported panels. | No automatic blame, selection order, medical inference or prediction. |
| **6. Appendix and export** | Metric dictionary, source fields, exceptions, corrections and authorised rows. | Export rights are documented. | No hidden formula, raw sensitive fields or customer-data reuse by default. |

**Service interaction:** agree the question before processing; confirm what was sold; send an exception summary before the full report; walk through the findings; record whether a question/decision changed; ask for a repeat review only after delivering value.

#### Club Workspace: conditional screens and acceptance criteria

| Screen | Purpose | Minimum acceptance behaviour |
|---|---|---|
| **Club home** | Show authorised matches, report status and next review meeting. | A user sees only their club’s records; empty/stale/failed states are explicit. |
| **Intake and mapping** | Upload an approved file, confirm source/schema and map columns without changing raw input. | Raw file is immutable; mapping version, hash, uploader, authority and timestamp are logged. |
| **Validation and exceptions** | Resolve duplicates, scoring-mode ambiguity, missing IDs/periods/exposure and reconciliation failures. | Invalid rows are quarantined with reasons; “continue with reduced scope” requires explicit agreement. |
| **Review builder** | Select supported panels, inspect calculations and add coach wording. | Every displayed metric links to definition, source fields and QA status; analyst cannot silently edit a number without an audit entry. |
| **Report QA and release** | Approve, release, revoke and export. | Four-eyes check for sold scope and totals; export permissions and recipient are logged; revocation is tested. |
| **History and comparison** | Compare only authorised, like-defined matches. | Season/competition definition changes and small samples remain visible; no automatic league ranking. |
| **Roles, privacy and retention** | Separate owner, coach, viewer and analyst capabilities. | Least privilege, MFA/session policy as appropriate, deletion/export evidence and no cross-tenant identifiers in URLs. |
| **Support and unit economics** | Log effort, support, failures and value. | Setup, cleanup, analysis, QA and support minutes are separately measured; manual workarounds remain visible. |

#### League Distribution and Predictions Lab: UI excluded for now

League Distribution is an onboarding and permissions model first. Do not build a league dashboard merely because one league shows interest. Any later league view should contain only the clubs, fields and purposes authorised in writing; it must not imply that administering a competition grants blanket access to player records.

Predictions Lab has no scheduled UI. A later experiment would need a separate pre-match audience, feature cutoffs, rolling-origin evaluation and a prospective benchmark. Retrospective R² on mirrored match rows is not forecast skill ([time-series cross-validation](https://otexts.com/fpptr/tscv.html)).

#### Shared design system and accessibility

- Use one component library across public and private delivery: scope bar, metric card, evidence table, missing-data badge, exception panel, report status and export action.
- Keep club colours as identity accents, not the sole carrier of meaning. Normal text needs 4.5:1 contrast and meaningful non-text indicators need at least 3:1 against adjacent colours ([WCAG contrast](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html)).
- Every chart has a short text alternative and a data-table route. Every icon-only button has an accessible name; every interactive card works by keyboard.
- Mobile uses one clear scope/filter flow, no hover-only information, and a printable/export route that does not require horizontal scrolling.
- Every empty state says whether the cause is no data, an unsupported field, a filter with no matches, a failed load or a permission restriction.
- Source-level checks are not rendered proof. Mobile, keyboard, contrast, loading, print and export acceptance tests remain mandatory.

### 3. ELI5 competitor strategy

#### The simple market choice

Imagine a volunteer coach after a match. PlayHQ, a league supplier, a spreadsheet or video may already provide numbers. The coach still asks:

1. **What changed?**
2. **Which passage or player trend deserves a look?**
3. **What should we discuss on Tuesday?**
4. **What does the file not know?**

The free site answers a smaller public version of that job. The paid service answers it privately with authorised club data and a human check. The Workspace remembers the process. The league distributes it. Prediction tries to answer a different question and stays parked.

**ELI5 strategy:** do not try to out-capture Powercoach, out-distribute Champion Data, out-video iSports or out-free Speccy. Be the careful assistant who turns an existing authorised file into three reviewable questions and shows the working.

#### Who to worry about

The scores below preserve the earlier 15-rival review. Closeness is /10 and threat is likelihood × damage /25. They are structured judgements, not market shares or measured win probabilities.

| Rival/group | Closeness | Threat | Strategic meaning and current evidence |
|---|---:|---:|---|
| **Champion Data** | 8 estimate | **25 high** | Official AFL incumbent and supplier power; accredited access limits matter more than feature similarity ([API/warehouse access](https://championdata.atlassian.net/servicedesk/customer/portal/8)). Do not build a business that depends on unauthorised official data. |
| **Traits Insights** | 9 estimate | **20 high** | Closest conceptual player-development/recruitment offer. Its custom profiles show the value of club vocabulary, but evidence of current community distribution is limited ([FAQ](https://www.traitsinsights.com/faqs)). |
| **Premier Data** | 8 estimate | **16 high** | Stats, vision, reports, apps and league distribution. Now also lists a A$250 + GST weekly club-report package and is SFL’s 2027 partner ([weekly reports](https://premierdata.com.au/product/2026-weekly-club-match-reports/); [SFL](https://play.afl/nswact/news/sfl-partner-premier-data-ahead-inaugural-2027-season)). |
| **Speccy Nightly** | 7 estimate | **16 high** | Free all-club/player history and exports weaken a generic paid dashboard ([site](https://speccynightly.com/); [media/exports](https://speccynightly.com/media)). |
| **Powercoach** | 9 estimate | **15 high** | Closest community coaching workflow. A$499/A$999/A$1,999 season tiers, automated quarter/post-game reviews and video/drills mean a report alone is insufficient differentiation ([pricing](https://powercoach.ai/pricing)). |
| **StatCoachLive** | 8 estimate | **12 medium** | Low-cost live stats and AI reports; another reason not to fight capture or generic summaries ([plans](https://statcoachlive.com/)). |
| **Kickd / Rookie Me Play / KickChasers** | 8 estimate each | **9 medium each** | Watch low-cost community match-day, rotation and player-profile bundles. They are substitutes for volunteer time even when not like-for-like diagnostics. |
| **Wheelo Ratings** | 6 estimate | **6 low** | Deep public statistics/models and strong forecasts, but no verified equivalent club diagnostic. Prediction leadership is not development evidence ([stats](https://www.wheeloratings.com/afl_stats.html)). |
| **Official AFL app/site, Great Coach, Superstat, Game Day Statbook Pro, ScorX** | 5–9 estimates | **2–6 low** | Defaults, coaching tools, video and junior records can take attention. Monitor, but do not broaden the roadmap to chase each one. |

#### Price and substitute reality

| Offer | Public price observed | What it means for AFL Club Insights |
|---|---|---|
| **Powercoach Foundation / Match Day / Performance** | A$499 / A$999 / A$1,999 per team/season, which the vendor describes as about A$25 / A$50 / A$100 per game over 20 games. Separate pay-per-game rates are A$29 / A$59 / A$119. Match Day includes AI quarter-break and post-game PDF reviews ([pricing](https://powercoach.ai/pricing)). | The season anchor already has strong automated substitutes. A human service needs capped scope and a separate reason to exist. |
| **Premier Data Weekly Club Match Reports** | A$250 plus GST based on 18 games plus two finals; linked Club Season Review A$750 plus GST ([product](https://premierdata.com.au/product/2026-weekly-club-match-reports/)). | Treat a generic match report as a commodity. Ask what decision remains unresolved after the club reads its incumbent report. |
| **iSports** | From A$225 plus GST per coded game; Video Analyser A$37.50 plus GST/month or A$450 plus GST/year; TEAM A$59 plus GST/month with coding or A$750 plus GST/year alone ([AFL stats](https://isports.net.au/afl-stats/)). | Human coding plus vision is established. Do not promise equivalent delivery without including its labour. |
| **StatCoachLive** | A$15.95 / A$69.75 / A$129.50 per month excluding GST ([plans](https://statcoachlive.com/)). | Low-cost self-service sets another reference point for software-only features. |
| **PlayHQ** | Public price not established in this review. Current marketing advertises metric tracking and reporting exports ([AFL](https://get.playhq.com/find-your-sport/afl); [reporting](https://get.playhq.com/features/reporting)). | Do not invent a “PlayHQ tax,” export schema or inability to capture possessions. Qualify the actual competition and file. |
| **Speccy / Wheelo / Squiggle** | Free or supporter-funded substitutes ([Speccy](https://speccynightly.com/media); [Wheelo support](https://ko-fi.com/wheeloratings); [Squiggle](https://squiggle.com.au/)). | Supporter payment is not evidence that clubs will pay for a diagnostic, and free statistics do not validate a private-service budget. |

These bundles are not like-for-like. Their purpose is to bound the alternatives, not to derive a price by copying a competitor.

#### Where to win, and where not to fight

| Do not fight head-on | Better move | Trade-off accepted |
|---|---|---|
| Free AFL stats and tipping | Keep the public site useful; compete on explanation and development workflow. | Free users may never become buyers; the Showcase is a credibility asset, not a proven funnel. |
| Live capture and video AI | Accept an authorised export or an incumbent output; link findings to the club’s vision review. | Less control over capture quality and no complete vertical stack. |
| League-wide exclusive distribution | Start with an adult grade whose coach has a problem and authority; screen the incumbent and seek partnership where useful. | Slower expansion and possible dependence on a supplier’s goodwill. |
| GPS, pressure, medical or “true player value” claims | State what public counts cannot measure and leave those questions to appropriate systems/professionals. | Fewer headline-grabbing claims and no medical/GPS upsell in the pilot. |
| Generic post-match PDF | Sell the review meeting, development vocabulary, exception handling and follow-through. | Human delivery limits scale and may reveal unattractive economics. |
| One dashboard per club or league | One analytical core with competition-specific configuration and permissions. | Some local definitions require custom mapping rather than a universal benchmark. |

**Defensibility:** the existing U23 and quarter presentation is a head start, not a moat. Harder-to-copy assets would be trusted club terminology, repeatable data mappings, longitudinal authorised history, documented review outcomes and an embedded weekly habit. No exclusive-data claim is justified.

**Likely rival responses and the response:** bundling a similar report into an existing league package would make a standalone generic PDF weaker, so preserve a clearly differentiated development decision and partner rather than duplicate the feed. A price cut would not fix unclear value; use measured effort and stopped-scope evidence. Better incumbent exports could reduce cleanup and increase partnership value, but should not be assumed. A free copy of the public interface is possible; the defence is trust, workflow and service quality, not hiding basic formulas.

### 4. Competition, data availability and route to market

#### Competition and league matrix

“Expand to all teams” means one reusable architecture and qualification process, not a promise that every competition has equivalent data or rights. CRAN’s fitzRoy manual lists AFLM, AFLW, VFL, VFLW, WAFL, U18B and U18G among fixture competition options, while explicitly noting that not all sources have non-AFL data. Package code availability does not establish field depth, update reliability or redistribution rights ([CRAN fitzRoy manual](https://cran.r-project.org/web/packages/fitzRoy/refman/fitzRoy.html)).

| Competition/context | What is documented | What remains unknown | Route and initial decision |
|---|---|---|---|
| **AFL men’s** | Existing Showcase covers all 18 clubs. fitzRoy 1.9.0 is MIT-licensed package code; NUMBAT says underlying AFL/Champion Data statistics have no open data licence and warns about coverage/definitions ([CRAN](https://cran.r-project.org/web/packages/fitzRoy/index.html); [NUMBAT](https://numbat.space/data/afl.html)). | Commercial redistribution/derived-report scope, reliable fixtures/freshness and permitted paid use. | Keep the public base only within documented rights scope. Do not assume paid access through package code. |
| **AFLW** | fitzRoy supports AFLW data; NUMBAT’s current dictionary finds different fields from AFLM, including missing `ratingPoints` and extended statistics ([NUMBAT](https://numbat.space/data/afl.html)). | Rights, quarter/exposure support and whether league/club definitions are comparable. | Reuse components only after a competition-specific field audit. Never copy AFLM benchmarks into AFLW. |
| **VFL/VFLW** | fitzRoy’s fixture/player-stat functions include VFL/VFLW options, but source coverage is not universal ([CRAN manual](https://cran.r-project.org/web/packages/fitzRoy/refman/fitzRoy.html)). | Actual player/quarter depth, freshness, licensing and club demand. | Feasibility only. A paid route needs a rights-cleared club/vendor file and one qualified adult grade. |
| **WAFL/WAFLW** | fitzRoy’s competition options include WAFL; the fetched manual does not establish equivalent WAFLW coverage or all fields. | Source depth for WAFLW, private export rights, age/exposure and period linkage. | Treat each competition separately. Do not advertise support from a function argument alone. |
| **SANFL/SANFLW and other state leagues** | Public fixtures/statistics may be available, and league suppliers may provide richer workflows. | No universal private schema, rights or buyer evidence was established in this review. | Start with supplier map and one adult-grade discovery sample. Build a connector only after repeated paid mappings prove it. |
| **Community competitions using PlayHQ** | Current marketing advertises disposals, goals, behinds, tackles, marks, clearances and reporting exports; the 2023 guide documents score entry and selected player statistics at printed pp. 158–162 ([current AFL page](https://get.playhq.com/find-your-sport/afl); [2023 guide](https://play.afl/sites/default/files/2023-10/playhq-community-club-userguide-v5.pdf)). | Competition settings, actual export columns, player minutes, age, player-period linkage and commercial reuse. Indexed support pages are not a verified current schema. | **Capability-gate each authorised file.** Sell Team Period only if supported; add development/player-period panels only when their fields and rights exist. |
| **Community competitions using Powercoach/Premier/iSports or another supplier** | Richer paid capture, statistics, reports and vision products exist ([Powercoach](https://powercoach.ai/pricing); [Premier Data](https://premierdata.com.au/product/2026-weekly-club-match-reports/); [iSports](https://isports.net.au/afl-stats/)). | Whether the club can export and authorise derived analysis; whether the incumbent already answers the coaching question. | Prefer an overlay/partnership, not duplicate capture. Disqualify if the incumbent report satisfies the same job at lower total effort. |
| **Club-owned spreadsheet/independent coding** | A club may have direct knowledge of its own collection process and fields. | Consistent IDs, formula provenance, volunteer time, third-party content and permission to share/export. | Strong concierge candidate if two real files are repeatable and authority is clear. Do not assume “club-owned” means every contributor and vendor has granted commercial rights. |
| **League with an official supplier** | AFL Sydney appointed iSports for 2026 Premier Division statistics; SFL appointed Premier Data for 2027 statistics, app and performance analysis ([AFL Sydney](https://play.afl/nswact/aflsydney/matchvision-statistics); [SFL](https://play.afl/nswact/news/sfl-partner-premier-data-ahead-inaugural-2027-season)). | Tender/exclusivity terms, data access, permitted overlay and whether clubs can buy independently. | Screen before direct club sales. Seek a complementary partner route or choose another segment; do not imply a league deal is available. |
| **Junior/school competitions** | Large potential audience, but no safe initial scope. | Guardians, age assurance, safeguarding, privacy and school/vendor permissions. | **Out of scope.** Do not use junior data to make the initial U23 or community product look broader. |

#### Data capability ladder

Use five separate questions for every competition and file:

1. **Public:** what can be seen lawfully?
2. **Captured:** what does the competition actually record?
3. **Exportable:** what can the authorised administrator obtain in a usable format?
4. **Received:** what did the club actually supply?
5. **Usable and authorised:** what passes grain, quality and commercial-permission checks?

A public page, an admin screen, a CSV column and a legally usable paid input are different evidence states. Never skip from level 1 to level 5.

| Capability in the received file | Team Period Review | Development Add-on | Player-Period Add-on | Required response if absent |
|---|---|---|---|---|
| Stable match, club and date IDs | Required | Required | Required | Hold affected calculations; resolve identity before longitudinal claims. |
| Period/final scores and scoring mode | Required | Supports match context | Required | Team-period panel is unsupported; do not infer from final score alone. |
| Stable player ID and player-match rows | Not required | Required | Required | No individual trend; names alone are not stable joins. |
| Valid DOB or authorised U23 cohort/age band matching the match/season | Not required | Required for U23 | Required for U23 | Neither field means U23 is unknown. Exact age is unknown without DOB; a matching authorised cohort is sufficient for the cohort label. Adult eligibility is separate. |
| Player appearance/participation indicator | Not required | Required to distinguish selection from appearance | Required | Report selection only if that is all the file supports; do not call it games played. |
| Verified player minutes or defensible exposure | Not required for team quarters | Required only for per-minute rates | Required for period rates | Use counts/per-appearance context or omit the rate; never treat missing exposure as zero. |
| Player events with period and player keys | Not required | Not required for player-match trends | Required | Keep team-period and player-match panels separate. |
| Opposition/team totals at the same grain | Needed for team-share metrics | Needed for team-relative metrics | Needed for period shares | Show own count only, or omit the share. |
| Commercial/private-processing authority | Required | Required | Required | No paid processing, exports or derived products until scope is documented. |

#### Market reality and segment priority

The AFL’s scale numbers justify exploration, not a revenue forecast. Community budgets and volunteer capacity are also material constraints: a late-2024 survey of 2,659 community clubs across 83 sports reported 28% in deficit, 95% reporting increased costs and 27% reporting fewer volunteers versus 17% reporting more. It is multi-sport and self-reported, not AFL-specific willingness-to-pay evidence ([community-club survey discussion](https://pmc.ncbi.nlm.nih.gov/articles/PMC13809473/)).

Prioritise in this order:

1. **Adult community/state-league team with a named coach, budget holder, data custodian and repeatable authorised export.**
2. **Club already paying a supplier but unable to answer a specific development question.** Seek an overlay or partner route.
3. **League with several qualified clubs and a clear supplier gap.** Start a permission/distribution conversation only.
4. **Professional/AFL club direct sale.** Do not prioritise without accredited data access, a differentiated development method and a route past incumbent suppliers.

### 5. Buyer qualification, rights and commercial discovery

#### Qualify three people, not just one enthusiastic coach

| Role | What must be learned | Evidence of a qualified opportunity |
|---|---|---|
| **Coach/development owner** | The recurring review problem, current artifact and what would change. | Can describe the last review, show the current report/spreadsheet and identify a decision the new review would support. |
| **Budget holder** | Current spend, procurement route, authority and renewal condition. | Has authority for the proposed commitment or names the person who does; a coach’s enthusiasm is not counted as a paid commitment. |
| **Data custodian/PlayHQ or vendor administrator** | Source, export path, fields, third-party terms, viewers and deletion. | Can supply two authorised real files per target data type, identify restrictions and approve the processing/export scope. |

A league administrator, club secretary or volunteer analyst may hold more than one role, but each role must be answered separately. Track repeat requests and paid commitments by person and authority.

#### Qualification and disqualification rules

| Qualified for concierge discovery | Disqualify or pause for now |
|---|---|
| Adult grade with a real post-match/review meeting and a coach willing to test the handoff. | Minors, school competitions or any request to relax safeguarding/privacy controls. |
| Two authorised real files per target data type before paid processing; one usable file per pilot match. | Only a screenshot, public link or verbal description of fields; no repeatable export. |
| Rights path names PlayHQ/vendor/club/league requirements and permits the proposed private processing, derivative and export scope. | “The club has the file, so we can sell reports” without a commercial/derivative decision. |
| The incumbent supplier and current spend are known. | The incumbent already answers the same question adequately and no distinct overlay is wanted. |
| Buyer accepts a capped match block, one mapping revision and measured cleanup. | Unlimited weekly analyst support, live capture, video AI and bespoke integrations are expected in one low fee. |
| Missing fields can lead to an agreed reduced scope before work starts. | Buyer insists on player-period, age, pressure, GPS or causal claims that the data cannot support. |
| Budget holder sees a credible alternative and agrees a paid next step. | Only free alternatives, no budget authority or no repeat-use request. Continue learning, but do not count demand as validated. |
| Health, GPS, raw vision and identifiable junior records are excluded. | Medical/GPS/raw vision ingestion or public customer examples are required for the first pilot. |

#### Discovery questions before showing a price

1. “Walk me through the last post-match review. Who attended, what did they look at and what changed afterwards?”
2. “Which report or spreadsheet do you use now? Can you show a de-identified example?”
3. “Who supplies the statistics and vision? What do you pay in money and volunteer hours each season?”
4. “What remains unanswered after the current report: quarter patterns, development opportunities, rotations, selection, opposition context or something else?”
5. “Where did the current process last produce a wrong, late or unused output?”
6. “Which fields arrive: match/period scores, stable player IDs, disposals, inside 50s, DOB/cohort, appearances, minutes/exposure and player-period events?”
7. “Who can export the file, and what do the club, league and vendor terms say about private analysis, commercial derivatives, CSV/PDF exports and retention?”
8. “Who decides whether a new service is purchased, and what budget would it come from?”
9. “How many matches would you want reviewed, how quickly, and what would make you request a second block?”
10. “What cleanup or explanation does a volunteer currently do each week?”
11. “If we could support only Team Period Review because development fields are missing, would that still be useful? What would you remove?”
12. “What would make you stop after one review or decline to pay?”

Do not ask “Would you pay A$499?” as the opening question. Record spontaneous alternatives and budget first. The A$499–999 season range can be used later only as a sensitivity comparison against a clearly lower-touch future offer.

#### Fixed-scope commercial tests

| Test package | Sold scope | Required proof before quoting | Primary learning |
|---|---|---|---|
| **Team Period Review — four-match block** | Onboarding, four authorised match files, one Team Period report per match, one walkthrough and one revision round. | Rights path, two real file examples per type, reconciled period scoring and a coach/budget holder. | Will a club pay for interpretation rather than a stats feed, and how much mapping/QA is needed? |
| **Development Add-on — four-match block** | Everything needed for authorised adult cohort/player-match analysis; per-minute rates only if exposure exists. | Stable player IDs, cohort/age and appearance fields; exposure if rates are sold. | Is development context valuable enough to repeat, and does it change a review question? |
| **Player-Period Add-on — feasibility only** | A separately scoped panel for genuine player-period linkage. | Player and period keys, period exposure, scoring/event definitions and rights. | Is the extra complexity worth paying for, or is a separate team/player panel clearer? |
| **League feasibility conversation** | No software promise. Map supplier, permissions, common definitions and club demand. | League/club/vendor roles and a reason the incumbent does not already solve the job. | Is distribution possible without competing with an official supplier or requesting blanket player access? |

**Demand and data gate:** complete ten qualified interviews across at least five independent clubs, three genuine repeat-use requests and two authorised paid commitments. For each serious pilot opportunity, inspect **two authorised real sample files per target data type** and confirm rights, supported scope and effort **before a binding quote or paid commitment**. Earlier expressions are conditional interest only, not a passed demand gate. One usable authorised file per pilot match is a separate delivery requirement. Two commitments permit more concierge discovery only; they do not trigger automation. Renewals and paid commitments must come from someone with spending authority.

#### Rights decision matrix

This matrix is a decision log, not legal advice. The Australian Copyright Council notes that facts/data are not inherently protected by copyright but their expression may be; that general distinction does not settle contracts, database rights, privacy, confidentiality or a particular export ([Australian Copyright Council](https://www.copyright.org.au/browse/book/ACC-Databases-INFO066)).

| Proposed use | Default position | Required evidence/decision before proceeding |
|---|---|---|
| **Publish the existing free AFL-derived Showcase** | Do not equate public availability or MIT package code with permission to redistribute the underlying statistics. | Source-by-source rights review for facts, presentation, images, club marks and exports. NUMBAT specifically notes no open data licence for AFL/Champion Data statistics ([NUMBAT](https://numbat.space/data/afl.html)). Restrict promotion/data/exports as advised if unresolved. |
| **Privately process a club file** | Separate confidentiality, privacy and contract checks. | Named data custodian; source, subjects, viewers, purpose, processing location/retention/deletion and vendor terms. A club’s possession alone is insufficient evidence. |
| **Sell a derived club report** | Hold until commercial derivative scope is explicit. PlayHQ terms require a licence for commercial use of **PlayHQ content** ([terms](https://www.playhq.com/terms)). | Written club/vendor/PlayHQ/league scope as applicable. Distinguish independently captured data from PlayHQ-hosted or vendor-tagged content and cover payment, derivative metrics, recipients and distribution. |
| **Export CSV or Excel to the club** | Do not include raw third-party rows by default. | Export rights for raw and derived fields, recipient list, retention and safe spreadsheet generation. Derived aggregates may reduce exposure but do not automatically settle permission. |
| **Use PlayHQ API or another integration** | No integration promise. Indexed documentation distinguishes public API visibility from private approved-partner access and discusses association credential routes ([PlayHQ API guidance](https://support.playhq.com/hc/en-au/articles/5692630887065-How-To-Use-PlayHQ-API-s)). | Current written API documentation, credential owner, approval, rate limits, visibility, commercial scope and a maintained export alternative. |
| **Create league aggregates or benchmarks** | No automatic cross-club access or benchmark. | Purpose and recipient authority, comparable metric definitions, minimum cell sizes, small-club protection, player-level access rule and vendor/league permission. |
| **Train a model on customer data** | Excluded by default. | Separate informed opt-in, purpose, lawful basis/rights, retention, withdrawal/deletion approach and whether de-identification is genuinely effective. No bundled consent hidden in the service agreement. |
| **Show a public sample or sales screenshot** | Synthetic or de-identified demo by default. | Written publication permission even for “de-identified” club examples; check small-team re-identification and player names/DOB. |
| **Retain history after a season or termination** | Minimum necessary retention, not indefinite accumulation. | Contracted retention period, deletion/export date, backup treatment and evidence of deletion. |
| **Use club logos, player photos or vendor material** | Not needed for the diagnostic. | Separate brand/image permission; omit rather than assuming the data permission covers creative assets. |

### 6. Concierge operating model and unit economics

#### Intake-to-renewal workflow

1. **Approve the discovery contact and record the three roles.**
2. **Agree the coaching question and review meeting before discussing a broad feature list.**
3. **Map the incumbent supplier, current artifact, money cost and volunteer effort.**
4. **Record the rights decision for private processing, derivative reports, exports, retention and public examples.**
5. **Request two authorised real files per target data type before paid processing.**
6. **Profile each file without altering the raw copy:** source, schema, grain, match/period/player keys, timestamps, encoding and file hash.
7. **Run the capability check and quote only supported panels.** Explicitly mark anything sold but unsupported; never substitute a thinner report silently.
8. **Agree fixed scope:** match count, walkthrough, revision round, turnaround, cleanup allowance, change-control and stop rule.
9. **Receive one usable authorised file per pilot match and validate scoring mode, regulation/overtime, duplicates and totals.**
10. **Quarantine exceptions and send a scope/quality summary before full analysis.**
11. **Calculate with shared metric definitions and produce the report, exception sheet and authorised export.**
12. **Complete independent report QA:** totals, formula, grain, wording, missingness, recipient and file security.
13. **Deliver the walkthrough and capture coach wording/questions.**
14. **Log setup, mapping, cleanup, analysis, QA, delivery and support minutes separately.**
15. **Record whether a question/decision changed, whether another review is requested and who authorised it.**
16. **Delete or retain according to the agreement; export only authorised material.**
17. **Use repeat paid use and measured effort to decide whether any single bottleneck deserves automation.**

#### Data-quality exception register

| Exception | Detection | Product response | Customer-facing wording |
|---|---|---|---|
| **Mirrored team rows or duplicate matches** | Count rows and distinct match IDs; inspect both team perspectives. | Create a canonical match table and separate team-match views; use unique matches for independence and match-clustered uncertainty where modelling. | “Two team perspectives describe one match; they are not independent matches.” |
| **“By period” versus progressive “end of period” scores** | Compare raw labels and reconcile increments to final score. Indexed PlayHQ documentation describes both modes ([Period Scores](https://support.playhq.com/hc/en-au/articles/900005707403-Period-scores)). | Require explicit scoring mode. Quarantine ambiguous files rather than differencing cumulative scores as if they were period increments. | “The score mode must be confirmed before quarter margins are released.” |
| **Overtime** | Match status and period labels exceed regulation. | Keep regulation and overtime separate; show which was used in every denominator. | “Regulation and overtime are not combined silently.” |
| **Period-type/settings change blanks history** | Compare current and prior competition files. | Request a source reconciliation/export and mark affected history unavailable. | “The source does not provide comparable historical periods for this selection.” |
| **Period/final or player/team totals do not reconcile** | Automated score and statistic checks, including rushed behinds. | Hold affected panel; document rounding and source differences. NUMBAT warns that player-summed scores can omit rushed behinds ([NUMBAT](https://numbat.space/data/afl.html)). | “The player sum differs from the official score; the official total is retained and the gap is flagged.” |
| **Zero is an undefined percentage** | Check denominator fields and patterns such as 0% with no attempts/disposals. | Convert undefined ratios to `NA` before averaging; preserve true zero only when the denominator supports it. | “No attempts” is not the same as “0% accuracy.” |
| **Player names change or duplicate** | Compare stable player ID, name, DOB/team and match. | Join on stable ID; show the latest authorised display name. NUMBAT documents real AFLW name changes ([NUMBAT](https://numbat.space/data/afl.html)). | “Player history uses the source ID, not a name-only join.” |
| **Time on ground/minutes missing** | Check whether exposure is minutes, percentage, estimated or absent. | No per-minute rate without usable exposure. If percentage is converted, store period length, overtime treatment and estimate flag. | “Counts are available; exposure-adjusted rates are not supported for this file.” |
| **Age/cohort missing** | Inspect DOB/cohort authority and coverage. | No U23 assignment. Adult eligibility is a separate field; unknown is not adult or junior by assumption. | “Cohort is unknown for these players, so they are not included in the U23 panel.” |
| **Position changes or broad interchange labels** | Compare position by match and source definition. | Treat position as team-sheet context, not observed location. Avoid positional benchmarks when the role is unclear. | “Named position does not prove where the player spent the match.” |
| **CSV formula-like cells** | Inspect leading `=`, `+`, `-`, `@`, tabs/control characters and external links. | Apply a documented, target-tested spreadsheet-safe export process while preserving raw evidence; validate recipient and content. OWASP notes that escaping alone can fail after Excel saves/reopens a CSV and no universal sanitisation works for every consumer ([OWASP CSV injection guidance](https://owasp.org/www-community/attacks/CSV_Injection)). | “Formula-like cells are handled with a documented spreadsheet-safe process and tested in the target applications.” |
| **Formula/encoding/date/time-zone failure** | Parse with explicit types, UTF-8 checks and source timezone. | Quarantine malformed values; store UTC instant and local match date/venue timezone where relevant. | “Dates and identities were standardised without guessing ambiguous values.” |
| **Rights or recipient unclear** | Compare request with the rights decision record. | Stop processing/delivery; do not move the file to a more convenient platform as a workaround. | “Delivery is paused until the authorised scope and recipient are confirmed.” |
| **Sold scope exceeds available data** | Compare sold checklist with validated capabilities. | Pause and agree a reduced scope/refund/change before producing a reduced report. | “The file supports Team Period only; the Development Add-on will not be delivered as sold.” |

#### Report QA and release checklist

| QA layer | Release requirement |
|---|---|
| **Commercial scope** | Quote, supported panels, recipient, export and walkthrough match. Any reduction has written agreement before delivery. |
| **Identity and grain** | One canonical match ID; explicit team-match, team-period, player-match and player-period tables; no accidental row multiplication after joins. |
| **Reconciliation** | Regulation/overtime, period/final and available player/team totals reconcile or the discrepancy is visible and approved. |
| **Formula and denominator** | Metric dictionary version, formula, denominator, minimum sample and missing rule match the implementation. Undefined ratios are `NA`. |
| **Statistical wording** | Descriptive language matches the design. No causal, forecast, injury, pressure or “best player” claim from an unsupported statistic. |
| **Small samples and comparisons** | Show n and exposure; avoid league ranks when definitions differ. Peer groups, positions and seasons are explicit. |
| **Editorial** | One to three useful questions, no blame, no hidden missing data, coach notes distinguished from calculated findings. |
| **Security and export** | Correct tenant/recipient, safe CSV cells, no secrets/raw sensitive fields, authorised PDF/CSV and release/revocation log. |
| **Human review** | Analyst and a second reviewer sign off before any paid release. A failed check holds the report; it does not become a footnote after sending. |

#### Illustrative 20-review season sensitivity

These are arithmetic scenarios, **not forecasts or recommended prices**. Assumptions: A$60/hour analyst opportunity cost, 20 reviews and no other costs. At 20 reviews, the same dollar amount per review also equals analyst minutes funded per review before all other costs.

| Season revenue | Revenue/review at 20 reviews | Analyst minutes funded/review before all other costs |
|---|---:|---:|
| A$499 | A$24.95 | 24.95 minutes |
| A$749 | A$37.45 | 37.45 minutes |
| A$999 | A$49.95 | 49.95 minutes |

At A$60/hour, analyst labour across 20 reviews is A$600 at 30 minutes/review, A$1,200 at 60 minutes and A$1,800 at 90 minutes. Contribution before all other costs is:

| Season revenue | 30 min/review | 60 min/review | 90 min/review |
|---|---:|---:|---:|
| A$499 | −A$101 | −A$701 | −A$1,301 |
| A$749 | A$149 | −A$451 | −A$1,051 |
| A$999 | A$399 | −A$201 | −A$801 |

Onboarding, cleanup, support, hosting, software, acquisition, legal, insurance, tax/GST and product maintenance are excluded, so these figures overstate viability. A low season price cannot include unlimited weekly bespoke analysis.

#### Illustrative four-match concierge sensitivity

GPT-6.2 Sol’s additional scenario uses A$60/hour, one hour of setup/walkthrough, 15/30/60 delivery minutes per match and A$15/A$45/A$90 other attributed costs. A$499 is used only as an arithmetic test price, not a recommendation.

| Scenario | Setup/walkthrough | Four-match delivery | Other attributed costs | Total attributed cost | Contribution at A$499 | Contribution margin |
|---|---:|---:|---:|---:|---:|---:|
| 15 min/match | A$60 | A$60 | A$15 | **A$135** | **A$364** | **about 73%** |
| 30 min/match | A$60 | A$120 | A$45 | **A$225** | **A$274** | **about 55%** |
| 60 min/match | A$60 | A$240 | A$90 | **A$390** | **A$109** | **about 22%** |

For a purely illustrative 50% contribution target, the corresponding price floors are A$270, A$450 and A$780: total attributed cost ÷ (1 − 0.50). This is not a target margin or list price. The scenarios exclude fixed product, legal, security and acquisition overhead and assume the file is usable. A 120-minute messy-file review would invalidate the low-effort scenario.

#### Unit-economics log required for every pilot

Record club, grade, competition, incumbent supplier, source/schema version, buyer role, sold panels, quote and payment authority; then setup, file-request, mapping, cleanup, analysis, QA, walkthrough and support minutes. Add hosting/software, export, acquisition, refund, legal/insurance allocation and tax/GST treatment. Record report turnaround, repeat request, renewal, exception count, value evidence and deletion date. A positive contribution on one friendly pilot is not product-market fit, and free founder time is not zero economic cost.

### 7. Metric dictionary and analytical contract

#### Grain first

Every table and chart must declare one of these grains. Joins must be many-to-one or explicitly validated; a join that unexpectedly multiplies rows fails the release check.

| Grain | One row means | Primary identity | Typical use |
|---|---|---|---|
| **Match** | One completed fixture | `match_id` | Unique-match counts, final reconciliation and season form. |
| **Team-match** | One club’s perspective on one match | `match_id + team_id` | Margin, totals and opponent context. The current 414 rows are this grain across 207 matches. |
| **Team-period** | One club in one regulation/overtime period | `match_id + team_id + period_id + period_type` | Quarter margins, conversion and late-game patterns. |
| **Player-match** | One player’s recorded participation for one club in one match | `match_id + player_id` | Appearances, per-game/per-exposure trends and U23 development. |
| **Player-period** | One player in one period | `match_id + player_id + period_id + period_type` | Player-period analysis only when genuine linkage exists. |
| **Club-season** | One club in one competition season | `club_id + competition_id + season` | Five-season context; not a substitute for match-level evidence. |

#### Required metric definitions

| Metric and grain | Formula and denominator | Required fields | Missing/quality rule | Interpretation limit |
|---|---|---|---|---|
| **Unique matches — match** | Count distinct `match_id`; show both club perspectives separately if needed. | Match ID, status, clubs and date. | Unknown/duplicate IDs are quarantined until resolved. | Does not represent 2 × matches independent observations. |
| **Recent form — team-match** | Mean margin over the last `n` completed matches, default n = 6 with n shown; equal weight per match. | Match ID/date, team and opponent score, status and competition. | Fewer than n means “last available n,” not a full six-match claim; finals inclusion is explicit. | Fixture strength and list changes are not adjusted unless separately modelled and validated. |
| **Match margin — team-match** | `team score − opponent score`; win/loss/draw uses the sign. | Official final team scores, match ID, teams and status. | Use official totals; reconstruct gaps separately. | Margin does not identify why the result occurred. |
| **Period margin — team-period** | `period points for − period points against`; regulation and overtime shown separately. | Match/team/period IDs, scoring mode and official period scores. | Ambiguous cumulative/increment mode or unreconciled totals holds the panel. | A quarter pattern is descriptive, not evidence of fitness, pressure or coaching causation. |
| **Late-game shift — team-period** | `Q4 margin − mean(Q1, Q2, Q3 margins)` for the same match scope. | The four regulation period margins and completed-period indicators. | Undefined if any required regulation period is missing; never substitute zero. | One number can hide the direction of earlier quarters; show the full sequence beside it. |
| **Scoring-shot conversion — team-match or team-period** | `100 × goals / (goals + behinds)` at the same grain. | Goals and behinds at that grain. | Denominator 0 gives `NA`, not 0%; show attempts. | Accuracy is not shot quality, distance, pressure or expected score. |
| **Goal per inside 50 — team-match/period** | `goals / inside 50 entries`, with both counts shown. | Goals and inside 50s captured at the same grain. | Zero or missing entries, or incompatible source definitions, give `NA`. | Entry quality and repeat entries are not measured. |
| **Clearance share — team-period** | `100 × team clearances / (team + opponent clearances)` when both are comparable. | Team/opponent clearances at the same period and definition. | No share if either side is missing or definitions differ. | Does not reveal clearance quality, territory or first possession. |
| **Contested-possession rate — player or team** | `100 × contested possessions / (contested + uncontested possessions)`. | Comparable contested and uncontested counts. | Undefined denominator gives `NA`; do not treat a source’s undefined zero as a true rate. | Capture definitions and pressure context can differ between competitions. |
| **Disposal efficiency — player or team** | `100 × effective disposals / disposals`, using the source’s effectiveness definition. | Effective disposals and total disposals at the same grain. | No disposals gives `NA`; do not infer effectiveness merely from kicks + handballs. | Effectiveness is not metres gained, decision quality or pressure. |
| **Score involvements — player-match** | Count per appearance; show source definition and involvement totals. | Player ID, match, score involvements and appearance. | Missing is not zero. Do not divide by official team score unless a unique scoring-chain definition supports it. | Multiple players can be involved in one scoring chain; the metric is partly connected to the outcome. |
| **Inside/rebound 50 balance — team-match** | `inside 50s for − against` and `rebound 50s for − against` separately. | Comparable team and opponent counts. | Missing opposition totals means show own count only or omit. | Territory counts do not prove pressure, field position quality or scoring causation. |
| **Player appearances — player-match** | Count distinct matches with a recorded appearance/participation indicator. | Player ID, match ID and appearance status. | Selection/team-sheet inclusion is a separate metric. Missing participation is unknown. | Appearance does not establish exposure, role or development. |
| **Exposure minutes — player-match/period** | Use supplied verified minutes directly. Otherwise estimate explicitly: `period duration minutes × period TOG% ÷ 100`; for a whole match use `full-match duration minutes × whole-match TOG% ÷ 100`. Sum only compatible grains. | Player ID, matching period/full-match duration, TOG source, regulation/overtime rule and whether minutes are verified or estimated. | Missing TOG% does not invalidate supplied verified minutes. For an estimate, missing duration or matching TOG gives no exposure estimate. Exposure missing or 0 gives `NA`; estimates are never presented as GPS. | Interchange, injury and source timing can make estimates imprecise. Period and whole-match exposure are not interchangeable. |
| **Per-30-minute rate — player-match/period** | `statistic count ÷ exposure minutes × 30`; show numerator and exposure. | Supported statistic, positive exposure and matching grain. | Exposure missing or 0 gives `NA`; estimated exposure produces an estimated rate label. | Rates reduce exposure distortion but do not measure role, opponent or causation. |
| **Per-full-game rate — player-match only** | With verified whole-match minutes: `whole-match count ÷ exposure minutes × declared full-match minutes`. With whole-match TOG% only: `whole-match count ÷ (whole-match TOG% ÷ 100)`. Derive an exposure row first where needed. | Whole-match statistic, matching full-match duration/TOG or verified minutes, regulation/overtime rule and source. | Do not use period TOG% as a direct denominator for a whole-match count. A period estimate must first be calculated as period duration × period TOG; label any subsequent scaling and do not present it as a full-game measurement. No positive exposure gives `NA`. | This is a match-stat approximation, not GPS workload. The TOG version assumes output scales with time and requires whole-match coverage. |
| **Position-group benchmark — player-match within group** | Mean or median of the declared per-full-game player-match values within competition, season and mapped position group; show player-game count. | Player ID, position group/mapping, player-game appearance and supported statistics. | Small/uncovered groups stay descriptive. Do not combine positions with incompatible source definitions. | Describes statistical match demands, not physical demands or a training prescription. |
| **Age/cohort at reference date and U23 flag — player-season** | With valid DOB, calculate completed years at 1 January of the competition season; proposed U23 rule is age < 23 on that date. Alternatively use an authorised U23 cohort/age band explicitly tied to the same season/reference date. Version any rule change and never mix DOB-derived and supplied cohorts silently. Adult eligibility is separate. | Player ID plus either valid authorised DOB or an authorised cohort/age band, competition season/reference date and source/version. | Neither valid input means U23 is unknown. Without DOB, exact age is unknown but the authorised cohort label may still be used. No name-based guessing or inference from points. | U23 is a reporting cohort, not proof of development potential, eligibility, adult status or age at every match. |
| **Recent development shift — player** | Median supported per-appearance/per-30 value in the latest three eligible appearances minus the median in the previous three. | At least three appearances in each window, same competition/definition and exposure where used. | Otherwise show the appearances without a shift score; one exceptional match remains visible. | Not a causal improvement score, selection recommendation or significance test. |
| **Peer percentile — player** | Percentage of comparable players at or below the player’s value for the stated metric, with direction shown for “lower is better.” | Competition, season, role group, minimum appearances and metric definitions. | Proposed minimum 20 comparable players and three appearances each; otherwise descriptive values only. | Cross-league, cross-gender and changed definitions are not comparable by default; percentiles are not player ratings. |
| **Data coverage — field/grain** | For each required field: non-missing valid rows ÷ expected rows at the declared grain. | Expected grain, source field, validity rule and competition. | Show field-level coverage and reasons; an aggregate completeness score cannot hide a missing critical field. | High coverage does not prove accuracy, representativeness or permission. |
| **Team score reconstruction check — team-match** | `sum(player goals) × 6 + sum(player behinds)` compared with official team score. | Player scoring rows and official team total. | Difference is an exception, not automatically an error; rushed behinds may explain it ([NUMBAT](https://numbat.space/data/afl.html)). | Never overwrite the official score with a player sum. |
| **Descriptive model R² — match/team-match** | `1 − residual sum of squares / total sum of squares` on the declared dataset and outcome. | Unique-match design, formula, sample, transformations and uncertainty method. | Total sum of squares 0 gives `NA`. Mirrored rows cannot be treated as independent for uncertainty. Label in-sample R² as descriptive. | R² is not forecast accuracy, causal effect or coaching value. |
| **Forecast error — future only** | Predeclared MAE/RMSE and, if relevant, calibration on future matches, compared with a simple benchmark. | Pre-match feature cutoffs, forecast timestamp, outcomes and rolling-origin splits. | No result if future information enters features or evaluation. | A forecast metric does not establish player-development value; this module is parked ([rolling-origin evaluation](https://otexts.com/fpptr/tscv.html)). |

**Calculation note:** the per-30 formula is deliberately `count ÷ exposure minutes × 30`, not a percentage. Every formula is a proposed contract to test against real authorised files, not a claim that the current app already implements it.

#### Statistical corrections carried into every tier

1. **Unique-match modelling:** the current 414 team rows represent 207 unique matches twice. Mirroring does not automatically change the fitted R² point estimate, but treating the rows as independent understates uncertainty. Use a unique-match design or match-clustered uncertainty before making inferential claims ([live bundle](https://gauravwarke.github.io/afl-club-insights/app.json)).
2. **Metric wording:** `team_league_link.csv` ranks score involvements first (`r = 0.85`), while copy calls inside 50s the strongest link. Remove the single-strongest headline and show the ranked values in context; do not promote score involvements as an independent causal driver.
3. **Undefined percentages:** NUMBAT documents `goalAccuracy` and `disposalEfficiency` zeros when the denominator is absent; convert these to missing before averaging ([NUMBAT](https://numbat.space/data/afl.html)).
4. **Exposure and positions:** time on ground varies materially, substitutes/injuries affect counts and named positions are not observed locations. Show rates only with exposure and role caveats.
5. **Competition definitions:** AFL men’s and AFLW competitions can have different fields, quarter lengths, player counts and substitute contexts. Do not reuse a threshold merely because the column name matches.
6. **Current outputs are not Richmond-only:** 194 under-23 rows and 90 five-season club-season rows each cover all 18 clubs. Stale comments/helpers need cleanup, but the plan must not claim the live outputs lack coverage ([live bundle](https://gauravwarke.github.io/afl-club-insights/app.json)).
7. **Current sharing is club-only:** the source implements `?club=` initial selection, not complete tab/filter state. Add stateful sharing rather than claiming no club links exist ([app source, club selection](https://github.com/GauravWarke/afl-club-insights/blob/main/app/app.R#L320-L324)).
8. **Forecast discipline:** the Squiggle article used in earlier research is dated 20 December 2019, not 2026. Its existence does not prove a sustainable commercial feed or forecast value ([Squiggle article](https://squiggle.com.au/all-i-want-for-christmas-is-an-afl-api/)).

#### R implementation constraint

The eventual approved implementation should stay within the existing project’s simple R/tidyverse style: explicit imports, `filter`, `mutate`, `group_by`, `summarise`, validated joins, `distinct`, `count` and readable `case_when` mappings. Proposed calculations must be readable by a student analyst. No new package, API, infrastructure, untaught modelling method or code change is authorised by this plan.

### 8. Shared analytical core, split delivery and security

#### Architecture to preserve option value

| Layer | Responsibility | Public Showcase | Concierge Club Review | Conditional Workspace/League |
|---|---|---|---|---|
| **Source adapters** | Map one source/schema to the canonical contract without editing the raw file. | Current rights-cleared public sources. | Manual file profile and versioned mapping. | Only repeated approved mappings; no speculative universal connector. |
| **Raw evidence store** | Immutable source file, hash, source, authority, received time and retention class. | Public bundle/version record only. | Encrypted per-club working area with restricted access. | Tenant-partitioned private storage and backup policy. |
| **Validation and quarantine** | Check grain, keys, scoring mode, duplicates, types, totals, exposure, formula-like cells and rights. | Build-time checks appropriate to public data. | Exception sheet before analysis. | Same checks with tenant-aware jobs and auditable overrides. |
| **Canonical model** | Match, team-match, team-period, player-match, player-period and club-season tables. | Only authorised grains used by current public outputs. | Only supported grains per club/match. | Tenant ID on every private record and query. |
| **Metric/report modules** | Versioned formulas, missing rules, tables, text templates and QA checks. | Public report and methods. | Same calculations delivered as PDF/CSV plus walkthrough. | Same code path; private delivery must not fork metric definitions silently. |
| **Presentation** | Scope bar, accessible components, report status and exports. | Existing Shinylive-style public delivery retained. | Human-reviewed A4/PDF/CSV, not a fake self-service portal. | Authenticated private app or private batch output after selection. |
| **Operations** | Logging, retention/deletion, support, incident handling and unit economics. | Public freshness and correction log. | Manual delivery and effort log. | Tenant access, monitoring, backup/restore, vulnerability patching and support ownership. |

The key rule is **share calculations, not data or access assumptions**. Public Shinylive delivers source and bundled data to the browser, so secrets and confidential club records do not belong there ([Shinylive explanation](https://blog.thecoatlessprofessor.com/programming/r/there-are-no-secrets-in-shinylive/)).

#### Hosting choices remain open

| Option | Appropriate use | Benefits to test | Costs/risks to test | Decision status |
|---|---|---|---|---|
| **Existing public Shinylive delivery** | Free, public, rights-cleared Showcase only. | No login and preserves the current base. | Source/data are public; loading behaviour remains unmeasured; public redistribution rights are separate. | **Retain for public scope only.** |
| **Private manual/encrypted batch process** | First concierge delivery and possibly first small automation. | Avoids a portal; limits attack surface; tests the actual report bottleneck. | Manual recipient/access/retention discipline, secure file exchange and key/backup management. | **Leading low-complexity candidate, not an implementation approval.** |
| **Posit Connect** | Later managed private R delivery if economics and controls fit. | Documented authenticated users, named-user/group access and service/viewer resource options ([Posit access controls](https://docs.posit.co/connect/admin/access-controls/index.html)). | Licence/infrastructure, per-user model, tenant isolation design, hosting region, backups and support. | **Unselected.** |
| **shinyapps.io / Connect Cloud** | Potential managed route after migration terms are understood. | Managed deployment may reduce operations. | Automatic migration waves start in 2027; every private viewer uses a billable seat; cryptic links are not equivalent to authenticated club access ([Posit migration](https://docs.posit.co/shinyapps.io/guide/migration/)). | **Do not default to it.** Model all coaches/viewers and public/private needs. |
| **ShinyProxy/container on a managed or unmanaged VM** | Later self-hosted private delivery if the team can operate it. | Control over deployment, region and authentication architecture ([ShinyProxy documentation](https://www.shinyproxy.io/documentation/)). | Identity, patching, monitoring, backups, incident response, upgrades and support. Core Droplets are unmanaged; DigitalOcean lists Basic 4 GiB at US$24/month and 8 GiB at US$48/month before backups and operations ([pricing](https://www.digitalocean.com/pricing/droplets)). | **Unselected.** List price is not total cost. |
| **Another managed R/container service** | A comparator if the shortlist fails requirements. | Portability and managed security options may be better for the actual viewer count. | New vendor, egress, residency, support and lock-in questions. | **Open comparator; no vendor selected.** |

Select only after scoring: total cost per active club and viewer, authentication/MFA, tenant isolation, data residency, encryption, audit logs, backups and tested restore, security patching, accessibility, support hours, observability, export/exit portability and subcontractor/privacy terms. **Self-hosting is not automatically cheaper or safer; Australian hosting is not automatically a universal legal requirement.** Customer, contract and privacy advice determine the actual requirement.

#### Privacy and tenancy acceptance tests

Privacy Act coverage is fact-dependent. OAIC says clubs with annual turnover over A$3 million are covered, and smaller clubs can also be covered in situations including providing a health service and holding health information. The Children’s Online Privacy Code was registered on 10 December 2026 and introduces requirements from 10 December 2027 for covered online services likely to be accessed by people under 18; its application to this future product needs advice. The initial adult-only, no-health/GPS/raw-vision scope is a deliberate risk reduction, not a claim that all other clubs are exempt ([OAIC sporting clubs](https://www.oaic.gov.au/privacy/privacy-guidance-for-organisations-and-government-agencies/organisations/sporting-clubs); [Children’s Code](https://www.oaic.gov.au/news/media-centre/landmark-code-sets-new-standard-for-childrens-online-privacy)).

| Test | Pass condition |
|---|---|
| **Cross-tenant record access** | Club A user cannot read, search, infer or modify Club B data through pages, direct IDs, APIs, downloads or background jobs. OWASP recommends tenant context, access control and isolation at every data path ([multi-tenant guidance](https://cheatsheetseries.owasp.org/cheatsheets/Multi_Tenant_Security_Cheat_Sheet.html)). |
| **Roles and sessions** | Coach, viewer, club owner and analyst permissions differ; logout, expiry, revocation, invitation and password/MFA policy work. No shared admin credential. |
| **Files and exports** | Club A cannot access Club B raw/report files or backups through predictable names, signed-link reuse or a revoked session. Export recipient and authority are logged. |
| **Background jobs and caches** | Tenant context is set and cleared correctly; failed jobs cannot leave another club’s data in a shared cache, temporary folder, log or retry queue. |
| **Upload safety** | File type/size and schema are validated; malicious content and spreadsheet formula risks are blocked or mitigated with target-tested controls; raw evidence remains unchanged and access-controlled. |
| **Secrets and environments** | No secrets in public source/data, browser storage or logs. Development/test uses synthetic data; production credentials have least privilege and rotation. |
| **Encryption and key handling** | Encryption in transit and at rest is verified; keys/backups have separate access. A hosting provider’s default alone is not accepted as evidence. |
| **Audit and privacy** | Uploader, authority, mapping version, release, export and deletion are auditable. Personal information is minimised and access is logged without leaking content into logs. |
| **Retention/deletion** | Expiry, termination, raw/report/export deletion and backup treatment are executed and evidenced. Restore tests do not resurrect deleted data into an active service unnoticed. |
| **Backup and recovery** | Restore is tested to an isolated environment within the agreed recovery point/time; recovered data retains tenant and retention controls. |
| **Incident response** | Named owner, containment, evidence preservation, notification decision path and customer contact are rehearsed before real data. |
| **Accessibility and security together** | Authentication, errors, session timeout and exports remain keyboard/screen-reader usable and do not reveal whether another tenant’s record exists. |

#### Known-case test pack before any build release

Use synthetic data with expected answers for: mirrored match rows; true duplicate rows; cumulative versus by-period scoring; overtime; missing quarters; rushed-behind reconciliation; no attempts versus true 0%; missing exposure versus zero minutes; name changes with stable IDs; join row multiplication; position changes; small peer groups; CSV formula cells; tenant A/B direct-object access; revoked exports; retention deletion; and public/private formula parity. A release passes only when expected values, missing states, warnings and access denials all match the contract.

### 9. Approval-gated build waves

See the [detailed wave plans](#detailed-wave-plans) at the beginning of this document.

### 10. Consolidated acceptance scorecard

| Dimension | Release/learning test | Evidence status today |
|---|---|---|
| **Statistical grain** | Unique match and canonical grain tests pass; mirrored rows are not independent; join row counts are as expected. | Source audit identified the issue; correction not implemented or tested. |
| **Metric correctness** | Every metric matches a hand-calculated known case; undefined denominator becomes `NA`; overtime and score modes reconcile. | Contract proposed; private/community exports untested. |
| **Rights** | Free publication, private processing, paid derivatives, exports, league aggregates and model training each have an explicit scope or are disabled. | Unresolved; the PlayHQ-content commercial licence requirement and NUMBAT warning are documented, with independent data ownership assessed separately. |
| **Demand** | Ten qualified interviews across 5+ independent clubs, three repeat-use requests and two authorised paid commitments. | Zero interviews/commitments claimed. |
| **Automation demand** | At least three paying teams, repeat multi-match use, viable measured economics and one bottleneck before automation starts. | Zero paying teams claimed. |
| **Value** | Coach can name a question/decision informed by the review; repeat request and renewal are recorded without claiming team-performance causation. | Unproven. |
| **Usability** | 5/5 target users share/export unaided; below 5/5 iterate/retest; fewer than 4/5 after one iteration stops feature work. | Untested. |
| **Accessibility** | Keyboard, focus, accessible names, alt/table route, reflow, error states and contrast checked in rendered output; normal text target 4.5:1. | Source gaps only; no rendered WCAG claim. |
| **Mobile/print/load** | Supported viewport matrix, no clipped content, meaningful loader/error/retry, A4 page-break and export checks pass; timing baseline logged. | Local browser remained at package loading; no general startup or mobile claim. |
| **Security/privacy** | All tenant, file, job, export, revocation, retention, backup and incident tests pass; minors/health/GPS/raw vision excluded from initial scope. | No private service or test exists. |
| **Economics** | All setup/cleanup/analysis/QA/support/hosting/acquisition/legal/tax costs logged; scope and price produce an agreed viable contribution. | Illustrative scenarios only; no measured pilot economics. |
| **Portability** | Export authorised outputs, mapping/version record and deletion evidence; switching host does not fork metric definitions. | Architecture requirement only. |

### 11. Risk register and final recommendation

#### Principal risks and early stop signals

| Risk | Early signal | Mitigation and stop rule |
|---|---|---|
| **Rights prevent the intended free or paid use** | PlayHQ/vendor/club cannot state private, derivative, export or commercial scope for the content each controls. | Stop affected processing/promotion; use only authorised data and obtain specific advice. Assess independently captured data separately from PlayHQ content; hosting does not cure rights. |
| **Official/incumbent supplier removes the opening** | AFL Sydney/SFL-style supplier already provides the requested review, or a league requires exclusivity. | Partner or move segment. Do not build duplicate capture/reporting. |
| **PlayHQ fields vary by competition/settings** | Two real files have different columns, cumulative scores, missing history or no exposure/player-period link. | Capability-gate each file; sell only supported panels; no universal schema claim. Stop if the reduced scope is not valuable. |
| **Volunteer/community budgets cannot sustain human delivery** | Buyer likes the sample but only free alternatives, no budget holder or repeated request for unlimited analyst time. | Cap scope and measure effort; stop if viable contribution cannot be reached without unrealistic volume. |
| **Generic PDF is commoditised** | Buyer compares only report count/price with Powercoach/Premier/iSports. | Return to the distinct development decision and workflow. If no distinct value is confirmed, stop. |
| **False precision or misleading player claims** | Small samples, missing exposure, name joins or score-mode ambiguity produce confident wording. | Quarantine, show missingness and require second-person QA. Hold any report that fails reconciliation or overclaims. |
| **Privacy/re-identification or minors enter scope** | Club supplies health/GPS/raw vision, identifiable juniors or requests public examples/league player access. | Refuse/return/delete under agreed process and pause the affected workflow; obtain advice before any expanded scope. |
| **Hosting creates tenant or cost failure** | Cross-tenant test failure, per-viewer seat growth, unmanaged patching or backups that do not restore. | Do not launch; use secure manual/private batch fallback; choose hosting only after total-cost and security review. |
| **Founder capacity splits across public fixes, sales and platform** | No measured interviews/reviews, rising manual support and unimplemented free-site credibility corrections. | Sequence work; no Workspace until three paying teams and repeat use. Stop feature work before adding another surface. |
| **Free site loses trust** | Stale data, loader with no useful fallback, inaccessible cards/charts or 414-row claim remains visible. | Correct before promotion; restrict rights-unclear outputs; keep public site useful but honest. |
| **Prediction expands scope prematurely** | Stakeholders ask for tipping/accuracy before repeat diagnostic use. | Park the request; reopen only through the separate forecast gate. |
| **Model or council errors become product facts** | A vendor-specific schema, price or hosting recommendation is repeated without a current primary source. | Treat council outputs as hypotheses; verify against current primary sources and record the correction. |

#### Final recommendation

The refined business is a **staged evidence system**, not a feature checklist:

- The free site earns trust and demonstrates the method.
- The concierge review tests whether authorised data can support a paid coaching/development decision at viable human effort.
- The Workspace automates only the repeated bottleneck after at least three paying teams and repeat paid use.
- League Distribution changes the channel, not the codebase, and only after permissions and repeatable club value.
- Predictions waits for a separate reason to exist.

The next approval should cover **one** workstream: either the Free Showcase trust corrections and rendered test plan, or the customer/rights discovery pack and outreach list. Neither code nor outreach is authorised by this document. The plan should not advance to a private platform simply because the document is complete.

### Appendix A — Deep Research Model Council synthesis

#### Where Models Agree

Claude Opus 5.5, GPT-6.2 Sol and Gemini Neon independently reviewed the Deep Research evidence. Their reports are synthesis inputs, not market proof.

| Finding | Claude Opus 5.5 | GPT-6.2 Sol | Gemini Neon | Consolidated resolution |
|---|---|---|---|---|
| Preserve Free Showcase → Concierge Review → conditional Workspace/League; defer predictions. | ✓ | ✓ | ✓ | Retained as the product sequence. |
| Deliver manually before private software. | ✓ | ✓ | ✓ | Concierge first; no portal before repeat paid evidence. |
| Split reports by verified data capability and never silently substitute a reduced report. | ✓ | ✓ | ✓ | Team Period, Development and Player-Period modules are separate. |
| Screen commercial rights and incumbent suppliers before a quote/paid processing. | ✓ | ✓ | ✓ | Three roles and a rights decision are mandatory. |
| Cap human delivery; do not include unlimited reviews in a season anchor. | ✓ | ✓ | ✓ | Fixed setup plus per-match/block scope; measure all effort. |
| Separate public and private delivery while reusing metric definitions. | ✓ | ✓ | ✓ | Shared analytical core; no shared private/public data store. |

#### Where Models Disagree

| Topic | Claude Opus 5.5 | GPT-6.2 Sol | Gemini Neon | Resolution |
|---|---|---|---|---|
| **PlayHQ-only scope** | Leaned to exposure/selection review based on historical guide. | Current material does not establish a universal current schema. | Proposed PlayHQ Lite versus vendor/club-data Full. | Current marketing explicitly advertises possessions, so vendor-name labels are rejected. Use file-by-file capability gating. |
| **Pilot price** | A$150–300 for a three- or four-match bundle. Unpaired, that spans A$37.50–100 per review; A$50–75 applies only to A$150/3 or A$300/4. | A$499 four-match example with cost scenarios; not a list price. | A$250–400 for four matches at 45 minutes each. | No recommended price. These are unvalidated test inputs. At 120 minutes per review, labour alone is A$360–480 across three/four reviews. |
| **League timing** | Rights conversations in parallel; league product last. | Supplier screen and later manual distribution test. | League product after stable Workspace and permissions. | Start rights/supplier conversations early; keep league software and benchmarks last. |
| **Hosting** | Managed private R in Australia. | Do not select; private batch may be the first automation. | Self-hosted Docker/ShinyProxy in Australia. | No host selected. Compare managed, self-hosted and private batch on total cost/security/viewer/ops requirements. |
| **Automation threshold** | Three paying teams, median ≤45 minutes/review target and one bottleneck. | Three paying teams, repeat use, viable economics, repeatable schemas and changed decision. | Three paying teams, repeat use and post-build support <15 minutes/game target. | Common gate retained; 45/15-minute figures are targets to validate, not facts or extra automatic gates. |
| **Free fixes versus discovery** | Parallel rights/concierge discovery. | Trust first, with synthetic discovery possible. | Stage 0 before paid Stage 1. | Approved synthetic research may run in parallel; real paid processing waits for rights, files and trust requirements. |

#### Unique Discoveries

| Model | Finding carried into the plan | Qualification |
|---|---|---|
| **GPT-6.2 Sol** | Scoring-mode/overtime checks, canonical grain and tenant-aware record/file/job/export tests. | Period Scores guidance is indexed historical documentation; direct support-page access later returned 404. Confirm against real exports. |
| **Claude Opus 5.5** | Association/league rights and credential routes may need early conversations, and failed data/rights/incumbent conditions should stop the pilot. | The distinctive contribution is early association involvement, not sole discovery of the approved-partner restriction. Indexed API guidance also needs current confirmation; it does not make league software early or prove access. |
| **Gemini Neon** | Connect Cloud private-viewer seats and 2027 migration can change product economics. | Does not prove self-hosting is cheaper or safer; total operations remain unmeasured. |
| **GPT-6.2 Sol** | Four-match contribution and price-floor scenarios show how effort changes viability. | A$499 and the 50% target are illustrative arithmetic only, not recommended price/margin. |

**Shared technical findings, not claimed as unique:** Claude Opus 5.5 and GPT-6.2 Sol both identify spreadsheet formula-injection risk. GPT also identifies the approved-partner restriction; Claude’s distinct contribution is the early association/credential path.

#### Comprehensive Analysis

The council’s convergence on sequencing is stronger than any individual feature suggestion. All three models identify the same commercial danger: a small season anchor cannot support unlimited human analysis, while a narrow paid report already has credible alternatives. Their disagreements are most useful where they expose hidden assumptions. Claude Opus 5.5 and Gemini Neon relied on historical PlayHQ material to infer a standard community schema. The independent synthesis’s current-marketing check—not a finding unique to GPT-6.2 Sol—shows why that universal no-possessions claim is unsafe. GPT’s documentation-based capability-evidence approach is the safer resolution. This does not prove the fields can be exported or used commercially. It makes two authorised real files per target data type and one usable file per pilot match necessary.

The pricing disagreement is similarly informative. Claude’s A$150–300 three- or four-match range spans A$37.50–100 per review unless price and count are paired; A$50–75 applies only to A$150/3 and A$300/4. At 120 minutes per review, labour alone is A$360–480 across that bundle. Gemini’s A$250–400 range and GPT’s A$499 example each depend on different labour and overhead assumptions. None observed a buyer or measured delivery. The plan therefore avoids selecting a list price. It uses setup plus capped scope, asks about current alternatives and authority before price, and keeps the four-match arithmetic as a sensitivity case. The season A$499–999 range remains relevant only to a future lower-touch product; even the best four-match contribution scenario excludes fixed legal, security, acquisition and product costs.

The league disagreement is resolved by separating permission discovery from software distribution. Association or vendor approval may be needed before private access, so those conversations can begin early. That does not justify a league portal before several clubs demonstrate value. Hosting follows the same option-value principle: Gemini’s viewer-seat discovery rules out a lazy default to Connect Cloud, while Claude’s managed-service preference does not remove the need to compare per-viewer fees and support. GPT’s private-batch option is the simplest first automation candidate. No platform choice is final.

The resulting plan protects against the main failure mode identified across the council: building an attractive shell around uncertain rights, variable exports and unproven human economics. Its acceptance tests deliberately make a stopped pilot a useful outcome. If the reduced data-supported review is not valuable, if an incumbent already answers the question, or if viable contribution is impossible, the correct decision is to stop rather than add predictions, league dashboards or another statistics feed.

### Appendix B — Earlier competitor scoring record

#### Scoring method and limits

- **Closeness /10:** same customer 0–3 + same job 0–3 + same region/channel 0–2 + similar price 0–2. AFL Club Insights has no settled paid price, so every price component is **1 and estimated**.
- **Threat /25:** likelihood of taking customers in the next 12 months (1–5) × damage if they do (1–5). **15+ high, 8–14 medium, under 8 low.**
- These are judgements, not measured market shares. One-point changes can swap nearby ranks. Champion Data’s threat includes supplier leverage; KickChasers was added during the independent missed-rival check.
- Vendor pages are strong evidence for the vendor’s own current stated features/prices and weaker evidence for quality, customer outcomes or future moves.

C/J/R/P = customer/job/region/price. L/D = likelihood/damage.

| Rival | Group | Closeness parts | L | D | Status |
|---|---|---:|---:|---:|---|
| **Champion Data** | Professional AFL data, club/video/API | 3/3/1/1 = **8 estimate** | 5 | 5 | **25 high** |
| **Traits Insights** | Professional player development/recruitment | 3/3/2/1 = **9 estimate** | 4 | 5 | **20 high** |
| **Premier Data** | Community/league stats, vision and apps | 3/3/1/1 = **8 estimate** | 4 | 4 | **16 high** |
| **Speccy Nightly** | Free all-club analytics/prosumer | 2/2/2/1 = **7 estimate** | 4 | 4 | **16 high** |
| **Powercoach** | Community capture and post-game coaching | 3/3/2/1 = **9 estimate** | 3 | 5 | **15 high** |
| **StatCoachLive** | Low-cost community live stats/AI | 3/2/2/1 = **8 estimate** | 3 | 4 | **12 medium** |
| **Kickd** | Low-cost community match-day app | 3/2/2/1 = **8 estimate** | 3 | 3 | **9 medium** |
| **Rookie Me Play** | Community rotations/admin/stats | 3/2/2/1 = **8 estimate** | 3 | 3 | **9 medium** |
| **KickChasers** | Community live stats/player profiles | 3/2/2/1 = **8 estimate** | 3 | 3 | **9 medium; provisional** |
| **Wheelo Ratings** | Public advanced stats/model substitute | 1/2/2/1 = **6 estimate** | 2 | 3 | **6 low** |
| **Official AFL Live app/site** | Default scores, stats and vision | 1/1/2/1 = **5 estimate** | 3 | 2 | **6 low** |
| **Great Coach AFL** | Established coaching/rotation app | 3/2/2/1 = **8 estimate** | 2 | 3 | **6 low** |
| **Superstat** | Video-to-stats; current AFL launch not established | 1/2/1/1 = **5 estimate** | 1 | 4 | **4 low; watchlist** |
| **Game Day Statbook Pro** | Community live-stat tracking | 3/3/2/1 = **9 estimate** | 1 | 4 | **4 low** |
| **ScorX** | Junior/parent stat and training record | 2/2/2/1 = **7 estimate** | 1 | 2 | **2 low; new-price watch** |

The earlier independent check confirmed five high, four medium and six low threat bands and the arithmetic of the 15 scores. The research window was **29 September–28 December 2026 inclusive: 91 calendar dates, 90 elapsed days**. “Every competitor I could find” is not a census, and thin complaint samples are not treated as representative.

### Appendix C — Audit, verification and unresolved limits

#### Source and calculation facts carried forward

- The current public bundle has 414 team rows and 207 unique match IDs, each appearing twice. Mirroring does not automatically change the R² point estimate; independence/uncertainty wording is the issue ([app bundle](https://gauravwarke.github.io/afl-club-insights/app.json)).
- In the current all-club bundle, `team_league_link.csv` ranks **score involvements first (`r = 0.85`)**, then inside 50s (`r = 0.64`), while app copy calls inside 50s the strongest single link. The plan therefore removes the single-“strongest link” headline rather than promoting the outcome-adjacent score-involvement statistic into it. Let the ranked table show the values with its scope and missingness; no correlation proves a coaching lever ([live app bundle](https://gauravwarke.github.io/afl-club-insights/app.json)). The table and claim need reconciliation.
- Current under-23 and five-season outputs cover all 18 clubs: 194 player rows and 90 club-season rows. They are not Richmond-only.
- The source supports club-only `?club=` initial selection, not full tab/filter state. Eight `renderPlot()` calls omit explicit `alt`; rendered alternatives remain untested ([app source](https://github.com/GauravWarke/afl-club-insights/blob/main/app/app.R)).
- NUMBAT’s data-quality warnings are part of the analytical contract: undefined percentages can appear as zero, time on ground varies, player-summed scores may omit rushed behinds and player IDs are more stable than names ([NUMBAT](https://numbat.space/data/afl.html)).
- fitzRoy’s MIT licence covers package code, not automatically the underlying AFL/Champion Data statistics. Champion Data separately restricts its AFL API/Data Warehouse to AFL-accredited organisations ([CRAN](https://cran.r-project.org/web/packages/fitzRoy/index.html); [Champion Data](https://championdata.atlassian.net/servicedesk/customer/portal/8)).
- The local browser did not progress beyond “Loading packages and starting app…”. No rendered mobile, accessibility, interaction, loading or print test is claimed, and no universal startup-time conclusion is drawn.

#### Deep Research source cautions

- Current PlayHQ marketing is evidence of advertised tracking/reporting, not a universal competition export contract ([AFL](https://get.playhq.com/find-your-sport/afl); [reporting](https://get.playhq.com/features/reporting)).
- PlayHQ support pages were found in search-indexed copies, but direct sandbox-browser navigation redirected to an en-US 404 on 28 December 2026. Games Played, Career Statistics, Period Scores and API guidance are therefore treated as indexed historical documentation, not verified live schema ([Games Played](https://support.playhq.com/hc/en-au/articles/900003258726-Generate-a-Games-Played-Report); [Career Statistics](https://support.playhq.com/hc/en-au/articles/9991906435097-Generate-a-Total-Career-Statistics-Report); [Period Scores](https://support.playhq.com/hc/en-au/articles/900005707403-Period-scores); [API guidance](https://support.playhq.com/hc/en-au/articles/5692630887065-How-To-Use-PlayHQ-API-s)).
- The 2023 PlayHQ community guide documents an entry workflow at printed pp. 158–162, not current universal exports, player minutes or player-quarter linkage ([guide](https://play.afl/sites/default/files/2023-10/playhq-community-club-userguide-v5.pdf)).
- No source proves universal player minutes, player-quarter linkage, age coverage or commercial reuse permission. These remain real-file and rights gates.
- Powercoach, Premier Data, iSports and StatCoachLive pages support their own stated prices/features at the research date, not product quality, customer outcomes or willingness to switch ([Powercoach](https://powercoach.ai/pricing); [Premier Data](https://premierdata.com.au/product/2026-weekly-club-match-reports/); [iSports](https://isports.net.au/afl-stats/); [StatCoachLive](https://statcoachlive.com/)).

#### Independent verification status

The earlier consolidated tier plan passed an independent source/arithmetic/attribution check after corrections. The Deep Research refinement then passed a fresh independent recheck on 28 December 2026 after correcting gate ordering, PlayHQ wording/attribution, council credits, price arithmetic, U23 cohort handling and exposure grain. The final recheck is recorded in `afl-deep-tier-recheck.md`. These checks cover document consistency and cited sources, **not** buyer demand, legal rights, private exports, rendered behaviour, security, hosting or actual pilot economics.

#### Unresolved limits

1. Commercial and free-publication rights by source, including PlayHQ/vendor/club derivative and export scope.
2. Actual authorised community export schemas, player minutes, age/cohort, player-period linkage and competition settings.
3. Buyer demand, budget authority, renewal, acquisition effort and competitor response.
4. Actual concierge effort and contribution after all costs.
5. Hosting selection, total cost, data residency requirement, tenant security and operational ownership.
6. Rendered public/private accessibility, mobile, loading, print and export behaviour.
7. Privacy Act/Children’s Online Privacy Code applicability to the eventual service and customer contracts.
8. Whether any league will permit a complementary overlay or distribution arrangement.
9. Whether any later descriptive context or forecast produces a distinct, repeatable user benefit.

**Bottom line:** the base is worth preserving, the tier sequence is sound, and the next commercial test is a narrow rights-cleared concierge review. The research supports a disciplined test; it does not support a claim that the business, universal data schema, legal permission or platform economics are already proven.