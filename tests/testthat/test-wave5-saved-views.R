# Wave 5: saved views. Plain words: imported view files are checked (damaged or
# hand-edited entries are skipped, odd links are refused), the window lists the views the
# browser holds, and an opened view's note is printed on the club review.
library(testthat); library(shiny)
app_dir <- normalizePath(file.path(dirname(dirname(getwd())), "app"), mustWork = FALSE)
if (!dir.exists(app_dir)) app_dir <- normalizePath("../../app")
old <- setwd(app_dir); on.exit(setwd(old), add = TRUE)
source("lib/helpers.R")

good <- '{"app":"AFL Club Insights","version":1,"views":[
  {"id":"v1767000000001","name":"Tigers quarters","note":"Look at Q3","query":"club=Richmond&tab=quarters&blowout=40","saved":"2026-12-29"},
  {"id":"v1767000000002","name":"Cats review","note":"","query":"club=Geelong%20Cats&tab=review","saved":"2026-12-29"}]}'

test_that("a good export file is accepted as it is", {
  r <- validate_views(good)
  expect_true(r$ok); expect_length(r$views, 2)
  expect_equal(r$views[[1]]$query, "club=Richmond&tab=quarters&blowout=40")
})

test_that("damaged entries are skipped and odd links are refused", {
  bad <- '{"views":[
    {"id":"v1","name":"ok","query":"club=Carlton"},
    {"id":"v2","name":"script","query":"club=<script>alert(1)</script>"},
    {"id":"v3","name":"unknown key","query":"club=Carlton&redirect=evil.com"},
    {"id":"x9","name":"bad id","query":"club=Carlton"},
    {"id":"v4","name":"","query":"club=Carlton"}]}'
  r <- validate_views(bad)
  expect_length(r$views, 1); expect_equal(r$skipped, 4)
  expect_match(r$msg, "4 skipped")
})

test_that("a file that is not a views file is rejected with a message", {
  expect_false(validate_views("not json at all")$ok)
  expect_false(validate_views('{"something":"else"}')$ok)
})

test_that("long names and notes are cut to the limits", {
  long <- sprintf('{"views":[{"id":"v1","name":"%s","note":"%s","query":"tab=team"}]}', strrep("a", 200), strrep("b", 900))
  v <- validate_views(long)$views[[1]]
  expect_equal(nchar(v$name), VIEW_NAME_MAX); expect_equal(nchar(v$note), VIEW_NOTE_MAX)
})

test_that("the window lists stored views, warns when storage is blocked, and prints the active note", {
  suppressMessages(source("app.R", local = TRUE))
  testServer(server, {
    session$setInputs(club = "Richmond")
    session$setInputs(saved_views = list(views = validate_views(good)$views, storage = "ok", active = "v1767000000001"))
    expect_match(output$views_list$html, "Your views (2)", fixed = TRUE)
    expect_match(output$print_review$html, "Look at Q3", fixed = TRUE)
    session$setInputs(view_name = "   ", view_save = 1)
    expect_match(output$view_save_msg$html, "Give the view a name first")
    session$setInputs(saved_views = list(views = list(), storage = "blocked", active = ""))
    expect_match(output$views_storage$html, "blocking storage")
    expect_match(output$views_list$html, "No saved views yet")
  })
})

test_that("every key the app writes into a view link is allowed, so saved views can reopen", {
  src <- readLines("app.R")
  start <- grep("  view_query <- reactive({", src, fixed = TRUE)
  end <- start + which(src[(start + 1):length(src)] == "  })")[1]
  block <- paste(src[start:end], collapse = " ")
  keys <- setdiff(regmatches(block, gregexpr("[a-z_]+(?= = )", block, perl = TRUE))[[1]], "collapse")
  expect_setequal(keys, VIEW_QUERY_KEYS)
  q <- "club=Collingwood&tab=quarters&compare=Fremantle&stat=margin&blowout=40&rounds=0-24&player=Taj%20Hotton&metric=contested_poss_pfg&min_games=5&seasons=2022-2026&demand_group=Midfielders&demand_club=Top%20four"
  expect_equal(clean_view_query(q), q)
})
