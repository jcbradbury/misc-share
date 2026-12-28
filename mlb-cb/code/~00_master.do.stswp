*==============================================================================
* 00_master.do
* Replication code for J.C. Bradbury, "Salary Caps, Parity, and Consumer
* Demand For Sports," Professor Nutjob newsletter (December 2026).
*
* TO RUN ON YOUR MACHINE, change ONE line: -global root- below, to the full
* path of the mlb-cb folder on your computer. Nothing else needs editing.
*
* Requirements: Stata 14 or later. 05_league_revenue.do needs an internet
* connection (it reads Forbes revenue data from GitHub) and installs the
* -mylabels- package from SSC if you don't have it.
*==============================================================================

clear all
set more off

* >>> CHANGE THIS to the mlb-cb folder on your computer <<<
*     e.g. Windows: "C:/Users/yourname/Downloads/misc-share/mlb-cb"
*          Mac:     "/Users/yourname/Downloads/misc-share/mlb-cb"
global root    "C:/path/to/misc-share/mlb-cb"

* ---- Nothing below this line needs to change ----

global raw     "$root/data/raw"
global derived "$root/data/derived"
global fig     "$root/figures"
cd "$root"

do "$root/code/01_noll_scully.do"           // ratios + all-league graph
do "$root/code/02_noll_scully_graphs.do"    // per-league graphs + 2x2 panel
do "$root/code/03_noll_scully_mlb_cba.do"   // MLB graph with CBA eras
do "$root/code/04_champions_rolling.do"     // distinct champions, 10 seasons

do "$root/code/05_league_revenue.do"       // Forbes revenue (reads from GitHub)
