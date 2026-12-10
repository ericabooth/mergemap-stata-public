* fx_ties.do: fixture pipeline for sortstate.do.  Its output depends on
* how Stata's sort orders tied rows: region takes four values across fifty
* states, so the sort, the m:1 merge and the collapse below all meet ties,
* and the order the tied rows take is written into both saved files.
use fxdata/census.dta, clear
sort region
gen long tieorder = _n
merge m:1 region using fxdata/regions.dta, keep(1 3) nogenerate
keep if pop > 0
save fxdata/out_ties1.dta, replace
collapse (mean) medage (first) id tieorder, by(region)
save fxdata/out_ties2.dta, replace
