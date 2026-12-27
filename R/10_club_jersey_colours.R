# Step 10: club colours taken from each club's home jersey (guernsey)
# Plain words: every club gets its real jersey colours. The app uses them two ways:
#   - accent: the first jersey colour that is bright enough to see on the dark page
#     (contrast 3:1 or more against the dark cards, the WCAG level for large text and
#     graphics). White is used only if no other jersey colour is bright enough.
#   - sash: the diagonal band on every page shows all the jersey colours as stripes.
# Colours are the clubs' published jersey colours (hex codes as used by the AFL and
# the clubs' brand guides; small differences between sources are possible).
source("app/lib/helpers.R")

jersey <- list(   # home jersey colours, main colour first
  "Adelaide Crows"    = c(short = "CROWS",     "#002B5C", "#E21937", "#FFD200"),
  "Brisbane Lions"    = c(short = "LIONS",     "#A30046", "#0055A3", "#FDBE57"),
  "Carlton"           = c(short = "BLUES",     "#0E1E2D", "#FFFFFF"),
  "Collingwood"       = c(short = "MAGPIES",   "#000000", "#FFFFFF"),
  "Essendon"          = c(short = "BOMBERS",   "#000000", "#CC2031"),
  "Fremantle"         = c(short = "DOCKERS",   "#2A0D54", "#FFFFFF"),
  "GWS GIANTS"        = c(short = "GIANTS",    "#F15C22", "#4A4F55", "#FFFFFF"),
  "Geelong Cats"      = c(short = "CATS",      "#1C3C63", "#FFFFFF"),
  "Gold Coast SUNS"   = c(short = "SUNS",      "#D93E39", "#F2A900", "#0055A3"),
  "Hawthorn"          = c(short = "HAWKS",     "#4D2004", "#FBBF15"),
  "Melbourne"         = c(short = "DEMONS",    "#0F1131", "#CC2031"),
  "North Melbourne"   = c(short = "KANGAROOS", "#003F87", "#FFFFFF"),
  "Port Adelaide"     = c(short = "POWER",     "#000000", "#008AAB", "#FFFFFF"),
  "Richmond"          = c(short = "TIGERS",    "#000000", "#FFD200"),
  "St Kilda"          = c(short = "SAINTS",    "#ED0F05", "#FFFFFF", "#000000"),
  "Sydney Swans"      = c(short = "SWANS",     "#ED171F", "#FFFFFF"),
  "West Coast Eagles" = c(short = "EAGLES",    "#062EE2", "#F2A900"),
  "Western Bulldogs"  = c(short = "BULLDOGS",  "#014896", "#E31937", "#FFFFFF")
)

# Pattern of each home jersey, drawn by the app in the diagonal band
pattern <- c("Adelaide Crows" = "hoops", "Brisbane Lions" = "yoke", "Carlton" = "plain", "Collingwood" = "stripes",
             "Essendon" = "sash", "Fremantle" = "chevron", "GWS GIANTS" = "panels", "Geelong Cats" = "hoops",
             "Gold Coast SUNS" = "yoke", "Hawthorn" = "stripes", "Melbourne" = "yoke", "North Melbourne" = "stripes",
             "Port Adelaide" = "chevron", "Richmond" = "sash", "St Kilda" = "panels", "Sydney Swans" = "yoke",
             "West Coast Eagles" = "chevron", "Western Bulldogs" = "hoops")

mix <- function(a, b, t) {   # blend colour a toward b by share t (0 = a, 1 = b)
  x <- (1 - t) * grDevices::col2rgb(a)[, 1] + t * grDevices::col2rgb(b)[, 1]
  grDevices::rgb(x[1], x[2], x[3], maxColorValue = 255)
}

out <- do.call(rbind, lapply(names(jersey), function(team) {
  j <- jersey[[team]]; short <- j[["short"]]; cols <- unname(j[names(j) != "short"])
  # Background: the main jersey colour, darkened until white text reads easily on it.
  # A black jersey gets a faint tint of its second colour so the page is not plain black.
  main <- cols[1]
  bg <- if (luminance(main) < 0.005) mix("#050505", cols[2], 0.07) else main
  while (luminance(bg) > 0.012) bg <- mix(bg, "#000000", 0.08)
  surface <- mix(bg, "#FFFFFF", 0.07)          # cards and chart panels, one step lighter
  line    <- mix(bg, "#FFFFFF", 0.18)          # borders and grid lines
  # Accent: first jersey colour readable on the card colour (contrast 3:1+), white last
  # The main colour is already the background, so the other jersey colours come first.
  # A colour just short of 3:1 is lightened a little (up to 30%) so it still reads as itself.
  lift <- function(h) { for (t in seq(0, .3, .02)) { x <- mix(h, "#FFFFFF", t); if (contrast(x, surface) >= 3) return(x) }; NA_character_ }
  # Order: other jersey colours, then white, then the main colour (it is the background,
  # so on its own it would look flat, e.g. red on red for Sydney).
  others <- cols[-1]
  cand <- c(others[toupper(others) != "#FFFFFF"], "#FFFFFF", if (luminance(cols[1]) >= 0.005) cols[1])
  v <- unname(vapply(cand, lift, character(1))); v <- v[!is.na(v)]
  ordered <- unique(v)
  # Hand-picked where the rule above lands on a colour fans would not call the club's
  # (a lifted navy, a grey); each pick is still a jersey colour and is checked for 3:1.
  pick <- c("GWS GIANTS" = "#F15C22", "Geelong Cats" = "#FFFFFF", "North Melbourne" = "#FFFFFF",
            "Brisbane Lions" = "#FDBE57")
  if (team %in% names(pick)) ordered <- unique(c(pick[[team]], ordered))
  stopifnot(contrast(ordered[1], surface) >= 3)
  accent <- ordered[1]; alt <- if (length(unique(ordered)) > 1) unique(ordered)[2] else "#FFFFFF"
  data.frame(team = team, short = short, official_primary = cols[1], official_secondary = cols[2],
             accent = accent, alt = alt, jersey = paste(cols, collapse = "|"),
             bg = bg, surface = surface, line = line, pattern = pattern[[team]])
}))

stopifnot(all(vapply(out$bg, function(b) contrast("#FFFFFF", b) >= 12, logical(1))))
write.csv(out, "app/data/club_colours.csv", row.names = FALSE)
print(out[, c("team", "accent", "alt", "bg", "surface", "pattern")])
