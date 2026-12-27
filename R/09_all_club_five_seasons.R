# Step 9: five seasons (2022-2026) for every club, home-and-away only
# Plain words: the same counts as step 4 (wins, losses, draws, average score for
# and against, percentage), but for all 18 clubs, plus each club's ladder place.
#   Percentage   = points for / points against x 100
#   Ladder place = sorted by premiership points (4 a win, 2 a draw), then percentage
# Data source: official AFL website via fitzRoy::fetch_results(source = "AFL").
library(fitzRoy)
library(dplyr)
library(tidyr)

one_season <- function(year) {
  r <- fetch_results(season = year, source = "AFL") %>%
    filter(grepl("^(Round|Opening Round)", round.name))            # drop finals
  home <- r %>% transmute(season = year, club = match.homeTeam.name,
                          pts_for = homeTeamScore.matchScore.totalScore,
                          pts_against = awayTeamScore.matchScore.totalScore)
  away <- r %>% transmute(season = year, club = match.awayTeam.name,
                          pts_for = awayTeamScore.matchScore.totalScore,
                          pts_against = homeTeamScore.matchScore.totalScore)
  bind_rows(home, away)                                             # one row per club per match
}

games <- bind_rows(lapply(2022:2026, one_season))

five <- games %>%
  group_by(club, season) %>%
  summarise(games = n(), wins = sum(pts_for > pts_against), losses = sum(pts_for < pts_against),
            draws = sum(pts_for == pts_against),
            avg_for = round(mean(pts_for), 1), avg_against = round(mean(pts_against), 1),
            percentage = round(100 * sum(pts_for) / sum(pts_against), 1), .groups = "drop") %>%
  mutate(prem_points = 4 * wins + 2 * draws) %>%
  group_by(season) %>%
  arrange(desc(prem_points), desc(percentage), .by_group = TRUE) %>%
  mutate(ladder = row_number()) %>%
  ungroup() %>%
  arrange(club, season)

stopifnot(n_distinct(five$club) == 18, all(table(five$season) == 18))
write.csv(five, "outputs/club_five_seasons.csv", row.names = FALSE)
file.copy("outputs/club_five_seasons.csv", "app/data/club_five_seasons.csv", overwrite = TRUE)
print(filter(five, club == "Richmond"))
