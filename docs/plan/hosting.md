# Hosting decision record: if private club data is ever needed

Written 29 December 2026 for Wave 5. **Nothing has been deployed.** This note only compares
options so a decision can be made later.

## Today
AFL Club Insights is a static site on GitHub Pages. Shinylive runs R in each visitor's
browser, so there is no server, no sign-in and no cost. Saved views (Wave 5) and checked
files (Wave 2) stay in the visitor's own browser. That is the right setup while all data is
public.

## When this stops being enough
Only if a club wants its **own private data** (vision codes, GPS, internal stats) shown to
**several staff**, with sign-in, access control and data kept off the public internet.

## Options

| Option | How it works | Sign-in | Rough cost | Effort | Fits when |
|---|---|---|---|---|---|
| Keep static (today) | GitHub Pages + shinylive; each person loads their own file in the browser | None | Free | None | Data is public, or each person can load the club file themselves |
| shinyapps.io (Posit) | The same Shiny app runs on Posit's servers | Built in (Standard plan and up) | Roughly USD 13–300 a month by tier | Low: deploy from RStudio | A small staff group needs a shared private app quickly |
| Posit Connect | Club-owned server for Shiny, R Markdown and scheduled R scripts | The club's own login (SSO) | Enterprise licence; quoted per organisation | Medium: needs IT | The club already uses R across departments |
| Container (Docker) on a cloud host | Shiny Server in a container on AWS, Azure or Google Cloud | Added in front (e.g. a login proxy) | Roughly USD 10–60 a month for a small server, plus setup time | High: needs someone to maintain it | IT wants full control and already runs containers |

Prices change; check each provider's current page before deciding.

## Recommendation
Stay static until a club asks for shared private data. If that happens, start with
shinyapps.io for a short pilot (fastest, no IT work), then move to the club's preferred
platform. The app code does not need to change between these options; only where it runs.

## Rules that do not change
- No club data is ever committed to the public repository.
- Each new data source gets a coverage report and the Wave 4 quality checks first.
