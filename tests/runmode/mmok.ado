*! mmok -- one PASS/FAIL check for the mergemap run-mode test harness.
*! Kept in an ado-file, not a program in the do-file, because the pipeline
*! under test runs "clear all", which drops in-memory programs but leaves the
*! adopath and the globals alone.
*!
*! Optional third argument: a 1 marks the check as one this Stata cannot
*! meet for a known reason, and a failure is then reported as SKIP and
*! counted in $NSKIP.  A check that passes anyway is still reported as PASS.
*! Optional fourth argument: the reason that the SKIP line prints.  Without
*! it, the line says that this Stata cannot report the sort randomizer's
*! state, which is the reason transparency.do uses.
*! A first argument of skip reports the check as SKIP without evaluating
*! anything, for a check whose input this Stata does not provide.
program define mmok
    version 16
    args cond
    local txt  `"`2'"'
    local excused `"`3'"'
    local why `"`4'"'
    if `"`why'"' == "" local why "this Stata cannot report the sort randomizer's state"
    if "$NPASS" == "" global NPASS = 0
    if "$NFAIL" == "" global NFAIL = 0
    if "$NSKIP" == "" global NSKIP = 0
    if `"`cond'"' == "skip" {
        global NSKIP = $NSKIP + 1
        display as txt "SKIP: `txt' (`why')"
    }
    else if `cond' {
        global NPASS = $NPASS + 1
        display as txt "PASS: `txt'"
    }
    else if `"`excused'"' != "" & `"`excused'"' != "0" {
        global NSKIP = $NSKIP + 1
        display as txt "SKIP: `txt' (`why')"
    }
    else {
        global NFAIL = $NFAIL + 1
        display as err "FAIL: `txt'"
    }
end
