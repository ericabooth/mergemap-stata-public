* fx_tieserr.do: fixture for sortstate.do that sorts on tied keys and then
* fails on purpose, so the sort state after a failed run can be checked.
use fxdata/census.dta, clear
sort region
gen long tieorder = _n
save fxdata/out_tieserr1.dta, replace
merge m:1 region using fxdata/no_such_file.dta, nogenerate
save fxdata/out_tieserr2.dta, replace
