*! version 0.5.10  27dec2026  Eric A. Booth, Sr Researcher, Texas 2036
*! _mm_keepif -- run-mode wrapper around keep.  See _mm_dropif; the two share
*! _mm_filter, which runs the real command and reports the row change.

program define _mm_keepif
    global MM_R_VV = _caller()
    version 16
    global MM_R_ARG : copy local 0
    _mm_tag
    global MM_R_FARG : copy global MM_R_ARG
    global MM_R_FCMD "keep"
    global MM_R_FLINE "$MM_R_TL"
    local mmf "$MM_R_TF"
    local dof "."
    if "`mmf'" != "." & "`mmf'" != "" local dof : copy global MM_R_B`mmf'
    global MM_R_FDOF : copy local dof
    capture _return drop _mmret
    capture _return hold _mmret
    _mm_filter
    _mm_tag done
end
