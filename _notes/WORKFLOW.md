# my-go-notes

My annotations on the Go source: inline comments written into Go files, plus
standalone notes in `_notes/`. This repo holds **only my changes**. Go itself
comes from upstream.

## Idea: one tree, two repos

There's one copy of every file on disk. `src/runtime/proc.go` is a single
file that holds upstream code *and* my comments. Only the *history* exists
twice.

```
~/Desktop/go_work/go/            the only directory with files
├── .git/                        CAMERA A: Go history, read-only
├── src/runtime/proc.go          upstream code + my comments, same file
├── _notes/  _scripts/
└── .github/README.md            the README GitHub shows for my-go-notes

~/Desktop/go_work/my-go-notes.git/   CAMERA B: my changes only (MBs) → GitHub (public)
```

Camera B's `.git` lives **outside** the tree. Its files live **inside** it:
`--git-dir=$HOME/Desktop/go_work/my-go-notes.git --work-tree=$HOME/Desktop/go_work/go`

**There's no merge step.** A merge needs two versions of a file, and there's
only one. Camera B just *remembers* the file's state, and `checkout` writes it
back.

### Why `.github/README.md` and not `README.md`

Upstream Go already tracks a root `README.md`. Editing it would put a
permanent conflict in camera A. GitHub shows `.github/README.md` before the
root one, and upstream has no file there, so the notes README goes there.

### Why `LICENSE` is in camera B

The annotated files are modified copies of BSD-licensed Go source. Their
headers point to "the LICENSE file", so the public repo ships that file
unchanged. Because it's identical to upstream's, checking it out changes
nothing on disk.

## Reading

| Question | Command |
|---|---|
| How old is this Go line? | `git blame --date=short src/runtime/proc.go` |
| How did this function evolve? | `git log -L :schedule:src/runtime/proc.go` |
| When did *I* write this note? | `gsync -- blame src/runtime/proc.go` |
| What have I annotated? | `gsync -- ls-files` |
| What did I change in a file? | `gsync -- log -p src/runtime/chan.go` |

Camera A on an annotated file:

```
^a1b2c3d (Russ Cox          2014-11-11 1) func schedule() {
00000000 (Not Committed Yet 2026-11-26 2) 	// AHMAD: every M loops here forever; never returns
^a1b2c3d (Russ Cox          2014-11-11 3) 	mp := getg().m
```

The real line ages survive and my comment stands out, because it's never
committed in camera A.

## Annotation style

- Tag every inline comment `// AHMAD:` so `grep -rn 'AHMAD:' src/` finds them all.
- Put each comment **on its own line**, inside function bodies or between
  declarations.
- Keep `gofmt` happy. A comment on its own line never changes formatting, so
  `go vet` / `gofmt -l` on an annotated file should stay clean.
- The annotated tree still builds. `cd src && ./make.bash` works with
  comments in place, so you can add a `println` as well as a comment, then
  remove it before syncing.

## Daily use

```bash
gsync                        # stage everything changed, commit, push
gsync "runtime: chan send"   # same, with a real commit message
```

Write a message when you finish a coherent piece. 300 commits named `sync`
can't be read later, which defeats half the point of keeping history.

## Setup (once)

```bash
cd ~/Desktop/go_work
git clone https://go.googlesource.com/go go
cd go && git checkout go1.27.4         # pin here; line numbers must not shift

# camera A: hide my files from upstream's `git status` without editing its .gitignore
printf '/_notes/\n/_scripts/\n/.github/README.md\n' >> .git/info/exclude

git init --bare -b main ~/Desktop/go_work/my-go-notes.git
G() { git --git-dir="$HOME/Desktop/go_work/my-go-notes.git" --work-tree="$HOME/Desktop/go_work/go" "$@"; }   # a function, not "$G": zsh won't word-split a variable
G config status.showUntrackedFiles no  # else it lists ~15k upstream files
G config core.bare false               # it has a work tree, just not beside it
G remote add origin git@github.com:ahmadateya/my-go-notes.git

chmod +x _scripts/gsync.sh
ln -s ~/Desktop/go_work/go/_scripts/gsync.sh ~/bin/gsync
gsync "init: go1.27.4"
```

## Cloning onto a new machine

Order matters: Go first, notes second.

```bash
cd ~/Desktop/go_work
git clone https://go.googlesource.com/go go
cd go && git checkout go1.27.4
printf '/_notes/\n/_scripts/\n/.github/README.md\n' >> .git/info/exclude

git clone --bare git@github.com:ahmadateya/my-go-notes.git ~/Desktop/go_work/my-go-notes.git
G() { git --git-dir="$HOME/Desktop/go_work/my-go-notes.git" --work-tree="$HOME/Desktop/go_work/go" "$@"; }   # a function, not "$G": zsh won't word-split a variable
G config core.bare false
G checkout -f -- .
G config status.showUntrackedFiles no

ln -s ~/Desktop/go_work/go/_scripts/gsync.sh ~/bin/gsync
```

You can't skip that `checkout` line. `gsync` lives inside the repo, so it
isn't on disk until camera B is laid down.

## Pitfalls

**Never run `gsync -- add -f .`.** `.` is the whole Go tree, and `-f`
overrides every `.gitignore`, so you'd stage all the untouched files plus
`bin/` and `pkg/`. Recover with `gsync -- reset` before committing.

**Never run these in `go/`:** `git checkout .`, `git stash`,
`git clean -xfd`, `git reset --hard`. Each one wipes the inline comments off
the tree. You can get them back from camera B *if* you pushed, so push often.

**Comments go on their own lines.** If you append to an existing line, that
line's blame moves to you and its real age is lost.
`.git-blame-ignore-revs` doesn't fix this.

**Go-specific placement traps:**
- Don't insert anything between a cgo preamble comment and `import "C"`.
  The preamble must sit right above the import, or cgo stops seeing it.
- Don't put a note above `//go:build` without a blank line after it, or the
  constraint stops being a constraint. Annotate after the `package` clause.
- A comment line directly above a `func` / `type` becomes part of its doc
  comment and shows up in `go doc`. Leave a blank line, or annotate inside
  the body, if that matters to you.

**Don't move the tag.** Notes are pinned to line positions in `go1.27.4`.
To read newer code, use camera A (`git log go1.28.0 -- src/runtime/proc.go`,
`git show go1.28.0:src/runtime/proc.go`) and leave the tree where it is.

**Camera A always shows the tree as dirty.** That's by design. `git pull`
there will refuse while files are modified. Run `gsync` first, then
re-checkout from camera B afterwards.

**Neither camera alone is a backup.** Deleting `my-go-notes.git` leaves the
comments on disk but loses their history. `git checkout .` in camera A
destroys the copy on disk, while camera B still has it.

**This repo is public.** Don't paste private code, tokens or work material
into notes. Check `gsync -- diff --cached` before you push anything you're
unsure about.
