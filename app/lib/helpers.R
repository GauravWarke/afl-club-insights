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
        tags$li("Source: official AFL match and player statistics via the fitzRoy R package. Corrections are listed on page 07."))))
}
