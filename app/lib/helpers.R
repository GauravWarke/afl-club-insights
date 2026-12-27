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
club_accent <- function(colours, club) {
  a <- colours$accent[colours$team == club]
  if (contrast(a, CARD_DARK) < 3) a <- colours$alt[colours$team == club]
  a
}

# Colour for the comparison club: its own accent, unless that looks too close to the
# primary club's accent, then its second colour, then sky blue as a last resort.
comparison_colour <- function(colours, primary, other, min_gap = 0.45) {
  p <- club_accent(colours, primary)
  for (cand in c(colours$accent[colours$team == other], colours$alt[colours$team == other], "#5BC8FF", "#FFFFFF")) {
    if (contrast(cand, CARD_DARK) >= 3 && colour_gap(cand, p) >= min_gap) return(cand)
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
