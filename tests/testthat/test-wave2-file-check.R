# Wave 2: check a file you bring. Plain words: each made-up sample gives the expected
# answer, renamed columns are matched, blanks are missing (never zero), wrong quarter
# totals and unpaired matches are listed, and the page never sends the file anywhere.
library(testthat); library(shiny)
app_dir <- normalizePath(file.path(dirname(dirname(getwd())), "app"), mustWork = FALSE)
if (!dir.exists(app_dir)) app_dir <- normalizePath("../../app")
old <- setwd(app_dir); on.exit(setwd(old), add = TRUE)
source("lib/helpers.R")
al <- read.csv("data/column_aliases.csv", stringsAsFactors = FALSE)
nd <- read.csv("data/page_needs.csv", stringsAsFactors = FALSE)
rd <- function(f) read.csv(file.path("data/samples", f), check.names = FALSE, colClasses = "character", na.strings = c("", "NA"))
verdict <- function(r) setNames(r$pages$supported, r$pages$page)

test_that("full match sample supports Team, Quarters and Five seasons only", {
  r <- file_report(rd("sample_matches_full.csv"), al, nd)
  expect_equal(unname(verdict(r)[c("02 Team", "03 Quarters", "04 Players", "05 Five seasons", "06 Benchmarks")]),
               c("Yes", "Yes", "No", "Yes", "No"))
  expect_equal(nrow(r$quarters), 0); expect_equal(nrow(r$unpaired), 0)
})

test_that("wrong quarter totals are listed row by row and downgrade the Quarters page", {
  r <- file_report(rd("sample_matches_bad_quarters.csv"), al, nd)
  expect_equal(r$quarters$row, c(4, 11))
  expect_equal(verdict(r)[["03 Quarters"]], "Partly")
})

test_that("renamed columns are matched and blanks are missing, not zero", {
  d <- rd("sample_players_renamed.csv")
  m <- map_columns(names(d), al)
  expect_equal(unname(m[c("player_name", "team", "round_number", "tog_pct", "contested_poss", "pressure_acts", "disposals")]),
               c("Player", "Club", "Rnd", "TOG", "CP", "Pressure", "Disp"))
  r <- file_report(d, al, nd)
  pa <- r$status[r$status$field == "pressure_acts", ]
  expect_equal(pa$status, "Partly supplied"); expect_match(pa$detail, "2 of 18 cells blank")
  expect_equal(verdict(r)[["04 Players"]], "Partly")
})

test_that("text in a number column is unusable, and a one-sided match is flagged", {
  d <- rd("sample_matches_full.csv"); d$tackles[3] <- "n/a"; d <- d[-2, ]
  r <- file_report(d, al, nd)
  expect_equal(r$status$status[r$status$field == "tackles"], "Unusable")
  expect_equal(verdict(r)[["02 Team"]], "No")
  expect_gte(nrow(r$unpaired), 1)
})

test_that("the file page reads only from the browser and has no network or file-writing code", {
  src <- readLines("app.R")
  block <- src[grep("# ---- 08 Check a file ----", src)[1]:grep("# ---- 09 Match review ----", src, fixed = TRUE)[1]]
  expect_false(any(grepl("url\\(|download\\.file|httr|curl|write\\.csv|writeLines|saveRDS|POST", block)))
})

test_that("the page renders a report for each sample and a clear message for a bad file", {
  suppressMessages(source("app.R", local = TRUE))
  testServer(server, {
    for (f in c("sample_matches_full.csv", "sample_matches_bad_quarters.csv", "sample_players_renamed.csv")) {
      session$setInputs(sample_file = f)
      expect_match(output$file_summary$html, "your file can", ignore.case = TRUE)
      expect_equal(lengths(regmatches(output$file_pages$html, gregexpr("rt-file-tile ", output$file_pages$html))), 5)
      expect_match(output$file_columns$html, 'scope="col"', fixed = TRUE)
    }
    session$setInputs(sample_file = "sample_matches_bad_quarters.csv")
    expect_match(output$file_problems$html, "Row 4")
    expect_match(output$file_summary$html, "after a fix")
    session$setInputs(sample_file = "sample_matches_full.csv")
    expect_match(output$file_problems$html, "Nothing to fix")
    for (f in character(0)) {
    }
    session$setInputs(sample_file = "")
    tmp <- tempfile(fileext = ".csv"); writeLines("only_a_header", tmp)
    session$setInputs(own_file = data.frame(name = "empty.csv", size = 14, type = "text/csv", datapath = tmp))
    expect_match(output$file_summary$html, "no data rows")
  })
})
