*==============================================================================
* 02_noll_scully_graphs.do
* One graph per league (1970-2026) with free agency and salary-cap lines,
* plus a combined 2x2 panel. Each league has its own block, so labels can be
* placed by hand.
*
* Input: data/derived/noll_scully_wide.dta, saved by 01_noll_scully.do
*        (year nfl nba mlb nhl)
*
* Year convention on each axis:
*   NFL = season start year; NBA/NHL = season end year; MLB = calendar year
*
* Line styles:  restricted FA = short dash, unrestricted FA = dash,
*               salary cap / luxury tax = solid
*
* Adjusting a label:  text(Y X "label", place(P) ...)
*   Y = height on the y-axis (1 to 4), X = year,
*   place(e) puts the text to the right of X, place(w) to the left.
*   Labels sit in opaque white boxes (local lbl) so they cover lines they cross.
*
* Labor-market dates (year on each league's axis convention):
*   NFL  restricted FA 1977 (first refusal + compensation, 1977 CBA);
*        unrestricted FA 1993 (White settlement / 1993 CBA); cap 1994
*   NBA  restricted FA 1977 (Robertson settlement, 1976 -> 1976-77 season);
*        cap 1985 (soft cap, first season 1984-85); unrestricted FA 1989
*        (1988 CBA -> 1988-89 season)
*   MLB  free agency 1976 (Seitz decision Dec 1975; six-year FA from 1976);
*        no salary cap; luxury tax 1997
*   NHL  restricted FA 1989 (1988 CBA groups -> 1988-89 season);
*        unrestricted FA 1996 (1995 CBA Group III -> 1995-96 season);
*        cap 2006 (first season 2005-06)
*==============================================================================

clear all
set more off
version 14

* Paths come from 00_master.do (global root, raw, derived, fig)
if "$root" == "" {
    display as error "Set the paths first: run code/00_master.do (or define global root/raw/derived/fig)."
    exit 198
}

use "$derived/noll_scully_wide.dta", clear

* Shared look for all four graphs
local yaxis  ylabel(1(0.5)4, angle(horizontal) format(%3.1f) grid glcolor(gs14)) ///
             yscale(range(1 4))
local xaxis  xlabel(1970(5)2025, angle(45)) xscale(range(1970 2026))
local look   scheme(s1color) graphregion(color(white)) plotregion(lcolor(none)) ///
             legend(off) ytitle("Noll-Scully ratio") xtitle("")
local lbl    size(small) color(gs5) box fcolor(white) lcolor(white) ///
             margin(vsmall)


*------------------------------------------------------------------------------
* NFL
*   Restricted FA 1977 (1977 CBA: first refusal + compensation)
*   Unrestricted FA 1993 (White settlement / 1993 CBA)
*   Salary cap 1994
*------------------------------------------------------------------------------
twoway (line nfl year, lcolor(navy) lwidth(medthick)) ///
    , xline(1977, lcolor(gs7) lpattern(shortdash) lwidth(thin)) ///
      xline(1993, lcolor(gs7) lpattern(dash)      lwidth(thin)) ///
      xline(1994, lcolor(gs4) lpattern(solid)     lwidth(thin)) ///
      text(3.5 1977.1 "Restricted FA (1977)",   place(e) `lbl') ///
      text(2.75 1993.1 "Unrestricted FA (1993)", place(e) `lbl') ///
      text(2.0 1994.1 "Salary cap (1994)",      place(e) `lbl') ///
      `yaxis' `xaxis' `look' ///
      title("NFL", size(medium)) ///
    note("Noll-Scully ratio = {&sigma}{sub:actual} / {&sigma}{sub:ideal},  where {&sigma}{sub:ideal} = 0.5 / √G" ///
         "{&sigma}{sub:actual} = SD of team win%; G = games per team. 1.0 = perfect balance." ///
		 "Graph by J.C. Bradbury (jcbradbury.com) using Claude. Sources: Sports-Reference.com, ESPN, StatsCrew.com", ///
         size(vsmall)) ///	  
      name(g_nfl, replace)
graph export "$fig/noll_scully_nfl.png", name(g_nfl) width(2000) replace


*------------------------------------------------------------------------------
* NBA
*   Restricted FA 1977 (Robertson settlement 1976 -> 1976-77 season)
*   Salary cap 1985 (soft cap, first season 1984-85)
*   Unrestricted FA 1989 (1988 CBA -> 1988-89 season)
*   NBA values run high (up to 3.5), so labels sit below the line.
*------------------------------------------------------------------------------
twoway (line nba year, lcolor(cranberry) lwidth(medthick)) ///
    , xline(1977, lcolor(gs7) lpattern(shortdash) lwidth(thin)) ///
      xline(1985, lcolor(gs4) lpattern(solid)     lwidth(thin)) ///
      xline(1989, lcolor(gs7) lpattern(dash)      lwidth(thin)) ///
      text(4.0 1977.1 "Restricted FA (1977)",   place(e) `lbl') ///
      text(1.5 1985.1 "Salary cap (1985)",      place(e) `lbl') ///
      text(1.0 1989.1 "Unrestricted FA (1989)", place(e) `lbl') ///
      `yaxis' `xaxis' `look' ///
      title("NBA", size(medium)) ///
    note("Noll-Scully ratio = {&sigma}{sub:actual} / {&sigma}{sub:ideal},  where {&sigma}{sub:ideal} = 0.5 / √G" ///
         "{&sigma}{sub:actual} = SD of team win%; G = games per team. 1.0 = perfect balance." ///
		 "Graph by J.C. Bradbury (jcbradbury.com) using Claude. Sources: Sports-Reference.com, ESPN, StatsCrew.com", ///
         size(vsmall)) ///	
      name(g_nba, replace)
graph export "$fig/noll_scully_nba.png", name(g_nba) width(2000) replace


*------------------------------------------------------------------------------
* MLB
*   Free agency 1976 (Seitz decision Dec 1975; six-year FA from 1976)
*   No restricted stage; no salary cap
*   Luxury tax 1997 (1997-99, resumed 2003)
*------------------------------------------------------------------------------
twoway (line mlb year, lcolor(forest_green) lwidth(medthick)) ///
    , xline(1976, lcolor(gs7) lpattern(dash)  lwidth(thin)) ///
      xline(1997, lcolor(gs4) lpattern(solid) lwidth(thin)) ///
      text(3.5 1976.1 "Free agency (1976)", place(e) `lbl') ///
      text(3.0 1997.1 "Luxury tax (1997)",  place(e) `lbl') ///
      `yaxis' `xaxis' `look' ///
      title("MLB", size(medium)) ///
    note("Noll-Scully ratio = {&sigma}{sub:actual} / {&sigma}{sub:ideal},  where {&sigma}{sub:ideal} = 0.5 / √G" ///
         "{&sigma}{sub:actual} = SD of team win%; G = games per team. 1.0 = perfect balance." ///
		 "Graph by J.C. Bradbury (jcbradbury.com) using Claude. Sources: Sports-Reference.com, ESPN, StatsCrew.com", ///
         size(vsmall)) ///	
      name(g_mlb, replace)
graph export "$fig/noll_scully_mlb.png", name(g_mlb) width(2000) replace


*------------------------------------------------------------------------------
* NHL
*   Restricted FA 1989 (1988 CBA restricted FA groups -> 1988-89 season)
*   Unrestricted FA 1996 (1995 CBA Group III UFA -> 1995-96 season)
*   Salary cap 2006 (hard cap, first season 2005-06)
*   No value for 2005 (lockout), so the line has a gap.
*------------------------------------------------------------------------------
twoway (line nhl year, cmissing(n) lcolor(dkorange) lwidth(medthick)) ///
    , xline(1989, lcolor(gs7) lpattern(shortdash) lwidth(thin)) ///
      xline(1996, lcolor(gs7) lpattern(dash)      lwidth(thin)) ///
      xline(2006, lcolor(gs4) lpattern(solid)     lwidth(thin)) ///
      text(4.0 1989.1 "Restricted FA (1989)",   place(e) `lbl') ///
      text(3.5 1996.1 "Unrestricted FA (1996)", place(e) `lbl') ///
      text(3.0 2006.1 "Salary cap (2006)",      place(e) `lbl') ///
      `yaxis' `xaxis' `look' ///
      title("NHL", size(medium)) ///
    note("Noll-Scully ratio = {&sigma}{sub:actual} / {&sigma}{sub:ideal},  where {&sigma}{sub:ideal} = 0.5 / √G" ///
         "{&sigma}{sub:actual} = SD of team win%; G = games per team. 1.0 = perfect balance." ///
		 "Graph by J.C. Bradbury (jcbradbury.com) using Claude. Sources: Sports-Reference.com, ESPN, StatsCrew.com", ///
         size(vsmall)) ///	
      name(g_nhl, replace)
graph export "$fig/noll_scully_nhl.png", name(g_nhl) width(2000) replace


*------------------------------------------------------------------------------
* Combined 2x2 panel
*------------------------------------------------------------------------------
graph combine g_nfl g_nba g_mlb g_nhl, cols(2) ycommon ///
    graphregion(color(white)) scheme(s1color) ///
    title("Competitive balance and labor-market changes, 1970–2026", size(medium)) ///
	subtitle("(Noll-Scully ratio: SD of Win% / SD of Ideal Win%)") ///
    note("Noll-Scully ratio = {&sigma}{sub:actual} / {&sigma}{sub:ideal}, {&sigma}{sub:ideal} = 0.5 / √G. 1.0 = perfect balance." ///
         "Short-dashed: restricted free agency. Dashed: unrestricted free agency. Solid: salary cap (MLB: luxury tax)." ///
         "NBA/NHL seasons labeled by end year; NFL by start year. ABA and WHA teams excluded." ///
		 "Graph by J.C. Bradbury (jcbradbury.com) using Claude. Sources: Sports-Reference.com, ESPN, StatsCrew.com", ///
         size(vsmall)) ///
    name(g_combined, replace)
graph export "$fig/noll_scully_combined.png", name(g_combined) width(2400) replace
