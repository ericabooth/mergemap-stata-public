* fx_export.do -- Stata's own export commands, plain and behind prefixes.  Run
* mode has no wrapper for export, so every export line here must reach Stata
* exactly as it is written.  Each one writes its own file, so a line that did
* not run leaves a file missing.
use fxdata/master.dta, clear
keep if price > 4000
export delimited using "fxdata/exp_plain.csv", replace
quietly export delimited id make price using "fxdata/exp_quietly.csv", replace
capture export delimited using "fxdata/exp_capture.csv", nolabel replace
noisily export delimited using "fxdata/exp_noisily.tsv", delimiter(tab) replace
capture noisily export delimited using "fxdata/exp_capnois.csv", novarnames replace
export excel using "fxdata/exp_plain.xlsx", firstrow(variables) replace
quietly export excel id make mpg using "fxdata/exp_quietly.xlsx", sheet("cars") firstrow(variables) replace
save fxdata/out_export.dta, replace
