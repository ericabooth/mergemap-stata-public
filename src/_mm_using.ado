*! version 0.5.11  27dec2026  Eric A. Booth, Sr Researcher, Texas 2036
*! _mm_using -- split "keyvars using filename" at the top-level word "using".
*!
*! Input  : global MM_R_ARG
*! Output : global MM_R_KEYS  text before "using" (the key varlist)
*!          global MM_R_UF    the filename exactly as written, so that it can
*!                            be handed straight back to the real command
*!          global MM_R_UFD   the same path with surrounding quotes removed,
*!                            for the journal and the ledger

program define _mm_using
    version 16
    mata: _mm_usingm(st_global("MM_R_ARG"))
end

version 16
mata:
void _mm_usingm(string scalar s)
{
    real rowvector a
    real scalar    i, n, st, dq, dep, cut
    string scalar  keys, uf, ufd

    a   = ascii(s)
    n   = strlen(s)
    st  = dq = dep = cut = 0
    for (i = 1; i <= n + 1; i++) {
        if (i <= n) {
            if (!dq & a[i] == 96 & i < n) {
                if (a[i + 1] == 34) {
                    dep++
                    if (!st) st = i
                    i++
                    continue
                }
            }
            if (dep) {
                if (a[i] == 34 & i < n) {
                    if (a[i + 1] == 39) {
                        dep--
                        i++
                    }
                }
                continue
            }
            if (a[i] == 34) dq = !dq
            if (dq | (a[i] != 32 & a[i] != 9)) {
                if (!st) st = i
                continue
            }
        }
        if (st) {
            if (strlower(substr(s, st, i - st)) == "using") {
                cut = i
                break
            }
            st = 0
        }
    }
    keys = strtrim(cut ? substr(s, 1, st - 1) : s)
    uf   = strtrim(cut ? substr(s, cut, .) : "")
    ufd  = uf
    if (substr(ufd, 1, 2) == char(96) + char(34) &
        substr(ufd, -2, 2) == char(34) + char(39)) {
        ufd = substr(ufd, 3, strlen(ufd) - 4)
    }
    else if (substr(ufd, 1, 1) == char(34) & substr(ufd, -1, 1) == char(34)) {
        ufd = substr(ufd, 2, strlen(ufd) - 2)
    }
    if (keys == "") keys = "."
    st_global("MM_R_KEYS", keys)
    st_global("MM_R_UF",   uf)
    st_global("MM_R_UFD",  ufd)
}
end
