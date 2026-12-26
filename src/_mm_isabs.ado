*! version 0.5.5  09nov2026  Eric Booth
*! _mm_isabs -- is this path absolute?  Returns the answer in r(abs), 1 or 0.
*!
*! Absolute on any platform mergemap supports:
*!   /project/data.dta          unix and macOS
*!   C:\project\data.dta        Windows, drive letter in position 2
*!   \\server\share\data.dta    Windows UNC share
*!   \project\data.dta          Windows, root of the current drive
*!   ~/project/data.dta         the home folder; r(path) holds it expanded
*!
*! r(path) is the path with a leading ~ expanded (unchanged otherwise).
*!
*! With a second file, r(same) is 1 when both names mean the same file; a
*! third argument, replace, also looks for a link from one to the other.
*! With "" odd after the path, only r(odd) is returned: 1 when the path
*! contains a backtick, or a dollar sign before a letter, which Stata would
*! expand, so that the file written would have another name.
*!
*! A path that starts with a backslash is absolute on Windows, so the test
*! covers the UNC and root-relative forms as well as a leading slash and a
*! drive letter.

program define _mm_isabs, rclass
    version 16
    gettoken p 0 : 0
    gettoken other 0 : 0
    gettoken rep   0 : 0
    if "`rep'" == "odd" {
        mata: st_local("odd", strofreal(strpos(st_local("p"), char(96)) | regexm(st_local("p"), "[" + char(36) + "]([A-Za-z_]|" + char(123) + ")")))
        return scalar odd = `odd'
        exit
    }
    local p = strtrim(`"`p'"')
    local a = 0
    * A leading ~ is the home folder.  Stata's file commands expand it, but
    * a path that is pasted after c(pwd) or handed to the shell inside
    * quotes is not, so expand it here and return the result in r(path).
    if `"`p'"' == "~" | substr(`"`p'"', 1, 2) == "~/" |                   ///
        substr(`"`p'"', 1, 2) == "~" + char(92) {
        local h : env HOME
        if "`c(os)'" == "Windows" {
            local h : env USERPROFILE
            if `"`h'"' == "" {
                local hd : env HOMEDRIVE
                local hp : env HOMEPATH
                local h `"`hd'`hp'"'
            }
            if `"`h'"' == "" local h : env HOME
        }
        if `"`h'"' != "" {
            local p `"`h'`=substr(`"`p'"', 2, .)'"'
            local a = 1
        }
    }
    if substr(`"`p'"', 1, 1) == "/"       local a = 1
    if substr(`"`p'"', 1, 1) == char(92)  local a = 1
    if substr(`"`p'"', 2, 1) == ":"       local a = 1
    return scalar abs = `a'
    return local path `"`p'"'
    if `"`other'"' != "" {
        mata: st_local("same", strofreal(_mm_same(st_local("p"), st_local("other"), st_local("rep"))))
        return scalar same = `same'
    }
end

mata:
// the full name of a file: linked folders in its path are followed
string scalar _mm_full(string scalar f)
{
    string scalar p, d, b, w

    p = f
    if (p == "~" | substr(p, 1, 2) == "~/") {
        d = st_macroexpand(char(96) + ": environment HOME" + char(39))
        if (d != "") p = d + substr(p, 2, .)
    }
    w = pwd()
    pathsplit(pathresolve(w, p), d = "", b = "")
    // the last / matters: without it, _chdir() leaves out a .. at the end
    if (d != "") {
        if (_chdir(d + "/") == 0) d = pwd()
        (void) _chdir(w)
    }
    return(pathjoin(d, b))
}

// 1 when out is a link to the file in, or in is a link to out.  Two names with
// the same bytes are told apart by writing out again as a separate file, so
// that a later write to out cannot change in.
real scalar _mm_linked(string scalar out, string scalar in)
{
    real scalar   fh, gone
    string scalar s

    if (!fileexists(out) | !fileexists(in)) return(0)
    s = _mm_bytes(out, .)
    if (s == "") return(0)
    if (s != _mm_bytes(in, strlen(s))) return(0)
    if (_unlink(out)) return(0)
    gone = !fileexists(in)
    fh = fopen(out, "w")
    fwrite(fh, s)
    fclose(fh)
    return(gone)
}

// all bytes of a file; "" if its size is not want, or is over 1 GB
string scalar _mm_bytes(string scalar f, real scalar want)
{
    real scalar   fh, n
    string scalar s

    fh = _fopen(f, "r")
    if (fh < 0) return("")
    fseek(fh, 0, 1)
    n = ftell(fh)
    fseek(fh, 0, -1)
    s = (n > 0 & n <= 1e9 & (want >= . | n == want) ? fread(fh, n) : "")
    fclose(fh)
    return(s)
}

// is file p the file in?  Linked folders are followed, and letter case and the
// two ways to store an accented letter do not count; with replace, a file that
// is a link to the other one counts too.
real scalar _mm_same(string scalar p, string scalar in, string scalar rep)
{
    string scalar a, b

    a = _mm_full(p)
    b = _mm_full(in)
    if (ustrlower(ustrnormalize(a, "nfc")) == ustrlower(ustrnormalize(b, "nfc"))) return(1)
    return(rep != "" ? _mm_linked(a, b) : 0)
}
end
