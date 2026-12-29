# Helper functions for the all-club dashboard.
# Plain words: colour rules (so every club is readable on the dark page) and the
# small calculations the pages and the tests share.

BG_DARK <- "#0E0E0E"; CARD_DARK <- "#1A1A1A"

# ---- Colour rules -------------------------------------------------------------
hex_rgb <- function(h) grDevices::col2rgb(h)[, 1] / 255

# WCAG relative luminance and contrast ratio (1 = none, 21 = black on white)
luminance <- function(h) {
  c <- hex_rgb(h); c <- ifelse(c <= 0.03928, c / 12.92, ((c + 0.055) / 1.055)^2.4)
  sum(c * c(0.2126, 0.7152, 0.0722))
}
contrast <- function(a, b) { la <- luminance(a); lb <- luminance(b); (max(la, lb) + .05) / (min(la, lb) + .05) }

# How different two colours look (simple distance in RGB, 0 to about 1.7)
colour_gap <- function(a, b) sqrt(sum((hex_rgb(a) - hex_rgb(b))^2))

# Text colour to put on top of an accent fill (dark or white, whichever reads better)
text_on <- function(fill) if (contrast(fill, BG_DARK) >= contrast(fill, "#FFFFFF")) BG_DARK else "#FFFFFF"

# Text variant of a club colour. Graphics need 3:1; small text targets 4.5:1.
mix_colour <- function(a, b, t) {
  ca <- hex_rgb(a); cb <- hex_rgb(b)
  mixed <- as.numeric(ca + (cb - ca) * t)
  grDevices::rgb(mixed[1], mixed[2], mixed[3], maxColorValue = 1)
}
text_accent <- function(accent, surface, target = 4.5) {
  surfaces <- unique(as.character(surface))
  passes <- function(candidate) {
    all(vapply(surfaces, function(s) contrast(candidate, s) >= target, logical(1)))
  }
  if (passes(accent)) return(accent)
  end <- if (mean(vapply(surfaces, luminance, numeric(1))) > 0.5) "#000000" else "#FFFFFF"
  for (t in seq(0.1, 1, by = 0.1)) {
    candidate <- mix_colour(accent, end, t)
    if (passes(candidate)) return(candidate)
  }
  end
}

# A club's accent, a jersey colour bright enough to see on the dark cards (contrast 3 or more)
club_surface <- function(colours, club) {
  s <- colours$surface[colours$team == club]; if (length(s) && !is.na(s)) s else CARD_DARK
}
club_accent <- function(colours, club) {
  a <- colours$accent[colours$team == club]
  if (contrast(a, club_surface(colours, club)) < 3) a <- colours$alt[colours$team == club]
  a
}

# Colour for the comparison club: its own accent, unless that looks too close to the
# primary club's accent, then its second colour, then sky blue as a last resort.
comparison_colour <- function(colours, primary, other, min_gap = 0.45) {
  p <- club_accent(colours, primary); surf <- club_surface(colours, primary)
  for (cand in c(colours$accent[colours$team == other], colours$alt[colours$team == other], "#5BC8FF", "#FFFFFF", "#FFB000")) {
    if (contrast(cand, surf) >= 3 && colour_gap(cand, p) >= min_gap) return(cand)
  }
  "#FFFFFF"
}

# Colour meaning "below / worse": coral, unless the club accent is close to coral
bad_colour <- function(accent) {
  for (cand in c("#FF6B5B", "#B49AF0", "#5BC8FF")) if (colour_gap(cand, accent) >= 0.45) return(cand)
  "#FFFFFF"
}

# ---- Shared calculations ---------------------------------------------------------
# Season-average gap between two clubs on one stat (club A minus club B).
# Swapping the clubs flips the sign; the tests check this for all 306 ordered pairs.
pair_gap <- function(matches, a, b, stat) {
  mean(matches[[stat]][matches$team == a]) - mean(matches[[stat]][matches$team == b])
}

# Actual meetings between two clubs (head-to-head), seen from club A's side.
head_to_head <- function(matches, a, b) {
  matches[matches$team == a & matches$opponent == b,
          c("round_number", "score", "opp_score", "margin", "q1_margin", "q2_margin", "q3_margin", "q4_margin")]
}

# Default comparison club: the ladder leader, or the next club if that is the primary club
default_comparison <- function(clubs_by_ladder, primary) clubs_by_ladder[clubs_by_ladder != primary][1]

# Ordinal text: 1 -> 1st, 2 -> 2nd, 12.5 (a tie) -> "12.5th"
ordinal <- function(n) {
  if (n != round(n)) return(paste0(n, "th (tied)"))
  paste0(n, ifelse(n %% 100 %in% 11:13, "th", c("th", "st", "nd", "rd", rep("th", 6))[n %% 10 + 1]))
}

# ---- Shareable views -----------------------------------------------------------
# The URL carries the club, section and filter state. Values are encoded one at a
# time so player names with spaces or punctuation survive a copied link.
share_query <- function(params) {
  if (!length(params)) return("")
  keep <- vapply(params, function(x) {
    length(x) == 1 && !is.na(x) && nzchar(as.character(x))
  }, logical(1))
  params <- params[keep]
  if (!length(params)) return("")
  paste(vapply(names(params), function(nm) {
    paste0(nm, "=", URLencode(as.character(params[[nm]]), reserved = TRUE))
  }, character(1)), collapse = "&")
}

shared_value <- function(value, allowed, default) {
  if (length(value) == 1 && !is.na(value) && value %in% allowed) value else default
}

shared_number <- function(value, min, max, default) {
  n <- suppressWarnings(as.numeric(value))
  if (length(n) != 1 || is.na(n) || n < min || n > max) default else n
}

shared_range <- function(value, min, max, default = c(min, max)) {
  if (length(value) != 1 || is.na(value)) return(default)
  ok <- grepl("^[[:space:]]*[0-9]+[[:space:]]*-[[:space:]]*[0-9]+[[:space:]]*$", value)
  if (!ok) return(default)
  bits <- suppressWarnings(as.numeric(strsplit(value, "-", fixed = TRUE)[[1]]))
  if (length(bits) != 2 || anyNA(bits)) return(default)
  bits <- pmax(min, pmin(max, bits))
  if (bits[1] > bits[2]) default else bits
}

# ---- Jersey pattern for the diagonal band ------------------------------------------
# Plain words: draws the club's home jersey (stripes, hoops, sash, yoke, chevron, panels
# or plain) with CSS gradients, using the jersey colours in order.
jersey_css <- function(pattern, cols) {
  c1 <- cols[1]; c2 <- if (length(cols) > 1) cols[2] else cols[1]; c3 <- if (length(cols) > 2) cols[3] else c2
  switch(pattern,
    plain   = sprintf("linear-gradient(115deg, %1$s 0 40%%, %2$s 40%% 50%%, %1$s 50%%)", c1, c2),
    stripes = sprintf("repeating-linear-gradient(90deg, %s 0 16px, %s 16px 32px)", c1, c2),
    hoops   = if (length(cols) > 2) sprintf("repeating-linear-gradient(0deg, %s 0 34px, %s 34px 50px, %s 50px 66px)", c1, c2, c3)
              else sprintf("repeating-linear-gradient(0deg, %s 0 28px, %s 28px 56px)", c1, c2),
    sash    = sprintf("linear-gradient(115deg, %1$s 0 38%%, %2$s 38%% 60%%, %1$s 60%%)", c1, c2),
    yoke    = sprintf("linear-gradient(180deg, %2$s 0 22%%, %3$s 22%% 27%%, %1$s 27%%)", c1, c2, c3),
    chevron = sprintf("linear-gradient(150deg, %1$s 0 34%%, %2$s 34%% 44%%, %3$s 44%% 50%%, %1$s 50%%)", c1, c2, c3),
    panels  = sprintf("linear-gradient(90deg, %s 0 33%%, %s 33%% 66%%, %s 66%%)", c1, c2, c3),
    c1)
}

# ---- Shared user-interface pieces ----------------------------------------------
# Overview cards are native buttons: keyboard users get the same section links.
nav_card <- function(id, number, title, text) {
  actionButton(id,
    label = span(class = "rt-nav-card-body",
      span(class = "tag", number),
      span(class = "rt-nav-card-title", title),
      span(class = "rt-nav-card-text", text),
      span(class = "rt-nav-card-open", "Open section")),
    class = "rt-card rt-nav-card",
    `aria-label` = paste("Open", title))
}

# A native disclosure gives every chart a keyboard-reachable table alternative.
chart_data_details <- function(output_id, label) {
  tags$details(class = "rt-data",
    tags$summary(paste("View data:", label)),
    div(class = "rt-data-scroll", uiOutput(output_id)))
}

format_table_value <- function(x) {
  if (is.numeric(x)) {
    x <- ifelse(is.na(x), "—", format(round(x, 1), trim = TRUE, scientific = FALSE))
  } else {
    x <- ifelse(is.na(x), "—", as.character(x))
  }
  x
}

accessible_table <- function(d, caption) {
  d <- as.data.frame(d, stringsAsFactors = FALSE)
  if (!nrow(d) || !ncol(d)) return(p(class = "rt-note", "No rows are available for this selection."))
  tags$table(class = "rt-table rt-data-table",
    tags$caption(caption),
    tags$thead(tags$tr(lapply(names(d), function(nm) tags$th(scope = "col", nm)))),
    tags$tbody(lapply(seq_len(nrow(d)), function(i) {
      tags$tr(lapply(d[i, , drop = TRUE], function(x) tags$td(format_table_value(x))))
    })))
}

plot_card <- function(header, plot_id, height, data_id, data_label) {
  # Not "fill": the chart keeps its own height and the data table opens below it,
  # instead of both being squeezed into one fixed-height box (they used to overlap).
  card(full_screen = TRUE, fill = FALSE,
    card_header(header),
    card_body(fillable = FALSE, class = "rt-chart-body",
      plotOutput(plot_id, height = height, fill = FALSE),
      chart_data_details(data_id, data_label)))
}

scope_bar <- function() {
  # One quiet line a first-time reader can take in at a glance. The full scope and the
  # data-check detail sit behind "About this data", one click away.
  checks <- if (exists("data_info") && !is.null(data_info))
    sprintf("%d of %d data checks passed", data_info$checks_passed, data_info$checks_total) else NULL
  div(class = "rt-scope", role = "region", `aria-label` = "Data scope",
    p(class = "rt-scope-line",
      sprintf("%d %s season, home and away, rounds %d to %d. All %d clubs, %d matches.",
              DATA_SEASON, DATA_COMPETITION, DATA_ROUND_MIN, DATA_ROUND_MAX, DATA_CLUBS, DATA_MATCHES)),
    if (!is.null(checks)) span(class = "rt-scope-check", checks),
    tags$details(class = "rt-scope-more",
      tags$summary("About this data"),
      tags$ul(
        tags$li(sprintf("Each of the %d matches is counted once for each club, giving %d club-match rows. The two rows of a match are not independent.", DATA_MATCHES, DATA_MATCH_ROWS)),
        tags$li("Home-and-away games only; finals are not included."),
        tags$li(paste("Data as of:", DATA_AS_OF)),
        tags$li("Source: official AFL match and player statistics via the fitzRoy R package. Corrections are listed on page 09 (Straight talk)."))))
}

# ---- Wave 2: check a file you bring ------------------------------------------------
# Plain words: read a CSV in the browser, match its column names to the fields the app
# understands (using app/data/column_aliases.csv), then say for every column whether it
# is supplied, partly supplied, not supplied or unusable, and which pages the file could
# support. Nothing is uploaded anywhere: shinylive runs this inside the visitor's browser.

clean_name <- function(x) gsub("[^a-z0-9]+", "_", tolower(trimws(x)))

# Returns a named vector: app field -> the file's column that matches it (first match wins)
map_columns <- function(file_cols, aliases) {
  fc <- clean_name(file_cols)
  out <- character(0)
  for (i in seq_len(nrow(aliases))) {
    al <- clean_name(strsplit(aliases$aliases[i], "|", fixed = TRUE)[[1]])
    hit <- which(fc %in% al)
    if (length(hit)) out[[aliases$field[i]]] <- file_cols[hit[1]]
  }
  out
}

is_blank <- function(x) is.na(x) | (is.character(x) & trimws(x) == "")

# One row per app field: status and plain-language detail. Blank cells are "missing",
# never zero; a number column with text in it is "unusable".
column_status <- function(df, aliases) {
  m <- map_columns(names(df), aliases)
  do.call(rbind, lapply(seq_len(nrow(aliases)), function(i) {
    f <- aliases$field[i]; type <- aliases$type[i]
    out <- function(...) { r <- data.frame(...); r$label <- if ("label" %in% names(aliases)) aliases$label[i] else f; r }
    if (!f %in% names(m)) return(out(field = f, file_column = "—", status = "Not supplied", detail = "No matching column"))
    x <- df[[m[[f]]]]; blank <- is_blank(x); n <- length(x)
    if (type == "number") {
      num <- suppressWarnings(as.numeric(as.character(x)))
      bad <- sum(!blank & is.na(num))
      if (bad > 0) return(out(field = f, file_column = m[[f]], status = "Unusable",
                                     detail = sprintf("%d of %d cells are not numbers", bad, n)))
    }
    if (all(blank)) out(field = f, file_column = m[[f]], status = "Not supplied", detail = "Column is empty")
    else if (any(blank)) out(field = f, file_column = m[[f]], status = "Partly supplied",
                                    detail = sprintf("%d of %d cells blank (shown as missing, not zero)", sum(blank), n))
    else out(field = f, file_column = m[[f]], status = "Supplied", detail = sprintf("%d values", n))
  }))
}

# One row per page: can this file support it? "Yes" only when every needed field is fully
# supplied; "Partly" when all are present but some have blanks; otherwise "No" with what is missing.
page_capability <- function(status, needs) {
  do.call(rbind, lapply(seq_len(nrow(needs)), function(i) {
    req <- strsplit(needs$needs[i], "|", fixed = TRUE)[[1]]
    st <- status$status[match(req, status$field)]
    lab <- function(x) if ("label" %in% names(status)) status$label[match(x, status$field)] else x
    missing <- lab(req[st %in% c("Not supplied", "Unusable")])
    partial <- lab(req[st == "Partly supplied"])
    verdict <- if (length(missing)) "No" else if (length(partial)) "Partly" else "Yes"
    detail <- if (length(missing)) paste("Needs:", paste(missing, collapse = ", "))
              else if (length(partial)) paste("Has blanks in:", paste(partial, collapse = ", "))
              else needs$why[i]
    data.frame(page = needs$page[i], supported = verdict, detail = detail)
  }))
}

# Rows where the four quarter scores do not add up to the final score
quarter_mismatches <- function(df, aliases) {
  m <- map_columns(names(df), aliases)
  need <- c("q1", "q2", "q3", "q4", "score")
  if (!all(need %in% names(m))) return(NULL)
  v <- lapply(need, function(f) suppressWarnings(as.numeric(as.character(df[[m[[f]]]]))))
  total <- v[[1]] + v[[2]] + v[[3]] + v[[4]]
  bad <- which(!is.na(total) & !is.na(v[[5]]) & total != v[[5]])
  if (!length(bad)) return(data.frame())
  data.frame(row = bad + 1,   # +1: row 1 of the file is the header
             team = if ("team" %in% names(m)) df[[m[["team"]]]][bad] else NA,
             round = if ("round_number" %in% names(m)) df[[m[["round_number"]]]][bad] else NA,
             quarters_add_to = total[bad], final_score = v[[5]][bad])
}

# Matches where only one club's row is in the file (the Team page needs both, because it
# works out "club minus opponent")
unpaired_matches <- function(df, aliases) {
  m <- map_columns(names(df), aliases)
  if (!all(c("team", "opponent", "round_number") %in% names(m))) return(NULL)
  k <- paste(df[[m[["team"]]]], df[[m[["opponent"]]]], df[[m[["round_number"]]]])
  rev <- paste(df[[m[["opponent"]]]], df[[m[["team"]]]], df[[m[["round_number"]]]])
  bad <- which(!rev %in% k)
  if (!length(bad)) return(data.frame())
  data.frame(row = bad + 1, team = df[[m[["team"]]]][bad], opponent = df[[m[["opponent"]]]][bad],
             round = df[[m[["round_number"]]]][bad])
}

# Everything the page shows, in one list, so the app and the tests use the same answer
file_report <- function(df, aliases, needs) {
  status <- column_status(df, aliases)
  pages <- page_capability(status, needs)
  qm <- quarter_mismatches(df, aliases)
  um <- unpaired_matches(df, aliases)
  if (!is.null(qm) && nrow(qm) && pages$supported[pages$page == "05 Quarters"] == "Yes") {
    pages$supported[pages$page == "05 Quarters"] <- "Partly"
    pages$detail[pages$page == "05 Quarters"] <- sprintf("Quarter scores do not add up on %d row(s); see below", nrow(qm))
  }
  if (!is.null(um) && nrow(um) && pages$supported[pages$page == "04 Team"] == "Yes") {
    pages$supported[pages$page == "04 Team"] <- "Partly"
    pages$detail[pages$page == "04 Team"] <- sprintf("%d row(s) have no matching row for the opponent; see below", nrow(um))
  }
  list(rows = nrow(df), cols = ncol(df), status = status, pages = pages,
       quarters = qm, unpaired = um)
}

# ---- Wave 3: match review builder ---------------------------------------------------
# Plain words: for 1 to 4 chosen matches of one club, show the quarters, the stats the club
# won and lost by most in that match, and how the match compares with the club's own season
# average. All numbers come straight from app/data/club_matches_2026.csv; nothing is modelled.
review_stats <- data.frame(
  col   = c("contested_poss_diff", "clearances_diff", "inside50s_diff", "tackles_diff",
            "pressure_acts_diff", "intercepts_diff", "turnovers_diff", "score_involvements_diff"),
  label = c("Contested possessions", "Clearances", "Inside 50s", "Tackles", "Pressure acts",
            "Intercepts", "Turnovers", "Score involvements"),
  better = c("high", "high", "high", "high", "neutral", "high", "low", "high"),
  stringsAsFactors = FALSE)

match_label <- function(r) {
  res <- if (r$margin > 0) sprintf("won by %d", r$margin) else if (r$margin < 0) sprintf("lost by %d", -r$margin) else "draw"
  sprintf("Round %d v %s (%s)", r$round_number, r$opponent, res)
}

# One match: quarters, stat table against the club's season average, best and worst stats
review_one <- function(cm, club, id) {
  season <- cm[cm$team == club, ]
  r <- season[season$match_id == id, ]
  if (nrow(r) != 1) return(NULL)
  q <- unlist(r[, c("q1_margin", "q2_margin", "q3_margin", "q4_margin")])
  tab <- data.frame(stat = review_stats$label, better = review_stats$better,
                    this_match = unlist(r[, review_stats$col]),
                    season_avg = round(colMeans(season[, review_stats$col]), 1), stringsAsFactors = FALSE)
  tab$vs_average <- round(tab$this_match - tab$season_avg, 1)
  # Better / worse than usual: how far this match sat from the club's own season average,
  # in units of the club's own game-to-game spread (standard deviation), so stats with big
  # numbers (score involvements) do not crowd out stats with small numbers (clearances).
  # More is better except turnovers; pressure acts are left out because more pressure goes
  # with not having the ball.
  sds <- vapply(review_stats$col, function(cl) sd(season[[cl]]), numeric(1))
  z <- (tab$this_match - unlist(colMeans(season[, review_stats$col]))) / ifelse(sds > 0, sds, NA)
  good <- ifelse(tab$better == "low", -z, z)
  keep <- tab$better != "neutral" & !is.na(good)
  ranked <- tab[keep, ]; g <- good[keep]
  list(id = id, round = r$round_number, opponent = r$opponent, score = r$score, opp_score = r$opp_score,
       margin = r$margin, label = match_label(r), quarters = q,
       quarters_ok = sum(q) == r$margin,
       best = ranked$stat[order(-g)][1:2], worst = ranked$stat[order(g)][1:2], table = tab)
}

# Choices for the picker, newest round first
match_choices <- function(cm, club) {
  s <- cm[cm$team == club, ]; s <- s[order(-s$round_number), ]
  setNames(s$match_id, vapply(seq_len(nrow(s)), function(i) match_label(s[i, ]), character(1)))
}

# The CSV a user downloads: scope lines first, then one row per match and stat
review_csv_lines <- function(reviews, club, scope) {
  rows <- do.call(rbind, lapply(reviews, function(m) data.frame(
    club = club, round = m$round, opponent = m$opponent, score = m$score, opp_score = m$opp_score,
    margin = m$margin, stat = m$table$stat, this_match_diff = m$table$this_match,
    season_avg_diff = m$table$season_avg, vs_season_avg = m$table$vs_average)))
  con <- textConnection("out", "w", local = TRUE)
  write.csv(rows, con, row.names = FALSE); close(con)
  c(paste0("# ", scope), "# Stats are club minus opponent in that match. Season average = the club's average over all its home-and-away games.", out)
}

# ---- Wave 5: saved views ---------------------------------------------------------------
# Plain words: a saved view is a name, a short note and the view link's settings (club,
# page, filters). Views live in the visitor's own browser. These functions check views
# coming from an imported file, so a broken or hand-edited file cannot inject anything.
VIEW_NAME_MAX <- 60; VIEW_NOTE_MAX <- 500; VIEW_MAX <- 200
VIEW_QUERY_KEYS <- c("club", "tab", "compare", "stat", "blowout", "rounds", "player", "metric", "min_games",
                     "seasons", "demand_group", "demand_club")
clean_view_query <- function(q) {
  q <- as.character(q)
  if (length(q) != 1 || is.na(q) || nchar(q) > 600) return(NA_character_)
  # Only the keys the share link uses, and only plain URL characters
  if (!grepl("^[A-Za-z0-9_=&%+.,~-]*$", q)) return(NA_character_)
  keys <- sub("=.*$", "", strsplit(q, "&", fixed = TRUE)[[1]])
  # Must list every key the app's view link writes (see view_query() in app.R); a test checks this.
  allowed <- VIEW_QUERY_KEYS
  if (length(keys) && !all(keys %in% allowed | keys == "")) return(NA_character_)
  q
}
validate_views <- function(json_text) {
  x <- tryCatch(jsonlite::fromJSON(json_text, simplifyVector = FALSE), error = function(e) NULL)
  if (is.null(x) || is.null(x$views) || !is.list(x$views)) return(list(ok = FALSE, msg = "This is not a saved-views file from AFL Club Insights.", views = list()))
  keep <- list(); skipped <- 0
  for (v in head(x$views, VIEW_MAX)) {
    q <- clean_view_query(v$query); nm <- v$name; id <- v$id
    if (is.null(nm) || is.null(id) || is.na(q) || !is.character(nm) || !nzchar(trimws(nm)) || !grepl("^v[0-9]{1,16}$", id)) { skipped <- skipped + 1; next }
    keep[[length(keep) + 1]] <- list(id = id, name = substr(trimws(nm), 1, VIEW_NAME_MAX),
                                     note = substr(if (is.character(v$note)) v$note else "", 1, VIEW_NOTE_MAX),
                                     query = q, saved = if (is.character(v$saved)) substr(v$saved, 1, 10) else "")
  }
  list(ok = TRUE, views = keep, skipped = skipped + max(0, length(x$views) - VIEW_MAX),
       msg = sprintf("%d view%s ready to add%s.", length(keep), if (length(keep) == 1) "" else "s",
                     if (skipped) sprintf(", %d skipped because they were damaged", skipped) else ""))
}
