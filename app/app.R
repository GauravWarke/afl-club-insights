# AFL Club Insights - Shiny dashboard (all 18 clubs)
#
# Plain words: a dashboard that shows results already made by the R and Python
# scripts. It does no new analysis; every number is read from a CSV.
# Pick a club at the top right: the colours, text and every page follow that club.
# Richmond is the starting club. Players and Five seasons cover all 18 clubs.
# View links carry club, section and filters; no account or server database is used.
#
# Run from the project folder:
#   shiny::runApp("app")
#
# Design: dark page, the chosen club's colour as the accent, a diagonal "sash" band
# on each page header, big condensed headings, and "finding rows"
# (a sentence + a big number + rank) for team stats.

library(shiny)
library(bslib)
library(ggplot2)
library(dplyr)
library(tidyr)
library(ggrepel)   # labels that move apart so they do not overlap

source("lib/helpers.R", local = TRUE)   # colour rules, UI pieces and shared calculations

# ---- 1. Read the result tables ----------------------------------------------
read_out <- function(f) read.csv(file.path("data", f))

link      <- read_out("team_league_link.csv")
model     <- read_out("team_margin_model.csv")
five      <- read_out("club_five_seasons.csv")              # all 18 clubs, 2022-2026
young     <- read_out("young_tracker_2026.csv")             # all clubs; percentiles are league-wide
by_game   <- read_out("young_tracker_by_game_2026.csv")     # all clubs
demands_by_team <- read_out("match_demands_by_team_2026.csv")   # every club, by position group
club_matches <- read_out("club_matches_2026.csv")           # every club's games (R/08_all_club_data.R)
club_profile <- read_out("club_profile_2026.csv")           # every club's season averages and ranks
colours   <- read_out("club_colours.csv")
quarters_by_team <- read_out("quarters_by_team_2026.csv")  # every club, average margin by quarter

# Ladder: most wins, then percentage (points for / points against)
ladder <- club_matches %>% group_by(team) %>%
  summarise(wins = sum(margin > 0), pct = 100 * sum(score) / sum(opp_score), .groups = "drop") %>%
  arrange(desc(wins), desc(pct))
clubs_by_ladder <- ladder$team
top_four <- clubs_by_ladder[1:4]
all_clubs <- sort(clubs_by_ladder)
DATA_CLUB <- "Richmond"   # default club; player and five-season files now cover every club

# Honest snapshot labels. The files have no match-date column, so an exact
# "data as of" calendar date cannot be claimed.
DATA_COMPETITION <- "AFL men's"
DATA_SEASON <- 2026
DATA_CLUBS <- length(all_clubs)
DATA_MATCHES <- length(unique(club_matches$match_id))
DATA_MATCH_ROWS <- nrow(club_matches)
DATA_ROUND_MIN <- min(club_matches$round_number)
DATA_ROUND_MAX <- max(club_matches$round_number)
DATA_GAMES_PER_CLUB <- as.integer(max(table(club_matches$team)))
DATA_U23_PLAYERS <- nrow(young)
# Written by R/11_data_quality.R on each refresh, so the label is never typed by hand
data_info <- if (file.exists("data/data_info.csv")) read.csv("data/data_info.csv") else NULL
DATA_AS_OF <- if (!is.null(data_info)) {
  sprintf("Snapshot checked on %s (%d of %d data checks passed), not a live feed; exact match dates are not supplied.",
          format(as.Date(data_info$checked_on), "%d %b %Y"), data_info$checks_passed, data_info$checks_total)
} else "Bundled CSV snapshot, not a live feed; exact match dates are not supplied."

# ---- 2. Fixed colours and theme --------------------------------------------
BLK <- "#0E0E0E"; INK <- "#1A1A1A"; MUTE <- "#B0B0B0"; PAPER <- "#F4F2EC"; WHITE <- "#FFFFFF"

theme_app <- bs_theme(
  version = 5, bg = BLK, fg = "#EDEDED", primary = "#EDEDED", secondary = MUTE,   # neutral; the club colour is added by the server
  base_font = font_google("Barlow", local = FALSE), heading_font = font_google("Barlow Condensed", wght = c(500, 700), local = FALSE),
  "border-radius" = "6px"
)

# Chart theme in the club's colours: card colour behind, grid lines one step lighter
gg_club <- function(surface = INK, line = "#2C2C2C") theme_minimal(base_size = 14, base_family = "sans") +
  theme(plot.background = element_rect(fill = surface, colour = NA),
        panel.background = element_rect(fill = surface, colour = NA),
        panel.grid.minor = element_blank(),
        panel.grid.major = element_line(colour = line),
        text = element_text(colour = "#F2F2F2"), axis.text = element_text(colour = "#E0E0E0", size = 12),
        axis.title = element_text(colour = "#F2F2F2", size = 12),
        legend.position = "top", legend.title = element_blank(), legend.text = element_text(size = 14),
        plot.margin = margin(10, 22, 10, 10))   # room so the last axis label is not cut off
gg_theme <- gg_club()

# ---- 3. Small building blocks -----------------------------------------------
page_header <- function(num, title, point) {
  div(class = "rt-header", div(class = "rt-sash"),
      h1(class = "rt-title", title), p(class = "rt-point", point))
}
finding_row <- function(label, sentence, value, rank_text, bad = TRUE) {
  div(class = "rt-row",
      div(class = "rt-row-label", label, div(class = "rt-row-rank", rank_text)),
      div(class = "rt-row-text", HTML(sentence)),
      div(class = paste("rt-row-value", if (bad) "bad" else "ok"), value))
}
kpi <- function(value, label) div(class = "rt-kpi", div(class = "rt-kpi-v", value), div(class = "rt-kpi-l", label))
notice <- function(...) div(class = "rt-notice", ...)

# Static hosting puts the app in an iframe. Read and update the top-level URL so
# a shared link opens the same view instead of only the default Richmond page.
app_js <- tags$script(HTML('
(function() {
  function sameOriginParent() {
    try {
      if (window.parent && window.parent !== window &&
          window.parent.location.origin === window.location.origin) return window.parent;
    } catch (e) {}
    return null;
  }
  function initialQuery() {
    var p = sameOriginParent();
    var s = p ? p.location.search : window.location.search;
    return s.replace(/^[?]/, "");
  }
  function viewUrl(query) {
    var p = sameOriginParent();
    var url = new URL(p ? p.location.href : window.location.href);
    url.search = query ? "?" + query : "";
    url.hash = "";
    return url.href;
  }
  function syncQuery(query) {
    try {
      var p = sameOriginParent();
      var target = p || window;
      var url = new URL(viewUrl(query));
      target.history.replaceState(null, "", url.pathname + url.search + url.hash);
    } catch (e) {
      try {
        var here = new URL(window.location.href);
        here.search = query ? "?" + query : "";
        window.history.replaceState(null, "", here.pathname + here.search + here.hash);
      } catch (e2) {}
    }
  }
  function copyText(text, done, failed) {
    function fallback() {
      var box = document.createElement("textarea");
      box.value = text;
      box.setAttribute("readonly", "");
      box.style.position = "fixed";
      box.style.opacity = "0";
      document.body.appendChild(box);
      box.select();
      var ok = false;
      try { ok = document.execCommand("copy"); } catch (e) { ok = false; }
      document.body.removeChild(box);
      if (ok) done(); else failed();
    }
    if (navigator.clipboard && window.isSecureContext) {
      navigator.clipboard.writeText(text).then(done).catch(fallback);
    } else {
      fallback();
    }
  }
  function shareBoot() {
    if (!window.Shiny || !window.Shiny.addCustomMessageHandler) {
      window.setTimeout(shareBoot, 100);
      return;
    }
    Shiny.addCustomMessageHandler("aflSyncQuery", function(msg) {
      syncQuery(msg.query || "");
    });
    Shiny.addCustomMessageHandler("aflCopyView", function(msg) {
      var query = msg.query || "";
      syncQuery(query);
      copyText(viewUrl(query), function() {
        Shiny.setInputValue("share_copy_status", {status: "copied", nonce: Date.now()}, {priority: "event"});
      }, function() {
        Shiny.setInputValue("share_copy_status", {status: "failed", nonce: Date.now()}, {priority: "event"});
      });
    });
    var sent = false;
    function sendInitialQuery() {
      if (sent) return;
      if (!window.Shiny.shinyapp) {
        window.setTimeout(sendInitialQuery, 100);
        return;
      }
      sent = true;
      Shiny.setInputValue("share_outer_query", initialQuery(), {priority: "event"});
    }
    document.addEventListener("shiny:connected", sendInitialQuery);
    sendInitialQuery();
  }
  shareBoot();

  // ---- Saved views (Wave 5) ----
  // A saved view = the view link (club, page, filters) + a name + a short note. It is kept in
  // the storage of this browser only: nothing is sent to a server, and other people and other
  // browsers cannot see it. If storage is blocked or full, the page says so instead of failing.
  var KEY = "afl_club_insights_views_v1", ACTIVE = "afl_club_insights_active_view";
  function store() { var p = sameOriginParent(); try { return (p || window).localStorage; } catch (e) { return null; } }
  function readViews() {
    var st = store(); if (!st) return null;
    try { var v = JSON.parse(st.getItem(KEY) || "[]"); return Array.isArray(v) ? v : []; } catch (e) { return []; }
  }
  function writeViews(v) {
    var st = store(); if (!st) return "blocked";
    try { st.setItem(KEY, JSON.stringify(v)); return "ok"; } catch (e) { return "full"; }
  }
  function activeId() { try { var p = sameOriginParent(); return (p || window).sessionStorage.getItem(ACTIVE) || ""; } catch (e) { return ""; } }
  function setActive(id) { try { var p = sameOriginParent(); (p || window).sessionStorage.setItem(ACTIVE, id || ""); } catch (e) {} }
  function sendViews(status) {
    var v = readViews();
    Shiny.setInputValue("saved_views", {views: v || [], storage: v === null ? "blocked" : (status || "ok"),
                                        active: activeId(), nonce: Date.now()}, {priority: "event"});
  }
  function viewsBoot() {
    if (!window.Shiny || !window.Shiny.addCustomMessageHandler || !window.Shiny.shinyapp) { window.setTimeout(viewsBoot, 120); return; }
    Shiny.addCustomMessageHandler("aflViewsSave", function(msg) {
      var v = readViews(); if (v === null) { sendViews("blocked"); return; }
      var id = "v" + Date.now();
      v.unshift({id: id, name: msg.name, note: msg.note || "", query: msg.query || "", saved: new Date().toISOString().slice(0, 10)});
      var r = writeViews(v); if (r === "ok") setActive(id); sendViews(r);
    });
    Shiny.addCustomMessageHandler("aflViewsDelete", function(msg) {
      var v = readViews() || []; sendViews(writeViews(v.filter(function(x) { return x.id !== msg.id; })));
    });
    Shiny.addCustomMessageHandler("aflViewsOpen", function(msg) {
      setActive(msg.id); syncQuery(msg.query || "");
      var p = sameOriginParent(); (p || window).location.reload();
    });
    Shiny.addCustomMessageHandler("aflViewsImport", function(msg) {
      var v = readViews(); if (v === null) { sendViews("blocked"); return; }
      var ids = {}; v.forEach(function(x) { ids[x.id] = true; });
      (msg.views || []).forEach(function(x) { if (!ids[x.id]) v.push(x); });
      sendViews(writeViews(v));
    });
    Shiny.addCustomMessageHandler("aflViewsExport", function(msg) {
      var blob = new Blob([JSON.stringify({app: "AFL Club Insights", version: 1, exported: new Date().toISOString(), views: readViews() || []}, null, 2)],
                          {type: "application/json"});
      var a = document.createElement("a"); a.href = URL.createObjectURL(blob); a.download = "afl-club-insights-views.json";
      document.body.appendChild(a); a.click(); setTimeout(function() { URL.revokeObjectURL(a.href); a.remove(); }, 500);
    });
    sendViews();
  }
  viewsBoot();
})();
'))

# Team rows: stat, label, sentence when above opponents, sentence when below,
# and which direction is "good" (so the big number is coloured honestly).
si_link <- link$correlation_with_margin[link$stat == "score_involvements"]
i50_link <- link$correlation_with_margin[link$stat == "inside50s"]
si_link <- if (length(si_link)) sprintf("%.2f", si_link[1]) else "not available"
i50_link <- if (length(i50_link)) sprintf("%.2f", i50_link[1]) else "not available"
territory_more <- paste0("Went inside 50 <b>%s</b> more times a game. Its simple correlation with margin was ", i50_link,
                         "; score involvements ranked higher (", si_link, ") but sit close to the score itself. Association, not cause.")
territory_fewer <- paste0("Went inside 50 <b>%s</b> fewer times a game. Its simple correlation with margin was ", i50_link,
                          "; score involvements ranked higher (", si_link, ") but sit close to the score itself. Association, not cause.")
stat_rows <- list(
  list("contested_poss", "Contested ball", "Won the ball in dispute <b>%s</b> more times a game than opponents.", "Won the ball in dispute <b>%s</b> fewer times a game than opponents.", "high"),
  list("inside50s", "Territory", territory_more, territory_fewer, "high"),
  list("intercepts", "Intercepts", "Won the ball back from the opposition <b>%s</b> more times a game.", "Won the ball back from the opposition <b>%s</b> fewer times a game.", "high"),
  list("turnovers", "Ball use", "Turned the ball over <b>%s</b> more times a game than opponents.", "Turned the ball over <b>%s</b> fewer times a game than opponents.", "low"),
  list("clearances", "Stoppages", "Won <b>%s</b> more clearances a game than opponents.", "Won <b>%s</b> fewer clearances a game than opponents.", "high"),
  list("pressure_acts", "Pressure", "Recorded <b>%s</b> more pressure acts than opponents. Across the league more pressure acts go with losing, because the side without the ball does the chasing.", "Recorded <b>%s</b> fewer pressure acts than opponents. Across the league more pressure acts go with losing, because the side without the ball does the chasing.", "neutral")
)

match_stat_choices <- c("Final margin" = "margin", "Contested possessions" = "contested_poss_diff",
                        "Inside 50s" = "inside50s_diff", "Clearances" = "clearances_diff",
                        "Turnovers" = "turnovers_diff", "Pressure acts" = "pressure_acts_diff",
                        "Tackles" = "tackles_diff", "Intercepts" = "intercepts_diff")
player_metric_choices <- c("Contested possessions" = "contested_poss_pfg", "Pressure acts" = "pressure_acts_pfg",
                           "Disposals" = "disposals_pfg", "Score involvements" = "score_involvements_pfg",
                           "Intercepts" = "intercepts_pfg")
stat_label <- function(x) names(match_stat_choices)[match_stat_choices == x]
metric_label <- function(x) names(player_metric_choices)[player_metric_choices == x]
metric_labels <- c(contested_poss = "Contested possessions", pressure_acts = "Pressure acts",
                   tackles = "Tackles", disposals = "Disposals")

# Base styling. Club colours come in as CSS variables (--acc, --on-acc), set by the server.
app_style <- tags$style(HTML(paste0(
  sprintf("
  :root { --acc:#FFD200; --on-acc:#0E0E0E; --bg:#161304; --surf:#262315; --line:#3a3729; }
  .bslib-sidebar-layout > .sidebar, .bslib-sidebar-layout { background:var(--surf) !important; border-color:var(--line) !important; }
  .rt-scoreboard { display:grid; grid-template-columns:repeat(4, 1fr); border-top:3px solid var(--acc); border-bottom:1px solid var(--line); margin:0 0 1.5rem; }
  .rt-scoreboard .rt-kpi { background:transparent; border:0; border-left:1px solid var(--line); border-radius:0; padding:1rem 1.2rem; }
  .rt-scoreboard .rt-kpi:first-child { border-left:0; padding-left:0; }
  @media (max-width: 768px) { .rt-scoreboard { grid-template-columns:1fr 1fr; } .rt-scoreboard .rt-kpi:nth-child(3) { border-left:0; padding-left:0; } }
  body { background:%1$s; font-size:18px; line-height:1.55; }
  .tab-content > .tab-pane { padding:0 3rem 3rem 3rem; }
  .irs--shiny .irs-bar, .irs--shiny .irs-single, .irs--shiny .irs-from, .irs--shiny .irs-to { background:var(--acc); border-color:var(--acc); color:var(--on-acc); }
  .irs--shiny .irs-handle { border-color:var(--acc); }
  .irs--shiny .irs-grid-text, .irs--shiny .irs-min, .irs--shiny .irs-max { color:#E0E0E0; font-size:.85rem; }
  @media (max-width: 768px) {
    .rt-round-slider { margin-bottom:1.1rem; }
    .rt-round-slider .irs-grid-text { font-size:.78rem; }
    .rt-round-slider .js-grid-text-1, .rt-round-slider .js-grid-text-3,
    .rt-round-slider .js-grid-text-5, .rt-round-slider .js-grid-text-7 { display:none; }
  }
  .rt-min-games .irs-grid-text { font-size:.78rem; }
  .rt-min-games .js-grid-text-1, .rt-min-games .js-grid-text-3,
  .rt-min-games .js-grid-text-5, .rt-min-games .js-grid-text-7 { display:none; }
  .card { background:%3$s; border:1px solid var(--line); }
  .card-header { border-bottom:2px solid var(--acc); }
  .navbar { background:%1$s !important; border-bottom:3px solid var(--acc); }
  .navbar .nav-link { font-family:'Barlow Condensed'; letter-spacing:.04em; text-transform:uppercase; font-size:.95rem; color:#D6D6D6 !important; padding:.5rem .55rem !important; white-space:nowrap; }
  @media (min-width: 992px) and (max-width: 1199px) { .navbar .nav-link { font-size:.84rem; padding:.5rem .4rem !important; letter-spacing:.02em; } .navbar-brand { margin-right:.6rem; font-size:1.05rem; } }
  @media (min-width: 992px) { .navbar > .container-fluid, .navbar .navbar-collapse, .navbar .navbar-nav { flex-wrap:nowrap !important; } .navbar-brand { margin-right:1.2rem; white-space:nowrap; } }
  .navbar .nav-link.active { color:var(--acc-text) !important; border-bottom:2px solid var(--acc); }
  *:focus-visible, .irs-handle:focus, .navbar .nav-link:focus-visible, a:focus-visible, .selectize-input.focus, .form-control:focus { outline:2px solid var(--acc) !important; outline-offset:2px; box-shadow:none; }
  .rt-brand-club { color:var(--acc-text); }
  .rt-club-pick { min-width:230px; margin:0 0 0 1rem; }
  .rt-club-pick .form-group { margin-bottom:0; }
  .rt-club-pick .selectize-input { background:%3$s; border:2px solid var(--acc); color:#fff; font-family:'Barlow Condensed'; letter-spacing:.05em; text-transform:uppercase; }
  .selectize-dropdown .active { background:var(--acc) !important; color:var(--on-acc) !important; }
  .rt-header { position:relative; overflow:hidden; padding:2.2rem 0 1.6rem 0; margin-bottom:1rem; }
  .rt-sash { position:absolute; right:-4%%; top:-60%%; width:16%%; height:240%%; background:var(--acc); transform:rotate(28deg); opacity:.92; }
  .rt-num { font-family:'Barlow Condensed'; color:var(--acc-text); font-size:.8rem; letter-spacing:.2em; position:relative; }
  .rt-title { font-family:'Barlow Condensed'; font-weight:700; text-transform:uppercase; font-size:clamp(2.4rem,6vw,4.6rem); line-height:.95; margin:.3rem 0; position:relative; max-width:70%%; }
  .rt-point { color:#E6E6E6; font-size:1.25rem; max-width:62%%; position:relative; }
  .rt-row { display:grid; grid-template-columns:200px 1fr 130px; gap:1.4rem; align-items:center; padding:1.3rem 1.4rem; border-bottom:1px solid var(--line); }
  .rt-row-label { font-family:'Barlow Condensed'; text-transform:uppercase; letter-spacing:.05em; font-size:1.2rem; color:#fff; }
  .rt-row-rank { font-family:'Barlow Condensed'; font-size:.9rem; color:%2$s; margin-top:.25rem; }
  .rt-row-text { color:#F0F0F0; font-size:1.15rem; } .rt-row-text b { color:#fff; }
  .rt-row-value { font-family:'Barlow Condensed'; font-size:2.4rem; text-align:right; }
  .rt-row-value.bad { color:var(--acc); } .rt-row-value.ok { color:#D0D0D0; }
  .rt-panel { background:%3$s; border-radius:18px; padding:.4rem .2rem; }
  .rt-kpi { background:%3$s; border-radius:16px; padding:1rem 1.2rem; border-left:4px solid var(--acc); }
  .rt-kpi-v { font-family:'Barlow Condensed'; font-size:2.8rem; color:#fff; line-height:1; }
  .rt-kpi-l { color:#E0E0E0; font-size:1rem; margin-top:.35rem; }
  .rt-note { color:#D6D6D6; font-size:1rem; }
  .rt-notice { background:%3$s; border:1px solid var(--acc); border-left:6px solid var(--acc); border-radius:12px; padding:.9rem 1.2rem; margin:0 0 1.2rem 0; color:#F2F2F2; font-size:1.05rem; }
  .form-label, label { font-size:1.05rem; color:#fff; }
  table { font-size:1.1rem; color:#F0F0F0 !important; }
  .rt-card p, .rt-card li { font-size:1.1rem; }
  .rt-table { width:100%%; border-collapse:collapse; font-variant-numeric:tabular-nums; caption-side:bottom; }
  .rt-table th { font-family:'Barlow Condensed'; font-size:.78rem; letter-spacing:.12em; text-transform:uppercase; color:var(--acc-text); padding:.6rem .7rem; border-bottom:2px solid var(--acc); text-align:left; }
  .rt-table td { padding:.85rem .7rem; border-bottom:1px solid var(--line); color:#F2F2F2; font-size:1.1rem; vertical-align:middle; }
  .rt-table tbody tr:hover { background:var(--line); }
  .rt-t-season { font-family:'Barlow Condensed'; font-size:1.35rem !important; color:#fff; }
  .rt-t-coach { color:#E0E0E0 !important; font-size:1rem !important; }
  .rt-t-num { text-align:right; white-space:nowrap; }
  .rt-t-pct { display:flex; align-items:center; gap:.7rem; }
  .rt-t-bar-wrap { flex:1; height:8px; background:var(--line); border-radius:99px; overflow:hidden; min-width:60px; }
  .rt-t-bar { height:100%%; border-radius:99px; }
  .rt-table caption { color:#D6D6D6; font-size:.85rem; padding-top:.7rem; }
  .rt-card { background:var(--surf); color:#F4F4F4; border:1px solid var(--line); border-radius:6px; padding:1.3rem; height:100%%; border-top:4px solid var(--acc); }
  .rt-card h4 { font-family:'Barlow Condensed'; text-transform:uppercase; }
  .rt-card .tag { display:inline-block; color:var(--acc-text); font-size:.9rem; font-family:'Barlow Condensed'; font-weight:600; }
", "var(--bg)", MUTE, "var(--surf)"),
  sprintf("
  .rt-print-btn, .rt-share-btn { font-family:'Barlow Condensed'; letter-spacing:.06em; text-transform:uppercase; border:1px solid var(--acc); color:#fff; background:transparent; padding:.35rem .9rem; margin-right:auto; }
  .rt-share-btn { margin-right:0; }
  .rt-views-save { display:grid; gap:.3rem; margin-bottom:.6rem; } .rt-views-actions { display:flex; flex-wrap:wrap; gap:.6rem; align-items:flex-start; margin-bottom:.6rem; }
  .modal-content { background:var(--surf); color:#F4F4F4; border:1px solid var(--line); } .modal-header, .modal-footer { border-color:var(--line); } .modal-content h4 { font-family:'Barlow Condensed'; font-size:1.25rem; margin:1rem 0 .4rem; color:#fff; } .modal-content .btn-close { filter:invert(1); } .modal-title { font-family:'Barlow Condensed'; font-size:1.7rem; font-weight:600; color:#fff; }
  .rt-scope { display:flex; flex-wrap:wrap; align-items:baseline; gap:.35rem 1rem; padding:.4rem 1.5rem .2rem; color:#D9D9D9; font-size:.9rem; line-height:1.45; }
  .rt-scope-line { margin:0; }
  .rt-scope-check { color:#fff; font-size:.85rem; padding:.05rem .55rem; border:1px solid var(--line); border-radius:999px; white-space:nowrap; }
  .rt-scope-check::before { content:'\\2713'; color:var(--acc-text); margin-right:.35rem; font-weight:700; }
  .rt-scope-more { margin-left:auto; }
  .rt-scope-more summary { cursor:pointer; color:var(--acc-text); font-weight:600; list-style:none; }
  .rt-scope-more summary::-webkit-details-marker { display:none; }
  .rt-scope-more summary::after { content:' +'; } .rt-scope-more[open] summary::after { content:' \\2212'; }
  .rt-scope-more[open] { flex-basis:100%%; margin-left:0; order:3; }
  .rt-scope-more ul { margin:.5rem 0 .3rem; padding:.7rem 1rem .7rem 2rem; background:var(--surf); border:1px solid var(--line); border-radius:6px; max-width:70ch; }
  .rt-scope-more li { margin:.15rem 0; }
  .rt-share-feedback { align-self:center; color:#fff; font-size:.95rem; }
  .rt-share-feedback.rt-share-error { color:#FFD6D6; }
  .rt-nav-card { display:block; width:100%%; text-align:left; color:#F4F4F4; cursor:pointer; font-weight:400; border:1px solid var(--line); border-top:4px solid var(--acc); }
  .rt-nav-card:hover { border-color:var(--acc); background:var(--bg); color:#fff; }
  .rt-nav-card-body { display:flex; flex-direction:column; align-items:flex-start; gap:.5rem; }
  .rt-nav-card-title { font-family:'Barlow Condensed'; font-size:1.45rem; line-height:1.05; text-transform:uppercase; font-weight:600; color:#fff; }
  .rt-nav-card-text { font-size:1rem; line-height:1.45; color:#F0F0F0; white-space:normal; }
  .rt-nav-card-open { font-family:'Barlow Condensed'; text-transform:uppercase; letter-spacing:.08em; color:var(--acc-text); font-weight:600; margin-top:.25rem; }
  .rt-chart-body { display:flex; flex-direction:column; gap:.9rem; }
  .rt-chart-body > .shiny-plot-output { flex:none; }
  .rt-data { margin:0; border-top:1px solid var(--line); padding-top:.6rem; }
  .rt-data summary { cursor:pointer; color:var(--acc-text); font-size:.95rem; font-weight:600; padding:.3rem 0; list-style:none; display:flex; align-items:baseline; gap:.5rem; }
  .rt-data summary::-webkit-details-marker { display:none; }
  .rt-data summary::before { content:'+'; display:inline-block; width:1rem; text-align:center; font-weight:700; }
  .rt-data[open] summary::before { content:'\\2212'; }
  .rt-data summary:focus-visible { outline:2px solid var(--acc); outline-offset:3px; }
  .rt-data-scroll { overflow:auto; max-height:22rem; margin-top:.5rem; border:1px solid var(--line); border-radius:6px; background:var(--bg); scrollbar-color:var(--line) transparent; scrollbar-width:thin; }
  .rt-data-scroll::-webkit-scrollbar { width:8px; height:8px; } .rt-data-scroll::-webkit-scrollbar-thumb { background:var(--line); border-radius:4px; } .rt-data-scroll::-webkit-scrollbar-track { background:transparent; }
  .rt-data-table { width:100%%; margin:0; border-collapse:collapse; font-size:.92rem; font-variant-numeric:tabular-nums; }
  .rt-data-table caption { caption-side:top; text-align:left; padding:.55rem .75rem; color:#E8E8E8; font-size:.88rem; }
  .rt-data-table th { position:sticky; top:0; background:var(--surf); color:#fff; font-weight:600; text-align:left; padding:.45rem .75rem; border-bottom:1px solid var(--line); white-space:nowrap; }
  .rt-data-table td { padding:.35rem .75rem; border-bottom:1px solid var(--line); white-space:nowrap; }
  .rt-data-table tbody tr:last-child td { border-bottom:0; }
  .rt-wrap .rt-data-table td { white-space:normal; } .rt-wrap .rt-data-table { min-width:0; }
  .rt-data-table th { text-transform:none; letter-spacing:0; font-size:.88rem; }
  /* Wide tables scroll inside their own box on small screens instead of spilling out of the card */
  .rt-panel, .card > .card-body { overflow-x:auto; }
  .rt-panel > table, .card-body > table, .card-body > div > table { min-width:0; }
  .rt-correction-log td, .rt-correction-log th { vertical-align:top; }
  .rt-correction-log td:first-child { white-space:nowrap; }
  .card-header .shiny-text-output { color:inherit; }
  .rt-print { display:none; }
  @media print {
    html body, html body.bslib-page-navbar { background:#fff !important; color:#111 !important; }
    .navbar, .rt-club-bar, .rt-scope, .tab-content, .rt-notice { display:none !important; }
    .rt-print { display:block !important; color:#111; font-family:Inter, sans-serif; padding:0; }
    .rt-print h1 { font-family:'Barlow Condensed'; font-size:26pt; margin:0 0 4pt; color:#111; }
    .rt-print h2 { font-family:'Barlow Condensed'; font-size:13pt; margin:14pt 0 4pt; border-bottom:2pt solid #111; color:#111; }
    .rt-print table { width:100%%; border-collapse:collapse; font-size:10pt; }
    .rt-print td, .rt-print th { border-bottom:1px solid #ccc; padding:3pt 4pt; text-align:left; color:#111; }
    .rt-print .src { font-size:8pt; color:#555; margin-top:12pt; }
    @page { size:A4; margin:14mm; }
  }
  .rt-club-bar { display:flex; align-items:center; justify-content:flex-end; gap:.6rem; padding:.5rem 1.5rem .8rem; }
  .rt-club-bar label { font-family:'Barlow Condensed'; letter-spacing:.08em; text-transform:uppercase; color:#d7d7d7; margin:0; }
  .rt-club-bar .rt-club-pick { width:240px; }
  .rt-club-bar .form-group { margin:0; }
  @media (max-width: 768px) {
  .rt-club-bar { justify-content:stretch; flex-wrap:wrap; padding:.5rem 1rem .8rem; }
  .rt-print-btn, .rt-share-btn { order:3; width:100%%; margin:.4rem 0 0; }
  .rt-scope { padding:.4rem 1rem .2rem; font-size:.88rem; }
  .rt-scope-more { margin-left:0; flex-basis:100%%; }
  .tab-content .tab-pane .bslib-sidebar-layout.bslib-sidebar-layout { display:flex !important; flex-direction:column; }
  .bslib-sidebar-layout > .sidebar { order:-1; width:auto !important; border-right:0 !important; border-bottom:1px solid var(--line) !important; }
  .bslib-sidebar-layout > .collapse-toggle { display:none !important; }
  .rt-club-bar .rt-club-pick { flex:1; width:auto; }
    .rt-sash { display:none; }
    .rt-title, .rt-point { max-width:100%%; }
    .tab-content > .tab-pane { padding:0 1rem 2rem 1rem; }
    .rt-row { grid-template-columns:1fr; gap:.4rem; }
    .rt-row-value { text-align:left; }
    .rt-club-pick { margin:.6rem 0; min-width:0; width:100%%; }
  }
"))))

# ---- 4. Pages (text that depends on the club is drawn by the server) ---------
page_overview <- nav_panel("01 Overview", value = "overview",
  uiOutput("overview_header"),
  uiOutput("overview_kpis"),
  br(),
  layout_columns(col_widths = c(4, 4, 4),
    nav_card("open_team", "02 TEAM", "Where games were won and lost",
                    "Team stats against opponents, ranked across all 18 clubs, plus any club side by side."),
    nav_card("open_quarters", "03 QUARTERS", "When games were won and lost",
                    "Heavy losses against other games, quarter by quarter."),
    nav_card("open_players", "04 PLAYERS", "Who is developing",
                    "Each club's under-23s against every young player in the league."))
)

page_team <- nav_panel("04 Team", value = "team",
  uiOutput("team_header"),
  div(class = "rt-panel", uiOutput("team_rows")),
  br(),
  layout_columns(col_widths = c(4, 4, 4),
    selectInput("compare_club", "Compare with", choices = NULL),
    selectInput("match_stat", "Stat, per game (team minus opponent)", choices = match_stat_choices),
    div()),
  card(full_screen = TRUE, fill = FALSE, card_header(textOutput("match_compare_title", inline = TRUE)),
       card_body(fillable = FALSE, class = "rt-chart-body",
         plotOutput("match_compare_plot", height = "400px", fill = FALSE),
         div(class = "rt-note", uiOutput("match_compare_note")),
         chart_data_details("match_compare_data", sprintf("%d rounds per club: team minus that day's opponent, not head-to-head", DATA_GAMES_PER_CLUB)))),
  br(),
  card(card_header(textOutput("h2h_title", inline = TRUE)), uiOutput("h2h_table")),
  br(),
  p(class = "rt-note", sprintf("League model (%s club-match rows = %s unique matches × two club perspectives, all clubs): each extra inside 50 went with %+.2f points of margin and each extra turnover with %+.2f, holding contested possessions and pressure acts fixed. R-squared 0.52. The mirrored rows are not independent, so this R-squared is descriptive and no independent-row confidence intervals are claimed. Association, not cause.",
                  format(DATA_MATCH_ROWS, big.mark = ","), format(DATA_MATCHES, big.mark = ","),
                  model$estimate[model$term == "inside50s_diff"], model$estimate[model$term == "turnovers_diff"]))
)

page_quarters <- nav_panel("05 Quarters", value = "quarters",
  uiOutput("quarters_header"),
  layout_columns(col_widths = c(6, 6),
    sliderInput("blowout", "Call a loss 'heavy' when it is by this many points or more", min = 20, max = 80, value = 40, step = 5, width = "100%"),
    div(class = "rt-round-slider",
        sliderInput("rounds", "Rounds to include", min = min(club_matches$round_number), max = max(club_matches$round_number),
                    value = range(club_matches$round_number), step = 1, width = "100%"))),
  layout_columns(col_widths = c(7, 5),
    plot_card("Average quarter margin", "quarter_plot", "420px", "quarter_data", "selected rounds and heavy-loss threshold: games and quarter margins"),
    plot_card("Match by match", "margin_plot", "420px", "margin_data", "selected rounds: each game's final margin and result")),
  br(),
  layout_columns(col_widths = c(4, 8),
    div(class = "rt-note", HTML("Average margin in each quarter across the whole 2026 home-and-away season, for both clubs. Above zero = won that quarter on average.<br><br><b style='color:#fff'>Scope:</b> this chart uses the full season, so the sliders above do not change it. Pick the second club on page 04 (Team).")),
    plot_card(textOutput("quarter_compare_title", inline = TRUE),
          "quarter_compare_plot", "360px", "quarter_compare_data", sprintf("full season: %d games per club, average quarter margins", DATA_GAMES_PER_CLUB)))
)

page_players <- nav_panel("06 Players", value = "players",
  page_header("06 / PLAYERS", "Who is winning the ball",
              "The club's under-23s, per full game (adjusted for time on ground), as a percentile of every under-23 in the league with 5+ games."),
  layout_sidebar(
    sidebar = sidebar(width = 280, open = "always",
      selectInput("player", "Player", choices = NULL),
      selectInput("metric", "Game-by-game stat",
                  choices = player_metric_choices),
      div(class = "rt-min-games",
          sliderInput("min_games", "Show players with at least this many games", min = 5, max = 20, value = 5, step = 1)),
      uiOutput("player_card")),
    layout_columns(col_widths = c(6, 6),
      plot_card("Ball-winning vs pressure, league percentile", "scatter_plot", "520px", "scatter_data", "under-23 league percentiles at the selected games minimum"),
      plot_card("Game by game · dashed line = his season average", "trend_plot", "520px", "trend_data", "selected player: per-full-game values by game number, not date")))
)

page_history <- nav_panel("07 Five seasons", value = "history",
  uiOutput("history_header"),
  sliderInput("seasons", "Seasons", min = min(five$season), max = max(five$season), value = range(five$season), step = 1, sep = "", width = "50%"),
  layout_columns(col_widths = c(7, 5),
    plot_card("Average points a game", "five_plot", "400px", "five_data", "selected home-and-away seasons: scoring and record"),
    card(card_header("Record by season"), uiOutput("five_table")))
)

page_demands <- nav_panel("08 Benchmarks", value = "demands",
  page_header("08 / MATCH-STAT BENCHMARKS", "What a real game asks for",
              "Per full game, by position group, 2026. Match statistics only, not physical workload (no GPS). These are targets a training drill can be compared with."),
  layout_columns(col_widths = c(4, 8),
    div(
      selectInput("demand_group", "Position group", choices = c("Midfielders", "Forwards", "Backs", "Rucks")),
      selectInput("demand_club", "Compare with", choices = NULL),
      div(class = "rt-note", uiOutput("demand_help"))),
    plot_card(textOutput("demand_title", inline = TRUE), "demand_plot", "400px", "demand_data", "per-full-game position-group comparison and percentage difference")),
  br(),
  card(card_header(textOutput("demand_table_title", inline = TRUE)), uiOutput("demand_table"))
)

# ---- 08 Check a file (Wave 2) ----
aliases_tbl <- read.csv("data/column_aliases.csv", stringsAsFactors = FALSE)
needs_tbl   <- read.csv("data/page_needs.csv", stringsAsFactors = FALSE)
sample_label <- c("Made-up complete match file" = "sample_matches_full.csv",
                  "Made-up match file with mistakes" = "sample_matches_bad_quarters.csv",
                  "Made-up player file" = "sample_players_renamed.csv")
# ---- Match review page (Wave 3) ----
review_style <- tags$style(HTML("
  .rt-rev-controls { display:grid; grid-template-columns:minmax(0,1fr) auto; gap:1rem; align-items:end; margin-bottom:1rem; }
  .rt-rev-actions { display:flex; gap:.6rem; flex-wrap:wrap; padding-bottom:1rem; }
  .rt-rev-actions .btn { font-family:'Barlow Condensed'; letter-spacing:.05em; text-transform:uppercase; border:1px solid var(--acc); color:#fff; background:transparent; }
  .rt-rev-summary { background:var(--surf); border-left:6px solid var(--acc); border-radius:0 10px 10px 0; padding:.9rem 1.2rem; margin-bottom:1rem; }
  .rt-rev-summary h2 { font-family:'Barlow Condensed'; font-size:1.8rem; margin:0 0 .2rem; color:#fff; }
  .rt-rev-summary p { margin:0; color:#E6E6E6; }
  .rt-rev-grid { display:grid; grid-template-columns:repeat(auto-fit, minmax(min(340px, 100%), 1fr)); gap:1rem; }
  .rt-rev-card { min-width:0; background:var(--surf); border:1px solid var(--line); border-radius:10px; padding:1rem 1.2rem; }
  .rt-rev-card h3 { font-family:'Barlow Condensed'; font-size:1.5rem; margin:0; color:#fff; }
  .rt-rev-score { color:#E6E6E6; margin:.1rem 0 .8rem; }
  .rt-rev-q { display:grid; grid-template-columns:repeat(4, 1fr); gap:.4rem; margin-bottom:.9rem; }
  .rt-rev-q div { border:1px solid var(--line); border-radius:6px; padding:.4rem .5rem; text-align:center; }
  .rt-rev-q span { display:block; font-size:.8rem; color:#D9D9D9; }
  .rt-rev-q strong { font-family:'Barlow Condensed'; font-size:1.4rem; color:#fff; }
  .rt-rev-q .rt-up { border-top:3px solid #3DDC84; } .rt-rev-q .rt-down { border-top:3px solid #FF6B6B; } .rt-rev-q .rt-even { border-top:3px solid var(--line); }
  .rt-rev-two { display:grid; grid-template-columns:1fr 1fr; gap:.8rem; margin-bottom:.6rem; }
  .rt-rev-two h4 { font-size:.95rem; font-weight:600; color:#fff; margin:0 0 .25rem; }
  .rt-rev-two ul { margin:0; padding-left:1.1rem; color:#E6E6E6; font-size:.95rem; }
  .rt-rev-warn { border:1px solid #FFC247; border-radius:6px; padding:.5rem .7rem; color:#fff; margin-bottom:.6rem; }
  .rt-print-mr { display:none; }
  @media print {
    body.rt-printing-matches .rt-print { display:none !important; }
    body.rt-printing-matches .rt-print-mr { display:block !important; color:#111; }
    .rt-print-mr .rt-mr-page { page-break-after:always; break-after:page; }
    .rt-print-mr .rt-mr-page:last-child { page-break-after:auto; break-after:auto; }
    .rt-print-mr h1 { font-family:'Barlow Condensed'; font-size:24pt; margin:0 0 4pt; color:#111; }
    .rt-print-mr h2 { font-family:'Barlow Condensed'; font-size:13pt; margin:12pt 0 4pt; border-bottom:2pt solid #111; color:#111; }
    .rt-print-mr table { width:100%; border-collapse:collapse; font-size:10pt; }
    .rt-print-mr td, .rt-print-mr th { border-bottom:1px solid #ccc; padding:3pt 4pt; text-align:left; color:#111; }
    .rt-print-mr .src { font-size:8pt; color:#555; margin-top:10pt; }
  }
  @media (max-width: 768px) { .rt-rev-controls { grid-template-columns:1fr; } .rt-rev-grid { grid-template-columns:1fr; } }
"))
page_review <- nav_panel("02 Match review", value = "review",
  page_header("02", "Review chosen matches",
              "Pick up to four matches. For each one: the quarters, the stats that were better or worse than this club's usual, and the numbers behind them."),
  div(class = "rt-rev-controls",
    selectizeInput("review_matches", "Matches to review (up to 4)", choices = NULL, multiple = TRUE, width = "100%",
                   options = list(maxItems = 4, placeholder = "Pick a match")),
    div(class = "rt-rev-actions",
      downloadButton("review_csv", "Download CSV", class = "btn"),
      tags$button(type = "button", class = "btn", onclick = "document.body.classList.add('rt-printing-matches'); window.print(); setTimeout(function(){document.body.classList.remove('rt-printing-matches')}, 500);",
                  "Print match review"))),
  uiOutput("review_summary"),
  uiOutput("review_cards"))

# Styles for the Your file page, kept separate from app_style (R limits one sprintf text to 8,192 characters)
file_style <- tags$style(HTML("
  .rt-file-start { display:grid; grid-template-columns:minmax(0,3fr) minmax(0,2fr); gap:1rem; margin-bottom:1.5rem; }
  .rt-file-drop { border:2px dashed var(--line); border-radius:10px; padding:1.2rem 1.4rem .6rem; background:var(--surf); }
  .rt-file-drop:focus-within, .rt-file-drop:hover { border-color:var(--acc); }
  .rt-file-drop .form-label, .rt-file-drop label { font-family:'Barlow Condensed'; font-size:1.3rem; font-weight:600; color:#fff; }
  .rt-file-private { font-size:.92rem; color:#E6E6E6; margin:.2rem 0 .4rem; }
  .rt-file-samples { border:1px solid var(--line); border-radius:10px; padding:1rem 1.2rem; }
  .rt-file-samples-title { margin:0 0 .4rem; color:#fff; font-weight:600; }
  .rt-file-empty { border:1px solid var(--line); border-radius:10px; padding:1.5rem; color:#E6E6E6; text-align:center; }
  .rt-file-verdict { border-left:6px solid var(--line); background:var(--surf); border-radius:0 10px 10px 0; padding:1rem 1.3rem; margin-bottom:1rem; }
  .rt-file-verdict h2 { font-family:'Barlow Condensed'; font-size:2rem; margin:0 0 .25rem; color:#fff; }
  .rt-file-verdict p { margin:0; color:#E6E6E6; }
  .rt-file-verdict.rt-ok { border-left-color:#3DDC84; } .rt-file-verdict.rt-warn { border-left-color:#FFC247; } .rt-file-verdict.rt-bad { border-left-color:#FF6B6B; }
  .rt-file-tiles { display:grid; grid-template-columns:repeat(auto-fit, minmax(190px, 1fr)); gap:.8rem; margin-bottom:1.5rem; }
  .rt-file-tile { background:var(--surf); border:1px solid var(--line); border-top:4px solid var(--line); border-radius:8px; padding:.85rem 1rem; }
  .rt-file-tile.rt-ok { border-top-color:#3DDC84; } .rt-file-tile.rt-warn { border-top-color:#FFC247; } .rt-file-tile.rt-bad { border-top-color:#FF6B6B; opacity:.92; }
  .rt-file-tile-top { display:flex; align-items:center; gap:.45rem; font-size:.9rem; font-weight:600; color:#fff; }
  .rt-file-icon { display:inline-grid; place-items:center; width:1.4rem; height:1.4rem; border-radius:50%; font-weight:700; color:#111; }
  .rt-ok .rt-file-icon { background:#3DDC84; } .rt-warn .rt-file-icon { background:#FFC247; } .rt-bad .rt-file-icon { background:#FF8A8A; }
  .rt-file-tile-page { font-family:'Barlow Condensed'; font-size:1.35rem; font-weight:600; color:#fff; margin:.35rem 0 .2rem; }
  .rt-file-tile-why { font-size:.9rem; line-height:1.4; color:#E6E6E6; margin:0; }
  .rt-file-section { background:var(--surf); border:1px solid var(--line); border-radius:10px; padding:1rem 1.3rem; margin-bottom:1rem; }
  .rt-file-section h3 { font-family:'Barlow Condensed'; font-size:1.45rem; margin:0 0 .5rem; color:#fff; }
  .rt-file-fixes { margin:0 0 .5rem; padding-left:1.3rem; } .rt-file-fixes li { margin:.3rem 0; line-height:1.45; }
  .rt-file-more summary { cursor:pointer; font-weight:600; color:var(--acc-text); }
  .rt-file-more[open] summary { margin-bottom:.7rem; }
  .rt-file-missing { margin:.7rem 0 0; font-size:.92rem; color:#E6E6E6; }
  @media (max-width: 768px) { .rt-file-start { grid-template-columns:1fr; } .rt-file-verdict h2 { font-size:1.6rem; } }
"))

page_file <- nav_panel("03 Your file", value = "file",
  page_header("03", "Check your own file",
              "See which pages of this app your match or player stats could power, and what to fix first."),
  div(class = "rt-file-start",
    div(class = "rt-file-drop",
      fileInput("own_file", "Choose a CSV file", accept = c(".csv", "text/csv"), buttonLabel = "Choose file", placeholder = "No file chosen", width = "100%"),
      p(class = "rt-file-private", "Stays on your device: the file is read in your browser, never uploaded or saved, and is gone when you close the page.")),
    div(class = "rt-file-samples",
      p(class = "rt-file-samples-title", "No file to hand? Try a made-up one:"),
      radioButtons("sample_file", label = NULL, selected = "",
                   choiceNames = c("None", "A complete match file", "A match file with mistakes", "A player file with different column names"),
                   choiceValues = c("", "sample_matches_full.csv", "sample_matches_bad_quarters.csv", "sample_players_renamed.csv")))),
  uiOutput("file_summary"),
  uiOutput("file_pages"),
  uiOutput("file_problems"),
  uiOutput("file_columns"))

page_limits <- nav_panel("09 Straight talk", value = "limits",
  page_header("09 / LIMITS", "What this can't tell you",
              "Public data only. These are questions to check with vision, not answers."),
  layout_columns(col_widths = c(6, 6),
    div(class = "rt-card", h4("Limits"), tags$ul(
      tags$li("No Champion Data pressure rating, GPS or vision."),
      tags$li("Pressure acts are counts, not quality, and are inflated for a side that loses the ball often."),
      tags$li("Per-full-game rates assume output scales with time on ground."),
      tags$li("Match-by-match lines line up rounds, not opponents: two clubs played different teams each round. Real meetings are listed separately."),
      tags$li(sprintf("Player percentiles compare each young player with every under-23 in the league (%d players with 5+ games), not only his own club.", DATA_U23_PLAYERS)),
      tags$li("One season. Descriptive only: association, not cause, and no forecasts."))),
    div(class = "rt-card", h4("Questions for coaches"), tags$ol(
      tags$li("In competitive games, what changes in Q2 and Q3: rotations, stoppage set-ups, or ball use?"),
      tags$li("Which turnovers became opposition scores, and where?"),
      tags$li("For players who dropped late, is it role, load management, or form?")))),
  br(),
  div(class = "rt-card",
    h4("Data scope and correction log"),
    p(sprintf("Scope: %s %d home-and-away, rounds %d–%d, %d clubs, %d unique matches (%d club-match rows), no finals. Data as of: %s", DATA_COMPETITION, DATA_SEASON, DATA_ROUND_MIN, DATA_ROUND_MAX, DATA_CLUBS, DATA_MATCHES, DATA_MATCH_ROWS, DATA_AS_OF)),
    div(class = "rt-data-scroll",
      tags$table(class = "rt-table rt-correction-log",
        tags$caption("Display and method corrections in this build. No change to the bundled CSV files is claimed."),
        tags$thead(tags$tr(tags$th(scope = "col", "Date"), tags$th(scope = "col", "Correction"), tags$th(scope = "col", "What changed"))),
        tags$tbody(
          tags$tr(tags$td("2026-12-28"), tags$td("Territory wording"), tags$td("Removed the unsupported strongest-link headline. The page now reports the observed correlations and warns against a causal reading.")),
          tags$tr(tags$td("2026-12-28"), tags$td("Model scope"), tags$td("Distinguished 414 club-match rows from 207 unique matches. Mirrored rows are not treated as independent evidence.")),
          tags$tr(tags$td("2026-12-28"), tags$td("Access and sharing"), tags$td("Added keyboard section cards, chart table alternatives, chart descriptions and club/tab/filter links. Existing ?club= links remain supported.")),
          tags$tr(tags$td("2026-12-28"), tags$td("Data label"), tags$td("Made the bundled-snapshot limit explicit. Exact match dates are not supplied and are not invented.")))))),
  br(),
  p(class = "rt-note", "Source: AFL official match data via the fitzRoy R package. Metric definitions: docs/metric_dictionary.md.")
)

ui <- page_navbar(
  id = "tabs",
  title = span(style = "font-family:'Barlow Condensed';letter-spacing:.08em",
               span(class = "rt-brand-club", "AFL"), " CLUB INSIGHTS"),
  window_title = "AFL Club Insights",
  theme = theme_app, header = tagList(app_style, file_style, review_style, uiOutput("club_css"),
                   div(class = "rt-club-bar",
                       tags$button(type = "button", class = "btn rt-print-btn", onclick = "window.print()",
                                   `aria-label` = "Print or save this club's one-page review as PDF", "Print club review"),
                       actionButton("open_views", "Saved views", class = "btn rt-share-btn"),
                       actionButton("copy_view", "Copy view link", class = "btn rt-share-btn",
                                    `aria-label` = "Copy a link to this club, section and filter selection"),
                       span(id = "share_status", role = "status", `aria-live` = "polite", `aria-atomic` = "true",
                             uiOutput("share_feedback", inline = TRUE)),
                       tags$label(`for` = "club", "Club"),
                       div(class = "rt-club-pick",
                           selectInput("club", label = NULL, choices = all_clubs, selected = "Richmond", width = "100%"))),
                   scope_bar(), app_js),
  footer = tagList(uiOutput("print_review"), uiOutput("print_matches")),
  fillable = FALSE,
  page_overview, page_review, page_file, page_team, page_quarters, page_players, page_history, page_demands, page_limits
)

# ---- 5. Server -------------------------------------------------------------------
server <- function(input, output, session) {

  # The primary club (falls back to Richmond if the input is empty or unknown)
  club <- reactive({ if (isTruthy(input$club) && input$club %in% all_clubs) input$club else "Richmond" })
  comp <- reactive({
    x <- input$compare_club
    if (isTruthy(x) && x %in% all_clubs && x != club()) x else default_comparison(clubs_by_ladder, club())
  })
  acc  <- reactive(club_accent(colours, club()))
  pal  <- reactive(as.list(colours[colours$team == club(), c("bg", "surface", "line", "pattern", "jersey")]))
  gth  <- reactive(gg_club(pal()$surface, pal()$line))
  ccol <- reactive(comparison_colour(colours, club(), comp()))
  acc_text <- reactive(text_accent(acc(), c(pal()$surface, pal()$bg, pal()$line)))
  ccol_text <- reactive(text_accent(ccol(), c(pal()$surface, pal()$bg, pal()$line)))
  bad  <- reactive(bad_colour(acc()))
  bad_text <- reactive(text_accent(bad(), c(pal()$surface, pal()$bg, pal()$line)))
  short <- reactive(colours$short[colours$team == club()])
  rows <- reactive(club_matches %>% filter(team == club()) %>% arrange(round_number))
  prof <- reactive(club_profile %>% filter(team == club()))
  g <- function(s) { p <- prof(); p[p$stat == s, ] }

  # ---- Shareable club, tab and filters ------------------------------------------
  restore <- reactiveValues(tick = 0, compare = NULL, demand = NULL, player = NULL)
  allowed_tabs <- c("overview", "team", "quarters", "players", "history", "demands", "limits", "file", "review")

  # The static host wraps the app in an iframe, so JavaScript passes the top-level
  # query to Shiny. A bare ?club=Collingwood remains a valid short link.
  observeEvent(input$share_outer_query, once = TRUE, {
    raw <- if (isTruthy(input$share_outer_query)) input$share_outer_query else session$clientData$url_search
    q <- parseQueryString(raw)
    q_club <- shared_value(q$club, all_clubs, "Richmond")
    others <- setdiff(all_clubs, q_club)
    q_tab <- shared_value(q$tab, allowed_tabs, "overview")
    q_compare <- shared_value(q$compare, others, default_comparison(clubs_by_ladder, q_club))
    q_demand <- shared_value(q$demand_club, c("Top four", others), "Top four")
    q_rounds <- shared_range(q$rounds, min(club_matches$round_number), max(club_matches$round_number),
                             range(club_matches$round_number))
    q_seasons <- shared_range(q$seasons, min(five$season), max(five$season), range(five$season))
    q_blowout <- shared_number(q$blowout, 20, 80, 40)
    q_blowout <- 20 + 5 * round((q_blowout - 20) / 5)
    q_min_games <- round(shared_number(q$min_games, 5, 20, 5))

    restore$compare <- list(club = q_club, value = q_compare)
    restore$demand <- list(club = q_club, value = q_demand)
    restore$player <- list(club = q_club, value = q$player)
    updateNavbarPage(session, "tabs", selected = q_tab)
    updateSelectInput(session, "club", selected = q_club)
    updateSelectInput(session, "match_stat", selected = shared_value(q$stat, match_stat_choices, "margin"))
    updateSelectInput(session, "metric", selected = shared_value(q$metric, player_metric_choices, "contested_poss_pfg"))
    updateSelectInput(session, "demand_group", selected = shared_value(q$demand_group, c("Midfielders", "Forwards", "Backs", "Rucks"), "Midfielders"))
    updateSliderInput(session, "rounds", value = q_rounds)
    updateSliderInput(session, "seasons", value = q_seasons)
    updateSliderInput(session, "blowout", value = q_blowout)
    updateSliderInput(session, "min_games", value = q_min_games)
    restore$tick <- restore$tick + 1
  })

  # Comparison dropdowns never offer the primary club. On the first link restore
  # they use the requested values; later club changes keep the usual behaviour.
  observeEvent(list(club(), restore$tick), {
    others <- setdiff(clubs_by_ladder, club())
    target_c <- isolate(restore$compare)
    target_d <- isolate(restore$demand)
    restoring_c <- !is.null(target_c) && identical(target_c$club, club())
    restoring_d <- !is.null(target_d) && identical(target_d$club, club())
    current_c <- isolate(input$compare_club)
    current_d <- isolate(input$demand_club)
    keep <- if (restoring_c && target_c$value %in% others) target_c$value
            else if (isTruthy(current_c) && current_c %in% others) current_c else others[1]
    dkeep <- if (restoring_d && target_d$value %in% c("Top four", others)) target_d$value
             else if (isTruthy(current_d) && current_d %in% c("Top four", others)) current_d else "Top four"
    updateSelectInput(session, "compare_club", choices = sort(others), selected = keep)
    updateSelectInput(session, "demand_club", choices = c("Top four", sort(others)), selected = dkeep)
    isolate({
      if (restoring_c) restore$compare <- NULL
      if (restoring_d) restore$demand <- NULL
    })
  })

  # Player choices follow the club, with an optional player from a shared link.
  observeEvent(list(club(), restore$tick), {
    yc <- young_c()
    target <- isolate(restore$player)
    restoring <- !is.null(target) && identical(target$club, club())
    selected <- if (restoring && isTruthy(target$value) && target$value %in% yc$player_name) target$value else yc$player_name[1]
    updateSelectInput(session, "player", choices = yc$player_name, selected = selected)
    if (restoring) isolate(restore$player <- NULL)
  })

  observeEvent(input$open_team, updateNavbarPage(session, "tabs", selected = "team"))
  observeEvent(input$open_quarters, updateNavbarPage(session, "tabs", selected = "quarters"))
  observeEvent(input$open_players, updateNavbarPage(session, "tabs", selected = "players"))

  # ---- Saved views (Wave 5) ----
  views_state <- reactive({
    sv <- input$saved_views
    list(views = if (is.null(sv$views)) list() else sv$views, storage = if (is.null(sv$storage)) "ok" else sv$storage,
         active = if (is.null(sv$active)) "" else sv$active)
  })
  active_view <- reactive({
    st <- views_state(); hit <- Filter(function(v) identical(v$id, st$active), st$views)
    if (length(hit)) hit[[1]] else NULL
  })
  views_modal <- function() {
    modalDialog(title = "Saved views", easyClose = TRUE, size = "l",
      footer = modalButton("Close"),
      p(class = "rt-note", "A saved view keeps the club, page and filters you have now, with a name and a note. It stays in this browser only: it is not uploaded, and other people can't see it."),
      uiOutput("views_storage"),
      h4("Save this view"),
      div(class = "rt-views-save",
        textInput("view_name", "Name", placeholder = sprintf("e.g. %s quarters review", club()), width = "100%"),
        textAreaInput("view_note", "Note (optional, printed on the club review)", rows = 2, width = "100%",
                      placeholder = "What to look at, who it is for"),
        actionButton("view_save", "Save view", class = "btn rt-share-btn")),
      uiOutput("view_save_msg"),
      uiOutput("views_list"),
      h4("Move views to another computer"),
      div(class = "rt-views-actions",
        actionButton("views_export", "Export views (JSON file)", class = "btn rt-share-btn"),
        fileInput("views_import", NULL, accept = c(".json", "application/json"), buttonLabel = "Import views", placeholder = "No file chosen")),
      uiOutput("views_import_msg"))
  }
  output$views_storage <- renderUI(switch(views_state()$storage,
    blocked = div(class = "rt-rev-warn", "This browser is blocking storage (for example a private window or strict privacy settings), so views can't be saved here. Use \u201cCopy view link\u201d instead."),
    full = div(class = "rt-rev-warn", "This browser's storage for this site is full, so the view was not saved. Delete an old view or export your views first."),
    NULL))
  output$views_list <- renderUI({
    vs <- views_state()$views
    if (!length(vs)) return(tagList(h4("Your views (0)"), p(class = "rt-note", "No saved views yet.")))
    choices <- setNames(vapply(vs, `[[`, "", "id"), vapply(vs, function(v) sprintf("%s (%s)", v$name, v$saved), ""))
    tagList(h4(sprintf("Your views (%d)", length(vs))),
      selectInput("view_pick", NULL, choices = choices, width = "100%"),
      uiOutput("view_pick_note"),
      div(class = "rt-views-actions",
        actionButton("view_open", "Open", class = "btn rt-share-btn"),
        actionButton("view_delete", "Delete", class = "btn rt-share-btn")))
  })
  observeEvent(input$open_views, showModal(views_modal()))
  save_msg <- reactiveVal(NULL); import_msg <- reactiveVal(NULL)
  observeEvent(input$view_save, {
    nm <- trimws(input$view_name)
    if (!nzchar(nm)) { save_msg("Give the view a name first."); return() }
    session$sendCustomMessage("aflViewsSave", list(name = substr(nm, 1, VIEW_NAME_MAX),
                                                   note = substr(input$view_note, 1, VIEW_NOTE_MAX), query = view_query()))
    save_msg(sprintf("Saved \u201c%s\u201d.", substr(nm, 1, VIEW_NAME_MAX)))
  })
  output$view_save_msg <- renderUI({ m <- save_msg(); if (!is.null(m)) p(class = "rt-share-feedback", role = "status", m) })
  output$view_pick_note <- renderUI({
    v <- Filter(function(x) identical(x$id, input$view_pick), views_state()$views)
    if (length(v) && nzchar(v[[1]]$note)) p(class = "rt-note", tags$strong("Note: "), v[[1]]$note)
  })
  observeEvent(input$view_open, {
    v <- Filter(function(x) identical(x$id, input$view_pick), views_state()$views); req(length(v))
    session$sendCustomMessage("aflViewsOpen", list(id = v[[1]]$id, query = clean_view_query(v[[1]]$query)))
  })
  observeEvent(input$view_delete, { req(input$view_pick); session$sendCustomMessage("aflViewsDelete", list(id = input$view_pick)) })
  observeEvent(input$views_export, session$sendCustomMessage("aflViewsExport", list()))
  observeEvent(input$views_import, {
    txt <- paste(readLines(input$views_import$datapath, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
    r <- validate_views(txt); import_msg(r$msg)
    if (r$ok && length(r$views)) session$sendCustomMessage("aflViewsImport", list(views = r$views))
  })
  output$views_import_msg <- renderUI({ m <- import_msg(); if (!is.null(m)) p(class = "rt-share-feedback", role = "status", m) })

  view_query <- reactive({
    one <- function(x, d) if (length(x) == 1 && isTruthy(x)) x else d
    rounds <- if (length(input$rounds) == 2 && all(is.finite(input$rounds))) paste(input$rounds, collapse = "-") else NULL
    seasons <- if (length(input$seasons) == 2 && all(is.finite(input$seasons))) paste(input$seasons, collapse = "-") else NULL
    share_query(list(
      club = club(), tab = one(input$tabs, "overview"), compare = comp(),
      stat = one(input$match_stat, "margin"), blowout = input$blowout,
      rounds = rounds, player = input$player, metric = one(input$metric, "contested_poss_pfg"),
      min_games = input$min_games, seasons = seasons,
      demand_group = one(input$demand_group, "Midfielders"), demand_club = demand_other()))
  })

  # Keep the address bar in step after the first render; copying also forces a
  # final sync so the clipboard link matches the view even if a filter just moved.
  observeEvent(view_query(), {
    session$sendCustomMessage("aflSyncQuery", list(query = view_query()))
  }, ignoreInit = TRUE)

  share_note <- reactiveVal(NULL)
  observeEvent(input$copy_view, {
    q <- view_query()
    session$sendCustomMessage("aflSyncQuery", list(query = q))
    session$sendCustomMessage("aflCopyView", list(query = q))
  })
  observeEvent(input$share_copy_status, {
    share_note(list(status = input$share_copy_status$status))
  })
  observeEvent(view_query(), share_note(NULL), ignoreInit = TRUE)
  output$share_feedback <- renderUI({
    note <- share_note()
    if (is.null(note)) return(NULL)
    copied <- identical(note$status, "copied")
    span(class = if (copied) "rt-share-feedback" else "rt-share-feedback rt-share-error",
         if (copied) "Link copied: club, section and filters." else "Copy failed. Use the link in the browser address bar instead.")
  })

  output$brand <- renderText(short())
  output$club_css <- renderUI({
    a <- acc(); rgb <- paste(grDevices::col2rgb(a)[, 1], collapse = ",")
    jc <- strsplit(colours$jersey[colours$team == club()], "|", fixed = TRUE)[[1]]
    tags$style(HTML(sprintf(paste(
      ":root { --acc:%1$s; --acc-text:%5$s; --on-acc:%2$s; --bad:%3$s; --bs-primary:%1$s; --bs-primary-rgb:%4$s; --bs-link-color:%5$s; --bs-link-hover-color:%5$s; }",
      "html body .navbar { --bs-navbar-active-color:%5$s; --bs-navbar-hover-color:%5$s; --bs-nav-link-hover-color:%5$s; }",
      "html body .navbar .navbar-nav .nav-item .nav-link.active, html body .navbar .navbar-nav .nav-item .nav-link:hover, html body .navbar .navbar-nav .nav-link.active, html body .navbar .navbar-nav .show > .nav-link { color:%5$s !important; border-bottom-color:%1$s !important; }",
      ".navbar .navbar-nav .nav-link.active::after { background:%1$s !important; border-color:%1$s !important; }",
      "html body .rt-club-pick .selectize-control .selectize-input, html body .rt-club-pick .selectize-control .selectize-input.focus, html body .rt-club-pick .selectize-control .selectize-input.dropdown-active { border-color:%1$s !important; box-shadow:none !important; }",
      "html body .selectize-dropdown .active, html body .selectize-dropdown .option.selected { background-color:%1$s !important; color:%2$s !important; }",
      ".selectize-input.focus, .form-control:focus, .form-select:focus { border-color:%1$s !important; box-shadow:0 0 0 .2rem rgba(%4$s,.35) !important; }"),
      a, text_on(a), bad(), rgb, acc_text()),
      sprintf(":root { --bg:%s; --surf:%s; --line:%s; } body, .navbar, .bslib-page-navbar { background:%1$s !important; }", pal()$bg, pal()$surface, pal()$line),
      sprintf(".rt-sash { background:%s !important; box-shadow:0 0 0 3px %s; opacity:1 !important; }", jersey_css(pal()$pattern, jc), a)))
  })

  # ---- Printable one-page club review (shown only when printing) ----
  output$print_review <- renderUI({
    r <- rows(); w <- sum(r$margin > 0); l <- sum(r$margin < 0); d <- sum(r$margin == 0)
    tab <- function(head, body) tags$table(
      tags$thead(tags$tr(lapply(head, function(x) tags$th(scope = "col", x)))),
      tags$tbody(lapply(body, function(x) tags$tr(lapply(x, tags$td)))))
    stats <- lapply(stat_rows, function(x) { row <- g(x[[1]]); list(x[[2]], sprintf("%+.1f", row$avg_diff), paste(ordinal(row$rank_of_18), "of 18")) })
    qs <- quarters_by_team %>% filter(team == club())
    yc <- young_c() %>% arrange(desc(contested_poss_pctile)) %>% head(6)
    fv <- five_c() %>% arrange(desc(season))
    div(class = "rt-print",
      h1(sprintf("%s 2026 club review", club())),
      if (!is.null(active_view()) && nzchar(active_view()$note)) p(tags$strong(sprintf("Note (%s): ", active_view()$name)), active_view()$note),
      p(sprintf("%d wins, %d losses%s, %s on the ladder (home-and-away).", w, l, if (d) sprintf(", %d draw%s", d, if (d > 1) "s" else "") else "",
                ordinal(match(club(), clubs_by_ladder)))),
      h2("Team stats: club minus opponent, average a game"),
      tab(c("Stat", "Average difference", "Rank (1 = highest)"), stats),
      h2("Quarters: average margin"),
      tab(c("Quarter", "Average margin", "Quarters won"),
          lapply(seq_len(nrow(qs)), function(i) list(toupper(sub("_margin", "", qs$quarter[i])), sprintf("%+.1f", qs$avg_margin[i]), sprintf("%d of %d", qs$quarters_won[i], qs$games[i])))),
      h2("Under-23s: top 6 by contested possessions (league percentile)"),
      if (nrow(yc)) tab(c("Player", "Games", "Contested", "Pressure", "Disposals"),
          lapply(seq_len(nrow(yc)), function(i) list(yc$player_name[i], yc$games[i], yc$contested_poss_pctile[i], yc$pressure_acts_pctile[i], yc$disposals_pctile[i])))
      else p("No under-23 players with 5+ games."),
      h2("Five seasons"),
      tab(c("Season", "Ladder", "W-L-D", "Percentage"),
          lapply(seq_len(nrow(fv)), function(i) list(fv$season[i], ordinal(fv$ladder[i]), sprintf("%d-%d-%d", fv$wins[i], fv$losses[i], fv$draws[i]), sprintf("%.1f%%", fv$percentage[i])))),
      tagList(
        p(class = "src", "Source: official AFL match and player statistics via the fitzRoy R package. Home-and-away games only. Descriptive figures, not forecasts. Percentiles compare with every under-23 in the league with 5+ games. Made with AFL Club Insights."),
        p(class = "src", sprintf("Scope: %s %d home-and-away, rounds %d–%d, %d clubs, %d unique matches (%d club-match rows), no finals. Data as of: %s Corrections and metric definitions: in-app 09 Straight talk.",
                                 DATA_COMPETITION, DATA_SEASON, DATA_ROUND_MIN, DATA_ROUND_MAX, DATA_CLUBS,
                                 DATA_MATCHES, DATA_MATCH_ROWS, DATA_AS_OF))))
  })

  # ---- 08 Check a file ----
  own_data <- reactive({
    if (isTruthy(input$own_file)) {
      d <- tryCatch(read.csv(input$own_file$datapath, check.names = FALSE, colClasses = "character", na.strings = c("", "NA")),
                    error = function(e) structure(list(msg = conditionMessage(e)), class = "read_error"))
      list(name = input$own_file$name, data = d)
    } else NULL
  })
  # Uploading a file clears any sample choice, so the page shows one file at a time
  observeEvent(input$own_file, updateRadioButtons(session, "sample_file", selected = ""))
  own_data_now <- reactive({
    if (isTruthy(input$sample_file)) list(name = names(sample_label)[sample_label == input$sample_file],
                                          data = read.csv(file.path("data/samples", input$sample_file), check.names = FALSE,
                                                          colClasses = "character", na.strings = c("", "NA")))
    else own_data()
  })
  report_now <- reactive({
    od <- own_data_now(); req(od)
    if (inherits(od$data, "read_error") || !is.data.frame(od$data) || !nrow(od$data)) return(NULL)
    file_report(od$data, aliases_tbl, needs_tbl)
  })
  output$file_summary <- renderUI({
    od <- own_data_now()
    if (is.null(od)) return(div(class = "rt-file-empty", p("Choose a file, or try one of the made-up files, and the results appear here.")))
    if (inherits(od$data, "read_error")) return(div(class = "rt-file-verdict rt-bad", h2("This file could not be read"),
      p(sprintf("Save it as CSV (comma separated) and try again. Details: %s", od$data$msg))))
    r <- report_now()
    if (is.null(r)) return(div(class = "rt-file-verdict rt-bad", h2("This file has no data rows"),
      p("Check that the first row holds the column names and the rows below hold the data.")))
    ready <- sum(r$pages$supported == "Yes"); fixable <- sum(r$pages$supported == "Partly"); n <- nrow(r$pages)
    head <- if (ready == n) sprintf("Your file can power all %d pages", n)
            else if (ready + fixable == 0) "Your file can't power any page yet"
            else if (ready == 0) sprintf("Fix %s and your file can power %d of %d pages", if (fixable == 1) "one thing" else "a few things", fixable, n)
            else sprintf("Your file can power %d of %d pages%s", ready, n, if (fixable) sprintf(", and %d more after a fix", fixable) else "")
    found <- sum(r$status$status != "Not supplied")
    div(class = paste("rt-file-verdict", if (ready + fixable == 0) "rt-bad" else if (fixable) "rt-warn" else "rt-ok"),
        h2(head), p(sprintf("%s: %d rows and %d columns. %d of the %d stats this app uses were found.", od$name, r$rows, r$cols, found, nrow(r$status))))
  })
  output$file_pages <- renderUI({
    r <- report_now(); req(r)
    state <- c(Yes = "Ready", Partly = "Needs a fix", No = "Missing data")
    cls <- c(Yes = "rt-ok", Partly = "rt-warn", No = "rt-bad")
    icon <- c(Yes = "\u2713", Partly = "!", No = "\u2715")
    div(class = "rt-file-tiles", role = "list", `aria-label` = "Pages this file could power",
      lapply(seq_len(nrow(r$pages)), function(i) {
        v <- r$pages$supported[i]
        div(class = paste("rt-file-tile", cls[[v]]), role = "listitem",
            div(class = "rt-file-tile-top", span(class = "rt-file-icon", `aria-hidden` = "true", icon[[v]]), span(class = "rt-file-state", state[[v]])),
            div(class = "rt-file-tile-page", r$pages$page[i]),
            p(class = "rt-file-tile-why", r$pages$detail[i]))
      }))
  })
  output$file_problems <- renderUI({
    r <- report_now(); req(r)
    items <- list()
    if (!is.null(r$quarters) && nrow(r$quarters)) for (k in seq_len(nrow(r$quarters))) { q <- r$quarters[k, ]
      items[[length(items) + 1]] <- tags$li(sprintf("Row %d (%s, round %s): the quarters add up to %g, but the final score is %g.", q$row, q$team, q$round, q$quarters_add_to, q$final_score)) }
    if (!is.null(r$unpaired) && nrow(r$unpaired)) for (k in seq_len(nrow(r$unpaired))) { u <- r$unpaired[k, ]
      items[[length(items) + 1]] <- tags$li(sprintf("Row %d: %s v %s in round %s has no row for %s. Add it so the Team page can compare the two clubs.", u$row, u$team, u$opponent, u$round, u$opponent)) }
    un <- r$status[r$status$status == "Unusable", ]
    for (k in seq_len(nrow(un))) items[[length(items) + 1]] <- tags$li(sprintf("%s (column \u201c%s\u201d): %s. Replace them with numbers or leave them blank.", un$label[k], un$file_column[k], un$detail[k]))
    pt <- r$status[r$status$status == "Partly supplied", ]
    for (k in seq_len(nrow(pt))) items[[length(items) + 1]] <- tags$li(sprintf("%s (column \u201c%s\u201d): %s. Fill them in if you can.", pt$label[k], pt$file_column[k], sub(" \\(shown as missing, not zero\\)", "", pt$detail[k])))
    if (!length(items)) return(div(class = "rt-file-section", h3("Nothing to fix"), p("Every stat that was found is complete, the quarter scores add up and every match has both clubs.")))
    div(class = "rt-file-section", h3(sprintf("Fix %s first", if (length(items) == 1) "this" else sprintf("these %d things", length(items)))),
        tags$ol(class = "rt-file-fixes", items),
        if (nrow(pt)) p(class = "rt-note", "Blank cells are shown as missing, never counted as zero."))
  })
  output$file_columns <- renderUI({
    r <- report_now(); req(r)
    st <- r$status; got <- st[st$status != "Not supplied", ]; miss <- st$label[st$status == "Not supplied"]
    tags$details(class = "rt-file-section rt-file-more",
      tags$summary(sprintf("How your columns were read (%d matched, %d not in your file)", nrow(got), length(miss))),
      div(class = "rt-wrap", accessible_table(setNames(got[, c("file_column", "label", "status", "detail")], c("Your column", "Read as", "Status", "Detail")),
          "Columns in your file that matched a stat this app uses.")),
      if (length(miss)) p(class = "rt-file-missing", tags$strong("Not in your file: "), paste(miss, collapse = ", ")))
  })

  # ---- 09 Match review ----
  observeEvent(club(), {
    ch <- match_choices(club_matches, club())
    updateSelectizeInput(session, "review_matches", choices = ch, selected = unname(ch[1:3]), server = FALSE)
  })
  reviews <- reactive({
    ids <- input$review_matches
    if (!length(ids)) return(list())
    Filter(Negate(is.null), lapply(head(ids, 4), function(id) review_one(club_matches, club(), id)))
  })
  output$review_summary <- renderUI({
    rv <- reviews()
    if (!length(rv)) return(div(class = "rt-file-empty", p("Pick at least one match above to see its review.")))
    w <- sum(vapply(rv, function(m) m$margin > 0, logical(1))); l <- sum(vapply(rv, function(m) m$margin < 0, logical(1)))
    avg <- mean(vapply(rv, function(m) m$margin, numeric(1)))
    div(class = "rt-rev-summary",
        h2(sprintf("%s: %d match%s reviewed", club(), length(rv), if (length(rv) > 1) "es" else "")),
        p(sprintf("%d won, %d lost%s. Average margin %+.1f points. Stats are %s minus the opponent in that match; \u201cusual\u201d means %s's own season average.",
                  w, l, if (length(rv) - w - l) sprintf(", %d drawn", length(rv) - w - l) else "", avg, club(), club())))
  })
  output$review_cards <- renderUI({
    rv <- reviews(); req(length(rv))
    div(class = "rt-rev-grid", lapply(rv, function(m) {
      qbox <- lapply(1:4, function(k) div(class = if (m$quarters[k] > 0) "rt-up" else if (m$quarters[k] < 0) "rt-down" else "rt-even",
                                          span(paste("Qtr", k)), strong(sprintf("%+d", m$quarters[k]))))
      t <- m$table; t$change <- ifelse(t$better == "neutral", "\u2014", ifelse((t$vs_average > 0) == (t$better == "high"), "Better", ifelse(t$vs_average == 0, "Same", "Worse")))
      div(class = "rt-rev-card",
        h3(sprintf("Round %d v %s", m$round, m$opponent)),
        p(class = "rt-rev-score", sprintf("%s %d to %d (%s)", if (m$margin > 0) "Won" else if (m$margin < 0) "Lost" else "Drew", m$score, m$opp_score, sprintf("%+d", m$margin))),
        div(class = "rt-rev-q", role = "list", `aria-label` = "Quarter margins", qbox),
        if (!m$quarters_ok) div(class = "rt-rev-warn", sprintf("Check this match: the quarter margins add up to %+d, not %+d.", sum(m$quarters), m$margin)),
        div(class = "rt-rev-two",
          div(h4("Better than usual"), tags$ul(lapply(m$best, tags$li))),
          div(h4("Worse than usual"), tags$ul(lapply(m$worst, tags$li)))),
        tags$details(class = "rt-data", tags$summary("View the numbers"),
          div(class = "rt-data-scroll rt-wrap", accessible_table(
            setNames(t[, c("stat", "this_match", "season_avg", "vs_average", "change")], c("Stat", "This match", "Usual (season average)", "Difference", "For the club")),
            sprintf("%s round %d v %s: club minus opponent, compared with the club's season average. Pressure acts are not marked better or worse.", club(), m$round, m$opponent)))))
    }))
  })
  output$review_csv <- downloadHandler(
    filename = function() sprintf("%s_match_review.csv", gsub("[^A-Za-z]+", "_", club())),
    content = function(file) {
      rv <- reviews(); req(length(rv))
      writeLines(review_csv_lines(rv, club(), sprintf("%s %d home-and-away, %d unique matches in the data set; source: official AFL stats via fitzRoy. %s", DATA_COMPETITION, DATA_SEASON, DATA_MATCHES, DATA_AS_OF)), file)
    })
  output$print_matches <- renderUI({
    rv <- reviews(); if (!length(rv)) return(NULL)
    summary_page <- div(class = "rt-mr-page",
      h1(sprintf("%s: match review", club())),
      p(sprintf("%d match%s, %s %d home-and-away. Stats are %s minus the opponent; \u201cusual\u201d is %s's season average.",
                length(rv), if (length(rv) > 1) "es" else "", DATA_COMPETITION, DATA_SEASON, club(), club())),
      tags$table(tags$thead(tags$tr(tags$th(scope = "col", "Round"), tags$th(scope = "col", "Opponent"), tags$th(scope = "col", "Score"),
                                    tags$th(scope = "col", "Margin"), tags$th(scope = "col", "Better than usual"), tags$th(scope = "col", "Worse than usual"))),
        tags$tbody(lapply(rv, function(m) tags$tr(tags$td(m$round), tags$td(m$opponent), tags$td(sprintf("%d to %d", m$score, m$opp_score)),
                                                 tags$td(sprintf("%+d", m$margin)), tags$td(paste(m$best, collapse = ", ")), tags$td(paste(m$worst, collapse = ", ")))))),
      p(sprintf("Average margin across these matches: %+.1f points.", mean(vapply(rv, function(m) m$margin, numeric(1))))),
      p(class = "src", sprintf("Source: official AFL statistics via fitzRoy. Descriptive only, not a forecast. %s", DATA_AS_OF)))
    div(class = "rt-print-mr", summary_page, lapply(rv, function(m) {
      t <- m$table
      div(class = "rt-mr-page",
        h1(sprintf("%s v %s, round %d", club(), m$opponent, m$round)),
        p(sprintf("%s %d to %d. Quarter margins: %s.", if (m$margin > 0) "Won" else if (m$margin < 0) "Lost" else "Drew", m$score, m$opp_score,
                  paste(sprintf("Q%d %+d", 1:4, m$quarters), collapse = ", "))),
        h2("Better and worse than usual"),
        p(sprintf("Better: %s. Worse: %s.", paste(m$best, collapse = ", "), paste(m$worst, collapse = ", "))),
        h2("The numbers (club minus opponent)"),
        tags$table(tags$thead(tags$tr(tags$th(scope = "col", "Stat"), tags$th(scope = "col", "This match"), tags$th(scope = "col", "Season average"), tags$th(scope = "col", "Difference"))),
          tags$tbody(lapply(seq_len(nrow(t)), function(i) tags$tr(tags$td(t$stat[i]), tags$td(t$this_match[i]), tags$td(t$season_avg[i]), tags$td(sprintf("%+.1f", t$vs_average[i])))))),
        p(class = "src", sprintf("Source: official AFL statistics via fitzRoy. %s %d home-and-away. Descriptive only, not a forecast. %s", DATA_COMPETITION, DATA_SEASON, DATA_AS_OF)))
    }))
  })

  # ---- Overview ----
  output$overview_header <- renderUI({
    r <- rows(); w <- sum(r$margin > 0); l <- sum(r$margin < 0); d <- sum(r$margin == 0)
    rank_pos <- match(club(), clubs_by_ladder)
    title <- if (club() == "Richmond") "Lost the ball, not the effort" else paste(club(), "2026")
    page_header("01 / OVERVIEW", title,
                sprintf("%s 2026: %d wins, %d losses%s, %s on the ladder. Where the games went, quarter by quarter and stat by stat.",
                        club(), w, l, if (d) sprintf(", %d draw%s", d, if (d > 1) "s" else "") else "", ordinal(rank_pos)))
  })
  output$overview_kpis <- renderUI({
    r <- rows(); heavy <- r %>% filter(margin <= -40)
    q_heavy <- sum(as.matrix(heavy[, c("q1_margin", "q2_margin", "q3_margin", "q4_margin")]) > 0)
    cp <- g("contested_poss"); to <- g("turnovers")
    div(class = "rt-scoreboard",
      kpi(sprintf("%+.1f", cp$avg_diff), sprintf("Contested possession difference a game (%s of 18)", ordinal(cp$rank_of_18))),
      kpi(sprintf("%+.1f", to$avg_diff), sprintf("Turnovers vs opponents a game (%s)",
          if (to$rank_of_18 == 1) "most in the league" else if (to$rank_of_18 == 18) "fewest in the league" else paste(ordinal(to$rank_of_18), "most of 18"))),
      kpi(if (nrow(heavy)) q_heavy else "–",
          if (nrow(heavy)) sprintf("Quarters won in the %d loss%s by 40+ (of %d)", nrow(heavy), if (nrow(heavy) > 1) "es" else "", 4 * nrow(heavy))
          else "No losses by 40+ this season"),
      kpi(sum(r$margin > 0), "Wins (home-and-away)"))
  })

  # ---- Team ----
  output$team_header <- renderUI(page_header("04 / TEAM", "Where the games went",
    sprintf("%s minus opponent, average per game. Rank is out of 18 clubs (1 = highest number; tied clubs share a rank).", club())))
  output$team_rows <- renderUI({
    lapply(stat_rows, function(s) {
      row <- g(s[[1]]); v <- row$avg_diff; rk <- row$rank_of_18
      rank_text <- if (s[[1]] %in% c("turnovers", "pressure_acts")) paste(ordinal(rk), "most") else paste(ordinal(rk), "of 18")
      sentence <- sprintf(if (v >= 0) s[[3]] else s[[4]], format(abs(v), nsmall = 1))
      if (s[[1]] == "turnovers" && rk == 1) sentence <- sub("\\.$", ", the most in the league.", sentence)
      is_bad <- switch(s[[5]], high = v < 0, low = v > 0, neutral = FALSE)
      finding_row(s[[2]], sentence, sprintf("%+.1f", v), rank_text, bad = is_bad)
    })
  })
  output$match_compare_title <- renderText(sprintf("Match by match: %s vs %s (rounds lined up, not a head-to-head)", club(), comp()))
  match_compare_data <- reactive({
    d <- club_matches %>% filter(team %in% c(club(), comp())) %>%
      mutate(team = factor(team, levels = c(club(), comp())))
    d <- d %>% arrange(team, round_number) %>%
      select(round_number, team, opponent, all_of(input$match_stat))
    names(d) <- c("Round", "Club", "Opponent", stat_label(input$match_stat))
    d
  })
  match_alt <- reactive(sprintf(
    "Line chart. %s and %s, %s per game (team minus opponent), 2026 home-and-away rounds %d to %d. Positive means ahead. Each club has %d games. Rounds are lined up, not head-to-head; the clubs usually faced different opponents. A data table follows.",
    club(), comp(), tolower(stat_label(input$match_stat)), DATA_ROUND_MIN, DATA_ROUND_MAX, nrow(rows())))
  output$match_compare_plot <- renderPlot({
    d <- match_compare_data()
    ggplot(d, aes(Round, .data[[stat_label(input$match_stat)]], colour = Club, shape = Club, linetype = Club)) +
      geom_hline(yintercept = 0, colour = WHITE, linewidth = .5) +
      geom_line(linewidth = 1.1) + geom_point(size = 2.8) +
      scale_colour_manual(values = setNames(c(acc(), ccol()), c(club(), comp()))) +
      scale_shape_manual(values = setNames(c(16, 17), c(club(), comp()))) +
      scale_linetype_manual(values = setNames(c("solid", "22"), c(club(), comp()))) +
      scale_x_continuous(breaks = seq(DATA_ROUND_MIN, DATA_ROUND_MAX, 2)) +
      labs(x = "Round", y = paste(stat_label(input$match_stat), "(team minus opponent)")) + gth()
  }, alt = match_alt, bg = "transparent", res = 110)
  output$match_compare_data <- renderUI(accessible_table(
    match_compare_data(),
    sprintf("%s vs %s by round, 2026. Values are team minus that day's opponent, not head-to-head margins.", club(), comp())))
  output$match_compare_note <- renderUI({
    s <- club_matches %>% filter(team %in% c(club(), comp())) %>%
      group_by(team) %>% summarise(avg = mean(.data[[input$match_stat]]), above = sum(.data[[input$match_stat]] > 0), n = n())
    a <- s[s$team == club(), ]; o <- s[s$team == comp(), ]
    HTML(sprintf("Season average: <b style='color:%s'>&#9679; %s %+.1f</b> (ahead in %d of %d games) · <b style='color:%s'>&#9650; %s %+.1f</b> (ahead in %d of %d). Each point is one game: the team's number minus its opponent's that day. The two clubs played different opponents each round.",
                 acc_text(), club(), a$avg, a$above, a$n, ccol_text(), comp(), o$avg, o$above, o$n))
  })
  output$h2h_title <- renderText(sprintf("Head-to-head: when %s actually played %s", club(), comp()))
  output$h2h_table <- renderUI({
    h <- head_to_head(club_matches, club(), comp())
    if (!nrow(h)) return(p(class = "rt-note", style = "padding:1rem", sprintf("%s and %s did not meet in the 2026 home-and-away season.", club(), comp())))
    rws <- lapply(seq_len(nrow(h)), function(i) {
      r <- h[i, ]; col <- if (r$margin > 0) acc_text() else if (r$margin < 0) ccol_text() else WHITE
      tags$tr(tags$td(class = "rt-t-season", paste("Round", r$round_number)),
              tags$td(class = "rt-t-num", sprintf("%d – %d", r$score, r$opp_score)),
              tags$td(class = "rt-t-num", style = sprintf("color:%s;font-weight:600", col),
                      sprintf("%+d %s", r$margin, if (r$margin > 0) paste("·", club(), "won") else if (r$margin < 0) paste("·", comp(), "won") else "· draw")),
              tags$td(class = "rt-t-num", sprintf("%+d / %+d / %+d / %+d", r$q1_margin, r$q2_margin, r$q3_margin, r$q4_margin)))
    })
    tags$table(class = "rt-table",
      tags$caption(sprintf("Real meetings only, seen from %s's side. Margins are %s's score minus %s's.", club(), club(), comp())),
      tags$thead(tags$tr(tags$th(scope = "col", "Game"), tags$th(scope = "col", class = "rt-t-num", paste(short(), "– opponent")),
                         tags$th(scope = "col", class = "rt-t-num", "Margin"), tags$th(scope = "col", class = "rt-t-num", "Quarter margins Q1/Q2/Q3/Q4"))),
      tags$tbody(rws))
  })

  # ---- Quarters ----
  output$quarters_header <- renderUI({
    if (club() == "Richmond") page_header("05 / QUARTERS", "Blowouts all game. Close games slip mid-game.",
      "Average quarter margin. Heavy losses were lost in every quarter; closer games were lost in Q2 and Q3.")
    else page_header("05 / QUARTERS", "When the games were won and lost",
      sprintf("%s's average quarter margin, heavy losses against all other games.", club()))
  })
  match_sel <- reactive({
    rows() %>% filter(between(round_number, input$rounds[1], input$rounds[2])) %>%
      mutate(game_type = ifelse(margin <= -input$blowout, paste0("Lost by ", input$blowout, "+"), "Other games"))
  })
  quarter_data <- reactive({
    d <- match_sel()
    if (!nrow(d)) return(data.frame(Group = character(), Quarter = character(), Games = integer(),
                                    `Average margin` = numeric(), check.names = FALSE))
    d %>% pivot_longer(c(q1_margin, q2_margin, q3_margin, q4_margin), names_to = "quarter", values_to = "q_margin") %>%
      group_by(game_type, quarter) %>% summarise(Games = n(), `Average margin` = mean(q_margin), .groups = "drop") %>%
      mutate(Quarter = toupper(sub("_margin", "", quarter))) %>%
      select(Group = game_type, Quarter, Games, `Average margin`) %>% arrange(Group, Quarter)
  })
  quarter_alt <- reactive({
    groups <- quarter_data() %>% distinct(Group, Games)
    desc <- if (nrow(groups)) paste(sprintf("%s: %d games", groups$Group, groups$Games), collapse = "; ") else "no games in this filter"
    sprintf("Bar chart. Average margin in each quarter for %s, rounds %d to %d. %s. Above zero means the quarter was won on average. A data table follows.",
            club(), input$rounds[1], input$rounds[2], desc)
  })
  output$quarter_plot <- renderPlot({
    q <- quarter_data()
    validate(need(nrow(q) > 0, "No games in the chosen rounds. Widen the round range to see this chart."))
    q <- q %>% mutate(GroupLabel = paste0(Group, " (", Games, ")"),
                      label_text = ifelse(grepl("^Lost", Group), text_on(bad()), text_on(acc())))
    fills <- setNames(ifelse(grepl("^Lost", q$Group), bad(), acc()), q$GroupLabel)[!duplicated(q$GroupLabel)]
    q %>% ggplot(aes(Quarter, `Average margin`, fill = GroupLabel)) +
      geom_col(position = position_dodge(.75), width = .7) +
      geom_hline(yintercept = 0, colour = MUTE) +
      geom_label(aes(label = sprintf("%+.1f", `Average margin`), vjust = ifelse(`Average margin` < 0, 1.4, -.5), colour = label_text),
                   position = position_dodge(.75), size = 4.5, linewidth = 0,
                   label.padding = grid::unit(0.12, "lines"), show.legend = FALSE) +
      scale_fill_manual(values = fills) + scale_colour_identity() +
      scale_y_continuous(expand = expansion(mult = c(.15, .2))) +
      guides(fill = guide_legend(nrow = 2)) +
      labs(x = NULL, y = "Quarter margin (points)") + gth()
  }, alt = quarter_alt, bg = "transparent", res = 110)
  output$quarter_data <- renderUI(accessible_table(
    quarter_data(), sprintf("%s quarter-margin averages for the selected rounds and heavy-loss threshold.", club())))

  margin_data <- reactive({
    d <- match_sel()
    if (!nrow(d)) return(data.frame(Round = integer(), Opponent = character(), Margin = integer(), Result = character()))
    d %>% arrange(round_number) %>%
      transmute(Round = round_number, Opponent = opponent, Margin = margin,
                Result = ifelse(margin > 0, "Win", ifelse(margin <= -input$blowout, "Heavy loss", "Loss / draw")))
  })
  margin_alt <- reactive({
    d <- margin_data()
    sprintf("Column chart. %s final margin by round for %d selected games, rounds %d to %d: %d wins, %d losses or draws, and %d losses by %d points or more. Zero is a draw. A data table follows.",
            club(), nrow(d), input$rounds[1], input$rounds[2], sum(d$Result == "Win"),
            sum(d$Result == "Loss / draw"), sum(d$Result == "Heavy loss"), input$blowout)
  })
  output$margin_plot <- renderPlot({
    d <- margin_data()
    validate(need(nrow(d) > 0, "No games in the chosen rounds. Widen the round range to see this chart."))
    d %>% mutate(Result = factor(Result, levels = c("Win", "Loss / draw", "Heavy loss"))) %>%
      ggplot(aes(Round, Margin, fill = Result)) + geom_col(width = .8) +
      geom_hline(yintercept = 0, colour = MUTE) +
      scale_fill_manual(values = c("Win" = acc(), "Loss / draw" = "#5BC8FF", "Heavy loss" = bad()), drop = FALSE) +
      theme(legend.text = element_text(size = 12)) +
      labs(x = "Round", y = "Margin") + gth()
  }, alt = margin_alt, bg = "transparent", res = 110)
  output$margin_data <- renderUI(accessible_table(
    margin_data(), sprintf("%s match margins and results for the selected rounds.", club())))

  output$quarter_compare_title <- renderText(sprintf("Average quarter margin: %s vs %s (full season)", club(), comp()))
  quarter_compare_data <- reactive({
    d <- club_matches %>% filter(team %in% c(club(), comp())) %>%
      pivot_longer(c(q1_margin, q2_margin, q3_margin, q4_margin), names_to = "quarter", values_to = "q_margin") %>%
      group_by(team, quarter) %>% summarise(Games = n(), `Average margin` = mean(q_margin), .groups = "drop") %>%
      mutate(Team = factor(team, levels = c(club(), comp())), Quarter = toupper(sub("_margin", "", quarter)))
    d %>% select(Team, Quarter, Games, `Average margin`) %>% arrange(Team, Quarter)
  })
  quarter_compare_alt <- reactive(sprintf(
    "Grouped bar chart. Full-season average margin by quarter: %s against %s. Each club has %d games. This chart ignores the round and heavy-loss sliders. Above zero means the quarter was won on average. A data table follows.",
    club(), comp(), DATA_GAMES_PER_CLUB))
  output$quarter_compare_plot <- renderPlot({
    d <- quarter_compare_data() %>% mutate(label_text = ifelse(Team == club(), text_on(acc()), text_on(ccol())))
    d %>% ggplot(aes(Quarter, `Average margin`, fill = Team)) +
      geom_col(position = position_dodge(.75), width = .7) +
      geom_hline(yintercept = 0, colour = WHITE) +
      geom_label(aes(label = sprintf("%+.1f", `Average margin`), vjust = ifelse(`Average margin` < 0, 1.4, -.5), colour = label_text),
                   position = position_dodge(.75), size = 4.2, linewidth = 0,
                   label.padding = grid::unit(0.12, "lines"), show.legend = FALSE) +
      scale_fill_manual(values = setNames(c(acc(), ccol()), c(club(), comp()))) + scale_colour_identity() +
      scale_y_continuous(expand = expansion(mult = c(.15, .2))) +
      guides(fill = guide_legend(nrow = 2)) +
      labs(x = NULL, y = "Quarter margin (points)") + gth()
  }, alt = quarter_compare_alt, bg = "transparent", res = 110)
  output$quarter_compare_data <- renderUI(accessible_table(
    quarter_compare_data(), sprintf("Full-season average quarter margins: %s and %s, %d games each.", club(), comp(), DATA_GAMES_PER_CLUB)))

  # ---- Players and Five seasons: every club has its own rows ----
  young_c <- reactive(young %>% filter(team == club()))
  five_c  <- reactive(five %>% filter(club == club()))
  output$players_notice <- renderUI(NULL)  # kept for compatibility: no Richmond-only banner
  output$history_header <- renderUI({
    d <- five_c() %>% arrange(season); first <- d[1, ]; last <- d[nrow(d), ]; best <- d[which.min(d$ladder), ]
    title <- if (club() == "Richmond") "From finals to the rebuild" else sprintf("%s since %d", club(), first$season)
    point <- sprintf("Home-and-away results, %d to %d. Best finish: %s in %d (%d wins). Scoring went from %.0f to %.0f points a game; %d ended %s.",
                     first$season, last$season, ordinal(best$ladder), best$season, best$wins,
                     first$avg_for, last$avg_for, last$season, ordinal(last$ladder))
    page_header("07 / CONTEXT", title, point)
  })

  scatter_data <- reactive({
    selected <- if (isTruthy(input$player)) input$player else ""
    young_c() %>% filter(games >= input$min_games) %>% mutate(sel = player_name == selected)
  })
  scatter_alt <- reactive({
    d <- scatter_data()
    selected <- if (isTruthy(input$player)) input$player else "no player"
    sprintf("Scatter plot. %d %s under-23 players with at least %d games. Horizontal axis: pressure acts percentile; vertical axis: contested possessions percentile. Point size is games. %s is highlighted when included. Dashed lines mark the 50th percentiles. A data table follows.",
            nrow(d), club(), input$min_games, selected)
  })
  output$scatter_plot <- renderPlot({
    validate(need(nrow(young_c()) > 0, sprintf("No under-23 player records are available for %s.", club())))
    d <- scatter_data() %>% mutate(label_col = ifelse(sel, acc_text(), ccol_text()))
    validate(need(nrow(d) > 0, sprintf("No %s under-23 players have %d or more games. Lower the games filter.", club(), input$min_games)))
    d %>% ggplot(aes(pressure_acts_pctile, contested_poss_pctile)) +
      geom_hline(yintercept = 50, colour = "#555555", linetype = "dashed") + geom_vline(xintercept = 50, colour = "#555555", linetype = "dashed") +
      geom_point(aes(size = games, colour = sel), alpha = .9) +
      geom_text_repel(aes(label = sub(".* ", "", player_name)), colour = d$label_col, size = 3.4, seed = 1,
                      box.padding = .35, point.padding = .25, force = 2, max.overlaps = Inf,
                      min.segment.length = .3, segment.colour = "#555555", segment.size = .3) +
      scale_colour_manual(values = c(`TRUE` = acc(), `FALSE` = ccol()), guide = "none") +
      scale_size(range = c(1.8, 4.5), guide = "none") +
      coord_cartesian(xlim = c(0, 100), ylim = c(0, 105)) +
      labs(x = "Pressure acts percentile", y = "Contested possessions percentile") + gth()
  }, alt = scatter_alt, bg = "transparent", res = 110)
  output$scatter_data <- renderUI({
    d <- scatter_data() %>% arrange(desc(games), player_name) %>%
      transmute(Player = player_name, Games = games, `Age at season start` = age,
                `Time on ground (%)` = avg_tog, `Pressure percentile` = pressure_acts_pctile,
                `Contested possession percentile` = contested_poss_pctile,
                `Disposals percentile` = disposals_pctile,
                Selected = ifelse(sel, "Yes", ""))
    accessible_table(d, sprintf("%s under-23 players with %d or more games, league percentiles. Filter: %d+ games.", club(), input$min_games, input$min_games))
  })

  trend_data <- reactive({
    if (!isTruthy(input$player) || !(input$player %in% young_c()$player_name)) return(data.frame())
    d <- by_game %>% filter(team == club(), player_name == input$player) %>% arrange(game_no)
    if (!nrow(d)) return(data.frame())
    out <- data.frame(Game = d$game_no, Round = d$round_number, `Time on ground (%)` = d$tog_pct,
                      Value = d[[input$metric]], check.names = FALSE)
    names(out)[4] <- paste(metric_label(input$metric), "per full game")
    out
  })
  trend_alt <- reactive({
    d <- trend_data()
    selected <- if (isTruthy(input$player)) input$player else "the selected player"
    if (!nrow(d)) return(sprintf("Line chart. No 2026 game-by-game rows are available for %s at %s. Choose another player. A data table follows.", selected, club()))
    sprintf("Line chart. %s, %s: %s per full game across %d games in 2026. Season average %.1f, shown by the dashed line. Horizontal axis is game number, not calendar date. A data table follows.",
            selected, club(), tolower(metric_label(input$metric)), nrow(d), mean(d[[4]]))
  })
  output$trend_plot <- renderPlot({
    validate(need(isTruthy(input$player) && input$player %in% young_c()$player_name, "Choose a player from this club to see game-by-game numbers."))
    d <- trend_data()
    validate(need(nrow(d) > 0, sprintf("No game-by-game rows are available for %s at %s.", input$player, club())))
    value_col <- names(d)[4]
    game_breaks <- unique(round(seq(min(d$Game), max(d$Game), length.out = min(7, nrow(d)))))
    ggplot(d, aes(Game, .data[[value_col]])) +
      geom_hline(yintercept = mean(d[[value_col]]), colour = ccol(), linetype = "dashed", linewidth = .9) +
      geom_line(colour = acc(), linewidth = 1) + geom_point(colour = acc(), size = 3.5) +
      scale_x_continuous(breaks = game_breaks) +
      labs(x = "His game number (2026)", y = paste(metric_label(input$metric), "per full game")) + gth()
  }, alt = trend_alt, bg = "transparent", res = 110)
  output$trend_data <- renderUI(accessible_table(
    trend_data(), sprintf("%s game-by-game numbers for %s, 2026. Game number is not a calendar date.", metric_label(input$metric), input$player)))
  output$player_card <- renderUI({
    req(input$player %in% young_c()$player_name)
    p <- young_c()[young_c()$player_name == input$player, ][1, ]
    div(style = "margin-top:1rem",
        kpi(p$games, sprintf("games · age %.1f at season start · %.0f%% time on ground", p$age, p$avg_tog)),
        br(),
        div(class = "rt-note", HTML(sprintf(
          "Contested %sth · Pressure %sth · Disposals %sth percentile<br>Disposals change, 2nd half vs 1st: <b style='color:#fff'>%+.1f</b>",
          p$contested_poss_pctile, p$pressure_acts_pctile, p$disposals_pctile, p$disposals_change))))
  })
  five_data <- reactive({
    d <- five_c() %>% filter(between(season, input$seasons[1], input$seasons[2])) %>% arrange(season) %>%
      transmute(Season = season, `Points for` = avg_for, `Points against` = avg_against)
    d
  })
  five_alt <- reactive({
    d <- five_data()
    if (!nrow(d)) return(sprintf("Line chart. No five-season rows for %s in the selected seasons. Widen the season range. A data table follows.", club()))
    sprintf("Line chart. %s average points for and against per game, %d to %d home-and-away seasons. First season: %.1f for, %.1f against. Last season: %.1f for, %.1f against. A data table follows.",
            club(), min(d$Season), max(d$Season), d$`Points for`[1], d$`Points against`[1],
            d$`Points for`[nrow(d)], d$`Points against`[nrow(d)])
  })
  output$five_plot <- renderPlot({
    d <- five_data()
    validate(need(nrow(d) > 0, "No seasons are in this range. Widen the season slider."))
    d %>% pivot_longer(-Season, names_to = "Measure", values_to = "Points") %>%
      ggplot(aes(Season, Points, colour = Measure, shape = Measure)) + geom_line(linewidth = 1.2) + geom_point(size = 3) +
      scale_colour_manual(values = c("Points for" = acc(), "Points against" = bad())) +
      scale_x_continuous(breaks = five$season) +
      labs(x = NULL, y = "Average points a game") + gth()
  }, alt = five_alt, bg = "transparent", res = 110)
  output$five_data <- renderUI(accessible_table(
    five_data(), sprintf("%s average points for and against per game, selected home-and-away seasons.", club())))
  output$five_table <- renderUI({
    d <- five_c() %>% filter(between(season, input$seasons[1], input$seasons[2])) %>% arrange(desc(season))
    if (!nrow(d)) return(p(class = "rt-note", "No seasons are in this range. Widen the season slider."))
    max_pct <- max(five$percentage)
    rws <- lapply(seq_len(nrow(d)), function(i) {
      r <- d[i, ]; bar_col <- if (r$percentage >= 100) acc() else bad()
      tags$tr(
        tags$td(class = "rt-t-season", r$season),
        tags$td(class = "rt-t-num", ordinal(r$ladder)),
        tags$td(class = "rt-t-num", HTML(sprintf("<span style='color:%s'>%d</span>&ndash;%d&ndash;%d", acc_text(), r$wins, r$losses, r$draws))),
        tags$td(div(class = "rt-t-pct",
          div(class = "rt-t-bar-wrap", div(class = "rt-t-bar", style = sprintf("width:%.0f%%;background:%s", 100 * r$percentage / max_pct, bar_col))),
          span(class = "rt-t-num", sprintf("%.1f%%", r$percentage)))))
    })
    tags$table(class = "rt-table",
      tags$caption(sprintf("%s, home-and-away only. Ladder = end of home-and-away season (premiership points, then percentage). Club-colour bar = percentage 100%% or more (scored more than conceded); red bar = below 100%%.", club())),
      tags$thead(tags$tr(tags$th(scope = "col", "Season"), tags$th(scope = "col", class = "rt-t-num", "Ladder"), tags$th(scope = "col", class = "rt-t-num", "W–L–D"), tags$th(scope = "col", "Percentage"))),
      tags$tbody(rws))
  })

  # ---- Match-stat benchmarks ----
  # Per full game for a set of clubs, pooled by player-games (the same way the original top-four column was made)
  pooled <- function(teams, grp) {
    demands_by_team %>% filter(team %in% teams, group == grp) %>% group_by(metric) %>%
      summarise(v = sum(per_full_game * player_games) / sum(player_games), .groups = "drop")
  }
  demand_other <- reactive(if (identical(input$demand_club, "Top four") || !isTruthy(input$demand_club)) "Top four" else input$demand_club)
  demand_compare <- reactive({
    a <- demands_by_team %>% filter(team == club(), group == input$demand_group) %>% select(metric, Primary = per_full_game)
    o <- if (demand_other() == "Top four") pooled(top_four, input$demand_group) else
      demands_by_team %>% filter(team == demand_other(), group == input$demand_group) %>% select(metric, v = per_full_game)
    inner_join(a, rename(o, Other = v), by = "metric")
  })
  output$demand_title <- renderText(paste(club(), "vs", demand_other(), "-", tolower(input$demand_group)))
  demand_data <- reactive({
    d <- demand_compare()
    if (!nrow(d)) return(data.frame(Metric = character(), `Club per full game` = numeric(),
                                    `Comparison per full game` = numeric(), Difference = numeric(),
                                    `Difference (%)` = numeric(), check.names = FALSE))
    d %>% transmute(Metric = metric_labels[metric], `Club per full game` = Primary,
                    `Comparison per full game` = Other, Difference = Primary - Other,
                    `Difference (%)` = 100 * (Primary - Other) / Other)
  })
  demand_alt <- reactive(sprintf(
    "Horizontal bar chart. %s versus %s, %s. Four match statistics per full game, shown as percentage difference. Zero means the same output; positive means %s did more. A data table follows with all four numbers.",
    club(), demand_other(), tolower(input$demand_group), club()))
  output$demand_help <- renderUI(HTML(paste0(
    "<b style='color:#fff'>How to read it:</b> each bar is how much more or less ", club(), " players did per full game than players in the same position at the club you pick. \"Top four\" = ",
    paste(top_four, collapse = ", "), " together", if (club() %in% top_four) sprintf(" (this includes %s)", club()) else "", ". ",
    "Bars in the club colour = at or above; the second colour = below. The table below has all numbers, including the league average.<br><br>",
    "<b style='color:#fff'>Use in training:</b> code the same stats in a drill and compare. A drill well below these numbers is easier than a game.<br><br>",
    "<b style='color:#fff'>Limit:</b> match statistics only, not running load. Training data would complete the comparison.")))
  output$demand_plot <- renderPlot({
    d <- demand_data()
    validate(need(nrow(d) > 0, sprintf("No player-group rows are available for %s against %s. Choose another comparison.", club(), demand_other())))
    above <- paste(club(), "at or above"); below <- paste(club(), "below")
    d <- d %>% mutate(Metric = factor(Metric, levels = rev(unname(metric_labels))),
                      side = factor(ifelse(`Difference (%)` >= 0, above, below), levels = c(above, below)),
                      label = sprintf("%+.0f%%  (%.1f vs %.1f)", `Difference (%)`, `Club per full game`, `Comparison per full game`))
    d %>% ggplot(aes(`Difference (%)`, Metric, fill = side)) +
      geom_col(width = .55) +
      geom_vline(xintercept = 0, colour = WHITE, linewidth = .6) +
      geom_text(aes(label = label, hjust = ifelse(`Difference (%)` >= 0, -0.08, 1.08)), colour = WHITE, size = 4.3) +
      scale_fill_manual(values = setNames(c(acc(), bad()), c(above, below)), drop = FALSE) +
      scale_x_continuous(limits = c(-60, 60), labels = function(x) paste0(x, "%"), oob = scales::squish) +
      labs(x = paste(club(), "vs", demand_other(), "per full game (% difference)"), y = NULL) + gth()
  }, alt = demand_alt, bg = "transparent", res = 110)
  output$demand_data <- renderUI(accessible_table(
    demand_data(), sprintf("%s vs %s, %s: per-full-game match statistics and percentage gap.", club(), demand_other(), tolower(input$demand_group))))
  output$demand_table_title <- renderText(paste("Gap to the top four, all position groups:", club()))
  output$demand_table <- renderUI({
    grp <- c("Backs", "Forwards", "Midfielders", "Rucks")
    d <- bind_rows(lapply(grp, function(gp) {
      a <- demands_by_team %>% filter(team == club(), group == gp) %>% select(metric, Primary = per_full_game)
      a %>% inner_join(rename(pooled(top_four, gp), Top = v), by = "metric") %>%
        inner_join(rename(pooled(all_clubs, gp), League = v), by = "metric") %>% mutate(group = gp)
    })) %>% mutate(across(c(Primary, Top, League), ~ round(.x, 1)), gap = Primary - Top, metric = metric_labels[metric]) %>%
      arrange(group, metric)
    rws <- lapply(seq_len(nrow(d)), function(i) {
      r <- d[i, ]; gap_col <- if (r$gap >= 0) acc_text() else bad_text()
      tags$tr(tags$td(class = "rt-t-season", r$group), tags$td(r$metric),
              tags$td(class = "rt-t-num", sprintf("%.1f", r$Primary)),
              tags$td(class = "rt-t-num", sprintf("%.1f", r$Top)),
              tags$td(class = "rt-t-num", sprintf("%.1f", r$League)),
              tags$td(class = "rt-t-num", style = sprintf("color:%s;font-weight:600", gap_col), sprintf("%+.1f", r$gap)))
    })
    tags$table(class = "rt-table",
      tags$caption(sprintf("Per full game, 2026 home-and-away. Gap = %s minus top four (%s), from the rounded numbers. Top four = most wins, then percentage.",
                           club(), paste(top_four, collapse = ", "))),
      tags$thead(tags$tr(tags$th(scope = "col", "Group"), tags$th(scope = "col", "Stat"), tags$th(scope = "col", class = "rt-t-num", short()),
                         tags$th(scope = "col", class = "rt-t-num", "Top four"), tags$th(scope = "col", class = "rt-t-num", "League"),
                         tags$th(scope = "col", class = "rt-t-num", "Gap to top four"))),
      tags$tbody(rws))
  })
}

shinyApp(ui, server)
