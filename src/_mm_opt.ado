*! version 0.5.11  27dec2026  Eric A. Booth, Sr Researcher, Texas 2036
*! _mm_opt -- split a command's arguments at the first top-level comma and
*! classify the option list, without disturbing anything it does not name.
*!
*! Input  : global MM_R_ARG   command arguments (already macro-expanded)
*! Output : global MM_R_BODY  everything before the first top-level comma
*!          global MM_R_OPTS  the option string, verbatim
*!          global MM_R_OREST the option string minus generate()/nogenerate/
*!                            noreport -- every other option, keep() included,
*!                            is passed through byte for byte
*!          global MM_R_OKEEP argument of keep(), or ""
*!          global MM_R_OGEN  argument of generate(), or ""
*!          global MM_R_ONOGEN 1 if nogenerate was specified
*!          global MM_R_OFORCE 1 if force was specified
*!          global MM_R_OUPD  1 if update was specified
*!          global MM_R_OREPL 1 if replace was specified
*!          global MM_R_OASRT argument of assert(), or ""
*!          global MM_R_ONOREP 1 if noreport was specified
*!          global MM_R_OBAD  1 if the indicator was named more than once
*!
*! The text is read in Mata, because a macro holding part of a compound
*! quote cannot be compared in ado code.

program define _mm_opt
    version 16
    mata: _mm_optm(st_global("MM_R_ARG"))
end

version 16
mata:

// one flag per character: 1 if the character is inside quotes
real rowvector _mm_optq(real rowvector a)
{
    real scalar    i, n, dep, dq
    real rowvector q

    n   = cols(a)
    q   = J(1, n, 0)
    dep = dq = 0
    for (i = 1; i <= n; i++) {
        if (!dq & a[i] == 96 & i < n) {
            if (a[i + 1] == 34) {
                dep++
                q[i] = q[i + 1] = 1
                i++
                continue
            }
        }
        if (dep) {
            q[i] = 1
            if (a[i] == 34 & i < n) {
                if (a[i + 1] == 39) {
                    dep--
                    q[i + 1] = 1
                    i++
                }
            }
            continue
        }
        if (a[i] == 34) {
            q[i] = 1
            dq   = !dq
        }
        else q[i] = dq
    }
    return(q)
}

real scalar _mm_optis(string scalar full, string scalar nm, real scalar least)
{
    return(strlen(nm) >= least & substr(full, 1, strlen(nm)) == nm)
}

void _mm_optm(string scalar s)
{
    real rowvector a, q
    real scalar    i, n, st, dep, cut, p, drop
    string scalar  body, opts, tok, nm, arg, rest, keep, gen, asrt
    real scalar    ngen, nogen, frc, upd, repl, norep

    // the first comma outside quotes and parentheses
    a   = ascii(s)
    n   = strlen(s)
    q   = _mm_optq(a)
    cut = dep = 0
    for (i = 1; i <= n; i++) {
        if (q[i]) continue
        if      (a[i] == 40) dep++
        else if (a[i] == 41) dep--
        else if (a[i] == 44 & dep <= 0) {
            cut = i
            break
        }
    }
    body = strtrim(cut ? substr(s, 1, cut - 1) : s)
    opts = strtrim(cut ? substr(s, cut + 1, .) : "")

    // one option at a time; a space may stand before the parenthesis
    ngen  = 0
    rest  = keep = gen = asrt = ""
    nogen = frc = upd = repl = norep = 0
    a = ascii(opts)
    n = strlen(opts)
    q = _mm_optq(a)
    i = 1
    while (i <= n) {
        if (!q[i] & (a[i] == 32 | a[i] == 9 | a[i] == 44)) {
            i++
            continue
        }
        st  = i
        dep = 0
        while (i <= n) {
            if (!q[i]) {
                if (a[i] == 40) dep++
                else if (a[i] == 41) {
                    dep--
                    if (dep <= 0) {
                        i++
                        break
                    }
                }
                else if (dep == 0 & a[i] == 44) break
                else if (dep == 0 & (a[i] == 32 | a[i] == 9)) {
                    p = i
                    while (p < n & (a[p] == 32 | a[p] == 9)) p++
                    if (a[p] != 40) break
                    i = p
                    continue
                }
            }
            i++
        }
        tok = substr(opts, st, i - st)
        nm  = tok
        arg = ""
        p   = strpos(tok, "(")
        if (p) {
            nm  = substr(tok, 1, p - 1)
            arg = substr(tok, p + 1, .)
            if (substr(arg, -1, 1) == ")") arg = substr(arg, 1, strlen(arg) - 1)
        }
        nm   = strlower(strtrim(nm))
        drop = 0
        // keep() is recorded, but not removed: run mode lets the real merge
        // apply it, because dropping the rows afterwards changes how the key
        // sort breaks ties and therefore the row order
        if (p) {
            if      (nm == "keep") keep = arg
            else if (_mm_optis("generate", nm, 3)) {
                gen  = strtrim(arg)
                drop = 1
                ngen = ngen + 1 + (gen == "")
            }
            else if (_mm_optis("assert", nm, 3)) asrt = arg
        }
        else if (_mm_optis("nogenerate", nm, 5)) {
            nogen = drop = 1
            ngen++
        }
        else if (_mm_optis("noreport",   nm, 5)) norep = drop = 1
        else if (_mm_optis("force",      nm, 3)) frc   = 1
        else if (_mm_optis("update",     nm, 3)) upd   = 1
        else if (_mm_optis("replace",    nm, 3)) repl  = 1
        if (!drop) rest = strtrim(rest + " " + tok)
    }

    st_global("MM_R_BODY",   body)
    st_global("MM_R_OPTS",   opts)
    st_global("MM_R_OREST",  rest)
    st_global("MM_R_OKEEP",  keep)
    st_global("MM_R_OGEN",   gen)
    st_global("MM_R_OASRT",  asrt)
    st_global("MM_R_ONOGEN", strofreal(nogen))
    st_global("MM_R_OFORCE", strofreal(frc))
    st_global("MM_R_OUPD",   strofreal(upd))
    st_global("MM_R_OREPL",  strofreal(repl))
    st_global("MM_R_ONOREP", strofreal(norep))
    st_global("MM_R_OBAD",   strofreal(ngen > 1))
}
end
