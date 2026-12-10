*! version 0.5.7  10dec2026  Eric A. Booth, Sr Researcher, Texas 2036
*! _mm_srng: read or set the state of the randomizer that Stata's sort uses
*! to order tied rows.
*!
*! Stata's sort puts the rows in a random order before it sorts them, so
*! this randomizer decides the order that rows with equal keys take.  A sort
*! that has to order rows with tied keys advances it, in any frame, and so
*! do merge m:1, duplicates, bysort, egen group, joinby and Mata's sort();
*! collapse and contract advance it on Stata 16.1 but not on 19.5.  A sort
*! of rows already sorted on its keys, a sort on a unique key, merge 1:1,
*! use, save, append, preserve, frame put, levelsof and list leave it alone
*! (all measured on 16.1 and 19.5).  Every later sort or collapse in the
*! session therefore depends on the tie-breaking sorts before it.  Run mode
*! calls this program so that the user's pipeline, and the user's session
*! after the run, see the state a plain run would give them.
*!
*!     _mm_srng get state kind    stores the current state in the caller's
*!                                local state and the method in local kind
*!     _mm_srng set kind state    sets the randomizer to state
*!
*! kind rng:   c(sortrngstate) and set sortrngstate.  Stata 19.5 has both;
*!             Stata 16.1 has neither.
*! kind seed:  query sortseed, r(sortseed) and set sortseed, the route that
*!             the help for set sortseed documents.  Stata 16.1 offers only
*!             this route.  r(sortseed) changes with every sort that breaks
*!             a tie, and set sortseed with that value reproduces the tie
*!             order of the sorts that follow (measured on 16.1 and 19.5).
*! kind empty: neither route works.  get returns an empty state, set does
*!             nothing, and _mm_run prints a warning.
*!
*! get leaves r() as it found it: query sortseed replaces r(), so get moves
*! r() aside first and puts it back afterwards.  set changes nothing but the
*! randomizer, and an error from set is ignored.

program define _mm_srng
    version 16
    gettoken what 0 : 0
    if "`what'" == "get" {
        gettoken lstate 0 : 0
        gettoken lkind  0 : 0
        local st ""
        local kd ""
        capture local probe = c(sortrngstate)
        if !_rc {
            local st `"`c(sortrngstate)'"'
            if `"`st'"' != "" local kd "rng"
        }
        if "`kd'" == "" {
            local st ""
            tempname rr
            _return hold `rr'
            capture quietly query sortseed
            if !_rc local st `"`r(sortseed)'"'
            _return restore `rr'
            if `"`st'"' != "" local kd "seed"
        }
        c_local `lstate' `"`st'"'
        c_local `lkind' "`kd'"
    }
    else if "`what'" == "set" {
        gettoken kd st : 0
        local st = strtrim(`"`st'"')
        if `"`st'"' == "" exit
        if "`kd'" == "rng"  capture set sortrngstate `st'
        if "`kd'" == "seed" capture set sortseed `st'
    }
    else {
        di as err "_mm_srng: get or set"
        exit 198
    }
end
