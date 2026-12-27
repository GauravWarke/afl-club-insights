# Baseline record for Release A (all clubs)
Captured 28 Dec 2026, before any change to the live site.

## Revisions
| What | Revision | Note |
|---|---|---|
| Live site (`gh-pages`) | `1d0d61e` | `app.json` sha256 starts `d0bad2d709df3fd1` |
| `app.R` inside the live site | same as `cd1ce1c:app/app.R` | sha256 starts `cb5944cae505dc5a` for both, so the live site and the checked code are the same |
| `main` | `26b1515` | adds the copyright notice only; `app/` is unchanged since `cd1ce1c` |
| Branch point for this work | `26b1515` → `dev/all-club` | rollback target for the live site: `gh-pages` at `1d0d61e` |

## Richmond reference numbers (checked by the tests to 1 decimal place)
- Record: 3 wins, 20 losses (home-and-away 2026); 17th on the ladder.
- Differentials (rank of 18): contested possessions −9.7 (18th), inside 50s −9.7 (17th), intercepts −5.7 (18th), turnovers +5.8 (1st most), clearances −1.3 (12th), pressure acts +23.5 (2nd most).
- Losses by 40+: 12 games; average quarter margins −14.9 / −18.2 / −15.4 / −13.8; 3 of 48 quarters won.
- Other games: 11; average quarter margins +1.1 / −6.2 / −7.9 / +0.1.
- League model R² 0.52 (unchanged; same file).
- Match demands table: every Richmond, top-four and gap value matches the original `match_demands_2026.csv`.

## Known difference
- Gap in SD for contested possessions: −0.63 in the old file, −0.64 when rebuilt. Same formula, 0.01 apart; the cause is not traced (likely rounding of an intermediate value). Not shown on the dashboard.
