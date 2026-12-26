*! version 0.5.11  27dec2026  Eric A. Booth, Sr Researcher, Texas 2036
*! _mm_tag -- strip the "#file:line[:extra]#" marker that the run-mode
*! rewriter inserts immediately after an instrumented command word.
*!
*! Input  : global MM_R_ARG   (verbatim copy of the wrapper's `0')
*! Output : global MM_R_ARG   (the same text with the marker removed)
*!          global MM_R_TF    file index, or "."
*!          global MM_R_TL    original line number, or "."
*!          global MM_R_TX    extra field, or ""
*! Uses ": copy" throughout so that a literal $ or backtick surviving in a
*! user command is never re-expanded by this helper.
*!
*! Three words instead of a marker run the user's command as a plain run
*! would, between the wrapper's own steps:
*!     _mm_tag go <command>   puts back the r(), _rc and version that the
*!                            command would find in a plain run, and runs it
*!     _mm_tag hold           sets aside the r() that the command left
*!     _mm_tag done           the wrapper's last step: the r() and _rc that
*!                            the command left are what the next line sees
*! And _mm_tag keep <command> runs a macro drop and keeps the run's own
*! globals, which macro drop _all would remove.  Where it can, the rewriter
*! leaves the macro drop as it is, because that also drops the locals of the
*! do-file, and writes _mm_tag stash before it and _mm_tag unstash after it.

program define _mm_tag
    * _rc as the user's previous line left it; read before anything else
    local rc0 = _rc
    local vk = _caller()
    version 16
    gettoken what cmdline : 0
    if "`what'" == "go" {
        local vv "$MM_R_VV"
        if "`vv'" == "" local vv "`vk'"
        capture _return restore _mmret
        capture error $MM_R_RC0
        version `vv': `macval(cmdline)'
        global MM_R_RC1 = _rc
        exit
    }
    if "`what'" == "hold" {
        capture _return drop _mmret
        capture _return hold _mmret
        exit
    }
    if "`what'" == "done" {
        local rc1 "$MM_R_RC1"
        capture _return restore _mmret
        if "`rc1'" != "" capture error `rc1'
        exit
    }
    if "`what'" == "stash" {
        mata: st_global("MM_R_RC0", "`rc0'")
        mata: _mm_kn = _mm_own()
        mata: _mm_kv = J(rows(_mm_kn), 1, "")
        mata: for (_mm_ki = 1; _mm_ki <= rows(_mm_kn); _mm_ki++) _mm_kv[_mm_ki] = st_global(_mm_kn[_mm_ki])
        capture error `rc0'
        exit
    }
    if "`what'" == "unstash" {
        mata: for (_mm_ki = 1; _mm_ki <= rows(_mm_kn); _mm_ki++) st_global(_mm_kn[_mm_ki], _mm_kv[_mm_ki])
        mata: mata drop _mm_kn _mm_kv _mm_ki
        capture error $MM_R_RC0
        exit
    }
    if "`what'" == "keep" {
        * macro drop _all takes this program's locals too, so the copies
        * wait in Mata
        mata: st_global("MM_R_RC0", "`rc0'")
        mata: _mm_kn = _mm_own()
        mata: _mm_kv = J(rows(_mm_kn), 1, "")
        mata: for (_mm_ki = 1; _mm_ki <= rows(_mm_kn); _mm_ki++) _mm_kv[_mm_ki] = st_global(_mm_kn[_mm_ki])
        capture noisily `macval(cmdline)'
        local rc = _rc
        mata: for (_mm_ki = 1; _mm_ki <= rows(_mm_kn); _mm_ki++) st_global(_mm_kn[_mm_ki], _mm_kv[_mm_ki])
        mata: mata drop _mm_kn _mm_kv _mm_ki
        if `rc' exit `rc'
        capture error $MM_R_RC0
        exit
    }
    global MM_R_RC0 = `rc0'
    global MM_R_RC1 = `rc0'
    * a program that a do-file defined outlives the run; it then works as
    * written and reports nothing
    if `"$MM_R_JRN"' == "" global MM_R_NOLED "noledger"
    local s : copy global MM_R_ARG
    local f "."
    local l "."
    local x ""
    gettoken tok rest : s
    local n = strlen(`"`tok'"')
    if `n' >= 5 & substr(`"`tok'"', 1, 1) == "#" & substr(`"`tok'"', `n', 1) == "#" {
        local body = substr(`"`tok'"', 2, `n' - 2)
        local p = strpos("`body'", ":")
        if `p' > 1 {
            local f  = substr("`body'", 1, `p' - 1)
            local r2 = substr("`body'", `p' + 1, .)
            local p2 = strpos("`r2'", ":")
            if `p2' {
                local x  = substr("`r2'", `p2' + 1, .)
                local r2 = substr("`r2'", 1, `p2' - 1)
            }
            local l "`r2'"
            global MM_R_ARG : copy local rest
        }
    }
    global MM_R_TF "`f'"
    global MM_R_TL "`l'"
    global MM_R_TX "`x'"
end

version 16
mata:
// the names of the run's own globals
string colvector _mm_own()
{
    string colvector n
    real scalar      i
    real colvector   k
    n = st_dir("global", "macro", "MM_*")
    k = J(rows(n), 1, 0)
    for (i = 1; i <= rows(n); i++) {
        k[i] = regexm(n[i], "^MM_(R_|SRNG[01KV]$|LASTJ$|LASTOUT$)")
    }
    return(rows(n) ? select(n, k) : n)
}
end
