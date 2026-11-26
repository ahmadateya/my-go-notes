#!/usr/bin/env bash
#
#   gsync                          sync + commit + push
#   gsync "scheduler: findRunnable"  same thing but with commit msg
#   gsync -- blame src/runtime/proc.go   any git cmd on the my-go-notes repo
#
set -euo pipefail

# -- update this beside the go repo
GIT_DIR_PATH="${GO_NOTES_GIT:-$HOME/Desktop/go_work/my-go-notes.git}"
PIN="go1.27.4"                 # the tag every annotation's line positions belong to

SELF="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd -P)"
TREE="$(dirname "$SELF")"

# files that are mine (or that I must ship with my files) that camera A doesn't track as modified
MINE=(_notes _scripts .github/README.md .vscode LICENSE)
# ------------------------

G=(git --git-dir="$GIT_DIR_PATH" --work-tree="$TREE")
[ -d "$GIT_DIR_PATH" ] || { echo "gsync: no notes in $GIT_DIR_PATH" >&2; exit 1; }
cd "$TREE"

if [ "${1:-}" = "--" ]; then shift; exec "${G[@]}" "$@"; fi

# check_pin: guard against syncing annotations taken from the wrong upstream checkout.
# Return 0 to allow the sync, non-zero (with a message on stderr) to refuse it.
check_pin() {
    # TODO(ahmad): decide how strict this is (see WORKFLOW.md → Pitfalls)
    return 0
}
check_pin || exit 1

# 1. upstream files I annotated (modified in camera A, but not deleted)
git diff --name-only HEAD -z | while IFS= read -r -d '' p; do
    [ -e "$p" ] && printf '%s\0' "$p"
done | xargs -0 -r "${G[@]}" add -f --

# 2. my own files
for p in "${MINE[@]}"; do
    [ -e "$p" ] && "${G[@]}" add -f -- "$p"
done

# 3. files camera B already tracks (picks up deletions and reverted annotations)
"${G[@]}" add -u

if "${G[@]}" diff --cached --quiet; then echo "nothing to sync"; exit 0; fi

"${G[@]}" commit -q -m "${1:-sync $(date '+%Y-%m-%d %H:%M')}"
echo "-- committed successfully"
"${G[@]}" push -q origin HEAD 2>/dev/null || echo "gsync: failed to push" >&2
