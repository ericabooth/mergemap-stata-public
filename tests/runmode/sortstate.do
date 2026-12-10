* sortstate.do: mergemap run must leave Stata's sort randomizer where a
* plain run of the same do-files leaves it.
*
* Run from tests/runmode/:  stata-mp -b do sortstate.do
* Success check: the log must contain no line containing "FAIL".  The log
* does contain r(601) lines: the failing fixture fx_tieserr.do provokes them
* on purpose, once in the plain build and once under mergemap run.
*
* Stata's sort puts the rows in a random order before it sorts them, so a
* randomizer decides the order that tied rows take, and every sort that
* has to order tied rows advances that randomizer.  This file starts from
* a session that has already sorted, builds each fixture pipeline twice
* from the same randomizer state (once with a plain do, once under
* mergemap run) and then compares, for the two builds:
*   - c(sortrngstate) right after the build, where this Stata has it;
*   - r(sortseed) from query sortseed right after the build, which Stata
*     16.1 and 19.5 both report;
*   - the order of tied rows after one more sort (mmties);
*   - c(rngstate) before and after the build, because mergemap draws no
*     random numbers and must not move that state either;
*   - every dataset the build saves, with datasignature and cf _all.
* The three pipelines are fx_ties.do (sorts, an m:1 merge and a collapse,
* all on tied keys, run with examples(2) so the diagnostics run too),
* fx_tieserr.do (sorts on a tied key, then fails) and fx_build.do run with
* stop(0.01), which ends the run with r(9).

clear all
set more off
adopath ++ "../../src"
global NPASS = 0
global NFAIL = 0
global NSKIP = 0

capture confirm file "fxdata/regions.dta"
if _rc do makefx.do
capture mkdir base

which mergemap
which _mm_run

* ---- a session that has already sorted ----------------------------------
* A fixed seed makes the starting state repeatable; the tie sorts after it
* move the randomizer past the seed's starting point, as any working
* session does.  Run mode must start the pipeline from this state, not from
* the seed.
set sortseed 20261210
forvalues i = 1/3 {
    quietly use fxdata/census.dta, clear
    sort region
}
mmsrs get
global S0  `"$SRS"'
global S0K "$SRSK"
display as txt "sort randomizer read through: $S0K"
local c = ("$S0K" != "")
mmok `c' "this Stata reports the sort randomizer's state"
local nocrs = (`"$SRSC"' == "")

foreach sc in ties tieserr stop {
    if "`sc'" == "ties" {
        local f    "fx_ties.do"
        local ro   "examples(2)"
        local outs "fxdata/out_ties1.dta fxdata/out_ties2.dta"
    }
    if "`sc'" == "tieserr" {
        local f    "fx_tieserr.do"
        local ro   ""
        local outs "fxdata/out_tieserr1.dta"
    }
    if "`sc'" == "stop" {
        local f    "fx_build.do"
        local ro   "stop(0.01)"
        local outs "fxdata/out_build.dta"
    }
    display as txt _newline "==== `f': plain build, then mergemap run ===="
    foreach how in plain run {
        foreach o of local outs {
            capture erase "`o'"
        }
        * both builds start from the same randomizer state
        mmsrs set $S0K $S0
        local rng0 `"`c(rngstate)'"'
        if "`how'" == "plain" {
            capture noisily do `f'
        }
        else {
            capture noisily mergemap run `f', out("j_`sc'.tsv") `ro'
        }
        local rc_`how' = _rc
        * read everything before anything else can sort
        mmsrs get
        local c_`how' `"$SRSC"'
        local q_`how' `"$SRSQ"'
        local rngok_`how' = (`"`c(rngstate)'"' == `"`rng0'"')
        mmties
        local ord_`how' "$TIEORD"
        display as txt "`how' build of `f': rc = `rc_`how''"
        display as txt "  r(sortseed) after it: `q_`how''"
        if !`nocrs' display as txt "  c(sortrngstate) after it: `c_`how''"
        display as txt "  ids after one more sort on region: " ///
            substr("`ord_`how''", 1, 60) " ..."
        if "`how'" == "plain" {
            local j = 0
            foreach o of local outs {
                local ++j
                quietly use "`o'", clear
                quietly datasignature
                local sig`j' = r(datasignature)
                quietly save "base/sortstate_`sc'_`j'.dta", replace
            }
        }
    }

    if "`sc'" == "stop" {
        local c = (`rc_plain' == 0 & `rc_run' == 9)
        mmok `c' "`f': the plain build runs and stop(0.01) ends the run with r(9) [`rc_plain' vs `rc_run']"
    }
    else {
        local c = (`rc_plain' == `rc_run')
        mmok `c' "`f': plain build and mergemap run return the same rc [`rc_plain' vs `rc_run']"
    }
    if `nocrs' {
        mmok skip "`f': c(sortrngstate) after mergemap run equals c(sortrngstate) after the plain build" ///
            0 "this Stata has no c(sortrngstate)"
    }
    else {
        local c = (`"`c_plain'"' == `"`c_run'"')
        mmok `c' "`f': c(sortrngstate) after mergemap run equals c(sortrngstate) after the plain build"
    }
    local c = (`"`q_plain'"' == `"`q_run'"' & `"`q_plain'"' != "")
    mmok `c' "`f': r(sortseed) after mergemap run equals r(sortseed) after the plain build"
    local c = ("`ord_plain'" == "`ord_run'")
    mmok `c' "`f': one more sort orders the tied rows the same way after both builds"
    local c = (`rngok_plain' & `rngok_run')
    mmok `c' "`f': c(rngstate) is unchanged by either build"

    local j = 0
    foreach o of local outs {
        local ++j
        capture confirm file "`o'"
        if _rc {
            mmok 0 "`f': mergemap run saved `o'"
            continue
        }
        quietly use "`o'", clear
        quietly datasignature
        local c = ("`r(datasignature)'" == "`sig`j''")
        mmok `c' "`f': datasignature identical for `o'"
        capture noisily cf _all using "base/sortstate_`sc'_`j'.dta", verbose
        local c = (_rc == 0)
        mmok `c' "`f': cf _all clean for `o'"
    }
}

* ---- summary -------------------------------------------------------------
display as txt _newline "==== sortstate.do: $NPASS passed, $NFAIL failed, " ///
    "$NSKIP skipped ===="
if $NFAIL > 0 {
    display as err "FAIL: $NFAIL sort-state check(s) failed"
}

* ---- tidy the scratch journals this file wrote --------------------------
foreach sc in ties tieserr stop {
    capture erase "j_`sc'.tsv"
}
