*! mmties: the "one more sort" of sortstate.do.  It loads the fifty
*! states, sorts them on region (four values, so the sort meets ties), and
*! records the order the tied rows take, as the list of ids, in global
*! TIEORD.  Two sessions whose sort randomizers are in the same state
*! produce the same list.
program define mmties
    version 16
    quietly use fxdata/census.dta, clear
    sort region
    local ord ""
    forvalues i = 1/`=_N' {
        local ord "`ord' `=id[`i']'"
    }
    global TIEORD = strtrim("`ord'")
end
