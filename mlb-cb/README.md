# Competitive balance in MLB, NFL, NBA and NHL, 1970–2026

Data and Stata code behind the figures in J.C. Bradbury, "Salary Caps, Parity,
and Consumer Demand For Sports," *Professor Nutjob* newsletter, December 2026.
<!-- add the post's URL here once it is published -->

## Folder layout

```
mlb-cb/
├── code/
│   ├── 00_master.do                 set the path here, then run
│   ├── 01_noll_scully.do            team panels -> Noll-Scully ratios, all-league graph
│   ├── 02_noll_scully_graphs.do     one graph per league with free agency / cap lines, 2x2 panel
│   ├── 03_noll_scully_mlb_cba.do    MLB graph with collective bargaining agreement eras
│   ├── 04_champions_rolling.do      distinct champions in the last 10 seasons
│   └── 05_league_revenue.do         average team revenue and real revenue growth (Forbes)
├── data/
│   ├── raw/        team-season standings by league; champions by season
│   └── derived/    outputs of the code (also included here for convenience)
└── figures/        figures as published in the post
```

## How to run

**The only thing to change is one line in `code/00_master.do`:**

```stata
global root "C:/path/to/misc-share/mlb-cb"
```

Set it to the full path of the `mlb-cb` folder on your computer, then run
`00_master.do`. Every script builds its paths from `root`: it reads from
`data/raw/` and writes to `data/derived/` and `figures/`. Don't run the numbered
scripts on their own before running the master file, because they need the paths it sets.

Requirements:

- Stata 14 or later.
- An internet connection for `05_league_revenue.do`. It reads `leagues_revenue.dta`
  directly from the [*This One Will Be Different* replication package](https://github.com/jcbradbury/This-One-Will-Be-Different/tree/main/data).
  To work offline, download that file and change the `use` line in `05_league_revenue.do` to its location.
- `mylabels` (used by `05_league_revenue.do`). The script installs it from SSC if it is missing.

| Figure | Script |
|---|---|
| `noll_scully.png` | `01_noll_scully.do` |
| `noll_scully_nfl.png`, `_nba`, `_mlb`, `_nhl`, `noll_scully_combined.png` | `02_noll_scully_graphs.do` |
| `noll_scully_mlb_cba.png` | `03_noll_scully_mlb_cba.do` |
| `champions_rolling10.png` | `04_champions_rolling.do` |
| `lg_rev.png` | `05_league_revenue.do` |

## Data

### `data/raw/` team panels (one row per team per regular season)

| File | Seasons | Team-seasons |
|---|---|---|
| `nfl_teams.csv` | 1970–2025 | 1,669 |
| `nba_teams.csv` | 1969-70 to 2025-26 | 1,498 |
| `mlb_teams.csv` | 1970–2026 | 1,594 |
| `nhl_teams.csv` | 1969-70 to 2025-26 (no 2004-05) | 1,408 |

Variables: `league franchise season year team g w l t [otl] source [espn_abbr]`.

- `franchise` follows a team through relocations and renames (the Raiders are one franchise, `LV`; NFL codes use the current team's abbreviation, e.g. Houston Oilers → `TEN`).
- `year`: NBA and NHL use the year the season ended (2025-26 → 2026); the NFL uses the year the season started (2025 = Super Bowl LX, Feb 2026); MLB uses the calendar year.
- `otl` (NHL only) counts overtime and shootout losses; they are treated as losses.
- `source` records where each row came from.
- ABA and WHA teams are excluded until they joined the NBA (1976-77) and NHL (1979-80).

`champions_1970_2026.csv`: `league year champion franchise`. There was no MLB champion in 1994 or NHL champion in 2004-05.

### Sources (collected December 2026)

- **NBA:** [Basketball-Reference](https://www.basketball-reference.com/teams/) franchise pages.
- **NHL:** [Hockey-Reference](https://www.hockey-reference.com/teams/) franchise history pages, including the defunct Golden Seals/Cleveland Barons and the inactive Coyotes.
- **MLB:** [Baseball-Reference](https://www.baseball-reference.com/teams/) franchise pages.
- **NFL:** 1970–79 from [StatsCrew](https://www.statscrew.com/football/standings/l-NFL) league standings. 1980–2025 from the ESPN standings API (`https://site.api.espn.com/apis/v2/sports/football/nfl/standings?season=YYYY&level=1`). A few team-seasons ESPN omits or misstates were taken from StatsCrew; the header of `01_noll_scully.do` lists each one.
- **Champions:** league championship histories (Sports-Reference sites, NBA.com).
- **Revenue:** *Forbes* team valuations, various years, from `leagues_revenue.dta` in the replication package for *This One Will Be Different* ([jcbradbury/This-One-Will-Be-Different/data](https://github.com/jcbradbury/This-One-Will-Be-Different/tree/main/data)), which `05_league_revenue.do` reads directly. The 2025 values are entered in `05_league_revenue.do`.

## Measures

**Noll-Scully ratio** (Noll 1988; Scully 1989), for each league-season:

```
win%        = (W + 0.5 T) / G
σ_actual    = standard deviation of team win% (population SD, divide by N)
σ_ideal     = 0.5 / √Ḡ,   Ḡ = mean games per team
Noll-Scully = σ_actual / σ_ideal          1.0 = perfect balance; higher = less balance
```

**Distinct champions**: number of different franchises that won the title in the
10 seasons ending in each year (current season and the previous nine).

### Checks built into `01_noll_scully.do`

- games = wins + losses + ties (+ NHL overtime losses) for every team-season
- league-season wins = league-season losses (+ overtime losses)
- no duplicate franchise-seasons
- team counts per league-season are printed for comparison with league history

## Notes

The data were collected and the code written with help from Claude (Anthropic).
All records were checked as described above; please report any errors through
GitHub issues.

## Citation

Bradbury, J.C. 2026. "Salary Caps, Parity, and Consumer Demand For Sports."
*Professor Nutjob* (newsletter). Data and code: https://github.com/jcbradbury/misc-share/tree/main/mlb-cb

## License

Code: MIT. Data and figures: CC BY 4.0. See `LICENSE`.
