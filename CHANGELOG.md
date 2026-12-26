# mergemap changelog

## 0.5.12 (2026-12-27)

- A do-file that another do-file writes or changes during `mergemap run` runs
  as it is at that moment, and the journal notes that it was not instrumented.
- `out()` of `mergemap run` accepts a path that starts with `~`.
- `mergemap export` recognizes the journal it reads under a path that starts
  with `~`, under another letter case, and through a linked folder.
- `out()` writes over an earlier journal or an empty file, and no other file.

## 0.5.11 (2026-12-27)

- `mergemap run` accepts file names in compound double quotes, keeps every
  global and frame you have, and leaves `r()` and `_rc` after every `merge` as a
  plain run does.
- `stop()` takes a count of 1 or more or a share above 0, `mergemap export`
  does not write over the journal it reads, and `mergemap demo` refreshes only
  a folder that holds its own do-files.

## 0.5.10 (2026-12-27)

- In run mode a do-file runs under the version that a plain `do` would give it,
  and `r()` and `_rc` after an instrumented command are the ones a plain run
  leaves. A do-file may also use `macro drop _all` and `cd`.
- A failure that a do-file captures (`capture drop _merge`) is a note in the
  journal of a run and does not count toward `r(N_stop)`.
- A `merge` in the syntax of Stata 10 and earlier runs unchanged and is recorded
  with its row counts.
- For `merge, update` with `keep()`, the count of matched rows leaves out the
  updated rows. Counts that cannot be known are left missing.
- The scanner passes over the rows of `input` and the code of `mata`, `python`,
  and `java` blocks.
- `norowfilters` also hides `keep in` and `drop in`.
- `out()` writes over an earlier journal and no other file, and
  `mergemap export` to an existing workbook needs `replace`.

## 0.5.9 (2026-12-24)

- `mergemap run` passes Stata's `export delimited` and `export excel` lines
  through as you wrote them, also behind `quietly`, `capture`, and `noisily`. A
  scan lists these lines, and the journal of a run does not.
- `mergemap draw` writes over a page you named only with `replace`. The default
  `mergemap_map.html` is written again when a large map is drawn as a page.
- The help file and README list the commands that `warn()` and `stop()` grade.

## 0.5.8 (2026-12-10)

- `width(#)` sets the pixel width of the PNG that `mergemap draw` writes, from
  400 to 8000 (default 1600). It also applies to the PNG written with
  `export(svg)` and to every page of `page(dofile)`.

## 0.5.7 (2026-12-10)

- `mergemap run` leaves Stata's sort randomizer as a plain run leaves it, on
  Stata 16 and later. Tied rows sorted after a run can come out in a different
  order than under 0.5.6, and a `collapse` mean can differ in its last bits.

## 0.5.6 (2026-11-10)

- Commands behind `by`, `bysort`, and `frame name:` are on the map. Run mode runs
  such a line unchanged and records a note in the journal.
- After `draw`, `r(journal)` is always your journal, and the new `r(drawn)` names
  the file that was drawn, for example the shorter copy after a filter.
- In run mode, using-only rows count toward `warn()` and `stop()` when `keep()`
  keeps them. Results for such merges can differ from 0.5.5.
- `export(png)` and `export(svg)` write over an image you named only with
  `replace`.
- On SSC since 28 November 2026: `ssc install mergemap`.

## 0.5.5 (2026-11-09)

- `folder()` accepts quoted names with spaces, and paths may begin with `~` for
  the home folder.
- The last journal is remembered by its full path, so `draw`, `list`, `detail`,
  and `export` find it after a change of folder.
- Double quotes in conditions and file names with accents are kept in every
  output.
- After `draw`, `r(files)` lists every file written and `r(n_pages)` counts the
  images.
- `mergemap demo` also writes its map to `demo_map.html`.
- `mergemap export` writes an `.xlsx` workbook for a journal without joins or
  filters, with a header row only on the empty sheets.
- The receipt says when a using file is empty, and reports using-only rows kept
  by a 1:1 merge as `N using-only kept`.

## 0.5.4 (2026-11-09)

- `mergemap run` returns `r(N_events)`, `r(N_joins)`, `r(N_flags)`, `r(N_stop)`,
  `r(N_warn)`, `r(journal)`, and `r(files)`, also when the pipeline stops with an
  error.
- `mergemap draw`, `list`, `detail`, and `export` use the journal of the last run
  when you do not name one.
- Key values with backticks or dollar signs print as they are.

## 0.5.3 (2026-08-29)

- The check for a saved file older than its inputs reads the timestamp of `.dta`
  files of any size and label length.

## 0.5.2 (2026-08-23)

- The help file and README define the receipt, the journal, and the map before
  they use the words.
- `mergemap detail #, draw` draws one join with its observed counts (`teach`
  still works).
- `gallery/build_gallery.do` builds the example gallery, and `docs/` describes the
  journal column by column.

## 0.5.1 (2026-08-23)

- Shorter HTML maps: a file read and saved at once is one box, provenance and
  coverage take one line each, a loop shows `xN` after the file name, and the
  legend explains the marks `~` (a path built from a macro) and `x?` (a loop over
  a list known only at run time).

## 0.5.0 (2026-08-23)

- `norowfilters`, `novarfilters`, `notempfiles`, and `filesonly` choose what a map
  shows, and `r(hidden)` says what was left out.
- `mergemap draw` accepts an `if` on the journal's columns, for example
  `mergemap draw if line < 400`.
- `paths(base)`, `paths(parent)`, `paths(#)`, and `root(folder)` shorten the file
  labels in `draw`, `receipt`, `list`, and `export`.
- `mergemap export` writes an `.xlsx` workbook with the sheets `events`, `joins`,
  and `filters`.
- `compact`, `nocounts`, and `nokeys` apply to the HTML page.
- A standalone HTML page shows the map at full height.

## 0.4.1 (2026-08-21)

- `mergemap run` works on Stata 16.
- Output paths may be Windows network paths (`\\server\share\...`) or start at
  the root of the current drive.

## 0.4.0 (2026-08-21)

- `joinsonly`, `nofilters`, and `notransforms` apply to every drawing: HTML, PNG,
  SVG, mermaid, DOT, and the Results window.
- The help file has a section on naming files so that they map well.

## 0.3.3 (2026-08-21)

- The link that `mergemap draw` prints opens the page in your default browser, and
  the path is printed as text.

## 0.3.2 (2026-08-21)

- `mergemap demo` refreshes its own folder when you run it again.

## 0.3.1 (2026-08-20)

- `mergemap list` prints the journal as a table, and `full` shows every column.
- `mergemap detail #` prints everything the journal has on one event.
- `mergemap export` writes the journal as a `.dta` or `.csv` file with numeric
  counts and percentages.
- `mergemap clear` forgets the remembered journal and deletes no file.

## 0.3.0 (2026-08-20)

- `mergemap draw` draws the most recent journal, or one that you name, in the
  Results window or with `export(html|png|svg|mermaid|dot|erdiagram)`. A map with
  more than `maxnodes()` events is written as an HTML page.
- `mergemap sql` prints a table of joins in Stata, SQL, dplyr, and pandas, and
  draws one join form with example rows.

## 0.2.0 (2026-08-19)

- `mergemap run` runs the do-files and records the observed row counts, duplicate
  keys, `_merge` breakdown, and coverage. `examples(#)` lists sample rows by key
  and `_merge` category.
- `mergemap demo` writes and maps three small do-files, and `mergemap check` prints
  only the flagged events.
- `keep` and `drop` are on the map with the number of rows removed.
- `warn()` and `stop()` grade events by a count or a share, and `stop()` ends a run
  with an error.
- The receipt reports coverage percentages, key variables of different types, the
  most frequent unmatched keys, two do-files that write the same file, and a saved
  file older than its inputs.
- `embed` writes an HTML fragment, `page(dofile)` writes one PNG per do-file, and
  exports have a footer with the time, the Stata version, and the git commit.
- A wildcard or a folder can take the place of a list of do-files.
- Journal schema 2, with 34 columns.

## 0.1.0 (2026-08-19)

- First version: a scanner that reads do-files without running them, the journal,
  and four renderers (Results window, HTML, Stata graph, and mermaid or DOT text).
