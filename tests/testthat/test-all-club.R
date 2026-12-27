# Tests for the all-club dashboard (Release A)
# Run from the project folder:  Rscript -e 'testthat::test_dir("tests/testthat")'
# Plain words: checks every club loads, every pair of clubs compares fairly,
# Richmond's numbers match the saved baseline, and nothing is left over after switching.

library(testthat); library(shiny)
app_dir <- normalizePath(file.path(dirname(dirname(getwd())), "app"), mustWork = FALSE)
if (!dir.exists(app_dir)) app_dir <- normalizePath("../../app")
old <- setwd(app_dir); on.exit(setwd(old), add = TRUE)
source("lib/helpers.R")
cm <- read.csv("data/club_matches_2026.csv"); cp <- read.csv("data/club_profile_2026.csv")
colours <- read.csv("data/club_colours.csv")
clubs <- sort(unique(cm$team))

test_that("data covers 18 clubs, one row per club per game, quarters add up", {
  expect_equal(length(clubs), 18)
  expect_equal(nrow(cm), 2 * length(unique(cm$match_id)))
  expect_true(all(cm$q1_margin + cm$q2_margin + cm$q3_margin + cm$q4_margin == cm$margin))
  expect_setequal(colours$team, clubs)
})

test_that("each game's two rows mirror each other", {
  m <- merge(cm, cm, by = "match_id", suffixes = c("", ".o"))
  m <- m[m$team != m$team.o, ]
  expect_equal(m$margin, -m$margin.o)
  expect_equal(m$inside50s_diff, -m$inside50s_diff.o)
  expect_equal(m$opponent, m$team.o)
})

test_that("Richmond matches the Release A baseline (1 decimal place)", {
  r <- cp[cp$team == "Richmond", ]; v <- setNames(r$avg_diff, r$stat); rk <- setNames(r$rank_of_18, r$stat)
  expect_equal(unname(v[c("contested_poss", "turnovers", "inside50s", "intercepts", "pressure_acts", "clearances")]),
               c(-9.7, 5.8, -9.7, -5.7, 23.5, -1.3))
  expect_equal(unname(rk[c("contested_poss", "turnovers", "inside50s", "pressure_acts", "clearances")]), c(18, 1, 17, 2, 12))
  rm <- cm[cm$team == "Richmond", ]
  expect_equal(c(sum(rm$margin > 0), sum(rm$margin < 0)), c(3, 20))
  heavy <- rm[rm$margin <= -40, ]; other <- rm[rm$margin > -40, ]
  expect_equal(nrow(heavy), 12)
  expect_equal(unname(round(colMeans(heavy[, c("q1_margin","q2_margin","q3_margin","q4_margin")]), 1)), c(-14.9, -18.2, -15.4, -13.8))
  expect_equal(unname(round(colMeans(other[, c("q1_margin","q2_margin","q3_margin","q4_margin")]), 1)), c(1.1, -6.2, -7.9, 0.1))
  expect_equal(sum(as.matrix(heavy[, 8:11]) > 0), 3)
})

test_that("ranks: 1 = highest, ties share a rank, ranks sum to 171 per stat", {
  for (s in unique(cp$stat)) {
    x <- cp[cp$stat == s, ]
    expect_equal(sum(x$rank_of_18), sum(1:18))
    # ranks come from unrounded averages, so check order against the rounded values loosely
    o <- x[order(x$rank_of_18), ]
    expect_true(all(diff(o$avg_diff) <= 0))
  }
})

test_that("all 306 ordered pairs are symmetric; head-to-head mirrors", {
  stats <- c("margin", "contested_poss_diff", "inside50s_diff", "turnovers_diff", "q2_margin")
  n <- 0
  for (a in clubs) for (b in clubs) if (a != b) {
    n <- n + 1
    for (s in stats) expect_equal(pair_gap(cm, a, b, s), -pair_gap(cm, b, a, s))
    h1 <- head_to_head(cm, a, b); h2 <- head_to_head(cm, b, a)
    expect_equal(nrow(h1), nrow(h2))
    if (nrow(h1)) expect_equal(sort(h1$margin), sort(-h2$margin))
  }
  expect_equal(n, 306)
})

test_that("colours: every club accent and comparison colour readable, comparison differs from primary", {
  for (a in clubs) {
    expect_gte(contrast(club_accent(colours, a), club_surface(colours, a)), 3)
    for (b in setdiff(clubs, a)) {
      cc <- comparison_colour(colours, a, b)
      expect_gte(contrast(cc, club_surface(colours, a)), 3)
      expect_gte(colour_gap(cc, club_accent(colours, a)), 0.45)
    }
  }
})

test_that("app: all 18 clubs load, no self-comparison, no stale text", {
  app <- shinyAppDir(".")
  testServer(app, {
    session$setInputs(blowout = 40, rounds = c(0, 24), match_stat = "margin", demand_group = "Midfielders",
                      player = "Taj Hotton", metric = "disposals_pfg", min_games = 5, seasons = c(2022, 2026))
    prev <- NULL
    for (a in clubs) {
      session$setInputs(club = a, compare_club = a, demand_club = "Top four")
      expect_equal(club(), a)
      expect_false(comp() == a)                         # self-comparison blocked
      expect_equal(output$brand, colours$short[colours$team == a])
      expect_match(output$club_css$html, club_accent(colours, a), fixed = TRUE)
      hdr <- paste(output$overview_header$html, output$team_header$html)
      expect_match(hdr, a, fixed = TRUE)
      if (!is.null(prev) && !grepl(prev, a, fixed = TRUE) && !grepl(a, prev, fixed = TRUE)) expect_false(grepl(prev, hdr, fixed = TRUE))
      expect_match(output$demand_title, paste(a, "vs Top four"), fixed = TRUE)
      expect_null(output$players_notice$html)            # Release B: players built for every club, no banner
      if (a %in% c("Richmond", "Collingwood", "Sydney Swans")) {   # every chart draws without error
        for (o in c("match_compare_plot", "quarter_plot", "margin_plot", "quarter_compare_plot", "demand_plot"))
          expect_type(output[[o]], "list")
        expect_type(output$h2h_table, "list"); expect_type(output$demand_table, "list")
      }
      prev <- a
    }
  })
})
