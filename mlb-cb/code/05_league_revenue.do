*==============================================================================
* 05_league_revenue.do
* Average team revenue by league, 2007-2025 (Forbes estimates), and real
* compound annual revenue growth by league.
*
* INPUT: leagues_revenue.dta, read directly from the replication package for
*   J.C. Bradbury, "This One Will Be Different" (needs an internet connection):
*   https://github.com/jcbradbury/This-One-Will-Be-Different/tree/main/data
*   Offline: download that file and change the -use- line below to its path.
*   2025 values are entered below from Forbes' 2025 valuations.
*
* REQUIRES: mylabels (installed from SSC below if missing)
*==============================================================================

* Paths come from 00_master.do (global root, raw, derived, fig)
if "$root" == "" {
    display as error "Set the paths first: run code/00_master.do (or define global root/raw/derived/fig)."
    exit 198
}

capture which mylabels
if _rc ssc install mylabels

use "https://raw.githubusercontent.com/jcbradbury/This-One-Will-Be-Different/main/data/leagues_revenue.dta", clear 

keep if year >2006

replace mlb_rev = 418  if year==2025
replace nfl_rev = 711 if year==2025
replace nba_rev = 417  if year==2025
replace nhl_rev = 266 if year==2025
replace mls_rev = 82 if year==2025

mylabels 0(50)700, prefix($) myscale(@) local(dollab)
twoway line  mlb_rev year if year!=2020,  lp(solid) lc(gs0) lw(medthick) lcolor(forest_green)   ///
||  line nfl_rev year if year!=2020,  lp(solid) lc(gs0) lw(medium) lcolor(navy) ///
||  line nba_rev year if year!=2020,  lp(solid) lc(gs0) lw(medium) lcolor(cranberry) ///
||  line nhl_rev year if year!=2020, lp(solid) lc(gs0) lw(medium) lcolor(dkorange) ///
xlabel(2007(1)2025, labsize(medium) angle(45)) ///
ylabel(`dollab',  labsize(medium)) ///
ytitle(Average Team Revenue (in millions), size(medlarge)) ///
xtitle(, size(medlarge)) ///
name(lg_rev, replace) ///
legend(order(1 "MLB" 3 "NBA" 2 "NFL" 4 "NHL" ) ring(0) pos(11) size(medlarge) symxsize(11)) ///
title(Average Team Revenue by League (2007–2025), size(medlarge) ) ///
note("Revenue estimates from {it:Forbes} Business of Baseball/Basketball/Football/Hockey (various years, excludes 2020) ""J.C. Bradbury (jcbradbury.com)", size(small)) 

graph export "$fig/lg_rev.png", name(lg_rev) width(2000) replace

/* (Revenue growth bar chart. Not used in the newsletter post)
preserve

keep if inlist(year, 2007, 2025)
keep year mls_rev mlb_rev nhl_rev nba_rev nfl_rev

rename *_rev rev*
reshape long rev, i(year) j(league) string
reshape wide rev, i(league) j(year)

gen cagr = 100*((rev2025/rev2007)^(1/18)-1)

gen real_cagr = 100*((rev2025/rev2007 * 207.342/321.943)^(1/18)-1)

replace league = upper(league)

gen mlb = league == "MLB"

gsort -real_cagr
gen rank = _n
gen pctlabel = string(real_cagr, "%4.2f") + "%"

drop if league=="MLS"
twoway ///
    (bar real_cagr rank if league != "MLB" & league != "MLS", ///
        horizontal color("84 135 181") barwidth(.65)) ///
    (bar real_cagr rank if league == "MLB", ///
        horizontal color("217 119 6") barwidth(.65)) ///
    (scatter rank real_cagr, ///
        msymbol(none) mlabel(pctlabel) ///
        mlabposition(3) mlabcolor(black)), ///
    ylabel( 2 "NBA" 3 "NHL" 4 "NFL" 5 "MLB", ///
        angle(horizontal) nogrid) ///
    yscale(reverse) ///
    xlabel(0(1)5) ///
    xtitle("Compound annual growth rate (%)") ///
    ytitle("") ///
    title("Real Annual Revenue Growth by League") ///
    subtitle("2007–2025") ///
    legend(off) ///
    graphregion(color(white)) ///
    plotregion(color(white)) ///
    note("Revenue estimates from {it:Forbes} (various years); inflation adjustment using BLS CPI-U." ///
         "J.C. Bradbury (jcbradbury.com)", size(small))

restore


graph export "$fig/lg_rev_growth.png", width(2000) replace
*/