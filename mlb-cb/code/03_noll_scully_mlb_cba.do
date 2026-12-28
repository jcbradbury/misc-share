*==============================================================================
* 03_noll_scully_mlb_cba.do
* MLB Noll-Scully ratio, 1970-2026, with free agency (1976), the luxury tax
* (1997), and the first season of each collective bargaining agreement
* since 2003 (2003, 2007, 2012, 2017, 2022).
*
* Input: data/derived/noll_scully_wide.dta, saved by 01_noll_scully.do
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

* Graph settings
local yaxis  ylabel(1(0.5)4, angle(horizontal) format(%3.1f) grid glcolor(gs14)) ///
             yscale(range(1 4))
local xaxis  xlabel(1970(5)2025, angle(45)) xscale(range(1970 2026))
local look   scheme(s1color) graphregion(color(white)) plotregion(lcolor(none)) ///
             legend(off) ytitle("Noll-Scully ratio") xtitle("")
local lbl    size(small) color(gs5) box fcolor(white) lcolor(white) ///
             margin(vsmall)
*------------------------------------------------------------------------------
* MLB
*   Free agency 1976 (Seitz decision Dec 1975; six-year FA from 1976)
*   No restricted stage; no salary cap
*   Luxury tax 1997 (1997-99, resumed 2003)
*------------------------------------------------------------------------------
twoway (line mlb year, lcolor(forest_green) lwidth(medthick)) ///
    , xline(1976, lcolor(gs7) lpattern(dash)  lwidth(thin)) ///
      xline(1997, lcolor(gs4) lpattern(solid) lwidth(thin)) ///
	  xline(2003, lcolor(gs4) lpattern(shortdash) lwidth(thin)) ///
      xline(2007, lcolor(gs4) lpattern(shortdash) lwidth(thin)) ///
      xline(2012, lcolor(gs4) lpattern(shortdash) lwidth(thin)) ///	
      xline(2017, lcolor(gs4) lpattern(shortdash) lwidth(thin)) ///	 
      xline(2022, lcolor(gs4) lpattern(shortdash) lwidth(thin)) ///	 
      text(3.6 1976.1 "Free agency (1976)", place(e) `lbl') ///
      text(3.6 1997.1 "Luxury tax (1997)",  place(e) `lbl') ///
	  text(3.0 2005 "2003" "CBA",  `lbl') ///
      text(3.0 2009 "2007" "CBA",   `lbl') ///	 
      text(3.0 2014 "2012" "CBA",   `lbl') ///	 
      text(3.0 2019 "2017" "CBA",   `lbl') ///	 
	  text(3.0 2024 "2022" "CBA",   `lbl') ///	
      `yaxis' `xaxis' `look' ///
    title("MLB Competitive balance and CBA eras, 1970–2026", size(medium)) ///
	subtitle("(Noll-Scully ratio: SD of Win% / SD of Ideal Win%)") ///
	note("Noll-Scully ratio = {&sigma}{sub:actual} / {&sigma}{sub:ideal}, {&sigma}{sub:ideal} = 0.5 / √G. 1.0 = perfect balance." ///
		 "Graph by J.C. Bradbury (jcbradbury.com) using Claude. Sources: Sports-Reference.com", ///
         size(vsmall)) ///
      name(g_mlb_cba, replace)  
graph export "$fig/noll_scully_mlb_cba.png", name(g_mlb_cba) width(2000) replace