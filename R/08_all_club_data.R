# Step 8: all-club data (R)
# Plain words:
#   Builds the same team tables the app uses for Richmond, but for all 18 clubs,
#   so the dashboard can switch club. Pulls 2026 AFL match data with fitzRoy.
#   One row per team per game, home-and-away only (finals left out, as before).
# Output (app/data and outputs):
#   club_matches_2026.csv  every club's games: score, margin, quarter margins and stat differentials
#   club_profile_2026.csv  every club's season average differential, rank of 18 and spread measure
# Run from the project folder:  Rscript R/08_all_club_data.R

suppressMessages({ library(fitzRoy); library(dplyr); library(tidyr) })

players <- fetch_player_stats(2026, source = "AFL", comp = "AFLM")
results <- fetch_results(2026, source = "AFL", comp = "AFLM")

# ---- 1. Team totals per game, from player rows ----------------------------
stat_map <- c(contested_poss = "contestedPossessions", clearances = "clearances.totalClearances",
              inside50s = "inside50s", tackles = "tackles", pressure_acts = "extendedStats.pressureActs",
              intercepts = "intercepts", turnovers = "turnovers", score_involvements = "scoreInvolvements")
stats <- names(stat_map)

team_game <- players %>%
  filter(grepl("^(Round|Opening Round)", round.name)) %>%          # home-and-away only
  transmute(match_id = providerId, round_number = round.roundNumber, team = team.name,
            !!!setNames(lapply(stat_map, as.name), stats)) %>%
  group_by(match_id, round_number, team) %>%
  summarise(across(all_of(stats), ~ sum(.x, na.rm = TRUE)), .groups = "drop")

# Join each team to its opponent in the same game, then take team minus opponent
opp <- team_game %>% rename(opponent = team) %>% rename_with(~ paste0(.x, "_opp"), all_of(stats))
diffs <- team_game %>% inner_join(opp, by = c("match_id", "round_number"), relationship = "many-to-many") %>%
  filter(team != opponent)
for (s in stats) diffs[[paste0(s, "_diff")]] <- diffs[[s]] - diffs[[paste0(s, "_opp")]]

# ---- 2. Scores and quarter margins, from results ---------------------------
# periodScore holds each quarter's own score (not running totals).
q_score <- function(ps) {
  sapply(1:4, function(q) { x <- ps[ps$periodNumber == q, ]; if (nrow(x)) x$score.totalScore[1] else NA })
}
res <- results %>% filter(match.matchId %in% team_game$match_id)
id_col <- "match.matchId"
sides <- bind_rows(lapply(seq_len(nrow(res)), function(i) {
  r <- res[i, ]
  hq <- q_score(r$homeTeamScore.periodScore[[1]]); aq <- q_score(r$awayTeamScore.periodScore[[1]])
  h <- r$homeTeamScore.matchScore.totalScore; a <- r$awayTeamScore.matchScore.totalScore
  data.frame(match_id = r[[id_col]],
             team = c(r$match.homeTeam.name, r$match.awayTeam.name),
             score = c(h, a), opp_score = c(a, h),
             q1_margin = c(hq[1] - aq[1], aq[1] - hq[1]), q2_margin = c(hq[2] - aq[2], aq[2] - hq[2]),
             q3_margin = c(hq[3] - aq[3], aq[3] - hq[3]), q4_margin = c(hq[4] - aq[4], aq[4] - hq[4]))
}))

club_matches <- diffs %>%
  inner_join(sides, by = c("match_id", "team")) %>%
  mutate(margin = score - opp_score) %>%
  select(match_id, team, round_number, opponent, score, opp_score, margin,
         q1_margin, q2_margin, q3_margin, q4_margin, all_of(paste0(stats, "_diff"))) %>%
  arrange(team, round_number)

# ---- 3. Season profile for every club -------------------------------------
# rank_of_18: 1 = highest average differential (so for turnovers 1 = most turnovers).
#   Ties share the average rank, as in R's rank() default.
# gap_in_sd_team_game: average differential / SD of all team-game differentials
#   (the existing measure; not the SD between club averages).
diff_cols <- paste0(stats, "_diff")
team_game_sd <- sapply(diff_cols, function(d) sd(club_matches[[d]]))
club_profile <- club_matches %>%
  group_by(team) %>% summarise(across(all_of(diff_cols), mean), games = n(), .groups = "drop") %>%
  pivot_longer(all_of(diff_cols), names_to = "stat", values_to = "avg_diff") %>%
  group_by(stat) %>% mutate(rank_of_18 = rank(-avg_diff)) %>% ungroup() %>%
  mutate(gap_in_sd_team_game = round(avg_diff / team_game_sd[stat], 2),
         stat = sub("_diff$", "", stat), avg_diff = round(avg_diff, 1)) %>%
  arrange(team, stat)

# ---- 4. Checks and save ------------------------------------------------------
stopifnot(n_distinct(club_matches$team) == 18,
          nrow(club_matches) == 2 * n_distinct(club_matches$match_id),
          all(with(club_matches, q1_margin + q2_margin + q3_margin + q4_margin == margin)))
for (dir in c("outputs", "app/data")) {
  write.csv(club_matches, file.path(dir, "club_matches_2026.csv"), row.names = FALSE)
  write.csv(club_profile, file.path(dir, "club_profile_2026.csv"), row.names = FALSE)
}
cat("Games:", n_distinct(club_matches$match_id), " Team-games:", nrow(club_matches), "\n")
