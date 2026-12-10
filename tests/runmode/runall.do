* runall.do -- the whole run-mode test battery.
* Run from tests/runmode/:  /usr/local/bin/stata-mp -b do runall.do
*
* Everything goes to one log, runall.log (a nested do does not open a log
* of its own).  Success check on that log:
*   - no line containing "FAIL"
*   - exactly three lines starting with r(#: the r(601) that
*     runmode_errors.do provokes on purpose to prove a half-finished
*     pipeline still leaves a usable journal, and the two r(601) lines that
*     sortstate.do provokes with fx_tieserr.do, once in the plain build and
*     once under mergemap run
* Each of the four do-files can also be run on its own, and then writes its
* own log; transparency.log and runmode_tests.log must be free of r( lines,
* runmode_errors.log and sortstate.log are not.

clear all
set more off

display as txt _newline "================ building fixtures ================"
do makefx.do

display as txt _newline "================ transparency regression ================"
do transparency.do

display as txt _newline "================ run-mode behaviour ================"
do runmode_tests.do

display as txt _newline "================ deliberate failures ================"
do runmode_errors.do

display as txt _newline "================ sort state after a run ================"
do sortstate.do

display as txt _newline "================ run-mode battery complete ================"
