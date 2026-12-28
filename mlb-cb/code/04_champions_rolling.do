*==============================================================================
* 04_champions_rolling.do
* Number of different champions in the last 10 seasons (current + previous 9),
* by league and year. Computed for 1979-2026; the graph shows 1980-2026.
*
* INPUT: data/raw/champions_1970_2026.csv  (league year champion franchise)
*   year = NBA/NHL: year the season ended; NFL: year the season started
*          (2025 = Super Bowl LX, Feb 2026); MLB: calendar year
*   franchise = franchise code; relocated/renamed teams count as one
*               (e.g. Oakland/LA Raiders, Seattle SuperSonics/OKC Thunder)
*   No champion: MLB 1994 (strike), NHL 2004-05 (lockout)
*   The data start in 1970, so the first full 10-season window ends in 1979.
*   Windows covering MLB 1994 or NHL 2004-05 contain 9 titles.
*
* Sources: league championship histories, e.g.
*   https://www.nba.com/news/history-nba-champions
*   https://www.baseball-reference.com/postseason/world-series.shtml
*   https://www.hockey-reference.com/awards/stanley.html
*   https://www.pro-football-reference.com/super-bowl/
*==============================================================================

clear all
set more off
version 14

* Paths come from 00_master.do (global root, raw, derived, fig)
if "$root" == "" {
    display as error "Set the paths first: run code/00_master.do (or define global root/raw/derived/fig)."
    exit 198
}
local W 10                     // window length in seasons

import delimited "$raw/champions_1970_2026.csv", clear varnames(1) encoding("utf-8")
keep league year franchise
tempfile champs
save `champs'

* For each league and end year, count distinct franchises in the window
tempname post
tempfile results
postfile `post' str3 league int year int(nchamps ntitles) using `results', replace

foreach lg in NFL NBA MLB NHL {
    quietly summarize year if league == "`lg'", meanonly
    local last = r(max)
    local first = 1970 + `W' - 1
    forvalues y = `first'/`last' {
        preserve
        quietly keep if league == "`lg'" & inrange(year, `y' - `W' + 1, `y')
        local nt = _N
        quietly bysort franchise: keep if _n == 1
        local nc = _N
        restore
        post `post' ("`lg'") (`y') (`nc') (`nt')
    }
}
postclose `post'

use `results', clear
label var nchamps "Different champions in last `W' seasons"
label var ntitles "Titles awarded in last `W' seasons"
export delimited using "$derived/champions_rolling10.csv", replace

keep league year nchamps
replace league = lower(league)
reshape wide nchamps, i(year) j(league) string
rename nchamps* *
order year nfl nba mlb nhl

*------------------------------------------------------------------------------
* Line graph
*------------------------------------------------------------------------------
drop if year<1980
twoway ///
    (line nfl year, lcolor(navy)         lpattern(dash)      lwidth(medthick)) ///
    (line nba year, lcolor(cranberry)    lpattern(longdash)  lwidth(medthick)) ///
    (line mlb year, lcolor(forest_green) lpattern(solid)     lwidth(medthick)) ///
    (line nhl year, lcolor(dkorange)     lpattern(shortdash) lwidth(medthick)) ///
    , scheme(s1color) ///
    ylabel(2(1)10, angle(horizontal) grid glcolor(gs14)) ///
    xlabel(1980(5)2025) xscale(range(1979 2026)) ///
    ytitle("Different champions, last `W' seasons") xtitle("") ///
    title("Different champions in the last `W' seasons, 1980–2026", size(medium)) ///
    subtitle("(current season and previous `=`W'-1')", size(medsmall)) ///
    note("Counts distinct franchises winning the title in the `W' seasons ending in each year (maximum `W')." ///
         "No MLB champion in 1994 or NHL champion in 2004–05; windows containing those seasons have `=`W'-1' titles." ///
         "NBA/NHL seasons labeled by end year; NFL by start year.", size(small)) ///
    legend(order(3 "MLB" 2 "NBA" 1 "NFL"   4 "NHL") rows(1) position(6) region(lcolor(white))) ///
    graphregion(color(white)) plotregion(lcolor(none)) ///
    name(g_roll, replace)
graph export "$fig/champions_rolling10.png", name(g_roll) width(2000) replace
