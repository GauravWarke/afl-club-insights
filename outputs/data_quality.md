# Data quality report

Checked on 2026-12-29. Season 2026, rounds 0 to 24, 18 clubs, 207 unique matches (414 club-match rows).

FAIL stops the refresh. WARN is reported only. Missing values are never counted as zero.

| Check | Result | Detail |
|---|---|---|
| Same number of games for every club | PASS | 18 clubs, 23 games each |
| Club-match rows = 2 x unique matches | PASS | 414 rows, 207 unique matches |
| No duplicate club + round rows | PASS | none |
| Quarter scores add up to the final score | PASS | 414 club-match rows checked |
| Each match's two rows mirror each other | PASS | all matches |
| No missing values in app files | PASS | none |
| No empty app files | PASS | none |

## What changed since the last run
- No changes since the last run.

## Rows per app file
- club_colours.csv: 18 rows
- club_five_seasons.csv: 90 rows
- club_matches_2026.csv: 414 rows
- club_profile_2026.csv: 144 rows
- match_demands_2026.csv: 16 rows
- match_demands_by_team_2026.csv: 288 rows
- quarters_by_team_2026.csv: 72 rows
- richmond_five_seasons.csv: 5 rows
- richmond_matches_2026.csv: 23 rows
- team_league_link.csv: 8 rows
- team_margin_model.csv: 5 rows
- team_matches_2026.csv: 414 rows
- team_richmond_profile.csv: 8 rows
- team_richmond_quarters.csv: 8 rows
- young_tracker_2026.csv: 194 rows
- young_tracker_by_game_2026.csv: 2813 rows
