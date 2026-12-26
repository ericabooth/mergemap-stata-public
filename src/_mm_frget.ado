*! version 0.5.10  27dec2026  Eric A. Booth, Sr Researcher, Texas 2036
*! _mm_frget -- run-mode wrapper around frget.  frget IS rclass (r(k),
*! r(srclist), r(newlist)); those results are captured with "return add"
*! straight after the real command and passed back untouched.

program define _mm_frget
    global MM_R_VV = _caller()
    version 16
    global MM_R_ARG : copy local 0
    _mm_tag
    local 0   : copy global MM_R_ARG
    local mmf  "$MM_R_TF"
    local mml  "$MM_R_TL"
    local dof "."
    if "`mmf'" != "." & "`mmf'" != "" local dof : copy global MM_R_B`mmf'
    if `"`dof'"' == "" local dof "."
    capture _return drop _mmret
    capture _return hold _mmret

    global MM_R_ARG : copy local 0
    _mm_opt
    local opts : copy global MM_R_OPTS
    local body : copy global MM_R_BODY
    local all = strtrim(`"`body', `opts'"')
    if `"`opts'"' == "" local all `"`body'"'
    if `"`all'"' == "" local all "."

    local fname ""
    if regexm(`"`opts'"', "from\(([^)]*)\)") {
        local lv = regexs(1)
        local links : copy global MM_R_LINKS
        while `"`links'"' != "" {
            gettoken a links : links
            gettoken b links : links
            if `"`a'"' == `"`lv'"' local fname `"`b'"'
        }
    }

    local nin = _N
    local kin = c(k)
    capture noisily _mm_tag go frget `macval(0)'
    local rc = _rc
    local nk = .
    capture local nk = r(k)
    _mm_tag hold
    if `rc' {
        _mm_post , dofile(`"`dof'"') line(`mml') class(link) cmd(frget)      ///
            master(work) usingfile(`"frame:`fname'"') result(work)           ///
            nin(`nin') kin(`kin') opts(`"`all'"') severity(stop)             ///
            flags(`"!! frget failed with r(`rc') -- pipeline stopped here"')
        capture _return restore _mmret
        exit `rc'
    }
    local nout = _N
    local kout = c(k)
    local flags ""
    if `nk' < . local flags = trim(string(`nk', "%20.0fc")) + " variables brought over"

    _mm_post , dofile(`"`dof'"') line(`mml') class(link) cmd(frget)          ///
        master(work) usingfile(`"frame:`fname'"') result(work)               ///
        nin(`nin') kin(`kin') nout(`nout') kout(`kout') opts(`"`all'"')      ///
        flags(`"`flags'"')
    if "$MM_R_NOLED" == "" {
        di as txt "mergemap: frget " as res `"`all'"' as txt                 ///
            "   (`dof' line `mml')" _n "    " as res "`kin'" as txt          ///
            " -> " as res "`kout'" as txt " variables"
    }
    _mm_tag done
end
