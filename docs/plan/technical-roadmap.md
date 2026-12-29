# AFL Club Insights: technical roadmap, Waves 2–7

Rewritten 28 December 2026. The original plan (see `START-HERE.md`) set Waves 2–7 as
business steps: club interviews, paid pilots, hosting contracts and league permissions.
This version turns each wave into technical refinements and features that can be built and
tested in the existing stack: **R (fitzRoy, dplyr, Shiny, ggplot2), Python (pandas) and
shinylive on GitHub Pages**. Each wave keeps the original wave's purpose but changes what is
delivered.

Rules that still apply to every wave:
- The site stays free, needs no sign-in and has no server. Everything runs in the browser.
- 414 club-match rows are 207 matches; mirrored rows are never treated as independent.
- Missing means "not supplied", never zero. No exact dates are invented.
- No forecasts appear on the main pages. Wave 7 is a separate, clearly labelled tab.
- Every new chart gets a text description, a data table, a scope label and an entry in
  `docs/metric_dictionary.md` and `docs/chart_calculations.md`.
- Each wave ships to `/preview/` first and goes live only after sign-off.

| Wave | Was (business step) | Now (technical feature) | Size |
|---|---|---|---|
| 2 | Customer discovery and file checks | Bring-your-own-file import with a file checker **(live)** | Medium |
| 3 | Paid three- or four-match review | Match review builder and exports **(live)** | Medium |
| 4 | Automation business case | Automated data refresh and quality report **(live)** | Small–medium |
| 5 | Private club workspace | Saved views and in-browser workspace **(built, on preview)** | Medium |
| 6 | League distribution | More competitions (AFLW, VFL) and league-wide views | Large |
| 7 | Predictions lab | Model lab: tested against simple baselines | Large |

---

## Wave 2: bring-your-own-file import with a file checker

**Purpose:** let a club (or Gaurav, from a coding session) load its own match or player
CSV, and see exactly which pages that file can support.

**Features**
1. **Upload in the browser** (`fileInput`). The file is read only in the visitor's browser
   by shinylive; it is never uploaded to a server or saved.
2. **File checker ("capability matrix").** Reads the column names and reports, page by page,
   what the file supports: for example "Quarters page: yes (quarter scores found); Players
   page: no (no player ID or age column)". Uses a mapping table
   `app/data/column_aliases.csv` (e.g. `Disposals`, `disp`, `D` all mean disposals).
3. **Missing versus zero.** Every column gets a status: supplied, not supplied, partly
   supplied (with the count of blank cells), or unusable (wrong type).
4. **Score check.** If quarter scores are present, check they add up to the final score and
   list the rows that do not.
5. **Synthetic sample files** in `app/data/samples/` (made-up clubs and players) so the
   feature can be tried and tested without real club data.

**Acceptance tests**
- Each sample file gives the expected capability matrix.
- A file with a renamed column is matched through the alias table.
- Blank cells are reported as missing, never counted as zero.
- A file with a quarter-score error lists exactly the wrong rows.
- No upload code path writes to disk or the network (checked in Playwright by watching
  network requests during an upload).

## Wave 3: match review builder and exports

**Purpose:** the "three- or four-match review" becomes a feature anyone can run.

**Features**
1. **Pick 1–4 matches** for the selected club (or from an uploaded file).
2. **Per-match review:** quarter-by-quarter margins, the stats the club won and lost by most
   in that match, and how that match compares with the club's season average. Labelled as
   descriptive, with the match's round and opponent.
3. **Printable review** of the chosen matches (extends the existing one-page A4 review; one
   page per match plus a summary page).
4. **CSV download** of every table shown (`downloadHandler`), with the scope and source in
   the first lines of the file.
5. **Reconciliation flag:** if any match's quarter scores do not add up, the review shows a
   warning instead of hiding it.

**Acceptance tests**
- For 3 hand-checked matches, every number matches the raw CSV.
- Print produces one A4 page per match plus one summary page, white background.
- Each CSV opens cleanly in Excel and R; its numbers equal the on-screen tables.
- Choosing 0 or 5+ matches gives a clear message, not an error.

## Wave 4: automated data refresh and quality report

**Purpose:** the "automation decision" becomes automation of the work done by hand today:
re-running the R and Python scripts after each round.

**Features**
1. **One run-all script** (`R/00_run_all.R`) that runs every step in order, stops on the
   first failure and logs the time taken by each step.
2. **Data quality report** (`outputs/data_quality.md`) written on each run: rows per club,
   duplicate checks, missing values by column, quarter-score reconciliation, and what
   changed since the last run (new rounds, changed numbers).
3. **"Data as of" label** filled automatically from the newest round in the data.
4. **Optional scheduled refresh** using GitHub Actions. This needs a YAML workflow file,
   which is outside R/Python, so it will only be added with Gaurav's approval. Without it,
   the run-all script is run by hand.

**Acceptance tests**
- Running the script twice on the same data gives identical outputs.
- A deliberately broken input (a duplicated match) stops the run with a clear message.
- The quality report's counts equal independent counts from the raw files.

## Wave 5: saved views and in-browser workspace

**Purpose:** the "private club workspace" becomes personal saved views without accounts or a
server.

**Features**
1. **Saved views:** save the current club, tab and filters under a name, and reopen them.
   Stored in the visitor's own browser (local storage), so nothing leaves their device.
2. **Notes per view** (a short text box), printed on the club review.
3. **Export and import of saved views** as one small JSON file, so a set of views can move
   to another computer.
4. **Workspace from an uploaded file (Wave 2):** the uploaded data stays loaded for that
   browser tab only.
5. **Hosting decision record** (`docs/plan/hosting.md`): if real private data is ever
   needed, compare a private Shiny host, Posit Connect and a container, with costs. Written
   only; nothing deployed.

**Acceptance tests**
- Save, reload the page and reopen: the club, tab and filters come back exactly.
- Local storage that is blocked or full gives a message, not a crash.
- An exported then imported views file restores every view.

## Wave 6: more competitions and league-wide views

**Purpose:** "league distribution" becomes covering more of the competitions an analyst works
with. VFL matters directly for the Richmond placement, which includes VFL gamedays.

**Features**
1. **Competition switcher:** AFL men's (now), AFLW and VFL where fitzRoy's official AFL
   source has the data. Each competition gets its own data folder and its own coverage
   report, because the stats recorded differ between competitions.
2. **Coverage label:** pages that a competition cannot support (for example, no player ages)
   say so instead of showing empty charts.
3. **League table page:** all clubs side by side for any stat, sortable, with the 207-match
   scope shown and no ranking of clubs on stats that are not comparable.
4. **Shared glossary** of every stat, with the competitions it is available for.

**Acceptance tests**
- Each competition's data passes the Wave 4 quality report.
- Switching competitions never shows numbers from the previous competition.
- Pages without enough data for a competition show the coverage message.
- The existing AFL men's tests still pass unchanged.

## Wave 7: model lab, tested against simple baselines

**Purpose:** the "predictions lab" stays separate and is only built to test honestly.

**Features**
1. **A separate tab, "Model lab (experimental)",** never mixed into the main pages.
2. **Rolling-origin test:** for each round, fit only on earlier rounds and predict that
   round's margins, so no future data is used.
3. **Compare against simple baselines:** home team wins, the higher-ladder team wins, and
   last season's percentage. A model is only shown as useful if it beats these.
4. **Accuracy and calibration charts:** tips correct, average margin error, and whether
   "70% chance" teams win about 70% of the time.
5. **Plain-language limits** on the tab: retrospective R² is not prediction accuracy, and
   these are not betting tips.

**Acceptance tests**
- Leakage test: changing any later round's data does not change earlier predictions.
- Baseline numbers are re-computed independently and match.
- If no model beats the baselines, the tab says so plainly.

---

## Suggested order

Wave 4 first (small, and makes every later wave safer), then 2 → 3 (they build on each
other), then 5, then 6, then 7. Each wave is approved separately before work starts.
