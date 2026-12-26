*! version 0.5.11  27dec2026  Eric A. Booth, Sr Researcher, Texas 2036
*! _mm_rclear -- drop every run-mode global.  Run state is
*! deliberately kept in globals (they survive "clear all", ado-files reload
*! lazily, and the journal is appended per event), so it has to be cleared
*! explicitly at the start and end of a run.

program define _mm_rclear
    version 16
    capture macro drop MM_R_*
    capture macro drop MM_RW_*
end
