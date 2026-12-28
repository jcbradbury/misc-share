*==============================================================================
* 01_noll_scully.do
* Noll-Scully competitive balance ratio by league and season, 1970-2026
* NFL, NBA, MLB, NHL -- built from team-level regular-season standings
*==============================================================================
*
* DATA FILES (team-season panels, one row per team per season)
*   (all in data/raw/)
*   nfl_teams.csv   1970-2025 seasons, 1,669 team-seasons
*   nba_teams.csv   1969-70 to 2025-26 seasons, 1,498 team-seasons
*   mlb_teams.csv   1970-2026 seasons, 1,594 team-seasons
*   nhl_teams.csv   1969-70 to 2025-26 seasons (no 2004-05), 1,408 team-seasons
*
*   Variables: league franchise season year team g w l t [otl] source [espn_abbr]
*     franchise = franchise code that follows relocations/renames
*                 (NBA/NHL/MLB: the source's code; NFL: current team's
*                 abbreviation, e.g. Houston Oilers -> TEN, St. Louis Rams -> LAR)
*     season    = season as the source labels it (e.g. "2025-26")
*     year      = NBA/NHL: year the season ended (2025-26 -> 2026)
*                 NFL: year the season started (2025 = season ending Feb 2026)
*                 MLB: calendar year
*     g w l t   = games, wins, losses, ties (regular season)
*     otl       = NHL only: overtime + shootout losses
*     source    = where that row came from
*     espn_abbr = NFL 1980+ only: ESPN's own abbreviation for that season
*
*   Rival leagues are NOT included: ABA (1967-76) teams appear only from
*   1976-77, when four joined the NBA; WHA (1972-79) teams only from 1979-80,
*   when four joined the NHL. 1970s NBA and NHL ratios therefore describe the
*   established league alone, while it competed with a rival for players.
*
* SOURCES (collected 2-3 Dec 2026)
*   NBA  Basketball-Reference franchise index and franchise pages
*        https://www.basketball-reference.com/teams/
*        e.g. https://www.basketball-reference.com/teams/BOS/
*        (NBA rows only; ABA seasons excluded)
*
*   NHL  Hockey-Reference franchise index and franchise history pages
*        https://www.hockey-reference.com/teams/
*        e.g. https://www.hockey-reference.com/teams/BOS/history.html
*        Defunct/inactive franchises included:
*          Oakland/California Golden Seals, Cleveland Barons (1967-78)
*            https://www.hockey-reference.com/teams/CLE/history.html
*          Phoenix/Arizona Coyotes (1996-97 to 2023-24)
*            https://www.hockey-reference.com/teams/PHX/
*
*   MLB  Baseball-Reference franchise index and franchise pages
*        https://www.baseball-reference.com/teams/
*        e.g. https://www.baseball-reference.com/teams/BOS/
*
*   NFL  1970-1979: StatsCrew league standings, one page per season
*          https://www.statscrew.com/football/standings/l-NFL/y-YYYY
*        1980-2025: ESPN standings API, one call per season
*          https://site.api.espn.com/apis/v2/sports/football/nfl/standings?season=YYYY&level=1
*        (Pro-Football-Reference blocked automated access.)
*        ESPN omits or misstates some pre-2000 team-seasons. These rows come
*        from StatsCrew instead (source = "StatsCrew ..." in nfl_teams.csv):
*          Missing from ESPN, added:
*            Baltimore Colts 1980 7-9, 1981 2-14, 1982 0-8-1, 1983 7-9
*              https://www.statscrew.com/football/standings/t-IND
*            Cincinnati Bengals 1982 7-2, 1984 8-8, 1986 10-6, 1987 4-11, 1990 9-7
*              https://www.statscrew.com/football/standings/t-CIN
*          Wrong in ESPN, corrected:
*            1989 Dallas Cowboys 1-15 (ESPN: 1-13)
*            1997 Pittsburgh Steelers 11-5 (ESPN: 10-5)
*            1997 Washington Redskins 8-7-1 (ESPN: 8-6-1)
*        Cross-check: every 1980-2025 ESPN row was compared with StatsCrew.
*        All agree except five 17-game-season records where StatsCrew sums
*        to 16 games (2022 PHI, 2023 BAL and SF, 2024 DET and KC); ESPN kept.
*        ESPN labels Washington 2019-21 "Commanders"; names set to Redskins
*        (2019) and Football Team (2020-21).
*
* METHOD
*   win% = (W + 0.5*T) / G        (NHL: OT/shootout losses count as losses)
*   sd_actual = standard deviation of team win% within league-season
*               (population SD, i.e. divide by N, as in Noll 1988 / Scully 1989)
*   sd_ideal  = 0.5 / sqrt(Gbar),  Gbar = mean games per team that season
*   Noll-Scully = sd_actual / sd_ideal      (1.0 = perfect balance)
*
*
*==============================================================================

clear all
set more off
version 14

* Paths come from 00_master.do (global root, raw, derived, fig)
if "$root" == "" {
    display as error "Set the paths first: run code/00_master.do (or define global root/raw/derived/fig)."
    exit 198
}

*------------------------------------------------------------------------------
* 1. Read and stack the four league files
*------------------------------------------------------------------------------
tempfile panel
local first = 1
foreach lg in nfl nba mlb nhl {
    import delimited "$raw/`lg'_teams.csv", clear varnames(1) encoding("utf-8") ///
        stringcols(2 3 5)
    capture confirm variable otl
    if _rc gen otl = 0
    if `first' {
        save `panel'
        local first = 0
    }
    else {
        append using `panel'
        save `panel', replace
    }
}
use `panel', clear

order league franchise season year team g w l t otl source
sort league year team
label var league    "League"
label var franchise "Franchise code (source)"
label var season    "Season label (source)"
label var year      "Season year (see header)"
label var team      "Team name that season"
label var g         "Games played"
label var w         "Wins"
label var l         "Losses"
label var t         "Ties"
label var otl       "OT/shootout losses (NHL)"

* Panel identifiers (franchise-level panel within each league)
egen teamid = group(league franchise)
label var teamid "Franchise id (league x franchise)"
xtset teamid year

*------------------------------------------------------------------------------
* 2. Data checks
*------------------------------------------------------------------------------
* games = wins + losses + ties + OT losses for every team-season
assert g == w + l + t + otl

* every game has a winner and a loser: league-season wins = losses (+OTL)
bysort league year: egen double sum_w  = total(w)
bysort league year: egen double sum_lo = total(l + otl)
assert sum_w == sum_lo
drop sum_w sum_lo

* no duplicate franchise-seasons
isid league franchise year

* teams per league-season (compare against league history)
bysort league year: gen nteams = _N
tabstat nteams, by(league) statistics(min max) nototal
drop nteams

*------------------------------------------------------------------------------
* 3. Noll-Scully ratio by league-season
*------------------------------------------------------------------------------
gen double winpct = (w + 0.5*t) / g
label var winpct "Win% (ties = half win)"

bysort league year: egen double mwp = mean(winpct)
gen double sqdev = (winpct - mwp)^2

collapse (mean) var_wp = sqdev  gbar = g  (count) nteams = winpct, ///
    by(league year)

gen double sd_actual = sqrt(var_wp)               // population SD
gen double sd_ideal  = 0.5 / sqrt(gbar)
gen double ns        = sd_actual / sd_ideal

label var sd_actual "SD of team win%"
label var sd_ideal  "Idealized SD = 0.5/sqrt(G)"
label var ns        "Noll-Scully ratio"
label var gbar      "Mean games per team"
label var nteams    "Teams"

format sd_actual sd_ideal %6.4f
format ns %5.3f
list league year nteams gbar ns if year >= 2022, sepby(league) noobs

* Long results file
save "$derived/noll_scully_long.dta", replace
export delimited using "$derived/noll_scully_long.csv", replace

* Wide: one row per year, one column per league
keep league year ns
replace league = lower(league)
reshape wide ns, i(year) j(league) string
rename ns* *
order year nfl nba mlb nhl
label var nfl "NFL"
label var nba "NBA"
label var mlb "MLB"
label var nhl "NHL"
save "$derived/noll_scully_wide.dta", replace
export delimited using "$derived/noll_scully_wide.csv", replace

* Summary by league
foreach v in nfl nba mlb nhl {
    quietly summarize `v'
    display as text %-4s upper("`v'") "  mean " %5.2f r(mean) ///
        "   min " %5.2f r(min) "   max " %5.2f r(max) "   N " r(N)
}

*------------------------------------------------------------------------------
* 4. Graph
*    MLB solid; others dashed. cmissing(n) leaves a gap at NHL 2005 (lockout).
*------------------------------------------------------------------------------
twoway ///
    (line nfl year, lcolor(navy)         lpattern(dash)      lwidth(medthick)) ///
    (line nba year, lcolor(cranberry)    lpattern(longdash)  lwidth(medthick)) ///
    (line mlb year, lcolor(forest_green) lpattern(solid)     lwidth(medthick)) ///
    (line nhl year, cmissing(n) lcolor(dkorange)     lpattern(shortdash) lwidth(medthick)) ///
    , scheme(s1color) ///
    yline(1, lcolor(gs10) lpattern(dot)) ///
    /* salary-cap introduction (uncomment to show):                       */ ///
    /* xline(1985, lcolor(cranberry%50) lpattern(dot))                    */ ///
    /* xline(1994, lcolor(navy%50) lpattern(dot))                         */ ///
    /* xline(2006, lcolor(dkorange%50) lpattern(dot))                     */ ///
    ylabel(1(0.5)3.5, angle(horizontal) format(%3.1f) grid glcolor(gs14)) ///
    xlabel(1970(5)2025) ///
    ytitle("Noll-Scully ratio") xtitle("") ///
    title("Competitive balance in the four major US leagues, 1970–2026", size(medium)) ///
	subtitle("(Noll-Scully ratio: SD of Win% / SD of Ideal Win%)") ///
    note("Noll-Scully ratio = {&sigma}{sub:actual} / {&sigma}{sub:ideal},  where {&sigma}{sub:ideal} = 0.5 / √G" ///
         "{&sigma}{sub:actual} = SD of team win%; G = games per team. 1.0 = perfect balance." ///
         "NBA/NHL seasons labeled by end year; NFL by start year." ///
		 "Graph by J.C. Bradbury (jcbradbury.com) using Claude. Sources: Sports-Reference.com, ESPN, StatsCrew.com", ///
         size(vsmall)) ///
    legend(order(1 "NFL" 2 "NBA" 3 "MLB" 4 "NHL") rows(1) position(6) region(lcolor(white))) ///
    graphregion(color(white)) plotregion(lcolor(none))

graph export "$fig/noll_scully.png", width(2000) replace
