# Wave 3: match review builder. Plain words: every number matches the raw match file for
# hand-picked matches, quarter margins add up, best/worst never use pressure acts, the CSV
# equals the on-screen numbers, and 0 or 5+ picks are handled.
library(testthat); library(shiny)
app_dir <- normalizePath(file.path(dirname(dirname(getwd())), "app"), mustWork = FALSE)
if (!dir.exists(app_dir)) app_dir <- normalizePath("../../app")
old <- setwd(app_dir); on.exit(setwd(old), add = TRUE)
source("lib/helpers.R")
cm <- read.csv("data/club_matches_2026.csv")

test_that("three hand-checked matches match the raw file", {
  for (k in list(c("Richmond", 24), c("Collingwood", 10), c("Geelong Cats", 1))) {
    raw <- cm[cm$team == k[1] & cm$round_number == as.integer(k[2]), ]
    m <- review_one(cm, k[1], raw$match_id)
    expect_equal(c(m$score, m$opp_score, m$margin), c(raw$score, raw$opp_score, raw$margin))
    expect_equal(unname(m$quarters), unname(unlist(raw[, c("q1_margin", "q2_margin", "q3_margin", "q4_margin")])))
    expect_equal(m$table$this_match[m$table$stat == "Inside 50s"], raw$inside50s_diff)
    expect_equal(m$table$season_avg[m$table$stat == "Turnovers"], round(mean(cm$turnovers_diff[cm$team == k[1]]), 1))
  }
})

test_that("quarters add up for every club-match row, and best/worst skip pressure acts", {
  for (i in seq_len(nrow(cm))) {
    m <- review_one(cm, cm$team[i], cm$match_id[i])
    expect_true(m$quarters_ok)
    expect_false("Pressure acts" %in% c(m$best, m$worst))
  }
})

test_that("the CSV holds the same numbers as the review, after the scope lines", {
  ids <- match_choices(cm, "Richmond")[1:3]
  rv <- lapply(ids, function(id) review_one(cm, "Richmond", id))
  lines <- review_csv_lines(rv, "Richmond", "scope")
  expect_match(lines[1], "^# scope")
  d <- read.csv(text = paste(lines[-(1:2)], collapse = "\n"))
  expect_equal(nrow(d), 3 * nrow(review_stats))
  expect_equal(d$this_match_diff, unname(unlist(lapply(rv, function(m) m$table$this_match))))
})

test_that("the page shows a message for no picks and caps at four", {
  suppressMessages(source("app.R", local = TRUE))
  testServer(server, {
    session$setInputs(club = "Richmond")
    session$setInputs(review_matches = character(0))
    expect_match(output$review_summary$html, "Pick at least one match")
    ids <- unname(match_choices(club_matches, "Richmond"))
    session$setInputs(review_matches = ids[1:6])
    expect_equal(length(reviews()), 4)
    expect_match(output$review_summary$html, "4 matches reviewed")
    expect_equal(lengths(regmatches(output$review_cards$html, gregexpr("rt-rev-card", output$review_cards$html))), 4)
    pages <- lengths(regmatches(output$print_matches$html, gregexpr('class="rt-mr-page"', output$print_matches$html)))
    expect_equal(pages, 5)   # one summary page + one page per match (4)
  })
})
