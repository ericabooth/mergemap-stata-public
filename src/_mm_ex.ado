*! version 0.5.7  10dec2026  Eric A. Booth, Sr Researcher, Texas 2036
*! _mm_ex -- examples(#): list a few sample rows of a join, showing the key
*! variables and the _merge category only, never whole rows.
*! The rows are copied into a scratch frame first, so the data in memory is
*! neither sorted nor altered.

program define _mm_ex
    version 16
    syntax , [keys(string) n(integer 5)]
    if `n' <= 0 exit
    if `"`keys'"' == "" | `"`keys'"' == "." exit
    * Nothing below sorts: frame put, keep, rename and list leave the sort
    * randomizer's state as they found it (measured on Stata 16.1 and 19.5).
    * The state is still read here and set back on the way out, after an
    * error too, so a later edit that adds a sort cannot change how the
    * user's later sorts order tied rows.  Nothing here draws random numbers
    * either, and no other part of the package does, so c(rngstate) is left
    * alone.
    _mm_srng get srs srk
    capture frame drop _mmex
    capture frame put `keys' _mm_merge_tmp, into(_mmex)
    local rc = 0
    if !_rc {
        capture noisily frame _mmex {
            qui keep if _mm_merge_tmp != 3
            rename _mm_merge_tmp _merge
            if _N == 0 {
                di as txt "    examples: every row matched"
            }
            else {
                local top = min(`n', _N)
                di as txt "    examples (unmatched rows, key and category only):"
                list `keys' _merge in 1/`top', noobs abbreviate(16)
            }
        }
        local rc = _rc
    }
    capture frame drop _mmex
    _mm_srng set `srk' `srs'
    if `rc' exit `rc'
end
