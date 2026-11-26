# my-go-notes

Notes I take while reading the Go source (compiler, runtime, standard
library), pinned to **go1.27.4**.

This repo holds only my own changes. Go itself comes from upstream.

## What's here

- **Inline annotations**: comments written straight into Go source files
  (`src/runtime/proc.go`, `src/runtime/chan.go`, `src/cmd/compile/…`, …),
  each on its own line, so `git blame` on the upstream tree still shows the
  real age of every original line.
- **`_notes/`**: standalone write-ups that mirror the Go repo layout
  (`_notes/src/runtime/proc.go.md` goes with `src/runtime/proc.go`), plus:
  - `_concepts/`: topics that span many files (the scheduler, the GC,
    escape analysis, interfaces and itabs)
  - `_todo/`: open questions and areas still to read
  - `_assets/`: diagrams and images used by the notes
- **`_scripts/`**: small helpers for keeping the notes in sync.

## Reading the notes

Check out upstream Go at `go1.27.4` and lay this repo over it. The
annotations depend on line positions, so they only line up on that tag. For
the full setup and daily workflow, see [`_notes/WORKFLOW.md`](../_notes/WORKFLOW.md).

## Disclaimer

These are personal study notes and may contain mistakes. The Go source and
its documentation are the authority. Go source code is © The Go Authors,
under the BSD-style license in [`LICENSE`](../LICENSE).
