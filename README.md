# mergemap

`mergemap` is a Stata command that maps the merges, appends and joins in your do-files, as a printed receipt, a diagram, or a figure for your appendix. It reads your code without running it, and it can run the code when you want the observed counts.

`mergemap` reads a sequence of do-files and reports the `merge`, `append`, `joinby`, `cross`, `frlink` and `frget` commands in them. It also reports the reshaping steps around those joins (`reshape`, `collapse`, `contract`, `xpose`, `fillin`, `duplicates`) and the filters that change your row count (`keep if`, `drop if`). By default it executes nothing and prints a numbered receipt of what it found.

<img width="720" alt="mergemap diagram of a build do-file" src="images/mergemap_diagram.png" />

## Rationale / use case for this package:

You might use `mergemap` when you inherit a project with six numbered do-files, a `build/` folder, and no record of which file feeds which. Scanning the do-files prints that record before you have read a line of the code.

It also helps when a merge went wrong and you cannot find where. Say the dataset came out at 1,448 rows and you expected 1,936. The map shows the `drop if missing(hours)` on line 31 that removed 488 of them. The merge usually gets the blame when a dataset comes out smaller than expected, but a `drop if` a few lines later is at least as often the cause, so `mergemap` reports both.

You may also need a figure of the data pipeline for a methods appendix, a data-management memo, or a slide that explains to a client how twelve raw files became one analysis file. `mergemap draw, export(png)` writes that figure. `export(html)` writes a page, and `export(mermaid)` writes the diagram as plain text in the mermaid format, which GitHub, Quarto, and VS Code draw with nothing installed (there is an example further down this page).

To see what your joins did to the data, use run mode, which executes the do-files and counts rows at each join. For one merge it might report that 99.1% of the master matched, that 95.2% of the crosswalk was used, that the key is `str5` on both sides, that 1,895 of the master's 1,936 rows repeat a county already seen, and that `keep(1 3)` dropped the two unmatched using rows.

If someone on the team is unsure what a merge form does, `mergemap sql` draws it as two toy tables and the rows it pairs, with the rule for how many rows come out. `mergemap detail #, draw` draws one of *your* joins the same way, with your counts in it.

> [!NOTE]
> `mergemap` describes work you have already done. It does not change your code or your data, and in its default mode it executes nothing.

---

## Install

The package contains the commands and a help file. It does not need any other Stata packages, Python, or LaTeX, and it downloads nothing at run time.

```stata
ssc install mergemap
```

To install the development version from this repository instead:

```stata
net install mergemap, from("https://raw.githubusercontent.com/ericabooth/mergemap-stata-public/main/") replace
discard
which mergemap
help mergemap
```

To download the regression tests as well, add `all`: `ssc install mergemap, all` copies the ancillary do-file into the current directory. The repository includes `mergemap.pkg` and `stata.toc`, so the GitHub install downloads all the package files in one call and you do not have to set an `adopath`. To download the tests from GitHub, use `net get`:

```stata
net get mergemap, from("https://raw.githubusercontent.com/ericabooth/mergemap-stata-public/main/")
```

Requires Stata 16 or later (the first version with frames).

## Start here

```stata
mergemap demo
```

This writes three small do-files into a new folder, scans them, and shows you the output. The example uses only `sysuse auto` and `sysuse census`, so there is nothing to download or prepare. The do-files are working code, so you can also execute them and map them in run mode.

Then use it on your own do-files, in the order you run them:

```stata
mergemap 01_clean.do 02_merge.do 03_analyze.do
mergemap build/                 // a folder, in name order
mergemap 0*.do                  // a pattern
mergemap, folder(build)         // or the explicit option
```

## The receipt

A scan prints a numbered index of what it found, in the order the code performs it.

```
1 of 2 joins flagged: 1 warn.
+-----------------------------------------------------------------------------------------+
| mergemap receipt: 01_build.do  (6 events, scan mode - nothing executed)                 |
+-----------------------------------------------------------------------------------------+
  # file        line command   keys        using/result            F flags
-------------------------------------------------------------------------------------------
  1 01_build.do   12 use                   ../raw/cps_2019.dta
  2 01_build.do   15 append x3             ../raw/cps_`y'.dta      F !! force used
  3 01_build.do   22 merge m:1 county      ../raw/county_key.dta     keep(1 3): using-only
                                                                     will be dropped
  4 01_build.do   31 drop if               missing(hours)
  5 01_build.do   40 collapse  county year
  6 01_build.do   42 save                  ../out/county_panel.dta
-------------------------------------------------------------------------------------------
6 events. Severity: !! marks warn and stop.
```

`#` is the event number, and `file` and `line` show where to go and fix it. `F` marks `force`, which lets Stata continue past a type mismatch it would otherwise refuse. `!!` marks anything suspicious. The flags are plain text in all the output formats, so you can still read them in a log file or a black-and-white printout. A loop appears once with its count, so the three near-identical appends above take a single line, marked `x3`.

## Scan mode and run mode

Scan mode is the default. `mergemap` reads your do-files as text and never executes them, so you can use it on code that will not currently run, on someone else's project, and on files whose data you do not have. A scan has no access to anything that exists only at run time, so it reports no observation counts and no match counts.

Run mode executes your do-files with instrumentation around the joins (wrapper commands that call the real ones and count the rows) and records what happened.

```stata
mergemap run 01_clean.do 02_merge.do 03_analyze.do
```

```
mergemap: merge m:1 county using ../raw/county_key.dta   (01_build.do line 22)
    key: county   county: str5 vs str5
    master 1,936 | using 42 | matched 1,919 | result 1,936
    coverage: 99.1% of master matched, 95.2% of using used
    top unmatched keys: 48999 (17)
    2 using-only dropped by keep(1 3); 17 master-only kept
```

Coverage is reported as a share of each side because a count means different things at different sizes: 500 unmatched rows may be minor at 2% of a file and serious at 40%. A lookup table that goes mostly unused usually means the key is wrong. The line of unmatched keys lets you tell "500 rows failed to match" from "one key failed to match 500 times".

> [!IMPORTANT]
> Run mode does not change your results. The wrappers call the real commands with your options, under the version that your do-file sets, and leave `r()` and `_rc` as a plain run does. The regression tests check this: the test pipeline is run plainly, then again under `mergemap run`, and every saved dataset must come out identical on `datasignature`, `cf _all`, the sort flag, and `describe`.
>
> That check also covers the order of tied rows. Stata's `sort` puts tied rows in an order that a randomizer picks, and run mode sorts where a plain run does not, because the scanner sorts before your do-files start and the receipt sorts after they finish. Run mode therefore reads the randomizer's state before it sorts anything and sets that state back just before your first command. Its last step is to set the state your last command left. As a result, your pipeline, and any `sort`, `merge` or `collapse` you run after `mergemap run`, order tied rows exactly as they would after a plain run, and `tests/runmode/sortstate.do` checks that. `mergemap` draws no random numbers, so it does not change `c(rngstate)`.

Use a scan to see the structure of the pipeline, and a run when you want the numbers.

A run drawn horizontally wraps the boxes into rows of up to seven. The name of each do-file is under its first box, and the observed counts are in the boxes they belong to: what matched, what share of each side took part, and which step removed the rows.

<img width="900" alt="A mergemap run-mode map drawn horizontally: four rows of boxes covering three do-files, tracing raw CPS files through an append, an m:1 county merge showing 209,101 matched and 99.7 percent master coverage, a drop that removed 6,519 rows, a collapse, then a participants panel, a reshape, a joinby that multiplied rows, an frlink, and a final flagged m:m merge." src="images/mergemap_run_horizontal.png" />

*Drawn from the example journal `docs/journal_run.tsv` with `mergemap draw docs/journal_run.tsv, export(png) layout(horizontal)`. Gray text is a note. Blue text with `!!` is a flag, in bold when it is a `stop`. The [gallery](https://ericabooth.github.io/code-portfolio/galleries/mergemap/) shows all the outputs on a smaller worked example you can reproduce with `mergemap demo`.*


## Drawing the map

```stata
mergemap draw                                            // Results window, or HTML if too big
mergemap draw, export(png)  saving(figures/pipeline)     // a figure for a paper; the figures folder must exist
mergemap draw, export(html) saving(pipeline.html)        // a self-contained page
mergemap draw, export(mermaid) saving(pipeline)          // text GitHub renders itself
```

With no argument, `draw` uses the most recent journal, which is the file of events that a scan or a run writes. The path to it is kept for the rest of the Stata session, including after `clear all` or a `cd`. In a new session, `draw` looks for `journal.tsv` in the working directory. In the usual case you run `mergemap build/` and then `mergemap draw`.

A file you name with `saving()` is not overwritten unless you add `replace`. That applies to `png` and `svg` too, which stop with r(602) if the image you named already exists. Without `saving()`, the default `mergemap_map` images are overwritten on every draw, but a default HTML, mermaid, or DOT file that exists needs `replace`. After a draw, `r(journal)` is the journal you drew. If an `if` or an option such as `nofilters` hid events, `r(drawn)` is the shortened copy that the drawing was made from.

<img width="720" alt="mergemap HTML output" src="images/mergemap_html.png" />

The HTML page is self-contained. It has no JavaScript and no external assets, and it needs no internet connection. You can open it by double-clicking it, and `mergemap` prints a clickable link to it in the Results window.

| `export()` | what you get |
|---|---|
| `smcl` | the drawing in the Results window (the default) |
| `html` | a self-contained page, with a node's full journal record shown when you hover over it |
| `png` / `svg` | a picture drawn by Stata's own graph engine |
| `mermaid` | the diagram as plain text in the mermaid format, which GitHub, Quarto and VS Code draw with nothing installed |
| `dot` | the diagram in Graphviz's DOT language, which you can open in an online viewer if you do not have Graphviz |
| `erdiagram` | a mermaid variant with the merge keys listed inside each box |

The Results window has a fixed width, so `draw` writes the HTML page instead of the SMCL drawing when there are more than `maxnodes()` events (default 8) or when you ask for `layout(horizontal)`. `forcesmcl` overrides this. When a PNG would be too dense for one readable image, `draw` splits it into one page per do-file. You can also ask for that with `page(dofile)`.

### When the map is too long

Suppose your build has a dozen do-files that read raw files, trim them, and merge them into an analysis file. Scanning a build like that can record a few thousand events, and most of them are not joins. In one pipeline used to test this package, 3,092 events broke down as 2,527 `keep` and `drop` statements, 240 saves and re-reads of tempfiles inside a single program, and 63 joins, and the full map came out about 208,000 pixels tall. You can shorten the drawing with the options below, each of which hides one or more kinds of event. The journal and the receipt still keep every event. The options combine, and `draw` prints a line saying what it hid, so a reader can tell that the map shows only part of the record.

```stata
mergemap draw, nofilters        // no keep/drop at all
mergemap draw, norowfilters     // keep the column trims, lose keep and drop with if or in
mergemap draw, novarfilters     // keep the row filters, lose the column trims
mergemap draw, notempfiles      // no saves to, uses of, or joins against tempfiles
mergemap draw, joinsonly        // notransforms + nofilters
mergemap draw, filesonly        // joinsonly + notempfiles: joins between named files
mergemap draw if strpos(dofile, "build") & line < 400     // one page of a long pipeline
mergemap draw if class == "join" & n_out < n_in           // only the joins that lost rows
```

Sizes for that 3,092-event journal, drawn as HTML:

| `mergemap draw ...` | events drawn | map height |
|---|---|---|
| (default) | 3,092 | 208,092 px |
| `nofilters` | 565 | 42,851 px |
| `joinsonly` | 407 | 26,955 px |
| `filesonly` | 167 | 10,419 px |
| `filesonly compact` | 167 | 8,451 px |
| `if !(strpos(dofile,"build") & line < 400), filesonly` | 129 | 8,295 px |

The `if` in `mergemap draw if ...` is evaluated on the journal's own columns, with the count columns as numbers, so you can divide a long pipeline by do-file, by line range, by kind of event, or by what happened to the rows. The column names are the ones you see in `mergemap export`. `compact` and `nokeys` reduce the HTML nodes to their labels.

Inside a box, the HTML page puts each fact on one line. A file that is read and saved straight away is one box (`survey2023.dta` over `→ #4 saved: survey2023_clean.dta`). A filter's row change goes on its own line (`keep if price < 12000 · 74 → 60 obs`, or flagged, `!! 209,634 → 203,115 (−6,519, 3.1%)`). A join that matched every row says `all 40 matched, 100% of both sides`. Two scan-mode advisories appear as short markers that the legend explains: `~` for a path built from a macro, and `×?` for a loop over a list that only exists at run time. The full record of an event is in the box's hover text and in the Excel export described below.

Run mode records the file paths it opened, so the boxes repeat your machine's folder layout. To shorten them, use `paths(base)` for file names alone, `paths(parent)` for the parent folder and the name, or `paths(#)` for the last `#` components. `root(folder)` cuts everything above a folder you name, so `C:\Users\me\projects\myproject\data\x.dta` and `/home/me/work/myproject/data/x.dta` read `data\x.dta` and `data/x.dta`, and the command gives the same labels on every machine the project is copied to. Both options also work for `mergemap receipt`, `mergemap list` and `mergemap export`.

`mergemap export, saving(joins.xlsx)` writes the journal to a workbook with three sheets:

- `events` has every event and every column (the receipt with nothing hidden).
- `joins` has one row per join, with counts, the `_merge` breakdown and coverage.
- `filters` has one row per `keep` or `drop`, with rows removed and the percent.

Count columns are stored as numbers, so you can sort and filter them in Excel. The workbook keeps all the filters, including any that you hid on the map.

### Mermaid maps on GitHub

`export(mermaid)` writes a flowchart that GitHub can display on a page like this one. The block below is the output of `mergemap draw, export(mermaid) joinsonly`, with its header and style lines trimmed. `joinsonly` leaves out the reshaping and filtering steps, so only the joins are drawn. GitHub adds pan and zoom controls, so you can still read a dense map.

```mermaid
flowchart TD
  classDef default fill:#ffffff,stroke:#606060,color:#202020;
  classDef mmfilter fill:#f4f4f4,stroke:#909090,color:#202020;
  classDef mmnote fill:#fafafa,stroke:#b0b0b0,color:#404040;
  classDef mmwarn fill:#ffffff,stroke:#4a6d8c,stroke-width:2.5px,color:#202020;
  classDef mmstop fill:#ffffff,stroke:#4a6d8c,stroke-width:4px,color:#202020;
  subgraph sg1["01_build.do"]
    d6["../raw/cps_2019.dta<br/>484 x 7"]
    d7["x3: ../raw/cps_2020.dta ... ../raw/cps_2022.dta<br/>1,452 x 22"]
    s3["work<br/>1,936 x 8<br/>!! force used"]
    d5["../raw/county_key.dta<br/>42 x 3"]
    s4["work<br/>1,936 x 10<br/>2 using-only dropped by keep(1 3)<br/>17 master-only kept"]
    d2["../out/county_panel.dta [saved, overwrites]<br/>123 x 4"]
  end
  d6 -- "append<br/>force<br/>+1,452 obs from 3 files" --> s3
  d7 --> s3
  s3 -- "merge m:1 county<br/>keep(1 3) nogenerate<br/>matched 1,919, master-only 17<br/>99.1% of master matched" --> s4
  d5 -. "using-only (2 dropped)<br/>95.2% of using used" .-> s4
  s4 --> d2
  class s3 mmwarn;
```

### Putting a map in a report

For Word or LaTeX, use `export(png)` or `export(svg)` and insert the file as a figure. The PNG is 1600 pixels wide by default. `width(#)` makes it anywhere from 400 to 8000 pixels wide, and the height follows the drawing's shape:

```stata
mergemap draw, export(png) saving(figures/pipeline) width(2400) replace
```

`width()` applies to `export(png)` and to `export(svg)`, which writes the PNG alongside the SVG. With any other export, `draw` prints a note and ignores it. A value that is not a whole number from 400 to 8000 is an error, r(198).

Inside a [`webdoc`](https://ideas.repec.org/c/boc/bocode/s458209.html) or [`webdoc2`](https://github.com/ericabooth/webdoc2-stata-public) report, add `embed`:

```stata
mergemap draw, export(html) saving(pipe_frag.html) embed details replace
```

This writes a fragment that you paste into an existing page. Its CSS selectors are all scoped under `.mm-`, its ids are unique to the diagram, and its SVG declares only a `viewBox`. It resizes and prints with the report, and its styles do not affect the rest of the page. A standalone page pasted into the same place would restyle the document around it.

## What each merge form does

```stata
mergemap sql            // the Stata / SQL / dplyr / pandas translation table
mergemap sql joinby     // one form, drawn as a worked example
```

Use `mergemap sql` when you, a student, or a collaborator from the R or Python side needs to see what a Stata merge form does to rows. It prints a table matching the Stata forms to their names in SQL, dplyr, and pandas. (The subcommand is named for SQL because that is where the shared join vocabulary comes from.) It also draws any form as a worked example, with two toy tables, the command, the result, and the rule for how many rows come out. A join pairs every row of one table with every row of the other and then keeps the pairs that satisfy a condition. That is why it can return *more* rows than either input, and why the familiar overlapping-circles picture cannot show the joins that go wrong.

```
mergemap sql: joinby id using B  (the real many-to-many)
within each key, every master row is paired with every using row: a cross
product inside the key

  master              using               result
  +------------+    +------------+    +------------------+
  | id   x     |    | id   y     |    | id   x    y      |
  | 1    a     |    | 1    p     |    | 1    a    p      |
  | 1    b     |    | 1    q     |    | 1    a    q      |
  +------------+    +------------+    | 1    b    p      |
                                      | 1    b    q      |
                                      +------------------+

  size rule, per key: rows = rows(master) x rows(using);  4 = 2 x 2
  2 rows and 2 rows made 4: joins can multiply, which is why mergemap
  reports row multiplication on every joinby

  SQL: INNER JOIN, dup keys  |  dplyr: many-to-many  |  pandas: validate="m:m"
```

Worked examples exist for `full`, `left`, `inner`, `fanout`, `joinby`, `append`, `cross`, and `mm`.

You can get the same diagram for your own joins. `mergemap detail #, draw` takes event `#` from your journal and draws its row pairing with the observed counts in place of the toy rows:

```
event 3, drawn: merge m:1 county

  master: 1,936 rows                   using: 42 rows
  key: county                          file: ../raw/county_key.dta
        |
        |  merge m:1 county, keep(1 3) nogenerate
        v
  result: 1,936 rows
  +--------------------------------------------+
  |  matched                            1,919  |
  |  master-only                           17  |
  |( using-only                     2 dropped )|
  +--------------------------------------------+
  coverage: 99.1% of master matched, 95.2% of using used
```

Categories that `keep()` dropped appear in parentheses, so the other counts in the box add up to the result count above it.

## Commands

| command | what it does |
|---|---|
| `mergemap` *dofiles* | scan the do-files (the default), which executes nothing |
| `mergemap demo` | write a worked example, scan it, show the output |
| `mergemap check` *dofiles* | print only the events that have a note or a warning in the flags column |
| `mergemap run` *dofiles* | execute with instrumentation and record what happened |
| `mergemap draw` | draw the map: Results window, HTML, PNG/SVG, mermaid, DOT, ER |
| `mergemap sql` | each merge form as a worked example, with its SQL, dplyr and pandas names |
| `mergemap list` | the journal as a table, or with `full`, every column |
| `mergemap detail` *#* | the journal's full record of one event, or with `draw`, a diagram of its row pairing |
| `mergemap export` | the journal as `.dta`, `.csv` or a three-sheet `.xlsx`, with counts stored as numbers |
| `mergemap receipt` *journal* | reprint a receipt from a saved journal |
| `mergemap clear` | clear the stored journal path, without changing any files |

### The options

`folder(path)` reads the `.do` files in a folder in name order. You rarely need it, since a folder passed as the argument does the same thing. A missing `.do` extension is added for you, and patterns like `0*.do` expand. If you mistype a name, `mergemap` prints *did you mean 01_build.do?*

`out(filename)` puts the journal where you want it. The default is `journal.tsv`, and `.tsv` is added to a name without an extension. It replaces an earlier journal, and stops with r(602) if the file is anything else. `noreceipt` skips the table. The journal is tab-separated with one line per event, and all the other outputs are built from it. Stata can read it back in, so you can keep it as your own audit record.

`warn(#)` and `stop(#)` set when unmatched rows are flagged. They are `mergemap run` options, because a scan counts no rows. They take either a count (`warn(500)`) or a share (`warn(.05)`, the default; `stop()` has none). Events are graded `note`, `warn` or `stop`, because 2% unmatched needs only a note and 40% is a crisis, and a single warning symbol would treat them alike.

A `stop` makes `mergemap run` exit with an error, so you can put it in a master do-file as a gate before the next step. The error comes after the last do-file has run, when its files are already saved. The run's counts stay in `r()` after that error (`r(N_stop)`, `r(N_warn)`, `r(N_joins)`, `r(journal)`), so you can also use `capture mergemap run build/` and then test `r(N_stop)`. A bare `mergemap draw` afterwards draws the journal the run just wrote.

A `merge m:m` with `force` is always a `stop`, whatever the thresholds say. For a `merge`, the unmatched rows that count are the master-only rows, plus the using-only rows when `keep()` explicitly retains them (`keep(2)`, `keep(using)`, `keep(match using)`). In that case the share is taken over master rows plus those using-only rows. A `keep if` or `drop if` is graded against the same thresholds by the rows it removes, and an `frlink` by the rows it leaves unmatched, so set `stop()` above any filter that is meant to drop rows. An `append`, `joinby` or `cross` is not compared with the thresholds.

`examples(#)` and `nochecks` also apply to run mode only. `examples(#)` lists a few sample rows per join, showing the keys and `_merge` only. `nochecks` skips the duplicate-key scan of using files, which is the expensive part on large data.

These options change the drawing:

- `style(boxes|rail)` picks full boxes (the default) or a compact rail.
- `layout(vertical|horizontal)` runs the map down the page or across it.
- `compact`, `nocounts` and `nokeys` leave detail out of the nodes, in the Results window and in HTML.
- `noellipsis` lists a loop's first and last file on separate lines, in the Results window only.
- `details` adds a written record of each join under the HTML map, folded until you click it.
- `accent(hex)` sets the single colour used for flags and arrowheads.
- `width(#)` sets the PNG's width in pixels (400 to 8000, default 1600).
- `noopen` writes the HTML without opening a browser.

`notransforms`, `nofilters`, `norowfilters`, `novarfilters` and `notempfiles` each hide one kind of event. `joinsonly` is the first two together, and `filesonly` also hides the tempfiles, which leaves the joins between named files. An `if` on the journal's columns (`mergemap draw if line < 400`) hides the events for which the condition is false. All of these cut a temporary copy of the journal before it is drawn and never change the journal itself, so they work in all the export formats. `draw` prints what it hid.

`paths(base|parent|#)` and `root(folder)` shorten file paths in the map, the receipt, the list and the export.

## Flags, and what to do about them

The do-file mapped below has a many-to-many `joinby` that more than doubles the rows, an `update replace` where only 15% of the master matched, a `keep if` that removes half the data, and a `merge m:m` run with `force`:

<img width="620" alt="mergemap diagram showing flagged joins" src="images/mergemap_diagram_analyze.png" />

| flag | what it means |
|---|---|
| `!! m:m` | `merge m:m` is not a join. It pairs rows by position within the key, which depends on the order your data happen to be in. If you want all pairings use `joinby`, and if you meant a lookup use `m:1`. |
| `!! force` | `force` let a merge go ahead despite a type mismatch in a variable that both files have. The merge succeeded, and the using file's values of that variable became missing. |
| `!! key type drift` | The key is stored differently on the two sides. If one side is a string and the other a number, as in `id: str6 vs long`, Stata stops the merge with error 106, even with `force`. If both are numbers (byte and long) or both are strings (str2 and str5), Stata widens the type and matches every row. |
| `N master-only kept`, `N using-only kept` | Rows found no partner. This is often fine, but sometimes it is the whole bug. |
| `!! also saved by` | Two do-files write the same file. The one that runs last overwrites the other, which is rarely what anyone intended. |
| `!! stale` | A saved dataset is older than something it was built from, so it does not reflect the current code. `mergemap` only reports this. To rebuild the file, use [`project`](https://ideas.repec.org/c/boc/bocode/s457685.html). |

## Limitations

A scan cannot resolve anything that is built at run time. A file name assembled from a macro appears as it is written in your code, and a loop over a list built from a directory listing cannot be counted. `mergemap` flags both, and run mode resolves them.

The scanner matches command names in your source, so it misses a join that does not appear there by name. That includes a join performed inside a command you wrote yourself, a join built up as text and then executed, and the merge wrappers on SSC. If your code uses `mmerge`, `dmerge`, `mergeall` or `pullin`, that join is not on the map at all and you get no warning, so on such a project expect the map to understate the joins.

A command on the same line as `if` or `else` (`if _N > 5 drop in 1`) is not on the map and is not instrumented. The same command inside braces, on a line of its own, is mapped and instrumented.

A command behind a `by`, `bys`, `bysort` or `frame name:` prefix (`bysort id: keep if _n == 1`, `frame f: merge 1:1 id using x`) is recorded in scan mode like any other, with the prefix named in its flags. Run mode does not instrument it, because the wrappers that count rows are not byable and do not follow another frame. It runs the line unchanged and writes a `note` event with no counts in the journal, so the rows that a `bysort id: keep if` removes show up only as a lower count at the next event.

Statements inside a `frame name { ... }` block are recorded as usual, and instrumented in run mode, with the flag `inside a frame name block`. Neither mode tracks which frame contains the data, so the map draws them as steps on the working data, and `frame change`, `cwf` and `frame copy` are not followed.

`mergemap run` rewrites your do-files into temporary copies with instrumented command names, keeping your line numbers. It does not alter your files. If one do-file writes another and then runs it, the new file runs as written, and the events inside it are not in the journal. Lines with `export`, `sysuse`, `webuse`, `saveold`, `preserve` or `restore` run unchanged and are not in the journal of a run, but a scan lists them. If a do-file uses `#delimit ;`, the scan is best-effort and is flagged that way, and run mode leaves that region uninstrumented. Avoid nesting `mergemap run` inside `webdoc do`, because both take control of how a do-file is executed.

Run mode reads and sets the sort randomizer's state through `c(sortrngstate)` where Stata has it, and through `query sortseed` and `set sortseed` otherwise. Stata 16 has only the second route. If a Stata offered neither route, run mode would print a note when it starts, because the scanner's and the receipt's sorts would then change the order of tied rows in your pipeline and in your later sorts, and a `collapse` mean could differ in the last bits. Scan mode executes nothing, so none of this affects it.

## See also

- [`precombine`](https://doi.org/10.1177/1536867X1501500301) (Chatfield): compares datasets *before* you combine them, including whether their value-label code sets agree. `mergemap` maps the joins afterwards, so you can use both.
- [`project`](https://ideas.repec.org/c/boc/bocode/s457685.html) (Picard): tracks dependencies and re-runs what changed. `mergemap` reports staleness but does not rebuild anything.
- [`iedropone`](https://github.com/worldbank/ietoolkit) (World Bank DIME): drops observations, and stops with an error unless exactly the expected number were dropped.
- [`flowchart`](https://ideas.repec.org/c/boc/bocode/s458387.html) (Dodd): CONSORT and PRISMA participant-flow diagrams. It covers a different domain and needs LaTeX.
- [`sankey`](https://github.com/asjadnaqvi/stata-sankey) (Naqvi): flow widths from `from`/`to`/`value` data.
- Eric's other Stata packages: [github.com/ericabooth](https://github.com/ericabooth)

## Repository layout

| path | contents |
|---|---|
| `src/` | the package: `mergemap.ado`, the `_mm_*` helpers, and the help file |
| `docs/` | the journal's column-by-column schema, with a scan and a run journal as examples |
| `tests/` | test data, 21 scenarios, a 3-file pipeline, and the regression tests |
| `tests/runmode/` | the run-mode tests, `runall.do`: the check that run mode does not change results, run-mode behaviour, runs that are meant to fail, and the sort-state check |
| `gallery/` | all the outputs on one page, `gallery.html`, and the do-files that build it |

Running the tests:

```stata
cd tests
do mergemap_pkgtest.do
```

The run-mode tests are in the repository only. Run them from their own folder:

```stata
cd tests/runmode
do runall.do
```

`CHANGELOG.md` records what changed and when.

## Companion book

`mergemap` is used in Chapter 6 of:

Booth, E. A., and E. Teas. January 2027. *Applied Program Evaluation Using Stata:
A Practical Workflow from Data to Deliverables*. Austin, TX: Applied Evidence Press.
<https://ericabooth.github.io/applied-evaluation-stata/>

## Author and license

Eric A. Booth, Sr Researcher, Texas 2036 (eric.a.booth@gmail.com).

Issues and PRs welcome at [github.com/ericabooth/mergemap-stata-public](https://github.com/ericabooth/mergemap-stata-public).

MIT. See [LICENSE](LICENSE). Copyright (c) 2026 Eric A. Booth.
