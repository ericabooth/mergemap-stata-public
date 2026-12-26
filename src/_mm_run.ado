*! version 0.5.12  27dec2026  Eric A. Booth, Sr Researcher, Texas 2036
*! _mm_run -- instrumented execution for mergemap.
*!
*! Called by mergemap as:
*!     _mm_run `"`files'"', out(`"`out'"') [examples(#) nochecks warn(#) stop(#)]
*!
*! How it works, and why.  Wrappers that shadow merge by name cannot call the
*! real merge (the wrapper wins the lookup and recurses), and use/save are
*! built-ins that cannot be shadowed at all.  So run mode rewrites each
*! do-file into a temporary copy in which recognised command words are
*! replaced, on the same line, by differently named _mm_* ado-files.  Line
*! numbers are preserved exactly, prefixes are preserved
*! (capture noisily merge -> capture noisily _mm_merge), and because the
*! wrappers are ado-files on the adopath a "clear all" in the middle of the
*! pipeline is harmless: they reload lazily, the run state is kept in
*! globals, and the journal is opened-written-closed once per event.
*!
*! No log is opened anywhere.  Stata caps simultaneous logs at five and
*! texdoc/webdoc own that stack, so nothing here captures printed output; the
*! wrappers compute what they need from the data instead.
*!
*! Sort state.  Stata's sort orders tied rows with a randomizer, and every
*! sort that has to order tied rows advances it (see _mm_srng).  Run mode
*! sorts where a plain run does not: the scanner that _mm_rw calls sorts
*! before the pipeline, and the receipt sorts after it.  _mm_run therefore
*! reads the randomizer's state before anything else, _mm_run_x sets that
*! state back immediately before the pipeline's first do-file and reads the
*! state again right after the pipeline's last command, and _mm_run sets that
*! second state back as its last action on every exit path.  The pipeline
*! starts from the user's state, and the session goes on from the state the
*! pipeline left, as after a plain run.  Apart from the command that each
*! wrapper runs for the user, the wrappers do not sort (their diagnostics run
*! in Mata; see _mm_keys), so the instrumented pipeline moves the randomizer
*! exactly as the plain pipeline does.

program define _mm_run, rclass
    local vv = _caller()
    version 16
    * the first do-file sees the r() that the user left
    capture _return drop _mmrun
    capture _return hold _mmrun
    * the state before run mode sorts anything; _mm_run_x reads it from the
    * globals and stores the post-pipeline state in MM_SRNG1
    _mm_srng get srs0 srk
    global MM_SRNG0 `"`srs0'"'
    global MM_SRNGK "`srk'"
    global MM_SRNG1 ""
    global MM_SRNGV "`vv'"
    capture noisily _mm_run_x `macval(0)'
    local rc = _rc
    return add
    * an error before the pipeline starts leaves the folder of instrumented
    * copies behind; it goes here
    if `"$MM_R_TMP"' != "" {
        _mm_run_tidy
        _mm_rclear
    }
    * after an error before the pipeline ran, MM_SRNG1 is empty and the
    * state read above is the one to set back
    local srs1 : copy global MM_SRNG1
    if `"`srs1'"' == "" local srs1 `"`srs0'"'
    capture _return drop _mmrun
    capture macro drop MM_SRNG0 MM_SRNGK MM_SRNG1 MM_SRNGV
    _mm_srng set `srk' `srs1'
    exit `rc'
end

program define _mm_run_x, rclass
    version 16
    * only the options run mode acts on: drawing options such as export() or
    * saving() are refused, because mergemap draw draws the run's journal
    syntax anything(name=files id="do-file list") [,                          ///
        out(string) EXAMPLEs(integer 0) noCHECKS warn(string) stop(string)    ///
        noFOLD noLEDger noRECEIPT DEBUG]

    if `"`out'"' == "" local out "journal.tsv"
    * the pipeline runs under the version of the caller, as a plain do would
    local vv "$MM_SRNGV"
    * a do-file may cd, so the journal is written by its full path; it may
    * replace an earlier journal, and nothing else
    _mm_isabs `"`out'"'
    local jrn `"`r(path)'"'
    mata: st_local("jrn", pathresolve(pwd(), st_local("jrn")))
    capture confirm file `"`jrn'"'
    if !_rc {
        tempname oh
        file open `oh' using `"`jrn'"', read text
        file read `oh' line
        file close `oh'
        mata: st_local("empty", strofreal(rows(cat(st_local("jrn"))) == 0))
        if substr(`"`macval(line)'"', 1, 10) != "seq" + char(9) + "dofile" & ///
            `empty' == 0 {
            di as err `"mergemap: out() names `out', which exists and is not a mergemap journal"'
            exit 602
        }
    }

    * the rewritten do-files call the wrappers by name, so fail early and
    * plainly if the package was installed without them
    foreach w in _mm_merge _mm_use _mm_save _mm_post _mm_rw _mm_pfx {
        capture which `w'
        if _rc {
            di as err "mergemap run: `w'.ado is not on the adopath; " ///
                "run mode needs the whole package, not mergemap.ado alone"
            exit 601
        }
    }

    * ---------------- resolve the do-file list ----------------
    * mergemap dispatches as  _mm_run `"`files'"', ...  so the whole list can
    * arrive wrapped in one compound quote; unwrap it before treating it as a
    * list, but leave quotes around individual names alone (a single file name
    * may legitimately contain spaces).
    local n0 = strlen(`"`files'"')
    if `n0' > 3 {
        if substr(`"`files'"', 1, 2) == char(96) + char(34) &   ///
           substr(`"`files'"', `=`n0'-1', 2) == char(34) + char(39) {
            local files = substr(`"`files'"', 3, `n0' - 4)
        }
    }
    if `"`files'"' == "" {
        di as err "mergemap run: do-file list required"
        exit 100
    }

    * ---------------- fresh run state ----------------
    _mm_rclear
    global MM_R_SEQ   = 0
    global MM_R_NEV   = 0
    global MM_R_NJOIN = 0
    global MM_R_NFLAG = 0
    global MM_R_NSTOP = 0
    global MM_R_NWARN = 0
    global MM_R_NF    = 0
    global MM_R_NSP   = 0
    global MM_R_EX    = `examples'
    global MM_R_NOCHK "`checks'"
    global MM_R_NOLED "`ledger'"
    global MM_R_WARN  ".05"
    if "`warn'" != "" global MM_R_WARN "`warn'"
    global MM_R_STOP  "`stop'"
    if "`stop'" != "" {
        capture confirm number `stop'
        if _rc {
            di as err "mergemap run: stop() must be a count or a 0-1 fraction"
            exit 198
        }
        if `stop' <= 0 {
            di as err "mergemap run: stop() must be a count of 1 or more, or a share above 0 and below 1;"
            di as err "    stop(1) stops at one row"
            exit 198
        }
    }
    if "`warn'" != "" {
        capture confirm number `warn'
        if _rc {
            di as err "mergemap run: warn() must be a count or a 0-1 fraction"
            exit 198
        }
        if `warn' < 0 {
            di as err "mergemap run: warn() must be a count of 1 or more, or a share from 0 to 1; warn(0) marks nothing"
            exit 198
        }
    }

    * ---------------- temporary tree for the instrumented copies ----------
    tempfile anchor
    * tempfile names are reused within a session, and a run left behind by
    * debug keeps its directory, so try a few suffixes before giving up
    local made = 0
    forvalues t = 0/49 {
        if `made' continue
        local cand `"`anchor'_mmrun`t'"'
        capture mkdir `"`cand'"'
        if !_rc {
            global MM_R_TMP : copy local cand
            local made = 1
        }
    }
    if !`made' {
        di as err "mergemap run: could not create a temporary directory"
        exit 603
    }

    * ---------------- rewrite every do-file, children included ------------
    local disp ""
    foreach f of local files {
        local ff `"`f'"'
        capture confirm file `"`ff'"'
        if _rc {
            capture confirm file `"`ff'.do"'
            if _rc {
                di as err `"mergemap run: file `ff' not found"'
                exit 601
            }
            local ff `"`ff'.do"'
        }
        _mm_reg , path(`"`ff'"')
        local disp = strtrim(`"`disp' `ff'"')
    }
    local top = $MM_R_NF
    local guard = 0
    local more = 1
    while `more' & `guard' < 64 {
        local ++guard
        local more = 0
        forvalues i = 1/$MM_R_NF {
            local done : copy global MM_R_D`i'
            if "`done'" == "0" {
                _mm_rw `i'
                local more = 1
            }
        }
    }

    * ---------------- open the journal with the v2 header -----------------
    tempname jh
    capture file close `jh'
    quietly file open `jh' using `"`jrn'"', write text replace
    file write `jh' "seq" _tab "dofile" _tab "line" _tab "class" _tab "cmd" _tab  ///
        "subtype" _tab "keys" _tab "master" _tab "usingfile" _tab "result" _tab   ///
        "n_in" _tab "k_in" _tab "n_using" _tab "k_using" _tab "n_out" _tab        ///
        "k_out" _tab "m1" _tab "m2" _tab "m3" _tab "m4" _tab "m5" _tab            ///
        "dup_master" _tab "dup_using" _tab "force" _tab "opts" _tab               ///
        "loop_n" _tab "loop_first" _tab "loop_last" _tab "severity" _tab          ///
        "keytypes" _tab "cover_master" _tab "cover_using" _tab "lifecycle" _tab   ///
        "flags" _n
    file close `jh'
    global MM_R_JRN : copy local jrn

    * ---------------- run the instrumented copies -------------------------
    di as txt _newline "mergemap run: executing " as res `"`disp'"' as txt   ///
        " with instrumentation" _newline
    * Say so when _mm_srng found no way to read the sort randomizer's
    * state.  Stata 16.1 and 19.5 both answer query sortseed (tested), so
    * this note is a fallback: without a state to set back, the scanner's
    * sorts above change the order that tied rows take in the pipeline, and
    * the receipt's sorts below change it for the user's later sorts.
    if "$MM_SRNGK" == "" {
        di as txt "mergemap run: this Stata reports the state of sort's " ///
            "tie-breaking randomizer"
        di as txt "               through neither c(sortrngstate) nor " ///
            "query sortseed, so run mode"
        di as txt "               cannot set that state back.  Where a " ///
            "sort, merge or collapse"
        di as txt "               meets tied keys, the pipeline and the " ///
            "sorts after the run can"
        di as txt "               order the tied rows differently than a " ///
            "plain run, and a collapse"
        di as txt "               (mean) can differ in the last bits.  " ///
            "Scan mode executes nothing"
        di as txt "               and is unaffected." _newline
    }
    * the user's state, set back immediately before the pipeline's first
    * command, so the scanner's sorts above leave no trace in the pipeline
    _mm_srng set $MM_SRNGK $MM_SRNG0
    capture _return restore _mmrun
    local rc = 0
    * while, and not forvalues: a macro drop _all in a do-file ends a
    * forvalues or foreach loop that is under way
    local nfile = $MM_R_NF
    local tmpd : copy global MM_R_TMP
    forvalues j = 1/`nfile' {
        local exec`j' : copy global MM_R_R`j'
        local orig`j' : copy global MM_R_A`j'
        local khsh`j' "${MM_R_K`j'}"
    }
    local i = 0
    while `i' < `top' & `rc' == 0 {
        local ++i
        * an earlier do-file of the list may have written this one
        local know ""
        local this : copy local exec`i'
        mata: st_local("know", fileexists(st_local("orig`i'")) ? ///
            strofreal(hash1(cat(st_local("orig`i'"))), "%21.0g") : "")
        if "`know'" != "`khsh`i''" {
            di as txt "mergemap run: " as res `"`orig`i''"' as txt ///
                " changed during the run; it runs unchanged and is not in the journal"
            local this : copy local orig`i'
        }
        capture error 0$MM_SRNGC
        capture noisily version `vv': do `"`this'"'
        local rc = _rc
        global MM_SRNGC ""
    }
    * the pipeline's last command has run, so read the state it left before
    * any of the steps below can sort; _mm_run sets this state back at the
    * end, which undoes the receipt's sorts
    _mm_srng get srs1 srk1
    global MM_SRNG1 `"`srs1'"'

    * ---------------- a do-file dropped the run's own globals -------------
    * macro drop _all on a line of its own keeps them (see _mm_rw).  Behind
    * an if or inside a longer line it takes them, and the record ends there;
    * the wrappers after it run the commands and write nothing
    if `"$MM_R_JRN"' == "" {
        di as txt _newline "mergemap run: a line of the do-files dropped every global, " ///
            "and with them the state of the run."
        di as txt "    The do-files ran to their end or first error, and the journal " ///
            "ends at that line."
        di as txt "    Put macro drop _all on a line of its own to record the rest."
        return local journal  `"`out'"'
        return local files    `"`disp'"'
        global MM_R_NF = `nfile'
        global MM_R_TMP : copy local tmpd
        forvalues j = 1/`nfile' {
            global MM_R_R`j' : copy local exec`j'
        }
        if "`debug'" == "" _mm_run_tidy
        _mm_rclear
        if `rc' exit `rc'
        exit
    }

    * ---------------- failures that the do-files captured ----------------
    * a wrapper cannot see a capture in front of it, so it records every
    * failure as the end of the pipeline.  If the pipeline went on, the
    * failure was captured, and the event is a note.
    if $MM_R_NSTOP > 0 {
        capture mata: _mm_recap(st_global("MM_R_JRN"), strtoreal(st_local("rc")))
    }

    * ---------------- collapse repeated loop events -----------------------
    if "`fold'" == "" & `rc' == 0 {
        capture _mm_fold , journal(`"`jrn'"')
    }

    * ---------------- headline, receipt, returns --------------------------
    local nev  = $MM_R_NEV
    local njn  = $MM_R_NJOIN
    local nfl  = $MM_R_NFLAG
    local nst  = $MM_R_NSTOP
    local nwn  = $MM_R_NWARN
    di as txt _newline "mergemap run: " as res "`nev'" as txt " events, " ///
        as res "`njn'" as txt " joins, journal " as res `"`out'"'
    if `nst' > 0 {
        di as txt "mergemap run: " as res "`nst' stop" as txt ", " ///
            as res "`nwn' warn" as txt " -- see the flags column"
    }
    else if `nwn' > 0 {
        di as txt "mergemap run: " as res "`nwn' warn" as txt " -- see the flags column"
    }
    if `rc' {
        di as err "mergemap run: the pipeline stopped with r(`rc'); the " ///
            "journal holds every event up to the failure"
    }
    if "`receipt'" != "noreceipt" & `nev' > 0 {
        capture noisily mergemap receipt `"`jrn'"'
    }

    return local tmpdir   `"$MM_R_TMP"'
    return local journal  `"`out'"'
    return local files    `"`disp'"'
    return scalar N_events = `nev'
    return scalar N_joins  = `njn'
    return scalar N_flags  = `nfl'
    return scalar N_warn   = `nwn'
    return scalar N_stop   = `nst'

    * ---------------- tidy up --------------------------------------------
    if "`debug'" == "" _mm_run_tidy
    else {
        di as txt "mergemap run: instrumented copies kept in " as res "$MM_R_TMP"
    }
    _mm_rclear

    if `rc' exit `rc'
    if `nst' > 0 {
        di as err "mergemap run: `nst' event(s) breached the stop threshold"
        exit 9
    }
end

program define _mm_run_tidy
    forvalues i = 1/$MM_R_NF {
        local p : copy global MM_R_R`i'
        capture erase `"`p'"'
        capture rmdir `"$MM_R_TMP/`i'"'
    }
    capture rmdir `"$MM_R_TMP"'
end

version 16
mata:
void _mm_recap(string scalar path, real scalar rc)
{
    string colvector   L
    string scalar      fl, tail, tab, head
    real scalar        i, j, p, q, r, n
    L    = cat(path)
    tab  = char(9)
    tail = " -- pipeline stopped here"
    n    = 0
    for (i = 2; i <= rows(L); i++) {
        q  = strrpos(L[i], tab)
        fl = substr(L[i], q + 1, .)
        if (substr(fl, 1, 3) != "!! ") continue
        if (substr(fl, -strlen(tail), .) != tail) continue
        p = strrpos(fl, " failed with r(")
        if (p == 0) continue
        r = strtoreal(substr(fl, p + 15, strrpos(fl, ")") - p - 15))
        if (i == rows(L) & rc != 0 & r == rc) continue
        fl = substr(fl, 4, strlen(fl) - 3 - strlen(tail)) +
            ", captured; the do-file went on"
        /* severity is column 29 of 34: five tabs before the flags column */
        head = substr(L[i], 1, q - 1)
        for (j = 1; j <= 4; j++) {
            q    = strrpos(head, tab)
            fl   = substr(head, q + 1, .) + tab + fl
            head = substr(head, 1, q - 1)
        }
        q    = strrpos(head, tab)
        L[i] = substr(head, 1, q) + "note" + tab + fl
        n++
    }
    if (n == 0) return
    unlink(path)
    p = fopen(path, "w")
    for (i = 1; i <= rows(L); i++) fput(p, L[i])
    fclose(p)
    st_global("MM_R_NSTOP", strofreal(strtoreal(st_global("MM_R_NSTOP")) - n))
    st_global("MM_R_NFLAG", strofreal(strtoreal(st_global("MM_R_NFLAG")) - n))
}
end
