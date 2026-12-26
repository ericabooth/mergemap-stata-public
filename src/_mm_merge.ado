*! version 0.5.10  27dec2026  Eric A. Booth, Sr Researcher, Texas 2036
*! _mm_merge -- run-mode wrapper around merge.  Transparent by construction.
*!
*! No log is opened anywhere.  Stata caps simultaneous logs at five and
*! texdoc/webdoc own that stack, so nothing here captures merge's printed
*! table; the wrapper counts the _merge categories from the data instead.
*!
*! What is and is not altered.  The ONLY option this wrapper touches is the
*! one that names the merge indicator: generate()/nogenerate are replaced by
*! generate(_mm_merge_tmp), the categories are counted, and the variable is
*! then renamed to the user's name or dropped, which reproduces the user's
*! semantics exactly (verified: identical datasignature, identical value
*! label, identical variable position).  keepusing(), update, replace,
*! sorted, force, assert(), nolabel and nonotes are passed through byte for
*! byte, and assert() therefore keeps Stata's own error behaviour.
*!
*! keep() is passed through too, so the real merge applies it and the rows
*! that remain are in the order a plain run gives them.  (On an m:1 merge with
*! duplicate master keys, using-only rows in the result change how the key
*! sort orders tied rows.)  The categories that keep() drops are counted from
*! key-only scratch frames; with nochecks they are left missing.
*!
*! merge refuses to overwrite an existing _merge (or generate()) variable
*! with r(110).  The same check runs here before the real merge.

program define _mm_merge
    global MM_R_VV = _caller()
    version 16
    global MM_R_ARG : copy local 0
    _mm_tag
    local 0    : copy global MM_R_ARG
    local mmf   "$MM_R_TF"
    local mml   "$MM_R_TL"
    local dof "."
    if "`mmf'" != "." & "`mmf'" != "" local dof : copy global MM_R_B`mmf'
    if `"`dof'"' == "" local dof "."
    capture _return drop _mmret
    capture _return hold _mmret

    * ---------------- pick the command apart ----------------
    global MM_R_ARG : copy local 0
    _mm_opt
    local body  : copy global MM_R_BODY
    local opts  : copy global MM_R_OPTS
    if `"`opts'"' == "" local opts "."
    local rest  : copy global MM_R_OREST
    local okeep : copy global MM_R_OKEEP
    local ogen  : copy global MM_R_OGEN
    local onogen  "$MM_R_ONOGEN"
    local oforce  "$MM_R_OFORCE"
    local oupd    "$MM_R_OUPD"
    local orepl   "$MM_R_OREPL"

    gettoken sub body2 : body
    * the syntax of Stata 10 and earlier names no cardinality; it runs as
    * written, and the event has the row counts but no match counts
    if !inlist(`"`sub'"', "1:1", "1:m", "m:1", "m:m") {
        _mm_using
        local uf : copy global MM_R_UFD
        _mm_lbl , path(`"`uf'"')
        local ulbl : copy global MM_R_LBL
        local keys : copy global MM_R_KEYS
        local nin = _N
        local kin = c(k)
        capture noisily _mm_tag go merge `macval(0)'
        local rc = _rc
        _mm_tag hold
        local sev "note"
        local fl "merge without 1:1, m:1, 1:m or m:m, run unchanged, match counts not recorded"
        if `rc' {
            local sev "stop"
            local fl "!! merge failed with r(`rc') -- pipeline stopped here"
        }
        _mm_post , dofile(`"`dof'"') line(`mml') class(join) cmd(merge)      ///
            keys(`"`keys'"') master(work) usingfile(`"`ulbl'"') result(work) ///
            nin(`nin') kin(`kin') nout(`=_N') kout(`=c(k)')                  ///
            opts(`"`opts'"') severity(`sev') flags(`"`fl'"')
        if "$MM_R_NOLED" == "" {
            di as txt "mergemap: merge `keys' using " as res `"`ulbl'"' as txt ///
                "   (`dof' line `mml')" _n "    " as res `"`fl'"'
        }
        if `rc' {
            capture _return restore _mmret
            exit `rc'
        }
        _mm_tag done
        exit
    }
    global MM_R_ARG : copy local body2
    _mm_using
    local keys  : copy global MM_R_KEYS
    local uf    : copy global MM_R_UF
    local ufd   : copy global MM_R_UFD
    * Journal label for the using file.  _mm_lbl turns a path under c(tmpdir)
    * into tempfile:<name>, which is how use, append, joinby and cross already
    * record a tempfile; without this the merge row carried the raw
    * /var/folders/.../St12345.000004 path and was the one event that did
    * not say "tempfile", so a draw that hides tempfile traffic missed it.
    _mm_lbl , path(`"`ufd'"')
    local ulbl : copy global MM_R_LBL

    * ---------------- which categories survive the user's keep()? ---------
    local kept "1 2 3 4 5"
    local kdrop ""
    local kexp "0"
    if `"`okeep'"' != "" {
        local codes ""
        * the words and abbreviations merge itself accepts (its Mata
        * result() function): mas(ters), us(ings), mat(ches|ched),
        * match_up(dates), match_con(flicts), or the codes 1-5
        foreach w of local okeep {
            local w = strlower("`w'")
            local l = strlen("`w'")
            if inlist("`w'", "1", "2", "3", "4", "5") local c "`w'"
            else if substr("masters", 1, max(3, `l')) == "`w'"          local c "1"
            else if substr("usings", 1, max(2, `l')) == "`w'"           local c "2"
            else if substr("matches", 1, max(3, `l')) == "`w'"          local c "3"
            else if substr("matched", 1, max(3, `l')) == "`w'"          local c "3"
            else if substr("match_updates", 1, max(8, `l')) == "`w'"    local c "4"
            else if substr("match_conflicts", 1, max(8, `l')) == "`w'"  local c "5"
            else local c ""
            if "`c'" != "" local codes "`codes' `c'"
        }
        local codes = strtrim("`codes'")
        if "`codes'" != "" {
            local kexp "1"
            local kept ""
            forvalues j = 1/5 {
                if strpos(" `codes' ", " `j' ") local kept "`kept' `j'"
                else local kdrop "`kdrop' `j'"
            }
            local kept  = strtrim("`kept'")
            local kdrop = strtrim("`kdrop'")
        }
    }

    * ---------------- before ----------------
    local nin = _N
    local kin = c(k)
    _mm_pre , keys(`"`keys'"') usingfile(`"`ufd'"') $MM_R_NOCHK
    local nusing  "$MM_R_NU"
    local kusing  "$MM_R_KU"
    local dupm    "$MM_R_DUPM"
    local dupu    "$MM_R_DUPU"
    local ktype   : copy global MM_R_KTYPE
    local kdrift  "$MM_R_KDRIFT"
    local covmn "$MM_R_COVMN"
    local covmd "$MM_R_COVMD"
    local covun "$MM_R_COVUN"
    local covud "$MM_R_COVUD"
    local covm  "$MM_R_COVM"
    local covu  "$MM_R_COVU"
    local topk  : copy global MM_R_TOPK

    * ---------------- reproduce merge's own name clash error ----------------
    local target ""
    if "`onogen'" == "0" {
        local target = cond(`"`ogen'"' == "", "_merge", `"`ogen'"')
        capture confirm variable `target', exact
        if !_rc {
            di as err "variable `target' already defined"
            capture _return restore _mmret
            exit 110
        }
    }
    capture confirm variable _mm_merge_tmp, exact
    if !_rc {
        di as err "_mm_merge_tmp is reserved by mergemap run and already exists"
        capture _return restore _mmret
        exit 110
    }

    * ---------------- run the real merge, keep() and all ------------------
    local rcmd `"merge `sub' `keys' using `macval(uf)'"'
    local rcmd `"`macval(rcmd)', `macval(rest)' generate(_mm_merge_tmp) noreport"'
    capture noisily _mm_tag go `macval(rcmd)'
    local rc = _rc
    _mm_tag hold
    if `rc' {
        _mm_post , dofile(`"`dof'"') line(`mml') class(join) cmd(merge)      ///
            subtype(`"`sub'"') keys(`"`keys'"') master(work)                 ///
            usingfile(`"`ulbl'"') result(work) nin(`nin') kin(`kin')         ///
            nusing(`nusing') kusing(`kusing') dupmaster(`dupm')              ///
            dupusing(`dupu') force(`oforce') opts(`"`opts'"')                ///
            severity(stop) keytypes(`"`ktype'"')                             ///
            flags(`"!! merge failed with r(`rc') -- pipeline stopped here"')
        * a failed assert() leaves the merged data in memory with its
        * indicator, under the name the user asked for
        capture confirm variable _mm_merge_tmp, exact
        if !_rc {
            if "`onogen'" == "1" qui drop _mm_merge_tmp
            else rename _mm_merge_tmp `target'
        }
        capture _return restore _mmret
        exit `rc'
    }

    * ---------------- categories: observed for the ones that survived, ----
    * ---------------- recovered from the key sets for the ones keep() ----
    * ---------------- removed (missing when nochecks skipped the frames) --
    forvalues j = 1/5 {
        if strpos(" `kept' ", " `j' ") {
            qui count if _mm_merge_tmp == `j'
            local m`j' = r(N)
        }
        else local m`j' "."
    }
    if "`covmd'" != "." {
        if !strpos(" `kept' ", " 1 ") local m1 = `covmd' - `covmn'
        if !strpos(" `kept' ", " 2 ") local m2 = `covud' - `covun'
        if !strpos(" `kept' ", " 3 ") {
            local m3 = `covmn'
            if "`sub'" == "1:m" local m3 = `covun'
        }
        * m:m pairs rows by position, so the key sets do not give its count
        if "`sub'" == "m:m" & !strpos(" `kept' ", " 3 ") local m3 "."
        * under update the matched rows split into 3, 4 and 5; what keep()
        * removed is known when it is one of the three, by subtraction
        if "`oupd'" == "1" & "`sub'" != "m:m" {
            local tot = `covmn'
            if "`sub'" == "1:m" local tot = `covun'
            local out3 ""
            foreach j in 3 4 5 {
                if strpos(" `kept' ", " `j' ") local tot = `tot' - `m`j''
                else {
                    local out3 "`out3' `j'"
                    local m`j' "."
                }
            }
            local out3 = strtrim("`out3'")
            if strlen("`out3'") == 1 local m`out3' = `tot'
        }
    }
    * _merge 4 and 5 exist only under update, so a keep() that removed them
    * from a plain merge removed nothing
    if "`oupd'" == "0" {
        if "`m4'" == "." local m4 = 0
        if "`m5'" == "." local m5 = 0
    }

    * ---------------- result shape ----------------
    * the scratch indicator is still in memory at this point; it is handed
    * over (or dropped) after the ledger has printed, so that examples() can
    * still read it, and k_out already accounts for that
    local nout = _N
    local kout = c(k)
    if "`onogen'" == "1" local kout = `kout' - 1

    * ---------------- coverage ----------------
    if "`covm'" == "." & "`m1'" != "." {
        if `nin' > 0 local covm = string(100 * (`nin' - `m1') / `nin', "%4.1f")
    }
    if "`covu'" == "." & "`m2'" != "." & "`nusing'" != "." {
        if `nusing' > 0 local covu = string(100 * (`nusing' - `m2') / `nusing', "%4.1f")
    }

    * ---------------- flags and severity ----------------
    local flags ""
    if "`sub'" == "m:m" {
        local flags "!! m:m pairs rows by row order within key (not a join)"
    }
    if "`oforce'" == "1" {
        local ff "!! force used"
        if "`kdrift'" == "1" local ff "!! force: `ktype'"
        local flags = cond("`flags'" == "", "`ff'", "`flags'; `ff'")
    }
    else if "`kdrift'" == "1" {
        local flags = cond("`flags'" == "", "!! key type drift: `ktype'", ///
            "`flags'; !! key type drift: `ktype'")
    }
    if "`oupd'" == "1" & "`orepl'" == "1" {
        local ff "update replace"
        if "`m5'" != "." {
            if `m5' > 0 local ff = trim(string(`m5', "%20.0fc")) + ///
                " nonmissing conflicts overwritten"
        }
        local flags = cond("`flags'" == "", "`ff'", "`flags'; `ff'")
    }
    foreach j of local kdrop {
        local lab "master-only"
        if "`j'" == "2" local lab "using-only"
        if "`j'" == "3" local lab "matched"
        if "`j'" == "4" local lab "missing-updated"
        if "`j'" == "5" local lab "conflict-updated"
        local ff ""
        if "`m`j''" == "." {
            local ff "`lab' dropped by keep(`okeep')"
        }
        else if `m`j'' > 0 {
            local ff = trim(string(`m`j'', "%20.0fc")) + " `lab' dropped by keep(`okeep')"
        }
        if "`ff'" != "" {
            local flags = cond("`flags'" == "", "`ff'", "`flags'; `ff'")
        }
    }
    if "`m1'" != "." {
        if `m1' > 0 & strpos(" `kept' ", " 1 ") {
            local ff = trim(string(`m1', "%20.0fc")) + " master-only kept"
            local flags = cond("`flags'" == "", "`ff'", "`flags'; `ff'")
        }
    }
    * using-only rows that keep() retains add rows without multiplying any;
    * they are reported as such and left out of the fan-out test
    local m2k = 0
    if "`m2'" != "." {
        if `m2' > 0 & strpos(" `kept' ", " 2 ") {
            local m2k = `m2'
            local ff = trim(string(`m2', "%20.0fc")) + " using-only kept"
            local flags = cond("`flags'" == "", "`ff'", "`flags'; `ff'")
        }
    }
    if `nin' > 0 {
        if `nout' - `m2k' > `nin' * 1.005 {
            local ff = "row multiplication x" + string((`nout' - `m2k') / `nin', "%4.2f")
            local flags = cond("`flags'" == "", "`ff'", "`flags'; `ff'")
        }
    }

    * severity counts master-only rows.  Using-only rows count too, but only
    * when keep() was given and retains them (keep(2), keep(using), keep(match
    * using) and so on): then they are rows the user chose to carry forward
    * unmatched, and the share is taken over master rows plus those rows.
    * Without keep() the default result also holds using-only rows, but
    * severity stays on the master side, as it always has.
    local unm = 0
    local den = `nin'
    if "`m1'" != "." local unm = `m1'
    if `m2k' > 0 & "`kexp'" == "1" {
        local unm = `unm' + `m2k'
        local den = `nin' + `m2k'
    }
    _mm_sev `unm' `den'
    local sev "$MM_R_SEV"
    if "`sub'" == "m:m" | "`oforce'" == "1" | "`kdrift'" == "1" {
        if "`sev'" == "note" local sev "warn"
    }
    if "`oupd'" == "1" & "`orepl'" == "1" & "`sev'" == "note" local sev "warn"
    if "`sub'" == "m:m" & "`oforce'" == "1" local sev "stop"

    * ---------------- journal ----------------
    _mm_post , dofile(`"`dof'"') line(`mml') class(join) cmd(merge)          ///
        subtype(`"`sub'"') keys(`"`keys'"') master(work)                     ///
        usingfile(`"`ulbl'"') result(work)                                   ///
        nin(`nin') kin(`kin') nusing(`nusing') kusing(`kusing')              ///
        nout(`nout') kout(`kout')                                            ///
        m1(`m1') m2(`m2') m3(`m3') m4(`m4') m5(`m5')                         ///
        dupmaster(`dupm') dupusing(`dupu') force(`oforce') opts(`"`opts'"')  ///
        severity(`sev') keytypes(`"`ktype'"') covermaster(`covm')            ///
        coverusing(`covu') flags(`"`flags'"')

    * ---------------- the ledger -----------------------------------------
    if "$MM_R_NOLED" == "" {
        di as txt "mergemap: merge `sub' `keys' using " as res `"`ulbl'"' ///
            as txt "   (`dof' line `mml')"
        local kt = cond(`"`ktype'"' == ".", "", `"   `ktype'"')
        di as txt "    key: " as res `"`keys'"' as txt "`kt'"
        local nud "."
        if "`nusing'" != "." local nud = trim(string(`nusing', "%20.0fc"))
        local mtot "."
        if "`m3'" != "." {
            local mtot = `m3'
            if "`m4'" != "." local mtot = `mtot' + `m4'
            if "`m5'" != "." local mtot = `mtot' + `m5'
            local mtot = trim(string(`mtot', "%20.0fc"))
        }
        di as txt "    master " as res trim(string(`nin', "%20.0fc")) ///
            as txt " {c |} using " as res "`nud'" ///
            as txt " {c |} matched " as res "`mtot'" ///
            as txt " {c |} result " as res trim(string(`nout', "%20.0fc"))
        if "`covm'" != "." {
            if "`covu'" == "." & "`nusing'" == "0" {
                di as txt "    coverage: " as res "`covm'%" as txt " of master matched; " ///
                    as txt "the using file is empty"
            }
            else if "`covu'" == "." {
                di as txt "    coverage: " as res "`covm'%" as txt " of master matched, " ///
                    as txt "using coverage n/a"
            }
            else {
                di as txt "    coverage: " as res "`covm'%" as txt " of master matched, " ///
                    as res "`covu'%" as txt " of using used"
            }
        }
        * key values are user data: macval() keeps a backtick or a dollar
        * sign inside a key from being read as macro syntax
        if `"`macval(topk)'"' != "" {
            di as txt "    top unmatched keys: " as res `"`macval(topk)'"'
        }
        if `"`flags'"' != "" {
            di as txt "    " as res `"`flags'"'
        }
    }
    if "$MM_R_EX" != "" & "$MM_R_EX" != "0" {
        _mm_ex , keys(`"`keys'"') n($MM_R_EX)
    }

    * ---------------- hand the indicator variable over --------------------
    * merge leaves _rc as the line before it left it
    global MM_R_RC1 "$MM_R_RC0"
    if "`onogen'" == "1" {
        qui drop _mm_merge_tmp
    }
    else {
        rename _mm_merge_tmp `target'
    }
    _mm_tag done
end
