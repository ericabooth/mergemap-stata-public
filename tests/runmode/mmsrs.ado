*! mmsrs: read or set the state of the randomizer that Stata's sort uses
*! to order tied rows, for the run-mode tests.  It uses what this Stata
*! offers: c(sortrngstate) and -set sortrngstate- where they exist, and
*! -query sortseed-, r(sortseed) and -set sortseed- otherwise (Stata 16.1
*! offers only these).  The tests keep their own copy of this logic, apart
*! from the package's _mm_srng, so that they also run against a release
*! that predates _mm_srng.
*!
*!   mmsrs get               sets globals SRSC (c(sortrngstate), or empty
*!                           where this Stata lacks it), SRSQ (r(sortseed)
*!                           from query sortseed), SRS (SRSC if set, else
*!                           SRSQ) and SRSK (rng, seed, or empty)
*!   mmsrs set kind state    sets the randomizer to state; kind is rng or seed
program define mmsrs
    version 16
    gettoken what 0 : 0
    if "`what'" == "get" {
        global SRSC ""
        global SRSQ ""
        global SRS  ""
        global SRSK ""
        capture local probe = c(sortrngstate)
        if !_rc global SRSC `"`c(sortrngstate)'"'
        capture quietly query sortseed
        if !_rc global SRSQ `"`r(sortseed)'"'
        if `"$SRSC"' != "" {
            global SRS  `"$SRSC"'
            global SRSK "rng"
        }
        else if `"$SRSQ"' != "" {
            global SRS  `"$SRSQ"'
            global SRSK "seed"
        }
    }
    else if "`what'" == "set" {
        gettoken kind state : 0
        local state = strtrim(`"`state'"')
        if "`kind'" == "rng"  set sortrngstate `state'
        if "`kind'" == "seed" set sortseed `state'
    }
    else {
        display as err "mmsrs: get or set"
        exit 198
    }
end
