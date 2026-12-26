*! version 0.5.12  27dec2026  Eric A. Booth, Sr Researcher, Texas 2036
*! _mm_do -- run-mode wrapper around do/run of a literal file name.  The
*! rewriter has already produced an instrumented copy of the child do-file
*! and stamped its index into this call's marker, so the child is run from
*! that copy.  Nothing else changes: the child keeps its own local and
*! tempfile scope exactly as a plain "do" would give it, and relative data
*! paths still resolve against the user's working directory because "do"
*! never changes it.

program define _mm_do
    global MM_R_VV = _caller()
    version 16
    global MM_R_ARG : copy local 0
    _mm_tag
    local 0   : copy global MM_R_ARG
    local mmf  "$MM_R_TF"
    local mml  "$MM_R_TL"
    local mmx  "$MM_R_TX"
    local dof "."
    if "`mmf'" != "." & "`mmf'" != "" local dof : copy global MM_R_B`mmf'
    if `"`dof'"' == "" local dof "."
    local rc0 "$MM_R_RC0"
    local vv  "$MM_R_VV"
    capture _return drop _mmret
    capture _return hold _mmret

    * marker extra field: d<child index> for do, r<child index> for run,
    * with "." in place of the index when the child could not be rewritten
    local flav = substr("`mmx'", 1, 1)
    local kid  = substr("`mmx'", 2, .)
    local cmd  = cond("`flav'" == "r", "run", "do")

    local 0 = strtrim(`"`0'"')
    gettoken tgt args : 0, parse(" ,")
    local tgtd `"`tgt'"'
    if substr(`"`tgtd'"', 1, 1) == char(34) {
        local tgtd = substr(`"`tgtd'"', 2, strlen(`"`tgtd'"') - 2)
    }

    local exec `"`tgt'"'
    local flags ""
    if "`kid'" != "" & "`kid'" != "." {
        local rw : copy global MM_R_R`kid'
        * after a cd the same name can be another file, or none, so the
        * instrumented copy stands in only for the file it was made from
        _mm_isabs `"`tgtd'"'
        local now `"`r(path)'"'
        mata: st_local("now", pathresolve(pwd(), st_local("now") + ///
            (pathsuffix(st_local("now")) == "" ? ".do" : "")))
        local was : copy global MM_R_A`kid'
        if `"`rw'"' != "" & `"`now'"' == `"`was'"' {
            * nor does it stand in for a file that was written since then
            local kold "${MM_R_K`kid'}"
            local knew ""
            mata: st_local("knew", fileexists(st_local("now")) ? ///
                strofreal(hash1(cat(st_local("now"))), "%21.0g") : "")
            if "`knew'" == "`kold'" local exec `"`rw'"'
            else local flags "child changed during the run, not instrumented"
        }
    }
    if `"`exec'"' == `"`tgt'"' & "`flags'" == "" local flags "child not instrumented"

    _mm_post , dofile(`"`dof'"') line(`mml') class(flow) cmd(`cmd')          ///
        master(work) usingfile(`"`tgtd'"') result(work) flags(`"`flags'"')
    if "$MM_R_NOLED" == "" {
        di as txt "mergemap: `cmd' " as res `"`tgtd'"' as txt                ///
            "   (`dof' line `mml')"
    }
    capture _return restore _mmret
    capture error `rc0'
    version `vv': `cmd' `"`exec'"' `macval(args)'
end
