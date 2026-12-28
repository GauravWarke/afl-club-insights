# Step 11: data quality report and "data as of" record
# Plain words: after every refresh, check the data before anyone uses it, and write down
# what changed. The run stops (error) if a check that would make the app wrong fails.
#
# Writes:
#   outputs/data_quality.md      - the report, in plain words
#   outputs/data_quality_last.csv - the counts from this run, used to spot changes next time
#   app/data/data_info.csv        - what the app shows as "Data as of"
#
# Checks (FAIL stops the run, WARN is reported only):
#   FAIL  every club has the same number of 2026 home-and-away games
#   FAIL  club-match rows = 2 x unique matches (each match seen from both clubs)
#   FAIL  no duplicate club + round rows
#   FAIL  quarter scores add up to the final score, for every club-match row
#   FAIL  each match's two rows mirror each other (my margin = minus their margin)
#   WARN  missing values in any app file (listed by file and column; missing is never zero)
#   WARN  any app file with no rows
suppressMessages({ library(dplyr) })

status <- data.frame(check = character(), result = character(), detail = character())
add <- function(check, ok, detail, fail = TRUE) {
  status[nrow(status) + 1, ] <<- list(check, if (ok) "PASS" else if (fail) "FAIL" else "WARN", detail)
}

cm <- read.csv("app/data/club_matches_2026.csv")
tm <- read.csv("data/clean/team_match.csv") %>% filter(season == 2026, !(is_final %in% c(TRUE, "True")))

# 1. games per club
g <- table(cm$team)
add("Same number of games for every club", length(unique(g)) == 1,
    sprintf("%d clubs, %s games each", length(g), paste(unique(g), collapse = "/")))

# 2. rows = 2 x matches
add("Club-match rows = 2 x unique matches", nrow(cm) == 2 * n_distinct(cm$match_id),
    sprintf("%d rows, %d unique matches", nrow(cm), n_distinct(cm$match_id)))

# 3. duplicates
dup <- cm %>% count(team, round_number) %>% filter(n > 1)
add("No duplicate club + round rows", nrow(dup) == 0,
    if (nrow(dup)) paste(sprintf("%s round %d", dup$team, dup$round_number), collapse = "; ") else "none")

# 4. quarter scores add up
bad_q <- tm %>% mutate(qsum = q1 + q2 + q3 + q4) %>% filter(abs(qsum - score) > 0)
add("Quarter scores add up to the final score", nrow(bad_q) == 0,
    if (nrow(bad_q)) paste(sprintf("%s round %d: quarters %g, final %g", bad_q$team, bad_q$round_number, bad_q$qsum, bad_q$score), collapse = "; ")
    else sprintf("%d club-match rows checked", nrow(tm)))

# 5. mirrored rows
mir <- cm %>% group_by(match_id) %>% summarise(n = n(), s = sum(margin), .groups = "drop") %>% filter(n != 2 | s != 0)
add("Each match's two rows mirror each other", nrow(mir) == 0,
    if (nrow(mir)) paste(mir$match_id, collapse = ", ") else "all matches")

# 6-7. missing values and empty files
files <- list.files("app/data", pattern = "\\.csv$", full.names = TRUE)
files <- setdiff(files, "app/data/data_info.csv")
miss <- do.call(rbind, lapply(files, function(f) {
  d <- read.csv(f, check.names = FALSE)
  n <- vapply(d, function(x) sum(is.na(x) | (is.character(x) & x == "")), numeric(1))
  data.frame(file = basename(f), rows = nrow(d), column = names(n), missing = n)
}))
m <- miss %>% filter(missing > 0)
add("No missing values in app files", nrow(m) == 0,
    if (nrow(m)) paste(sprintf("%s: %s (%d)", m$file, m$column, m$missing), collapse = "; ") else "none", fail = FALSE)
empty <- unique(miss$file[miss$rows == 0])
add("No empty app files", length(empty) == 0, if (length(empty)) paste(empty, collapse = ", ") else "none", fail = FALSE)

# Counts for change tracking
counts <- miss %>% distinct(file, rows)
counts <- rbind(counts, data.frame(file = c("rounds_max", "unique_matches"),
                                   rows = c(max(cm$round_number), n_distinct(cm$match_id))))
prev_path <- "outputs/data_quality_last.csv"
changes <- if (file.exists(prev_path)) {
  prev <- read.csv(prev_path)
  j <- full_join(prev, counts, by = "file", suffix = c("_before", "_now")) %>%
    filter(is.na(rows_before) | is.na(rows_now) | rows_before != rows_now)
  if (nrow(j)) sprintf("- %s: %s -> %s", j$file, j$rows_before, j$rows_now) else "- No changes since the last run."
} else "- First run: nothing to compare with."

# "Data as of": built from the data itself, not typed by hand
info <- data.frame(competition = "AFL men's", season = 2026,
                   round_min = min(cm$round_number), round_max = max(cm$round_number),
                   clubs = n_distinct(cm$team), unique_matches = n_distinct(cm$match_id),
                   club_match_rows = nrow(cm), checked_on = format(Sys.Date()),
                   checks_passed = sum(status$result == "PASS"), checks_total = nrow(status))
write.csv(info, "app/data/data_info.csv", row.names = FALSE)

report <- c(
  "# Data quality report", "",
  sprintf("Checked on %s. Season %d, rounds %d to %d, %d clubs, %d unique matches (%d club-match rows).",
          info$checked_on, info$season, info$round_min, info$round_max, info$clubs, info$unique_matches, info$club_match_rows), "",
  "FAIL stops the refresh. WARN is reported only. Missing values are never counted as zero.", "",
  "| Check | Result | Detail |", "|---|---|---|",
  sprintf("| %s | %s | %s |", status$check, status$result, gsub("\\|", "/", status$detail)), "",
  "## What changed since the last run", changes, "",
  "## Rows per app file",
  sprintf("- %s: %d rows", counts$file[seq_len(nrow(counts) - 2)], counts$rows[seq_len(nrow(counts) - 2)]))
writeLines(report, "outputs/data_quality.md")
write.csv(counts, prev_path, row.names = FALSE)

print(status)
if (any(status$result == "FAIL")) stop("Data quality check failed: see outputs/data_quality.md")
cat("Data quality: all blocking checks passed.\n")
