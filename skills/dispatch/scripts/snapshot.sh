#!/usr/bin/env bash
# Records the working tree, untracked files included, without writing to .git:
# the Codex workspace-write sandbox keeps .git read-only.
#   snapshot.sh take                   print a tree id for the current state
#   snapshot.sh diff <a> <b> [args]    git diff between two ids (writes nothing)
#   snapshot.sh clean                  delete the stored snapshots
set -euo pipefail

root=$(git rev-parse --show-toplevel)
cd "$root"
store="$root/.dispatch/snapshots"
objects=$(git rev-parse --path-format=absolute --git-path objects)
index=$(git rev-parse --path-format=absolute --git-path index)

use_store() {
  export GIT_OBJECT_DIRECTORY="$store" GIT_ALTERNATE_OBJECT_DIRECTORIES="$objects"
}

case "${1:-}" in
  take)
    mkdir -p "$store"
    tmp="$root/.dispatch/index.$$"
    trap 'rm -f "$tmp" "$tmp.lock"' EXIT
    if [ -f "$index" ]; then cp "$index" "$tmp"; fi
    use_store
    GIT_INDEX_FILE="$tmp" git add -A -- . ':(exclude).dispatch'
    GIT_INDEX_FILE="$tmp" git write-tree
    ;;
  diff)
    [ $# -ge 3 ] || { echo "usage: snapshot.sh diff <a> <b> [git diff args]" >&2; exit 2; }
    shift
    use_store
    git --no-pager diff "$@"
    ;;
  clean)
    rm -rf "$store"
    ;;
  *)
    echo "usage: snapshot.sh take | diff <a> <b> [git diff args] | clean" >&2
    exit 2
    ;;
esac
