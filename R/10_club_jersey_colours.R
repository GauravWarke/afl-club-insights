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

visible <- function(cols) cols[vapply(cols, function(h) contrast(h, CARD_DARK) >= 3, logical(1))]

out <- do.call(rbind, lapply(names(jersey), function(team) {
  j <- jersey[[team]]; short <- j[["short"]]; cols <- unname(j[names(j) != "short"])
  v <- visible(cols)
  ordered <- c(v[toupper(v) != "#FFFFFF"], v[toupper(v) == "#FFFFFF"])   # white last
  accent <- ordered[1]; alt <- if (length(ordered) > 1) ordered[2] else "#FFFFFF"
  data.frame(team = team, short = short, official_primary = cols[1], official_secondary = cols[2],
             accent = accent, alt = alt, jersey = paste(cols, collapse = "|"))
}))

write.csv(out, "app/data/club_colours.csv", row.names = FALSE)
print(out[, c("team", "accent", "alt", "jersey")])
