{smcl}
{* *! version 0.5.12  27dec2026  Eric A. Booth, Sr Researcher, Texas 2036}{...}
{vieweralsosee "[D] merge" "help merge"}{...}
{vieweralsosee "[D] append" "help append"}{...}
{vieweralsosee "[D] joinby" "help joinby"}{...}
{vieweralsosee "[D] frlink" "help frlink"}{...}
{viewerjumpto "Quick start" "mergemap##quickstart"}{...}
{viewerjumpto "Installation" "mergemap##install"}{...}
{viewerjumpto "Syntax" "mergemap##syntax"}{...}
{viewerjumpto "Description" "mergemap##description"}{...}
{viewerjumpto "Reading the receipt" "mergemap##receipt"}{...}
{viewerjumpto "Scan mode versus run mode" "mergemap##modes"}{...}
{viewerjumpto "Drawing the map" "mergemap##draw"}{...}
{viewerjumpto "Naming files so they map well" "mergemap##naming"}{...}
{viewerjumpto "Options" "mergemap##options"}{...}
{viewerjumpto "Examples" "mergemap##examples"}{...}
{viewerjumpto "Joins in Stata and SQL" "mergemap##sql"}{...}
{viewerjumpto "Flags and what to do about them" "mergemap##flags"}{...}
{viewerjumpto "Putting a map in a document" "mergemap##embed"}{...}
{viewerjumpto "Limitations" "mergemap##limits"}{...}
{viewerjumpto "Stored results" "mergemap##results"}{...}
{title:Title}

{phang}
{bf:mergemap} {hline 2} Map the merges, appends, and joins across your do-files

{marker quickstart}{...}
{title:Quick start}

{pstd}
If you have never run {bf:mergemap}, start with the demo. It writes three small
example do-files into a new folder, scans them, and shows you the output:{p_end}

{phang2}{stata "mergemap demo":. mergemap demo}{p_end}

{pstd}
Then map your own work. Give {bf:mergemap} your do-files in the order you run
them:{p_end}

{phang2}{cmd:. mergemap 01_clean.do 02_merge.do 03_analyze.do}{p_end}

{pstd}
or give it a folder, and it takes the {cmd:.do} files in name order:{p_end}

{phang2}{cmd:. mergemap build/}{p_end}

{pstd}
A scan executes nothing. {bf:mergemap} reads your do-files as text, prints a
numbered table of every join it found (the {bf:receipt}), and writes the same
record to a small file (the {bf:journal}, {cmd:journal.tsv} unless you choose a
name). To draw the map, type{p_end}

{phang2}{cmd:. mergemap draw}{p_end}

{pstd}
{cmd:mergemap draw} shows the map in the Results window when it fits, and writes
it as a self-contained HTML page when it does not.{p_end}

{marker install}{...}
{title:Installation}

{phang2}{cmd:. ssc install mergemap}{p_end}

{pstd}
The development version installs from the GitHub repository:{p_end}

{phang2}{cmd:. net install mergemap, from("https://raw.githubusercontent.com/ericabooth/mergemap-stata-public/main/") replace}{p_end}

{pstd}
or from a copy of the repository on your machine:{p_end}

{phang2}{cmd:. net install mergemap, from("/path/to/mergemap") replace}{p_end}

{pstd}
{cmd:mergemap} requires Stata 16 or later. It does not need any other Stata
packages, Python, LaTeX, or other external programs.{p_end}

{pstd}
The test battery is an ancillary file, so a plain install does not download it.
{cmd:ssc install mergemap, all} (or {helpb net get:net get mergemap} from GitHub) copies it
into the current directory if you want to run it.{p_end}

{marker syntax}{...}
{title:Syntax}

{p 8 17 2}
{cmd:mergemap} [{cmd:scan}] {it:{help filename:dofile}} [{it:dofile} ...] [{cmd:,}
{opt out(filename)} {opt fold:er(path)} {opt noreceipt}]

{p 8 17 2}
{cmd:mergemap check} {it:dofile} [{it:dofile} ...] [{cmd:,} {opt out(filename)}
{opt fold:er(path)}]

{p 8 17 2}
{cmd:mergemap run} {it:dofile} [{it:dofile} ...] [{cmd:,} {opt out(filename)}
{opt fold:er(path)} {opt ex:amples(#)} {opt nochecks} {opt noreceipt} {opt warn(#)}
{opt stop(#)}]

{p 8 17 2}
{cmd:mergemap draw} [{it:journalfile}] [{cmd:if} {it:exp}] [{cmd:,} {opt exp:ort(target)}
{opt sav:ing(filename)} {it:draw_options}]

{p 8 17 2}
{cmd:mergemap sql} [{cmd:full}|{cmd:left}|{cmd:inner}|{cmd:fanout}|{cmd:joinby}|{cmd:append}|{cmd:cross}|{cmd:mm}]

{p 8 17 2}
{cmd:mergemap demo} [{it:foldername}] [{cmd:,} {opt fold:er(path)} {opt replace}]

{p 8 17 2}
{cmd:mergemap receipt} {it:journalfile} [{cmd:,} {opt check} {opt paths(how)} {opt root(folder)}]

{p 8 17 2}
{cmd:mergemap list} [{it:journalfile}] [{cmd:,} {opt full} {opt paths(how)} {opt root(folder)}]

{p 8 17 2}
{cmd:mergemap detail} {it:#} [{it:journalfile}] [{cmd:,} {opt draw}]

{p 8 17 2}
{cmd:mergemap export} [{it:journalfile}] [{cmd:,} {opt f:ormat(dta|csv|xlsx)}
{opt sav:ing(filename)} {opt replace} {opt paths(how)} {opt root(folder)}]

{p 8 17 2}
{cmd:mergemap clear}

{pstd}
{it:dofile} may be a file name, a folder, or a pattern such as {cmd:0*.do}, and
you may give several of any kind in one call: {cmd:mergemap build/ mask/ extra.do}
scans two folders and then one file, in the order you list them. The {cmd:.do}
files in a folder and the files that match a pattern are taken in name order,
and a missing {cmd:.do} extension is added for you. The option
{opt folder(path)} does the same thing as a folder given as {it:dofile}. It
exists for programs that assemble the call, and you will not usually need
it.{p_end}

{pstd}
{it:journalfile} names a {bf:journal}, the file that {cmd:mergemap} writes when it
scans or runs your do-files, with one line per thing it found. Each recorded
thing (a join, a save, a {cmd:keep if}) is called an {bf:event}, and the
receipt's numbers ({cmd:#1}, {cmd:#2}, ...) count the events. The
{cmd:draw}, {cmd:receipt}, {cmd:list}, {cmd:detail}, and {cmd:export} subcommands
read a journal back. {cmd:receipt} needs the name of the journal. The other four
use the most recent journal if you leave the name out, so the usual sequence is
{cmd:mergemap build/} and then {cmd:mergemap draw}.{p_end}

{synoptset 26 tabbed}{...}
{synopthdr:subcommand}
{synoptline}
{synopt :{opt demo}}write a worked example, scan it, and show the output{p_end}
{synopt :{opt scan}}read do-files without running them {it:(the default)}{p_end}
{synopt :{opt check}}print only the events that have a note or a warning in the flags column{p_end}
{synopt :{opt run}}run the do-files and record what happened{p_end}
{synopt :{opt draw}}draw the map: Results window, HTML, PNG/SVG, mermaid, DOT{p_end}
{synopt :{opt sql}}how each merge form pairs rows, with its name in SQL, R, and Python{p_end}
{synopt :{opt receipt}}reprint the receipt from a saved journal{p_end}
{synopt :{opt list}}the journal as a table; {opt full} for every column{p_end}
{synopt :{opt detail} {it:#}}the journal's full record of event {it:#}; {opt draw} diagrams a join's row pairing{p_end}
{synopt :{opt export}}the journal as a dataset or workbook: {cmd:.dta}, {cmd:.csv}, {cmd:.xlsx}{p_end}
{synopt :{opt clear}}clear the stored journal path; no files are changed{p_end}
{synoptline}
{p2colreset}{...}

{marker description}{...}
{title:Description}

{pstd}
{cmd:mergemap} maps the merges, appends, and joins in a sequence of do-files, so
that you can see how a dataset was built. It finds every {helpb merge},
{helpb append}, {helpb joinby}, {helpb cross}, {helpb frlink}, and
{helpb frget}, along with the steps that change the shape of the data around them
({helpb reshape}, {helpb collapse}, {helpb contract}, {helpb xpose},
{helpb fillin}, {helpb duplicates}) and the steps that change how many rows you
have ({cmd:keep if}, {cmd:drop if}), and reports them in the order your code
performs them.{p_end}

{pstd}
These terms are used throughout this help file. An {bf:event} is one thing
{cmd:mergemap} found in your code: a join, a reshaping step, a {cmd:keep} or
{cmd:drop}, a {cmd:use}, or a {cmd:save}. The {bf:receipt} is the numbered
table printed in the Results window, with one row per event. The {bf:journal} is
the same record written to a tab-separated file, with one line per event. It has
every column the receipt shows and more. The drawings, lists, and exports are all
produced by reading a journal back, so you can draw this week what you scanned
last week. The {bf:map} is the drawing itself.{p_end}

{pstd}
The {cmd:keep} and {cmd:drop} statements are reported with the joins because they
change the row count too. When a dataset comes out smaller than you expected, the
cause is at least as often a {cmd:drop if} a few lines below the merge as the
merge itself. The receipt lists both in order, so you can compare them in one
place.{p_end}

{pstd}
{cmd:mergemap} does not write joins for you, and it does not change your code. It
describes work you have already done. You might use it when you inherit someone
else's project and need to see its structure, when a merge went wrong and you
need to find where, or when you need a record of a data pipeline for a report or
an appendix.{p_end}

{marker receipt}{...}
{title:Reading the receipt}

{pstd}
Every run prints a receipt first. It is a numbered index of what was found, with
one row per event, in the order the code performs them:{p_end}

{p 8 8 2}{c TLC}{hline 72}{c TRC}{p_end}
{p 8 8 2}{c |} {space 1}# {space 1}file{space 11}line{space 1}command{space 6}keys{space 6}using/result{space 6}F{space 1}flags{space 1}{c |}{p_end}
{p 8 8 2}{c BLC}{hline 72}{c BRC}{p_end}

{phang2}
{bf:#} is the event number, and the order the events happen in.{p_end}

{phang2}
{bf:file} and {bf:line} show where in your code the event happens, so you can
find it and fix it.{p_end}

{phang2}
{bf:command} is the Stata command with its form: {cmd:merge m:1},
{cmd:reshape wide}, and so on.{p_end}

{phang2}
{bf:keys} lists the variables the join matches on. Blank means the command does not
take a key ({cmd:append}, {cmd:xpose}).{p_end}

{phang2}
{bf:using/result} is the file, tempfile, or frame being brought in, or, for a
{cmd:save}, the file being written.{p_end}

{phang2}
{bf:F} marks {cmd:force}. Check any mark in this column: {cmd:force} tells
Stata to proceed through a type mismatch it would otherwise refuse.{p_end}

{phang2}
{bf:flags} contains a short note about the event, and {bf:!!} marks the
suspicious ones. See
{help mergemap##flags:Flags and what to do about them}.{p_end}

{marker modes}{...}
{title:Scan mode versus run mode}

{pstd}
Scan mode is the default. {cmd:mergemap} reads your do-files as text and never
executes them, so you can use it on code that will not currently run, on someone
else's project, and on files whose data you do not have. A scan has no access to
anything that exists only at run time, so it reports no observation counts, no
match counts, and no duplicate-key checks.{p_end}

{pstd}
Run mode executes your do-files with instrumentation around each join and records
what happened: observations in and out, the {cmd:_merge} breakdown, how many rows
on each side repeat a key value already seen, and what share of each side found a
partner. Run mode does not change your results. The wrappers call the real
commands with your options, under the version that your do-file sets, and leave
{cmd:r()} and {cmd:_rc} as a plain run does.{p_end}

{pstd}
Start with a scan, because it executes nothing. Switch to run mode when you need
the observed counts, or when a scanned map shows an unresolved macro or loop that
only execution can fill in.{p_end}

{marker draw}{...}
{title:Drawing the map}

{pstd}
{cmd:mergemap draw} makes a picture of a journal. With no argument, it uses
whatever the last {cmd:mergemap}, {cmd:mergemap run}, or {cmd:mergemap demo}
recorded in this session. In a new session, it looks for {cmd:journal.tsv} in the
working directory, which is where a scan writes by default. To draw any other
journal, give its file name.{p_end}

{pstd}
{opt export()} sets the output format:{p_end}

{synoptset 22 tabbed}{...}
{synopt :{opt export(smcl)}}the Results window; the default{p_end}
{synopt :{opt export(html)}}a self-contained page that uses no internet connection and no JavaScript{p_end}
{synopt :{opt export(png)}}a picture drawn by Stata's own graph engine{p_end}
{synopt :{opt export(svg)}}the same drawing, scalable{p_end}
{synopt :{opt export(mermaid)}}a text description of the diagram; see below{p_end}
{synopt :{opt export(dot)}}the same in Graphviz's DOT language{p_end}
{synopt :{opt export(erdiagram)}}a mermaid variant that lists each dataset's merge keys inside its box{p_end}
{synoptline}
{p2colreset}{...}

{pstd}
Mermaid and DOT are plain-text diagram languages. The export is a small text file
that names the boxes and arrows, and other software draws it. GitHub, Quarto,
VS Code, and {browse "https://mermaid.live":mermaid.live} draw mermaid text with
nothing installed. DOT is read by Graphviz and by several online viewers. Use
these formats when you want the map inside a README, a Quarto document, or a wiki
and do not want a separate image file. In a GitHub README, put the exported text
in a fenced code block marked {cmd:```mermaid} and GitHub draws it.{p_end}

{dlgtab:Reading the map}

{pstd}
A box is a dataset: a file, a frame, or the data in memory at that point. The
boxes run down a central column, the {bf:spine}, in the order your code uses
them. Files that are joined in enter from the side, and the arrows show the flow
of data. {bf:[saved]} marks a file your code writes. In the HTML page a dashed box
is a tempfile, and {bf:[tempfile from line 412]} says where it was made. In a PNG
or SVG a dashed box is a frame, and a tempfile is marked {bf:[tempfile]}.{p_end}

{pstd}
A stacked box labelled {cmd:x4:} is a loop drawn once, naming its first and last
file (in the Results window, {opt noellipsis} lists the two on separate lines). A
file on the spine that a loop wrote shows
{cmd:x4} after its name, and a loop that ran once shows the one file it resolved
to. {cmd:keep} and {cmd:drop} steps appear as slim boxes on the spine. Counts in
parentheses were dropped from the result. {cmd:!!} marks anything you should
check. The mark is always text, so it does not depend on colour.{p_end}

{dlgtab:Reading the HTML page}

{pstd}
Each box uses one line per fact. A file that is read and saved straight away,
with nothing drawn between, is one box, which shows the file's name, then
{cmd:-> #4 saved:} and the name it was saved under. If you hid the filters
between the read and the save with an option such as {opt nofilters}, the two
count lines in that box still show that they were there, because rows in and rows
saved differ. A filter or reshape puts its row change on its own line when it
fits, as in {cmd:keep if price < 12000 . 74 -> 60 obs}. A flagged one reads
{cmd:!! 209,634 -> 203,115 (-6,519, 3.1%)}.{p_end}

{pstd}
A join that matched every row says {cmd:all 40 matched, 100% of both sides} in one
line. Otherwise the {cmd:_merge} breakdown and
{cmd:cover: 99.7% of master . 99.2% of using} follow. The result,
{cmd:-> 8 x 63}, appears at the end of the command line.{p_end}

{pstd}
Two markers are explained once, in the legend. {cmd:~} after a name means the path
was built from a macro, and run mode resolves it. {cmd:x?} means a loop over a
list built at run time, which run mode counts. Hover over a box to see its full
record, including what the one-line forms leave out.{p_end}

{dlgtab:When the map is too long}

{pstd}
Suppose your build has a dozen do-files that read raw files, trim them, and merge
them into an analysis file. Scanning a build like that can record a few thousand
events, and most of them are not joins. In one pipeline used to test this package,
3,092 events broke down as 2,527 {cmd:keep} and {cmd:drop} statements, 240 saves
and re-reads of tempfiles inside a single program, and 63 joins, and the full map
came out about 208,000 pixels tall. You can shorten the drawing with the options
below, each of which hides one or more kinds of event. The journal and the receipt
still keep every event. The options combine, and {cmd:draw} prints a line saying
what it hid, so a reader can tell that the map shows only part of the
record:{p_end}

{phang2}{cmd:. mergemap draw, nofilters}{p_end}
{phang2}{cmd:. mergemap draw, norowfilters}{p_end}
{phang2}{cmd:. mergemap draw, novarfilters}{p_end}
{phang2}{cmd:. mergemap draw, notempfiles}{p_end}
{phang2}{cmd:. mergemap draw, filesonly}{p_end}
{phang2}{cmd:. mergemap draw if line < 400 & strpos(dofile, "01_")}{p_end}

{pstd}
{opt nofilters} hides every {cmd:keep} and {cmd:drop}. {opt norowfilters} hides
only the row filters ({cmd:keep} and {cmd:drop} with {cmd:if} or {cmd:in}), and
{opt novarfilters} hides only the variable lists ({cmd:keep varlist},
{cmd:drop varlist}), so you can keep the steps that change the row count and hide
the ones that only trim columns. {opt notempfiles} hides saves to, uses of, and
joins against a tempfile, which is most of what a loop inside a program produces.
{opt notransforms} hides the reshaping steps ({cmd:reshape}, {cmd:collapse},
{cmd:contract}, {cmd:duplicates} and similar commands).{p_end}

{pstd}
{opt joinsonly} is {opt notransforms} plus {opt nofilters}, so the map still shows
the files that your code reads and saves. {opt filesonly} adds
{opt notempfiles} to that, so the map shows how the files on disk are read, joined,
and saved. A join whose using side is a tempfile is
hidden by {opt notempfiles}. When that join is the one you want to see, use an
{cmd:if} instead.{p_end}

{pstd}
The {cmd:if} is evaluated on the journal's own columns, with the count columns as
numbers and the text columns as text, so you can divide a long pipeline by do-file
({cmd:if strpos(dofile, "mask")}), by line range ({cmd:if line >= 400}), by kind
of event ({cmd:if inlist(class, "join", "save")}), or by what happened to the rows
({cmd:if n_out < n_in}). The {cmd:dofile} column contains the do-file's name
without its folder ({cmd:01_clean.do}, not {cmd:build/01_clean.do}), so use only
the name in the condition. Column names are listed under
{help mergemap##results:Stored results} and in the header of the journal
file.{p_end}

{dlgtab:When the labels are too long}

{pstd}
Run mode records the file paths it opened, so a map of a project stored under
{cmd:C:\Users\me\Documents\projects\myproject\data\...} repeats that prefix in
every box. {opt paths(base)} shows file names alone, {opt paths(parent)} the
parent folder and the file name, and {opt paths(#)} the last {it:#} components.
{opt root(folder)} cuts everything above a folder you name, so a path becomes
relative to your project. With {opt root(myproject)} the example above reads
{cmd:data\...}. Because you name the project folder and do not type a prefix, the
command gives the same labels on every machine the project is copied to, whatever
folders it is stored in there. Both options also work for {cmd:mergemap receipt},
{cmd:mergemap list} and {cmd:mergemap export}.{p_end}

{dlgtab:When the Results window is too small}

{pstd}
The Results window has a fixed width. When there are more than {opt maxnodes(#)}
join, reshape, and filter events (default 8), or when you ask for
{opt layout(horizontal)}, {cmd:draw} writes the HTML page instead of the SMCL
drawing and prints the path along with a clickable link that opens it. In a GUI
session it also opens the page for you unless you specify {opt noopen}.
{opt forcesmcl} overrides the count. When a PNG would be too dense for one
readable image, {cmd:draw} splits it into one page per do-file and prints a
note.{p_end}

{marker naming}{...}
{title:Naming files so they map well}

{pstd}
A few habits when you name and arrange your files make the map more useful. None
of them are required, and none of them change how your code runs.{p_end}

{phang2}
Number your do-files in run order. With {cmd:01_clean.do}, {cmd:02_merge.do},
{cmd:03_analyze.do}, the folder order is the run order, so {cmd:mergemap build/}
gives you the pipeline in the order it runs. Without the numbers you have
to list the files yourself in the right order.{p_end}

{phang2}
Give a loop a list that can be read without running the code. A loop over a
literal list or a numlist resolves during the scan, so four merges become one
stacked node naming the first and last file:{p_end}

{phang3}{cmd:forvalues y = 2019/2022 {c -(}}{p_end}
{phang3}{cmd:    merge 1:1 id using acs_`y'.dta, nogenerate}{p_end}
{phang3}{cmd:{c )-}}{p_end}

{pstd}
A loop over a list built while the code runs, from a directory listing or an
{cmd:r()} result, cannot be counted without executing anything, so the map draws
one node showing the unresolved name and flags it. Run mode resolves it. If you
want the scan alone to be informative, use the literal list.{p_end}

{phang2}
Use one stub for a series of files and vary only the index. {cmd:acs_2019.dta}
through {cmd:acs_2022.dta} collapse into {cmd:x4: acs_2019.dta ... acs_2022.dta}.
Files called {cmd:acs19.dta}, {cmd:acs_2020_final.dta} and {cmd:ACS2021v2.dta} are
three unrelated names, so they are drawn as three separate nodes. {helpb reshape}
needs the same kind of name, a common stub with the varying part in one
place.{p_end}

{phang2}
Keep raw and built files in separate folders. If you read from {cmd:raw/} and
write to {cmd:built/}, the map shows which files are sources and which are
outputs, and {cmd:mergemap} can flag two do-files that write the same
path.{p_end}

{phang2}
Save under a name that describes what the file contains. The box shows the name
you chose, so {cmd:built/county_panel.dta} is easier to understand in a figure
than {cmd:temp2.dta}.{p_end}

{marker options}{...}
{title:Options}

{dlgtab:Which files to read}

{synoptset 26 tabbed}{...}
{synopt :{opt fold:er(path)}}read the {cmd:.do} files in {it:path}, in name order{p_end}
{synoptline}
{p2colreset}{...}

{pstd}
You will usually not need {opt folder()}, because a folder passed as the argument
does the same thing: {cmd:mergemap build/} and {cmd:mergemap, folder(build)} are
equivalent.{p_end}

{dlgtab:What to write}

{synoptset 26 tabbed}{...}
{synopt :{opt out(filename)}}write the journal here; default {cmd:journal.tsv}, and {cmd:.tsv} is added to a name without an extension; replaces an earlier journal, and stops with r(602) if the file is anything else{p_end}
{synopt :{opt noreceipt}}skip the receipt table{p_end}
{synoptline}
{p2colreset}{...}

{pstd}
The journal is a tab-separated file with one line per event, and all the other
outputs are built from it. You can read it back with {helpb import delimited} to
audit the joins yourself, or reprint the table with
{cmd:mergemap receipt}.{p_end}

{dlgtab:When to flag unmatched rows}

{synoptset 26 tabbed}{...}
{synopt :{opt warn(#)}}mark an event {bf:warn} when this many rows or more are unmatched, or removed by a filter; {cmd:warn(0)} marks nothing{p_end}
{synopt :{opt stop(#)}}mark it {bf:stop}, and return an error, at this many or more{p_end}
{synoptline}
{p2colreset}{...}

{pstd}
Both take either a count ({cmd:warn(500)}) or a share between 0 and 1
({cmd:warn(.05)}, the default). {cmd:mergemap} grades events {bf:note}, {bf:warn}
or {bf:stop}, because two percent unmatched needs only a note and forty percent is
a crisis, and a single warning symbol would treat them alike. A {bf:stop} makes
{cmd:mergemap run} exit with an error, so you can put it in a master do-file as a
gate before the next step. The error comes after the last do-file has run, when
its files are already saved.{p_end}

{pstd}
Both options belong to {cmd:mergemap run}. A scan counts no rows, so it takes
neither. {opt stop()} has no default, so without it no threshold produces a
{bf:stop}. A {cmd:merge m:m} with {opt force} is always a {bf:stop}, whatever the
thresholds say, because it pairs rows by position and lets the types of shared
variables disagree. A run containing one therefore always ends with r(9).{p_end}

{pstd}
For a {cmd:merge}, the unmatched rows that count are the master-only rows.
Using-only rows count as well when you ask for them. If {opt keep()} retains them
({cmd:keep(2)}, {cmd:keep(using)}, {cmd:keep(match using)}, or any abbreviation
{cmd:merge} accepts), they are rows you chose to keep unmatched, and the share is
then taken over the master rows plus those using-only rows. Without {opt keep()}
the result also contains using-only rows, but they do not count toward {bf:warn}
or {bf:stop}. The flag still reports them as {it:N} {cmd:using-only kept}.{p_end}

{pstd}
A {cmd:keep if} or {cmd:drop if} is graded the same way, by the rows it removes,
and an {cmd:frlink} by the rows it leaves unmatched. A filter that is meant to
remove 10% of the rows ends a run that has {cmd:stop(.10)} with an error, so set
{opt stop()} above any such filter. An {cmd:append}, {cmd:joinby} or {cmd:cross}
is not compared with the thresholds.{p_end}

{dlgtab:Run mode only}

{synoptset 26 tabbed}{...}
{synopt :{opt ex:amples(#)}}after each join, list up to {it:#} of its unmatched rows, keys and {cmd:_merge} only{p_end}
{synopt :{opt nochecks}}skip the duplicate-key check on using files, which is faster on large files{p_end}
{synoptline}
{p2colreset}{...}

{dlgtab:Draw only}

{synoptset 26 tabbed}{...}
{synopt :{opt sav:ing(filename)}}where to write; each format has a default name{p_end}
{synopt :{opt style(boxes|rail)}}Results-window style: full boxes (default), or {cmd:rail}, one line per event{p_end}
{synopt :{opt lay:out(vertical|horizontal)}}down the page (default) or across it{p_end}
{synopt :{opt maxnodes(#)}}the most events to draw in the Results window before switching to HTML{p_end}
{synopt :{opt forcesmcl}}draw in the Results window regardless of size{p_end}
{synopt :{opt compact}}one line per box (Results window); no count lines (HTML){p_end}
{synopt :{opt nocounts} {opt nokeys}}leave counts or keys out{p_end}
{synopt :{opt noellipsis}}list a loop's first and last file on separate lines (Results window only){p_end}
{synopt :{opt notrans:forms}}hide {cmd:reshape}, {cmd:collapse}, {cmd:contract} and similar steps{p_end}
{synopt :{opt nofilters}}hide every {cmd:keep} and {cmd:drop}, on rows or variables{p_end}
{synopt :{opt norow:filters}}hide {cmd:keep} and {cmd:drop} with {cmd:if} or {cmd:in} only{p_end}
{synopt :{opt novar:filters}}hide {cmd:keep varlist} and {cmd:drop varlist} only{p_end}
{synopt :{opt notemp:files}}hide saves to, uses of, and joins against tempfiles{p_end}
{synopt :{opt joinsonly}}{opt notransforms} and {opt nofilters}: no reshaping, {cmd:keep}, or {cmd:drop} steps{p_end}
{synopt :{opt filesonly}}{opt joinsonly} and {opt notempfiles}: only files with names of their own{p_end}
{synopt :{cmd:if} {it:exp}}draw the events for which {it:exp} is true, on the journal's columns{p_end}
{synopt :{opt paths(how)}}{cmd:full} (default), {cmd:base}, {cmd:parent}, or a number of trailing components{p_end}
{synopt :{opt root(folder)}}show every path relative to this folder{p_end}
{synopt :{opt det:ails}}under the HTML map, a written record of each join (the hover text's facts, in prose), each folded until clicked{p_end}
{synopt :{opt embed}}HTML as a fragment to paste into another page; see below{p_end}
{synopt :{opt acc:ent(hex)}}the one colour used for flags and arrowheads{p_end}
{synopt :{opt page(dofile)}}PNG/SVG as one image per do-file{p_end}
{synopt :{opt wid:th(#)}}pixel width of the PNG, a whole number from 400 to 8000; default 1600{p_end}
{synopt :{opt wrap(#)}}label wrap width{p_end}
{synopt :{opt replace}}overwrite a file named in {opt saving()}; the default {cmd:mergemap_map} images are always overwritten, and
a default HTML, mermaid, or DOT file that exists needs {opt replace}{p_end}
{synopt :{opt noopen}}write the HTML but do not open the browser{p_end}
{synoptline}
{p2colreset}{...}

{pstd}
An image you name with {opt saving()} is not overwritten unless you add
{opt replace}. If {it:stub}{cmd:.png} or {it:stub}{cmd:.svg} already exists (or any
page's file, with one image per do-file), {cmd:export(png)} and {cmd:export(svg)}
stop with r(602) before any page is drawn. HTML, mermaid, dot and
{cmd:mergemap export} work the same way. Without {opt saving()} the images go to
{cmd:mergemap_map.png} and {cmd:mergemap_map.svg}, which are overwritten on every
draw.{p_end}

{dlgtab:Receipt, list and export}

{synoptset 26 tabbed}{...}
{synopt :{opt check}}{cmd:receipt} only: print only the flagged events, as {cmd:mergemap check} does{p_end}
{synopt :{opt paths(how)}}shorten the file labels, as for {cmd:draw}{p_end}
{synopt :{opt root(folder)}}paths relative to a folder, as for {cmd:draw}{p_end}
{synopt :{opt f:ormat(dta|csv|xlsx)}}{cmd:export} only; follows the extension of {opt saving()} when omitted{p_end}
{synoptline}
{p2colreset}{...}

{pstd}
{cmd:mergemap export} to {cmd:.xlsx} writes three sheets. {bf:events} has every
event and every column (the receipt with nothing hidden). {bf:joins} has one row
per join with its counts, {cmd:_merge} breakdown and coverage. {bf:filters} has
one row per {cmd:keep} or {cmd:drop} with the rows it removed and the percent.
Count columns are stored as numbers, so you can sort and filter them in Excel. The
workbook keeps all the filters, including any that you hid on the map.{p_end}

{dlgtab:Demo only}

{synoptset 26 tabbed}{...}
{synopt :{opt fold:er(path)}}write the example here; default {cmd:mergemap_demo}; quote a name that contains a space{p_end}
{p2colreset}{...}

{pstd}
Running {cmd:mergemap demo} a second time refreshes the example in place. If the
folder already exists and does not have the demo's own do-files in it, the command
stops with r(602) and writes nothing. {opt replace} proceeds anyway. The demo's
diagram is too large for the Results window, so it is written to
{cmd:demo_map.html} in the same folder.{p_end}

{synoptset 26 tabbed}{...}
{synopt :{opt replace}}write the example into an existing folder that {cmd:mergemap} did not create{p_end}
{synoptline}
{p2colreset}{...}

{marker examples}{...}
{title:Examples}

{pstd}
The examples that write into a subfolder ({cmd:audit/}, {cmd:figures/}) assume
that folder already exists, because {cmd:mergemap} does not create it.{p_end}

{pstd}Write and scan a small example:{p_end}
{phang2}{stata "mergemap demo":. mergemap demo}{p_end}

{pstd}Map your do-files, in the order you run them:{p_end}
{phang2}{cmd:. mergemap 01_clean.do 02_merge.do 03_analyze.do}{p_end}

{pstd}Map a whole folder, or the files that match a pattern, in name order:{p_end}
{phang2}{cmd:. mergemap build/}{p_end}
{phang2}{cmd:. mergemap 0*.do}{p_end}

{pstd}Print only the events that have a note or a warning:{p_end}
{phang2}{cmd:. mergemap check build/}{p_end}

{pstd}Write the journal to a file you name, and skip the receipt table:{p_end}
{phang2}{cmd:. mergemap build/, out(audit/joins.tsv) noreceipt}{p_end}

{pstd}Run the do-files and record the observed counts:{p_end}
{phang2}{cmd:. mergemap run 01_clean.do 02_merge.do 03_analyze.do}{p_end}

{pstd}Run them and list up to five unmatched rows per join:{p_end}
{phang2}{cmd:. mergemap run build/, examples(5)}{p_end}

{pstd}Stop a master do-file if a merge or a filter loses too many rows:{p_end}
{phang2}{cmd:. mergemap run build/, warn(.02) stop(.10)}{p_end}

{pstd}Skip the duplicate-key check on very large using files:{p_end}
{phang2}{cmd:. mergemap run build/, nochecks}{p_end}

{pstd}Draw the most recent journal:{p_end}
{phang2}{cmd:. mergemap draw}{p_end}

{pstd}Draw the joins without the reshaping, {cmd:keep}, and {cmd:drop} steps:{p_end}
{phang2}{cmd:. mergemap draw, joinsonly}{p_end}

{pstd}Hide the reshaping steps and keep the filters, or the reverse:{p_end}
{phang2}{cmd:. mergemap draw, notransforms}{p_end}
{phang2}{cmd:. mergemap draw, nofilters}{p_end}

{pstd}Keep the row filters, which change the counts, and hide the column trims:{p_end}
{phang2}{cmd:. mergemap draw, novarfilters}{p_end}

{pstd}Show how the files on disk relate, without filters, reshaping steps, or tempfiles:{p_end}
{phang2}{cmd:. mergemap draw, filesonly export(html) saving(files.html) replace}{p_end}

{pstd}Draw a long pipeline one page at a time, divided by do-file name and line:{p_end}
{phang2}{cmd:. mergemap draw if strpos(dofile, "01_") & line < 400, filesonly export(html) saving(step1.html) replace}{p_end}
{phang2}{cmd:. mergemap draw if !(strpos(dofile, "01_") & line < 400), filesonly export(html) saving(main.html) replace}{p_end}

{pstd}Draw only the joins that lost rows:{p_end}
{phang2}{cmd:. mergemap draw if class == "join" & n_out < n_in}{p_end}

{pstd}Shorten the labels to file names, or to paths relative to the project folder:{p_end}
{phang2}{cmd:. mergemap draw, paths(base)}{p_end}
{phang2}{cmd:. mergemap draw, root(myproject) export(html) saving(map.html) replace}{p_end}

{pstd}Write the HTML map without the count lines or the keys:{p_end}
{phang2}{cmd:. mergemap draw, export(html) compact nokeys saving(thin.html) replace}{p_end}

{pstd}Map a numbered folder of do-files, then draw the map without the reshaping,
{cmd:keep}, and {cmd:drop} steps:{p_end}
{phang2}{cmd:. mergemap build/}{p_end}
{phang2}{cmd:. mergemap draw, joinsonly export(png) saving(figures/joins) replace}{p_end}

{pstd}Draw a figure for a report:{p_end}
{phang2}{cmd:. mergemap draw, export(png) saving(figures/pipeline) replace}{p_end}

{pstd}Draw a figure for a slide, wider than it is tall:{p_end}
{phang2}{cmd:. mergemap draw, export(html) layout(horizontal) saving(pipeline.html) replace}{p_end}

{pstd}Draw one line per event in the Results window, whatever the size of the map:{p_end}
{phang2}{cmd:. mergemap draw, style(rail) forcesmcl}{p_end}

{pstd}Write text to paste into a GitHub README or a Quarto document:{p_end}
{phang2}{cmd:. mergemap draw, export(mermaid) saving(pipeline) replace}{p_end}

{pstd}Write a fragment for a webdoc2 report, with the written record of each join ({opt details}):{p_end}
{phang2}{cmd:. mergemap draw, export(html) saving(pipe_frag.html) embed details replace}{p_end}

{pstd}Show what a {cmd:joinby} does to row counts:{p_end}
{phang2}{stata "mergemap sql joinby":. mergemap sql joinby}{p_end}

{pstd}Reprint a receipt from a journal you saved earlier:{p_end}
{phang2}{cmd:. mergemap receipt audit/joins.tsv}{p_end}

{pstd}List the journal as a table, then show one event in full, drawn with its counts:{p_end}
{phang2}{cmd:. mergemap list}{p_end}
{phang2}{cmd:. mergemap detail 4, draw}{p_end}

{pstd}Save the journal as a dataset, to audit or graph yourself:{p_end}
{phang2}{cmd:. mergemap export, saving(joins.dta) replace}{p_end}

{pstd}Save it as a workbook with every event, the joins, and the filters on three sheets:{p_end}
{phang2}{cmd:. mergemap export, saving(joins.xlsx) replace root(myproject)}{p_end}

{pstd}Print a receipt with file names only:{p_end}
{phang2}{cmd:. mergemap receipt audit/joins.tsv, paths(base)}{p_end}

{marker sql}{...}
{title:Joins in Stata and SQL}

{pstd}
If you know joins from SQL, R, or Python, this table shows the Stata command for
each of them and what it does to the rows.{p_end}

{synoptset 34}{...}
{synopthdr:Stata}
{synoptline}
{synopt :{cmd:merge 1:1} {it:k} {cmd:using} B}full outer join; every row from both sides{p_end}
{synopt :{cmd:merge 1:1} {it:k} {cmd:using} B{cmd:, keep(3)}}inner join; matched rows only{p_end}
{synopt :{cmd:merge 1:1} {it:k} {cmd:using} B{cmd:, keep(1 3)}}left join; all master rows{p_end}
{synopt :{cmd:merge 1:1} {it:k} {cmd:using} B{cmd:, keep(2 3)}}right join; all using rows{p_end}
{synopt :{cmd:merge 1:1} {it:k} {cmd:using} B{cmd:, keep(1)}}anti join; master rows with no match{p_end}
{synopt :{cmd:merge m:1} {it:k} {cmd:using} B}a lookup; many rows pull one row each{p_end}
{synopt :{cmd:merge 1:m} {it:k} {cmd:using} B}a fan-out; one row becomes many{p_end}
{synopt :{cmd:merge m:m} {it:k} {cmd:using} B}{bf:not a join}; see below{p_end}
{synopt :{cmd:joinby} {it:k} {cmd:using} B}the real many-to-many; all pairs within key{p_end}
{synopt :{cmd:cross using} B}cross join; every row against every row{p_end}
{synopt :{cmd:append using} B}union; stacks rows, matching variables by name{p_end}
{synopt :{cmd:frlink m:1} {it:k}{cmd:, frame(}B{cmd:)}}declares the relationship; moves nothing yet{p_end}
{synopt :{cmd:frget} {it:v}{cmd:, from(}{it:link}{cmd:)}}pulls columns along that relationship{p_end}
{synopt :{cmd:collapse (mean)} {it:x}{cmd:, by(}{it:k}{cmd:)}}aggregate; one row per group{p_end}
{synopt :{cmd:reshape long}/{cmd:wide}}unpivot and pivot{p_end}
{synoptline}

{pstd}
{cmd:mergemap sql} prints this table in the Results window. If you follow it with
one of {cmd:full}, {cmd:left}, {cmd:inner}, {cmd:fanout}, {cmd:joinby},
{cmd:append}, {cmd:cross}, or {cmd:mm}, it prints a worked example of that form
instead, with two toy tables of a few rows each, the command, the result, and the
rule for how many rows come out. The subcommand is named {cmd:sql} because the
join vocabulary most teams share ({it:left join}, {it:inner join}, and the rest)
comes from SQL. It does not require SQL, and it does not change your
data.{p_end}

{pstd}
You can get the same diagram for your own joins. {cmd:mergemap detail}
{it:#}{cmd:, draw} takes event {it:#} from the journal and draws its row pairing
with the observed counts in place of the toy rows, so you can see, for example,
where event 3's 533 master-only rows end up. If the event comes from a scan there
are no counts to draw, and the worked example for its form is shown instead, with
a note saying why.{p_end}

{pstd}
Venn diagrams are a popular way to explain joins, but they show the wrong thing. A
join pairs every row of one table with every row of the other and then keeps the
pairs that satisfy a condition. That is why it can return {it:more} rows than
either input, which no Venn diagram can show. {cmd:mergemap} draws rows and arrows
for this reason.{p_end}

{marker flags}{...}
{title:Flags and what to do about them}

{phang}
{bf:!! m:m} {space 2}{cmd:merge m:m} is not a join. It pairs the first master row
having a key with the first using row having that key, the second with the second,
and so on, so the result depends on the order your data happen to be in. If you
want all pairings, use {helpb joinby}. If you meant a lookup, use {cmd:m:1}. If
you did not know your key had duplicates, run {cmd:duplicates report} on
it.{p_end}

{phang}
{bf:!! force} {space 2}{opt force} lets Stata continue past a type mismatch, for
example a variable stored as a string in one file and numeric in the other. The
merge succeeds, and the using file's values of that variable become missing. Check
the variable named in the flag.{p_end}

{phang}
{bf:!! merge failed} {space 2}The pipeline stopped at this event, and the flag
includes Stata's error code. A failure that your do-file captured
({cmd:capture drop} {it:x}) is a note that ends in {it:captured; the do-file went on}, and
it does not count toward {cmd:r(N_stop)}. On a {cmd:1:1} or {cmd:m:1} merge the most
common cause is a key that is not unique on the side you declared unique, and
{cmd:duplicates report} on the key will show it. Run mode also records how many
rows on each side repeat a key value already seen ({cmd:dup_master} and
{cmd:dup_using} in the journal, {cmd:dup-key obs} on the map), so you can look for
the same problem in the merges that did not fail.{p_end}

{phang}
{it:N} {bf:master-only kept}, {it:N} {bf:using-only kept} {space 2}Rows did not find a
partner. This is often fine, but sometimes it is the whole bug. The flag reports
which side they came from and how many.{p_end}

{phang}
{it:N} {bf:using-only dropped by keep(}...{bf:)} {space 2}A {opt keep()} option removed
rows from the result. The map shows the count in parentheses so you can see what
was removed.{p_end}

{phang}
{bf:!! key type drift} {space 2}The key is stored differently on the two sides. If one
side is a string and the other a number, for example {cmd:id: str6 vs long}, Stata stops the
merge with error 106, even with {opt force}. If both sides are numbers
({cmd:byte} and {cmd:long}) or both are strings ({cmd:str2} and {cmd:str5}), Stata widens the
type and matches every row.{p_end}

{phang}
{bf:!! also saved by} {space 2}This {cmd:save} writes to a file that another
line, named in the flag, also writes. When both run, the second save replaces
the first save's output, and anything that reads the file gets whichever version
was written most recently. Usually one of the two saves is left over from an
older draft of the code. Rename one target, or delete the save you no longer
want.{p_end}

{phang}
{bf:!! stale} {space 2}A saved dataset is older than something it was built from,
so it does not reflect the current code or the current inputs. {cmd:mergemap} only
reports this. To rebuild the file, use {helpb project:project}.{p_end}

{marker coverage}{...}
{title:Counts and coverage}

{pstd}
In run mode {cmd:mergemap} reports, for each join, how the rows resolved and also what
share of each side took part: {it:94% of master matched, 61% of the crosswalk never used}.
From raw counts alone you cannot tell whether 500 unmatched rows are a rounding
error or a serious problem, or that most of a lookup table went unused, which
usually means the key is wrong. The shares show you both.{p_end}

{pstd}
{cmd:mergemap} also reports the most common unmatched key values, because 500
unmatched rows spread over 500 keys is a different problem from 500 rows sharing
one key.{p_end}

{marker embed}{...}
{title:Putting a map in a document}

{pstd}
For Word or LaTeX, use {cmd:draw, export(png)} or {cmd:export(svg)} and insert
the file as a figure. Vertical layout suits a page and horizontal suits a
slide. A long pipeline is easier to read as one image per do-file. You can ask for
that with {opt page(dofile)}, and {cmd:draw} also does it without being asked when
one image would be too dense to read.{p_end}

{pstd}
The PNG is 1600 pixels wide unless you ask otherwise. {opt width(#)} sets
the width, from 400 to 8000 pixels, and the height follows the drawing's
shape. A long or horizontal map, or a figure for a large-format poster,
is easier to read at a larger width:{p_end}

{phang2}{cmd:. mergemap draw, export(png) saving(figures/pipeline) width(2400) replace}{p_end}

{pstd}
{opt width()} applies to {cmd:export(png)} and to {cmd:export(svg)}, which
writes the PNG alongside the SVG. The SVG itself is scalable and has no pixel
width. With any other export, {cmd:draw} prints a note and ignores
{opt width()}. A value that is not a whole number from 400 to 8000 is an
error, r(198), whatever the export.{p_end}

{pstd}
For an HTML report, {cmd:export(html)} writes a self-contained page that needs no
internet connection, JavaScript, or installed software. Inside a {cmd:webdoc} or
{cmd:webdoc2} report, add {opt embed} to get a fragment instead. Its stylesheet is
scoped so that it cannot restyle the report around it, and the drawing scales with
the text column. Paste the fragment into the document body, and it resizes and
prints with the report.{p_end}

{pstd}
For a README, a wiki, or a Quarto document, {cmd:export(mermaid)} and
{cmd:export(dot)} write text that is drawn with nothing installed. GitHub, Quarto,
and VS Code draw mermaid natively, and online viewers draw DOT if you do not have
Graphviz. {cmd:export(erdiagram)} writes mermaid's entity-relationship form, where
the merge keys become attributes and the cardinalities become crow's-foot
symbols.{p_end}

{pstd}
A horizontal diagram is wider than any text column. Let it keep its own width and
scroll sideways, because its labels fall below two pixels when it is squeezed into
a text column.{p_end}

{marker limits}{...}
{title:Limitations}

{phang2}
In scan mode, anything built at run time stays unresolved. A file name assembled
from a macro appears as it is written in your code, and a loop over a list built
from a directory listing cannot be counted. {cmd:mergemap} flags both, and run
mode resolves them.{p_end}

{phang2}
The scanner matches command names in your source, so it misses a join that does
not appear there by name. That includes a join performed inside a command you
wrote yourself, and a join built up as text and then executed.{p_end}

{phang2}
A command on the same line as {cmd:if} or {cmd:else}
({cmd:if _N > 5 drop in 1}) is not on the map and is not instrumented. The same
command inside braces, on a line of its own, is mapped and instrumented.{p_end}

{phang2}
A command behind a {cmd:by}, {cmd:bys}, {cmd:bysort} or {cmd:frame} {it:name}
prefix ({cmd:bysort id: keep if _n == 1}, {cmd:frame f: merge 1:1 id using x})
is recorded in scan mode like any other, with the prefix named in its flags.
Run mode does not instrument it, because the wrappers that count rows are not
byable and do not follow another frame. It runs the line unchanged and records it
in the journal as a {bf:note} event with no counts, so the rows that a
{cmd:bysort id: keep if} removes show up only as a lower count at the next
event.{p_end}

{phang2}
Statements inside a {cmd:frame} {it:name} {cmd:{c -(} ... {c )-}} block
are recorded and, in run mode, instrumented as usual, with the flag
{cmd:inside a frame} {it:name} {cmd:block}. Neither mode tracks which frame
contains the data, so the map draws them as steps on the working data.
{cmd:frame change}, {cmd:cwf} and {cmd:frame copy} are not followed.{p_end}

{phang2}
{cmd:mergemap run} rewrites your do-files into temporary copies with instrumented
command names, keeping your line numbers. It does not alter your files. If one
do-file writes another and then runs it, the new file runs as written, and the
events inside it are not in the journal. Lines
with {cmd:export}, {cmd:sysuse}, {cmd:webuse}, {cmd:saveold}, {cmd:preserve} or
{cmd:restore} run unchanged and are not in the journal of a run, but a scan lists
them. If a do-file uses {cmd:#delimit ;}, the scan is best-effort and is flagged
that way. The journal of a run ends at a {cmd:macro drop _all} that shares its
line with another command, such as {cmd:if}. A {cmd:macro drop _all} on a line of
its own does not end it.{p_end}

{phang2}
Do not nest {cmd:mergemap run} inside {cmd:webdoc do}. Both take control of how a
do-file is executed.{p_end}

{phang2}
Stata's {cmd:sort} puts tied rows in an order that a randomizer picks, and run
mode sorts where a plain run does not, because the scanner sorts before your
do-files start and the receipt sorts after they finish. Run mode therefore reads
the randomizer's state before it sorts anything and sets that state back just
before your first command. Its last step is to set the state your last command
left. As a result, your pipeline, and every {cmd:sort}, {cmd:merge} or
{cmd:collapse} you run after {cmd:mergemap run}, order tied rows exactly as they
would after a plain run. Run mode reads and sets the state through
{cmd:c(sortrngstate)} where Stata has it, and through {cmd:query sortseed} and
{cmd:set sortseed} otherwise. Stata 16 has only the second route.
If a Stata offered neither route, run mode would print a note when it starts,
because tied rows could then come out in a different order than in a plain run
and a {cmd:collapse} mean could differ in the last bits. {cmd:mergemap} draws no
random numbers, so it does not change {cmd:c(rngstate)}. Two tests in the
package's GitHub repository check this: {cmd:tests/runmode/transparency.do}
and {cmd:tests/runmode/sortstate.do}.{p_end}

{marker results}{...}
{title:Stored results}

{pstd}{cmd:mergemap} stores the following in {cmd:r()}:{p_end}

{synoptset 22 tabbed}{...}
{p2col 5 22 26 2: Scalars}{p_end}
{synopt:{cmd:r(N_events)}}number of events recorded; after {cmd:run}, the counts in {cmd:r()} include every pass of a loop, which the receipt shows once{p_end}
{synopt:{cmd:r(N_joins)}}number of joins{p_end}
{synopt:{cmd:r(N_flags)}}number of events at severity {bf:warn} or {bf:stop}{p_end}
{synopt:{cmd:r(N_stop)}}number of events at severity {bf:stop}{p_end}
{synopt:{cmd:r(N_warn)}}after {cmd:run}: number of events at severity {bf:warn}{p_end}
{synopt:{cmd:r(n_pages)}}after {cmd:draw, export(png|svg)}: images written, one per page{p_end}
{p2col 5 22 26 2: Macros}{p_end}
{synopt:{cmd:r(journal)}}path to the journal file; after {cmd:draw}, always the journal you named (or the remembered one), even when a filter drew a cut copy{p_end}
{synopt:{cmd:r(drawn)}}after {cmd:draw}: the journal the drawing was made from. After {cmd:if}, {opt nofilters}, {opt notempfiles}, {opt joinsonly}, {opt paths()}, {opt root()} and the like, this is a cut copy of {cmd:r(journal)} written to {cmd:c(tmpdir)}, so copy it if you want to keep it; otherwise it equals {cmd:r(journal)}{p_end}
{synopt:{cmd:r(files)}}do-files scanned{p_end}
{synopt:{cmd:r(output)}}after {cmd:draw}: the file it wrote; with several, the first of the format asked for{p_end}
{synopt:{cmd:r(files)}}after {cmd:draw} to png, svg, mermaid, dot or erdiagram: every file written, such as {it:stub}{cmd:_td.mmd} and {it:stub}{cmd:_lr.mmd}, or one {it:stub}{cmd:_}{it:dofile}{cmd:.png} per page{p_end}
{synopt:{cmd:r(hidden)}}after {cmd:draw}: what the options and the {cmd:if} left out, in words{p_end}
{synopt:{cmd:r(file)}}after {cmd:export}: the dataset or workbook it wrote, with its extension{p_end}
{p2colreset}{...}

{pstd}
{cmd:mergemap run} leaves these results in place even when it returns an
error, whether the pipeline itself failed or an event crossed {opt stop()}, so
a script can capture the run and then test {cmd:r(N_stop)}. The journal the run
wrote also becomes the default for a later {cmd:mergemap draw}, {cmd:list},
{cmd:detail} or {cmd:export}.{p_end}

{pstd}
The journal's columns, for an {cmd:if} on {cmd:mergemap draw} and for your own
reading of the file:
{cmd:seq dofile line class cmd subtype keys master usingfile result}
{cmd:n_in k_in n_using k_using n_out k_out m1 m2 m3 m4 m5 dup_master dup_using}
{cmd:force opts loop_n loop_first loop_last severity keytypes cover_master}
{cmd:cover_using lifecycle flags}. {cmd:class} is one of
{cmd:source join link transform filter save flow note} ({cmd:source} is a
{cmd:use} or import, {cmd:link} an {cmd:frlink} or {cmd:frget}, {cmd:flow} a
{cmd:do}, {cmd:preserve}, {cmd:restore}, or {cmd:cd}, and {cmd:note} anything
else kept for context, such as a {cmd:#delimit} region). A filter's
{cmd:subtype} is {cmd:if} for a row filter (a scan writes {cmd:in} for
{cmd:keep in} and {cmd:drop in}) and, for a variable list, {cmd:vars} after a
scan and {cmd:.} after a run. {cmd:opts} contains a filter's condition.
{cmd:m1} through {cmd:m5} are the {cmd:_merge} counts. {cmd:usingfile} and
{cmd:result} contain file paths, {cmd:tempfile:}{it:name}, or
{cmd:frame:}{it:name}.{p_end}

{marker related}{...}
{title:Related commands}

{pstd}
{cmd:mergemap} describes joins that have already been written. The commands below
do related jobs, and for some questions one of them is the better choice.{p_end}

{phang2}
{cmd:precombine} (Chatfield, {it:Stata Journal} 15(3), and cited in
{bf:[D] merge}) compares two or more datasets you are about to combine: which
variables they share, which are unique to one file, and whether their value-label
code sets agree. It checks the files before you combine them, and {cmd:mergemap}
maps the joins afterwards, so you can use both.{p_end}

{phang2}
{cmd:project} (Picard) manages a project's build. It tracks which do-files depend
on which files and re-runs only what changed. {cmd:mergemap} reports when an output
looks stale but does not rebuild anything.{p_end}

{phang2}
{cmd:iedropone} (DIME's {cmd:ietoolkit}) drops observations, and stops with an
error unless exactly the expected number were dropped. {cmd:mergemap} reports what
happened, and {cmd:iedropone} checks it against the number you expect.{p_end}

{phang2}
{cmd:flowchart} (Dodd) draws CONSORT and PRISMA participant-flow diagrams, which
show how subjects were included and excluded. It charts participants where
{cmd:mergemap} charts datasets, and it needs LaTeX.{p_end}

{phang2}
{cmd:sankey} (Naqvi) draws a picture of row flows, with flow widths from
{cmd:from}/{cmd:to}/{cmd:value} data.{p_end}

{pstd}
If your code uses a merge wrapper such as {cmd:mmerge}, {cmd:dmerge},
{cmd:mergeall}, {cmd:pullin}, or a merge command of your own, that join is not on
the map at all, because the scanner matches Stata's own command names. You get no
warning, so on a project that uses a wrapper, expect the map to understate the
joins.{p_end}

{title:Also see}

{psee}
Manual: {manlink D merge}, {manlink D append}, {manlink D joinby}, {manlink D frlink}

{psee}
Help: {manhelp merge D}, {manhelp append D}, {manhelp joinby D},
{manhelp frlink D}, {manhelp frget D}, {manhelp reshape D}, {manhelp collapse D}

{title:Companion book}

{pstd}
{cmd:mergemap} is used in Chapter 6 of:{p_end}

{phang}
Booth, E. A., and E. Teas.  January 2027.
{it:Applied Program Evaluation Using Stata: A Practical Workflow from Data to}
{it:Deliverables}.  Austin, TX: Applied Evidence Press.
{browse "https://ericabooth.github.io/applied-evaluation-stata/"}{p_end}


{title:Author}

{pstd}Eric A. Booth{break}
Sr Researcher, Texas 2036{break}
eric.a.booth@gmail.com{p_end}

{pstd}
MIT License. Report issues at the
{browse "https://github.com/ericabooth/mergemap-stata-public":GitHub repository}.{p_end}
