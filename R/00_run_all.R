# Step 0: run the whole pipeline in order, with timings and a quality check at the end
# Plain words: one command refreshes everything. It stops at the first step that fails,
# so the app never gets half-updated data.
#
# Use (from the project folder):
#   Rscript R/00_run_all.R            # full refresh, including the download
#   Rscript R/00_run_all.R --no-download   # reuse data already downloaded (faster, offline)
#
# Writes outputs/run_log.csv: one row per step with its time and result.
args <- commandArgs(trailingOnly = TRUE)
skip_download <- "--no-download" %in% args

steps <- data.frame(
  step = c("01 download", "02 clean and audit", "03 team analysis", "04 Richmond five seasons",
           "05 young player tracker", "06 match demands", "07 team comparisons", "08 all-club data",
           "09 all-club five seasons", "05 copy tables to app", "10 club colours", "11 data quality"),
  cmd = c("Rscript", "python3", "Rscript", "Rscript", "python3", "Rscript", "Rscript", "Rscript",
          "Rscript", "Rscript", "Rscript", "Rscript"),
  script = c("R/01_export_richmond_simple.R", "python/02_clean_and_audit.py", "R/03_team_analysis.R",
             "R/04_five_season_summary.R", "python/05_young_player_tracker.py", "R/06_match_demands.R",
             "R/07_team_comparisons.R", "R/08_all_club_data.R", "R/09_all_club_five_seasons.R",
             "R/05_prepare_app_data.R", "R/10_club_jersey_colours.R", "R/11_data_quality.R"),
  needs_network = c(TRUE, FALSE, FALSE, TRUE, FALSE, FALSE, FALSE, FALSE, TRUE, FALSE, FALSE, FALSE))

if (skip_download) {
  # Without a download, start from the clean tables that already exist.
  stopifnot("No clean data: run once without --no-download" = file.exists("data/clean/team_match.csv"))
  steps <- steps[!steps$needs_network & steps$script != "python/02_clean_and_audit.py", ]
}

dir.create("outputs", showWarnings = FALSE)
log <- data.frame(step = character(), seconds = numeric(), result = character())
for (i in seq_len(nrow(steps))) {
  s <- steps[i, ]
  cat(sprintf("\n== %s (%s) ==\n", s$step, s$script))
  t0 <- Sys.time()
  code <- system2(s$cmd, s$script)
  secs <- round(as.numeric(difftime(Sys.time(), t0, units = "secs")), 1)
  log[nrow(log) + 1, ] <- list(s$step, secs, if (code == 0) "OK" else "FAILED")
  write.csv(log, "outputs/run_log.csv", row.names = FALSE)
  if (code != 0) stop(sprintf("Stopped: step '%s' failed. Nothing after it was run.", s$step))
}
cat(sprintf("\nAll %d steps finished in %.0f seconds. Report: outputs/data_quality.md\n", nrow(log), sum(log$seconds)))
