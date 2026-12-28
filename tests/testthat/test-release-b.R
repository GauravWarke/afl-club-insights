# Tests for Release B: Players and Five seasons for every club, printable review, tab numbers
# Plain words: every club has five seasons and its own young players, Richmond's numbers
# are unchanged from before, ladders are complete, and each club's pages render.

library(testthat); library(shiny)
app_dir <- normalizePath(file.path(dirname(dirname(getwd())), "app"), mustWork = FALSE)
if (!dir.exists(app_dir)) app_dir <- normalizePath("../../app")
old <- setwd(app_dir); on.exit(setwd(old), add = TRUE)
five  <- read.csv("data/club_five_seasons.csv")
young <- read.csv("data/young_tracker_2026.csv")
games <- read.csv("data/young_tracker_by_game_2026.csv")
clubs <- sort(unique(read.csv("data/club_matches_2026.csv")$team))

test_that("five seasons: 18 clubs x 5 seasons, ladder 1-18 each season, counts add up", {
  expect_setequal(unique(five$club), clubs)
  expect_equal(nrow(five), 18 * 5)
  for (s in unique(five$season)) expect_setequal(five$ladder[five$season == s], 1:18)
  expect_true(all(five$wins + five$losses + five$draws == five$games))
  # every win is someone's loss
  for (s in unique(five$season)) expect_equal(sum(five$wins[five$season == s]), sum(five$losses[five$season == s]))
})

test_that("Richmond five seasons match the original Richmond-only file", {
  ric <- five[five$club == "Richmond", ]; ric <- ric[order(ric$season), ]
  expect_equal(ric$wins, c(13, 10, 2, 5, 3)); expect_equal(ric$losses, c(8, 12, 21, 18, 20))
  expect_equal(ric$percentage, c(121.6, 93.6, 63.7, 66.0, 62.5), tolerance = 0.051)
})

test_that("young players: every club present, league-wide percentiles, Richmond unchanged", {
  expect_setequal(unique(young$team), clubs)
  expect_equal(nrow(young), 194)
  expect_true(all(young$games >= 5))
  expect_true(all(young$disposals_pctile >= 0 & young$disposals_pctile <= 100))
  ric <- young[young$team == "Richmond", ]
  expect_equal(nrow(ric), 16)
  expect_equal(ric$contested_poss_pctile[ric$player_name == "Taj Hotton"], 93)
  # each player's game rows belong to his club and count matches his games
  n <- table(paste(games$team, games$player_id))
  expect_equal(as.integer(n[paste(young$team, young$player_id)]), as.integer(young$games))
})

test_that("tabs are numbered 01-08 with no gaps", {
  src <- readLines("app.R")
  nums <- sort(as.integer(sub('.*nav_panel\\("(\\d+) .*', "\\1", grep('nav_panel\\("\\d+ ', src, value = TRUE))))
  expect_equal(nums, 1:8)
})

test_that("every club renders Players, Five seasons and the print review without stale data", {
  suppressMessages(source("app.R", local = TRUE))
  testServer(server, {
    for (cl in clubs) {
      session$setInputs(club = cl, seasons = c(2022, 2026), min_games = 5, metric = "disposals_pfg")
      session$setInputs(player = young_c()$player_name[1])
      expect_true(all(young_c()$team == cl))
      expect_equal(nrow(five_c()), 5)
      expect_true(grepl(cl, output$print_review$html, fixed = TRUE))
      expect_true(grepl(cl, output$five_table$html, fixed = TRUE))
      expect_no_error(output$scatter_plot); expect_no_error(output$trend_plot); expect_no_error(output$player_card)
    }
  })
})
