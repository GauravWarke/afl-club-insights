# AFL Club Insights: where every club's games were won and lost, and who is developing

**Live dashboard:** https://gauravwarke.github.io/afl-club-insights/

**What:** a public-data review of the 2026 AFL season for all 18 clubs. Pick a club and every page follows it: which parts of the game it won or lost, when in games it slipped, how its under-23 players compare with the league, and its last five seasons. The colours change to the club's jersey colours.
**Why:** it started as a Richmond review (Richmond is still the default club); the same questions apply to every club.
**Who it is for:** football analysis and development staff, as a starting point for review with vision.
**When to use it:** end-of-season review, and as a template that could run weekly in season.
**Stack:** R (data export, team analysis, Shiny dashboard), Python (cleaning, player tracker, PDF).

## Refresh everything with one command
`Rscript R/00_run_all.R` runs every step below in order, stops at the first failure, logs each step's time to `outputs/run_log.csv`, and finishes with a data quality check (`R/11_data_quality.R` → `outputs/data_quality.md`). Add `--no-download` to reuse data already downloaded. The app's "Data as of" label comes from `app/data/data_info.csv`, written by that check, so it is never typed by hand. If a blocking check fails (uneven games per club, duplicate rows, quarter scores that do not add up, matches whose two rows do not mirror), the refresh stops and the app data is not marked as checked.

## Run order (from this folder)
1. `R/01_export_richmond_simple.R` - downloads the data (AFL website first, AFL Tables as backup).
2. `python/02_clean_and_audit.py` - checks the data, builds clean tables, writes `outputs/audit_summary.md`.
3. `R/03_team_analysis.R` - differentials, league model, quarter margins.
4. `R/04_five_season_summary.R` - Richmond results 2022-2026.
5. `python/05_young_player_tracker.py` - under-23 tracker.
6. `python/06_build_brief.py` - builds `outputs/Richmond_2026_Tracker_Brief.pdf`.
7. `R/06_match_demands.R` - match demands by position group (Richmond, top four, league): the match side of a training-versus-match comparison.
8. `R/07_team_comparisons.R` - the same numbers for every club, so the dashboard can compare Richmond with any club picked from a dropdown.
9. `R/08_all_club_data.R` - all 18 clubs' games and season averages (scores, quarter margins, stat differentials, ranks), so the whole dashboard can switch club.
10. `R/05_prepare_app_data.R` - copies the result tables into `app/data`, so the dashboard folder is self-contained.
11. `app/app.R` - the Shiny dashboard. Pick any club at the top right: colours, text and the team pages follow it (Richmond is the starting club; Players and Five seasons are Richmond only). Run `shiny::runApp("app")` from the project folder. The `app` folder runs on its own, so it can be deployed to shinyapps.io as it is.

Tests: `Rscript -e 'testthat::test_dir("tests/testthat")'` checks all 18 clubs, all 306 club pairs, Richmond's numbers against the baseline, and colour contrast. Baseline record: `docs/baseline_release_A.md`.

The raw `data` folder is not in this repo: run step 1 to download it again from the AFL website.

## Main outputs
- `outputs/Richmond_2026_Tracker_Brief.pdf` - the 2-page brief.
- `outputs/*.csv` - every number in the brief.
- `docs/metric_dictionary.md` - source, formula, unit, comparison group, exclusions and meaning of every metric.

## Limits
Public data only: no Champion Data pressure rating, GPS or vision. One season. Association, not cause.

## Worked example: Sam Cumming
Raw rows: `outputs/young_tracker_by_game_2026.csv` (filter player_name = Sam Cumming): one row per game with time on ground and counts. Each count is divided by time on ground ÷ 100, those values are averaged to give his per-full-game rate, which is ranked against 194 league under-23s to give his percentile in `outputs/young_tracker_2026.csv`.


---

## Copyright

© 2026 Gaurav Warke. All rights reserved. This project is shared for viewing only. Copying, reusing, reverse engineering or using it to train AI is not permitted without written permission. See [LICENSE](LICENSE). To ask for permission, contact me on [LinkedIn](https://www.linkedin.com/in/gaurav-warke-b5493b394).


### Release B (all clubs)
- `R/09_all_club_five_seasons.R`: five seasons, 2022–2026, for all 18 clubs, with ladder place.
- `python/05_young_player_tracker.py` now saves under-23s for every club (percentiles stay league-wide).
- The app's Players and Five seasons pages follow the club picker. A **Print club review** button makes a one-page A4 summary (Save as PDF).
- Tests: `Rscript -e 'testthat::test_dir("tests/testthat")'`.


### Wave 2: Check your own file (page 03)
Load a CSV of match or player stats (or one of three made-up samples). The page matches its columns to the stats the app uses, labels each as supplied, partly supplied, not supplied or unusable (blanks are never zero), says which pages the file could support, and lists quarter totals that do not add up and matches missing the opponent's row. The file is read in the browser only. Logic: `app/lib/helpers.R` (`file_report()`); column names: `app/data/column_aliases.csv`; page needs: `app/data/page_needs.csv`; tests: `tests/testthat/test-wave2-file-check.R`.


### Wave 3: Match review (page 02)
Pick up to four matches for the selected club. Each gets a card with the score, the four quarter margins, the two stats most better and most worse than that club's usual (judged against the club's own season spread, so large and small stats compare fairly; pressure acts are excluded), and the numbers behind them. Download everything as a CSV (scope lines first) or print a summary page plus one A4 page per match. Logic: `review_one()` in `app/lib/helpers.R`; tests: `tests/testthat/test-wave3-match-review.R`.


### Wave 5: Saved views
The **Saved views** button saves the current club, page and filters with a name and a note, in this browser only (nothing is uploaded). Open or delete them later, export them as a JSON file and import them on another computer; imported files are checked first (`validate_views()` in `app/lib/helpers.R`). An open view's note prints on the club review. If private club data is ever needed, see `docs/plan/hosting.md`.
