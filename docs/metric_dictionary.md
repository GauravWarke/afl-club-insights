# Metric dictionary - Richmond 2026 tracker

**Source for every metric:** AFL official match data (Champion Data counts published on afl.com.au), downloaded with the fitzRoy R package (`fetch_player_stats`, `fetch_results`, `fetch_player_details`). Season: 2026 home-and-away (finals left out). Reference: Day, Nguyen et al., *fitzRoy - An R Package to Encourage Reproducible Sports Analysis*, The R Journal (2021). Stat definitions: [AFL stats glossary](https://www.afl.com.au/news/144837/stats-glossary-every-stat-explained/), [Champion Data glossary](https://www.championdata.com/glossary/afl/).

## Team metrics (R/03_team_analysis.R)

| Metric | Formula | Unit | Comparison group | Exclusions | What it means for the club |
| --- | --- | --- | --- | --- | --- |
| Differential (any stat) | Richmond total in a match minus opponent total, averaged over matches | count per game | All 18 clubs, 2026 | Finals | Positive = Richmond won that part of the game. The basic language of match review. |
| Rank of 18 | Clubs ordered by average differential, highest first | 1-18 | All 18 clubs | Finals | For most stats 18th = furthest behind. For turnovers and pressure acts, 1st = most recorded. |
| Gap in SD | Richmond average differential ÷ league standard deviation of that differential | standard deviations | All team-games 2026 | Finals | Puts stats with different sizes on one scale, so -0.7 SD is a big gap whatever the stat. |
| Correlation with margin | Pearson correlation between a differential and the final margin | -1 to 1 | 414 team-games, 2026 | Finals | How closely winning that stat goes with winning the game. Score involvements are left out of findings because they are almost the score itself. |
| Margin model | Linear regression: margin ~ contested possession, inside 50, pressure act and turnover differentials | points per unit of each differential; R-squared 0-1 | 414 team-games | Finals | Each coefficient is the margin linked to one more of that stat, holding the others fixed. Association, not cause. |
| Quarter margin | Richmond quarter score minus opponent quarter score | points | Richmond 2026 games, split into losses by 40+ and other games | Finals | Shows whether games were lost all game or in one stretch. |

## Player metrics (python/05_young_player_tracker.py)

| Metric | Formula | Unit | Comparison group | Exclusions | What it means for the club |
| --- | --- | --- | --- | --- | --- |
| Young player | Age at 2026 season start (5 Mar 2026) under 23, from date of birth | yes/no | n/a | Players with no date of birth (none in 2026) | The development group the tracker follows. |
| Per full game | Match count ÷ (time on ground % ÷ 100), averaged over games | count per full game | n/a | Games under 20% time on ground (mostly substitutes) | Fair comparison between a player who played 70% and one who played 90%. Assumes output scales with time on ground. |
| Percentile | Share of comparison players with a lower per-full-game value × 100 | 0-100 | All 194 under-23 players in the league with 5+ games | Players under 5 games | 90 = better than 90% of young players in the league on that stat. All positions are compared together. |
| Change, 2nd half vs 1st | Average per-full-game value in the player's later half of games minus his earlier half | count per full game | The player himself | as above | Did he hold, grow or drop his level through the season? A flag to check with vision and the development staff, not a verdict. |
| Pressure acts | Champion Data count of chasing, closing, corralling and physical pressure on the ball carrier | count | as above | as above | Defensive effort. Counts only, no quality rating; inflated for teams that lose the ball often. |
| Contested possessions | Possessions won while the ball is in dispute | count | as above | as above | Ball-winning in the contest, the area Richmond was furthest behind. |

## Data checks (python/02_clean_and_audit.py, outputs/audit_summary.md)
19,964 player-match rows, 0 duplicates, 0 missing values in any field used, quarter scores add to final scores in every match, home and away margins cancel in every match. Zero (played, no stat) and missing (no value) are counted separately.

## Match demand metrics (R/06_match_demands.R)

Purpose: the match side of a training-versus-match comparison. These are the numbers a training drill can be compared against. Training data is not public, so the training side is left for club data.

| Metric | Formula | Unit | Comparison group | Exclusions | What it means for the club |
| --- | --- | --- | --- | --- | --- |
| Position group | Player's most common named position in 2026: C, WL, WR, R, RR = Midfielders; RK = Rucks; FF, CHF, HFFL, HFFR, FPL, FPR = Forwards; FB, CHB, HBFL, HBFR, BPL, BPR = Backs | group | n/a | Bench names (INT, SUB, EMERG) are not used to set a group | Compares like with like: a midfielder's demands are different from a key back's. |
| Per full game (match demand) | Average over player-games of count ÷ (time on ground % ÷ 100), for contested possessions, pressure acts, tackles and disposals | count per full game | Richmond; top four; whole league; same position group | Finals; games under 20% time on ground | What one full game asks of a player in that role. A drill can be coded for the same stats and compared. |
| Top four | The four clubs with the most 2026 home-and-away wins, ties split by percentage: Fremantle, Sydney, Brisbane, Geelong | list | All 18 clubs | Finals | The standard Richmond is aiming for. |
| Gap to top four | Richmond per full game minus top four per full game; the chart shows it as a % of the top four value | count, or % | Same position group | as above | Below zero = Richmond players in that role did less than players at the best clubs. |

## Club comparisons (R/07_team_comparisons.R)

The same metrics as above, worked out for every club, so the dashboard can put Richmond next to any club picked from a dropdown.

| Comparison | Formula | Where it appears |
| --- | --- | --- |
| Match demands vs a club | Per full game by position group, as in R/06, for the chosen club (or the top four together). Gap % = (Richmond − club) ÷ club × 100 | Page 07 |
| Average quarter margin vs a club | Each club's quarter score minus its opponent's, averaged over its 23 home-and-away games | Page 03, lower chart |
| Match by match vs a club | Each game's team number minus its opponent's number that day (margin, contested possessions, inside 50s, clearances, turnovers, pressure acts, tackles), by round | Page 02, lower chart |

Note: in the match-by-match chart the two clubs played different opponents each round, so a single round is not a head-to-head. Read the season averages and the overall pattern.

## All-club metrics (R/08_all_club_data.R, Release A)
Source: AFL official match data via fitzRoy (`fetch_player_stats`, `fetch_results`, source "AFL"), 2026 home-and-away only (finals left out). One row per club per game (414 rows, 207 games); each game appears twice, once from each side.

| Metric | Formula | Unit | Comparison group | Plain meaning |
|---|---|---|---|---|
| Stat differential | club's team total in the game − opponent's team total (team totals = sum of player rows) | count per game | the opponent that day | Did the club win that part of the game? |
| Quarter margin | club's points in that quarter − opponent's points in that quarter | points | the opponent that day | Who won the quarter. The four add up to the final margin (checked for every row). |
| Season average differential (`avg_diff`) | mean of the club's 23 game differentials | count per game | all 18 clubs | The club's typical edge or gap. |
| Rank of 18 (`rank_of_18`) | `rank(-average)` on unrounded averages; 1 = highest number; tied clubs share the average rank | rank | all 18 clubs | For turnovers and pressure acts, 1 = the most, which is not "best". |
| Gap in SD, team-game (`gap_in_sd_team_game`) | season average ÷ SD of all 414 team-game differentials | standard deviations | every team-game | The existing spread measure, now named. It is not the SD between club averages; that would be a different, larger-looking number. |
| Ladder position | sorted by wins, then percentage (points for ÷ points against × 100) | position | all 18 clubs | Used for "top four" and the default comparison club. |
| Top four benchmark | per full game pooled across the top four clubs' player-games: Σ(per full game × player-games) ÷ Σ player-games | count per full game | top four clubs | Same method as the original top-four column (reproduced exactly). |
| Head-to-head | the club's rows where the opponent is the comparison club | points | actual meetings | Real games between the two clubs, kept apart from the round-by-round lines. |

Business meaning: the same questions (where are games lost, when, and what does a game demand) can now be asked of any club, which is how an opposition or list analyst would use it. Descriptive only: no significance tests or forecasts in Release A, because each game appears twice (once per side) and those rows are not independent.

## Release B: every club (Players, Five seasons, printable review)

| Metric | Source | Formula | Unit / scale | Comparison group | Business meaning |
|---|---|---|---|---|---|
| Ladder place (by season) | Official AFL results via `fitzRoy::fetch_results(source = "AFL")`, `R/09_all_club_five_seasons.R` | Sort clubs by premiership points (4 a win, 2 a draw), then percentage | 1st–18th | All 18 clubs, same season, home-and-away only | Where the club finished; finals are top 8 (top 10 from 2026) |
| Percentage (by season) | Same | Points for ÷ points against × 100 | % (100 = scored as much as conceded) | Same club | Over 100 = outscored opponents across the season |
| Average points for / against | Same | Total points ÷ games | Points a game | Same club | Attack and defence trend over five seasons |
| Under-23 percentile (any club) | Official AFL player stats via fitzRoy, `python/05_young_player_tracker.py` | Rank of per-full-game value among all 194 league under-23s with 5+ games × 100 | 0–100 (50 = league middle) | Whole league, not just the club, so a number means the same for every club | How a young player compares with his age group across the AFL |

## Wave 4: data quality checks (`R/11_data_quality.R`)

| Check | Source | Rule | Blocks the refresh? | Why it matters |
|---|---|---|---|---|
| Games per club | `app/data/club_matches_2026.csv` | Every club has the same number of home-and-away games (23 in 2026) | Yes | Uneven counts mean a missing or duplicated match, so every average would be off |
| Rows vs matches | Same | Club-match rows = 2 × unique matches (414 = 2 × 207) | Yes | Each match is seen from both clubs; rows are not independent matches |
| Duplicates | Same | No club appears twice in one round | Yes | A duplicate double-counts a game |
| Quarter totals | `data/clean/team_match.csv` | Q1 + Q2 + Q3 + Q4 = final score, every row | Yes | Quarter charts must add up to the result shown |
| Mirrored rows | `club_matches_2026.csv` | The two rows of a match have margins that sum to 0 | Yes | Catches a score typed against the wrong club |
| Missing values | All app files | Count of blank or NA cells by file and column | No (reported) | Missing is shown as missing, never as zero |

## Wave 2: Check your own file (page 03)

| Result | Source | Rule | Meaning for the reader |
|---|---|---|---|
| Column match | Your CSV's header row, `app/data/column_aliases.csv` | A column matches a stat when its name, lower-cased with spaces and symbols turned into `_`, is in that stat's alias list (e.g. `CP`, `contested`, `Contested Possessions` all mean contested possessions). First match wins. | You do not need to rename your columns to the app's names |
| Supplied | Your CSV | Every cell has a value (and, for number stats, every value is a number) | Usable as it is |
| Partly supplied | Your CSV | Some cells blank; count shown | Blanks stay missing and are never treated as 0 |
| Not supplied | Your CSV | No matching column, or the column is empty | The stat is not in the file |
| Unusable | Your CSV | A number stat has text in it (e.g. `n/a`); count shown | Fix those cells before using the column |
| Page tiles | `app/data/page_needs.csv` | Ready = every stat the page needs is Supplied; Needs a fix = all present but some have blanks, or quarter totals or match pairs fail; Missing data = a needed stat is missing or unusable | Which app pages this file could power; the headline counts Ready and Needs-a-fix pages |
| Quarter totals | Your CSV | Q1 + Q2 + Q3 + Q4 must equal the final score; failing rows listed by file row | Catches typing errors before any quarter chart is drawn |
| Match pairs | Your CSV | Each team/opponent/round row needs the opponent's matching row | The Team page compares each club with its opponent, so it needs both rows |

Privacy: the file is read by shinylive inside the visitor's browser. Nothing is uploaded or saved; it is gone when the page is closed or reloaded. The three sample files in `app/data/samples/` use made-up clubs and players.

## Wave 3: Match review (page 02)

| Result | Source | Formula | Scale | Meaning for the reader |
|---|---|---|---|---|
| Quarter margins | `club_matches_2026.csv` (`q1_margin`…`q4_margin`) | Club's points in the quarter minus the opponent's | Points; green = won the quarter, red = lost | Where in the match it was won or lost. A warning shows if the four do not add up to the final margin |
| This match | Same file (`*_diff` columns) | Club minus opponent for that stat in that match | Count | How the club went against that opponent on the day |
| Usual (season average) | Same file | Mean of the club's own `*_diff` over all its home-and-away games | Count | The club's normal level, so one match can be judged against it |
| Difference | Same file | This match − season average | Count | Positive = higher than usual (for turnovers, higher is worse) |
| Better / worse than usual | Same file | Distance from the club's own average in units of the club's own game-to-game standard deviation, sign-flipped for turnovers; top 2 each way. Pressure acts excluded (more pressure goes with not having the ball) | Ranked list | The stats that were most unusual for this club in this match, fairly compared across stats with different sizes |
| CSV download | The numbers on screen | Scope and source in the first two lines, then one row per match and stat | — | Take the review into Excel or R |
| Print | The numbers on screen | One summary page, then one A4 page per match, white background | — | Hand-out for a review meeting |

## Wave 5: Saved views (button above every page)

| Item | Where it is kept | Rule | Meaning for the reader |
|---|---|---|---|
| Saved view | This browser's local storage, key `afl_club_insights_views_v1` | Name (up to 60 characters), note (up to 500), and the view link settings: club, page and filters | Reopen exactly the same view later. Not uploaded; other people and other browsers can't see it |
| Note on print | The view opened in this tab | If a saved view is open, its note is printed on the club review | A reminder of why the view was saved, carried onto the hand-out |
| Export | A JSON file you download | All saved views in this browser | Move views to another computer |
| Import | A JSON file you choose | Each view is checked: the link may only use the app's own settings and plain characters; damaged entries are skipped and counted; at most 200 views | A broken or edited file can't add anything unexpected |
| Storage blocked or full | — | The window says so instead of failing | Use "Copy view link" instead |
