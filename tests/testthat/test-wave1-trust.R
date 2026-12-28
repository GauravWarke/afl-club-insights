# Wave 1 Free Showcase: trust wording, data scope, accessible alternatives,
# small-text contrast and share-link handling. No deployment is performed here.

library(testthat)
library(shiny)
app_dir <- normalizePath(file.path(dirname(dirname(getwd())), "app"), mustWork = FALSE)
if (!dir.exists(app_dir)) app_dir <- normalizePath("../../app")
old <- setwd(app_dir); on.exit(setwd(old), add = TRUE)
source("lib/helpers.R")
cm <- read.csv("data/club_matches_2026.csv")
colours <- read.csv("data/club_colours.csv")
clubs <- sort(unique(cm$team))
src <- readLines("app.R")
helper_src <- readLines("lib/helpers.R")

test_that("snapshot facts are labelled without inventing match dates", {
  expect_equal(nrow(cm), 414)
  expect_equal(length(unique(cm$match_id)), 207)
  expect_true(all(table(cm$match_id) == 2))
  expect_equal(length(clubs), 18)
  expect_true(all(table(cm$team) == 23))
  expect_equal(as.integer(max(table(cm$team))), 23)
  expect_equal(nrow(read.csv("data/young_tracker_2026.csv")), 194)
  expect_false(any(grepl("date", names(cm), ignore.case = TRUE)))
  expect_true(any(grepl("exact match dates are not supplied", src, fixed = TRUE)))
  expect_true(any(grepl("scope_bar()", src, fixed = TRUE)))
  expect_true(any(grepl("Data scope and correction log", src, fixed = TRUE)))
})

test_that("trust wording removes the old inside-50 headline and paired-row claim", {
  expect_false(any(grepl("strongest single link", src, fixed = TRUE)))
  expect_true(any(grepl("unique matches × two club perspectives", src, fixed = TRUE)))
  expect_true(any(grepl("mirrored rows are not independent", src, ignore.case = TRUE)))
  expect_true(any(grepl("score involvements ranked higher", src, fixed = TRUE)))
  expect_true(any(grepl("Association, not cause", src, fixed = TRUE)))
})

test_that("all eight plots have alt text and all three overview cards are buttons", {
  expect_equal(length(grep("<- renderPlot\\(", src)), 8)
  expect_equal(length(grep("alt = [a-z_]+, bg =", src)), 8)
  expect_true(all(c("match_alt", "quarter_alt", "margin_alt", "quarter_compare_alt",
                    "scatter_alt", "trend_alt", "five_alt", "demand_alt") %in%
                    sub(".*alt = ([a-z_]+), bg =.*", "\\1", grep("alt = [a-z_]+, bg =", src, value = TRUE))))
  expect_true(any(grepl('nav_card("open_team"', src, fixed = TRUE)))
  expect_true(any(grepl('nav_card("open_quarters"', src, fixed = TRUE)))
  expect_true(any(grepl('nav_card("open_players"', src, fixed = TRUE)))
  expect_true(any(grepl("actionButton(id", helper_src, fixed = TRUE)))
  expect_false(any(grepl('div(class = "rt-card", span(class = "tag", "02 TEAM"', src, fixed = TRUE)))
})

test_that("share helpers round-trip filters and reject invalid values", {
  q <- share_query(list(club = "Collingwood", tab = "players", player = "Massimo D'Ambrosio",
                        rounds = "0-24", compare = "Richmond"))
  parsed <- parseQueryString(paste0("?", q))
  expect_equal(parsed$club, "Collingwood")
  expect_equal(parsed$tab, "players")
  expect_equal(parsed$player, "Massimo D'Ambrosio")
  expect_equal(parsed$rounds, "0-24")
  expect_equal(parsed$compare, "Richmond")
  expect_false(grepl("player", share_query(list(club = "Collingwood", player = NA)), fixed = TRUE))
  expect_equal(shared_value("Not a club", clubs, "Richmond"), "Richmond")
  expect_equal(shared_value("Collingwood", clubs, "Richmond"), "Collingwood")
  expect_equal(shared_number("99", 5, 20, 5), 5)
  expect_equal(shared_number("12", 5, 20, 5), 12)
  expect_equal(shared_range("2-8", 0, 24, c(0, 24)), c(2, 8))
  expect_equal(shared_range("8-2", 0, 24, c(0, 24)), c(0, 24))
  expect_equal(shared_range("bad", 0, 24, c(0, 24)), c(0, 24))
})

test_that("accessible table has a caption, column headers and values", {
  tab <- as.character(accessible_table(data.frame(Club = "Collingwood", Value = 12.3), "Example caption"))
  expect_match(tab, "<table")
  expect_match(tab, "<caption")
  expect_match(tab, "Example caption", fixed = TRUE)
  expect_match(tab, 'scope="col"', fixed = TRUE)
  expect_match(tab, "Collingwood", fixed = TRUE)
  expect_match(tab, "12.3", fixed = TRUE)
  expect_match(as.character(accessible_table(data.frame(), "Empty")), "No rows", fixed = TRUE)
})

test_that("all club text accents meet the 4.5:1 target on their surfaces", {
  for (cl in clubs) {
    surface <- club_surface(colours, cl)
    backgrounds <- c(surface, colours$bg[colours$team == cl], colours$line[colours$team == cl])
    accent <- club_accent(colours, cl)
    for (bg in backgrounds) {
      expect_gte(contrast(text_accent(accent, backgrounds), bg), 4.5)
      expect_gte(contrast(text_accent(bad_colour(accent), backgrounds), bg), 4.5)
    }
    for (other in setdiff(clubs, cl)) {
      cmp <- text_accent(comparison_colour(colours, cl, other), backgrounds)
      for (bg in backgrounds) expect_gte(contrast(cmp, bg), 4.5)
    }
  }
})

test_that("all eight chart table routes and reactive alt texts render for a non-Richmond club", {
  app <- shinyAppDir(".")
  testServer(app, {
    session$setInputs(club = "Collingwood", compare_club = "Richmond", demand_club = "Top four",
                      demand_group = "Midfielders", match_stat = "inside50s_diff", blowout = 40,
                      rounds = c(0, 24), metric = "disposals_pfg", min_games = 5,
                      seasons = c(2022, 2026))
    session$setInputs(player = young_c()$player_name[1])
    for (o in c("match_compare_data", "quarter_data", "margin_data", "quarter_compare_data",
                "scatter_data", "trend_data", "five_data", "demand_data")) {
      html <- output[[o]]$html
      expect_true(is.character(html), info = o)
      expect_match(html, "<table", fixed = TRUE, info = o)
      expect_match(html, "<caption", fixed = TRUE, info = o)
      expect_match(html, 'scope="col"', fixed = TRUE, info = o)
    }
    for (a in c("match_alt", "quarter_alt", "margin_alt", "quarter_compare_alt",
                "scatter_alt", "trend_alt", "five_alt", "demand_alt")) {
      txt <- get(a)()
      expect_true(nzchar(txt), info = a)
      expect_match(txt, "A data table follows", fixed = TRUE, info = a)
    }
    expect_match(match_alt(), "Collingwood", fixed = TRUE)
    expect_match(match_alt(), "Richmond", fixed = TRUE)
    expect_match(demand_alt(), "Midfielders", ignore.case = TRUE)
    expect_match(match_alt(), "rounds 0 to 24", fixed = TRUE)
    expect_match(quarter_compare_alt(), "23 games", fixed = TRUE)
  })
})

test_that("standalone tables have captions first and scoped column headers", {
  app <- shinyAppDir(".")
  testServer(app, {
    session$setInputs(club = "Collingwood", compare_club = "Richmond", demand_club = "Top four",
                      demand_group = "Midfielders", match_stat = "inside50s_diff", blowout = 40,
                      rounds = c(0, 24), metric = "disposals_pfg", min_games = 5,
                      seasons = c(2022, 2026))
    session$setInputs(player = young_c()$player_name[1])
    expected_headers <- c(h2h_table = 4, five_table = 4, demand_table = 6)
    for (o in names(expected_headers)) {
      html <- output[[o]]$html
      expect_true(is.character(html), info = o)
      expect_match(html, "<table[^>]*>\\s*<caption", info = o)
      expect_equal(lengths(regmatches(html, gregexpr('scope="col"', html, fixed = TRUE))), expected_headers[[o]], info = o)
    }
    printed <- output$print_review$html
    expect_match(printed, "Data as of:", fixed = TRUE)
    expect_match(printed, "207 unique matches (414 club-match rows)", fixed = TRUE)
    expect_match(printed, "rounds 0–24", fixed = TRUE)
    expect_match(printed, "07 Straight talk", fixed = TRUE)
    expect_gte(lengths(regmatches(printed, gregexpr('scope="col"', printed, fixed = TRUE))), 15)
  })
})

test_that("an empty player selection is safe and computed labels stay current", {
  app <- shinyAppDir(".")
  testServer(app, {
    session$setInputs(club = "Collingwood", compare_club = "Richmond", demand_club = "Top four",
                      demand_group = "Midfielders", match_stat = "inside50s_diff", blowout = 40,
                      rounds = c(0, 24), metric = "disposals_pfg", min_games = 5,
                      seasons = c(2022, 2026))
    session$setInputs(player = character(0))
    expect_equal(nrow(trend_data()), 0)
    expect_match(trend_alt(), "A data table follows", fixed = TRUE)
    session$setInputs(player = young_c()$player_name[1])
    expect_match(trend_alt(), "A data table follows", fixed = TRUE)
  })
})

test_that("Wave 4: data quality record exists, passed, and matches the data", {
  info <- read.csv("data/data_info.csv")
  cm <- read.csv("data/club_matches_2026.csv")
  expect_equal(info$checks_passed, info$checks_total)
  expect_equal(info$unique_matches, length(unique(cm$match_id)))
  expect_equal(info$club_match_rows, nrow(cm))
  expect_equal(c(info$round_min, info$round_max), range(cm$round_number))
  expect_true(any(grepl("data_info.csv", src, fixed = TRUE)))
})
