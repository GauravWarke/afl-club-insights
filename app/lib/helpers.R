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
