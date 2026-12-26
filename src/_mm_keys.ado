*! version 0.5.11  27dec2026  Eric A. Booth, Sr Researcher, Texas 2036
*! _mm_keys -- duplicate counts, coverage, and top-k unmatched keys for a
*! join, computed in Mata with a hash table.
*!
*! Why Mata hash tables and not duplicates, contract or merge.  Stata's sort
*! orders tied rows with a randomizer, and every sort that has to order tied
*! rows advances it, in a scratch frame too (see _mm_srng).  _mm_pre calls
*! this program in the middle of the user's pipeline, just before the user's
*! join runs, so a sort here would change how the user's later sorts order
*! tied rows, and a collapse (mean) downstream could then differ in the last
*! bits.  duplicates and an m:1 merge advance the randomizer, and so does
*! Mata's sort() (all measured on Stata 16.1 and 19.5), so the code below
*! neither sorts nor calls sort(): asarray() counts the key values with a hash
*! table, which leaves the randomizer as it found it.  No caller needs to set
*! the state back after this program.
*!
*! Reads the key variables of the data in memory and of frame $MM_R_UKF.  Neither
*! is modified.
*!
*! Output globals: MM_R_DUPM MM_R_DUPU   obs minus distinct key values
*!                 MM_R_COVMN MM_R_COVMD master rows matched / master rows
*!                 MM_R_COVUN MM_R_COVUD using rows matched / using rows
*!                 MM_R_COVM MM_R_COVU   the two percentages
*!                 MM_R_TOPK             most frequent unmatched master keys

program define _mm_keys
    version 16
    syntax , keys(string) [k(integer 3)]
    foreach g in DUPM DUPU COVM COVU COVMN COVMD COVUN COVUD {
        global MM_R_`g' "."
    }
    global MM_R_TOPK ""
    if `"`keys'"' == "" | `"`keys'"' == "." exit
    capture frame $MM_R_UKF: qui count
    if _rc exit
    foreach v of local keys {
        capture confirm variable `v'
        if _rc exit
    }
    capture mata: _mm_kcalc("`keys'", `k')
end

version 16
mata:

string colvector _mm_kvec(string rowvector vars)
{
    real scalar    j, n, i, idx
    string colvector out, s
    real colvector   x

    n = st_nobs()
    out = J(n, 1, "")
    if (n == 0) return(out)
    for (j = 1; j <= cols(vars); j++) {
        idx = st_varindex(vars[j])
        if (idx == .) return(J(0, 1, ""))
        if (st_isstrvar(idx)) {
            s = st_sdata(., idx)
        }
        else {
            x = st_data(., idx)
            s = J(n, 1, "")
            for (i = 1; i <= n; i++) {
                if (x[i] == .) s[i] = "."
                else s[i] = strofreal(x[i], "%21x")
            }
        }
        out = out :+ (char(31) :+ s)
    }
    return(out)
}

// a key value goes on one display line: tabs and line breaks become spaces
string scalar _mm_kclean(string scalar v)
{
    string scalar t
    t = subinstr(v, char(9),  " ", .)
    t = subinstr(t, char(10), " ", .)
    t = subinstr(t, char(13), " ", .)
    return(t)
}

string scalar _mm_klab(string rowvector vars, real scalar row)
{
    real scalar   j, idx, x
    string scalar s
    s = ""
    for (j = 1; j <= cols(vars); j++) {
        idx = st_varindex(vars[j])
        if (j > 1) s = s + " "
        if (st_isstrvar(idx)) s = s + _mm_kclean(st_sdata(row, idx))
        else {
            // all digits of a whole number: 5123456789, not 5.12e+09
            x = st_data(row, idx)
            s = s + (x < . & x == floor(x) & abs(x) < 1e18 ? strofreal(x, "%21.0f") : strofreal(x))
        }
    }
    return(s)
}

void _mm_kcalc(string scalar keystr, real scalar topk)
{
    string rowvector vars
    string colvector km, ku, uk
    string scalar    cur, lab
    transmorphic     A, B, U
    real scalar      i, j, nb, covmn, covun, c, best, bi
    real rowvector   counts, reps

    vars = tokens(keystr)
    km   = _mm_kvec(vars)
    cur  = st_framecurrent()
    st_framecurrent(st_global("MM_R_UKF"))
    ku = _mm_kvec(vars)
    st_framecurrent(cur)
    if (rows(km) == 0 | rows(ku) == 0) return

    A = asarray_create("string", 1)
    asarray_notfound(A, 0)
    for (i = 1; i <= rows(km); i++) asarray(A, km[i], asarray(A, km[i]) + 1)
    B = asarray_create("string", 1)
    asarray_notfound(B, 0)
    for (i = 1; i <= rows(ku); i++) asarray(B, ku[i], asarray(B, ku[i]) + 1)

    covmn = 0
    for (i = 1; i <= rows(km); i++) {
        if (asarray(B, km[i]) > 0) covmn = covmn + 1
    }
    covun = 0
    for (i = 1; i <= rows(ku); i++) {
        if (asarray(A, ku[i]) > 0) covun = covun + 1
    }

    st_global("MM_R_DUPM",  strofreal(rows(km) - asarray_elements(A), "%18.0g"))
    st_global("MM_R_DUPU",  strofreal(rows(ku) - asarray_elements(B), "%18.0g"))
    st_global("MM_R_COVMN", strofreal(covmn,     "%18.0g"))
    st_global("MM_R_COVMD", strofreal(rows(km),  "%18.0g"))
    st_global("MM_R_COVUN", strofreal(covun,     "%18.0g"))
    st_global("MM_R_COVUD", strofreal(rows(ku),  "%18.0g"))
    st_global("MM_R_COVM",  strofreal(100 * covmn / rows(km), "%4.1f"))
    st_global("MM_R_COVU",  strofreal(100 * covun / rows(ku), "%4.1f"))

    /* the most frequent master keys with no partner in the using file */
    U = asarray_create("string", 1)
    asarray_notfound(U, 0)
    for (i = 1; i <= rows(km); i++) {
        if (asarray(B, km[i]) == 0) {
            if (asarray(U, km[i]) == 0) asarray(U, km[i], i)
        }
    }
    uk = asarray_keys(U)
    nb = rows(uk)
    if (nb == 0) return
    counts = J(1, nb, 0)
    reps   = J(1, nb, 0)
    for (j = 1; j <= nb; j++) {
        counts[j] = asarray(A, uk[j])
        reps[j]   = asarray(U, uk[j])
    }
    lab = ""
    for (c = 1; c <= min((topk, nb)); c++) {
        best = -1
        bi   = 0
        for (j = 1; j <= nb; j++) {
            if (counts[j] > best) {
                best = counts[j]
                bi   = j
            }
        }
        if (bi == 0) break
        if (lab != "") lab = lab + ", "
        lab = lab + _mm_klab(vars, reps[bi]) + " (" + strofreal(best, "%18.0gc") + ")"
        counts[bi] = -1
    }
    st_global("MM_R_TOPK", lab)
}

end
