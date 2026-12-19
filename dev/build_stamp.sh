#!/usr/bin/env bash
# What a build of the game is of, in one line: the commit, whether the
# checkout had changes beside it, a release's version tag, and the culebra
# that builds it. `just build` writes it beside build/flight-break
# (build/flight-break.from), and a build is measured only when it is the
# checkout's as it is; the ny package's version is made
# of it (dev/ny_package.sh), and the folder handed out keeps both
# (dev/assemble.sh).
#
#   dev/build_stamp.sh    # "<commit> clean|changed [<tag>] culebra 0.8.0-645-g... (vm+jit)"
#
# The commit is git's HEAD, unless the checkout's top has a file SOURCE: a
# checkout of the public mirror the game is built in
# is a copy of a commit of this repository, and the mirror writes which one
# there, so a build says the commit it is of here and not the mirror's. Its
# lines, each a word and a value:
#
#   commit <the commit's hash, 40 hexadecimal digits (64 in a SHA-256 repository)>
#   tag <the release's version tag, v and the version: v0.4.0, v0.4.0-rc.1>
#
# commit is there once; tag only in a release's, at most once. Blank lines
# and lines from # are passed over, a line's CR too (a checkout on Windows);
# any other line stops it. The tag goes in the stamp after the state. Whether
# the checkout has changes is git's either way, SOURCE itself not counted
# (git ignores it in this repository).
set -euo pipefail
cd "$(dirname "$0")/.."
commit=
tag=
if [ -f SOURCE ]; then
  n=0
  while IFS= read -r line || [ -n "$line" ]; do
    n=$((n + 1))
    line=${line%$'\r'}
    case "$line" in '' | '#'*) continue ;; esac
    read -r key value extra <<<"$line"
    ok=
    case "$key" in
      commit) [[ -z "$commit" && "$value" =~ ^[0-9a-f]{40}([0-9a-f]{24})?$ ]] && commit=$value && ok=1 ;;
      tag) [[ -z "$tag" && "$value" =~ ^v[0-9][0-9A-Za-z.+-]*$ ]] && tag=$value && ok=1 ;;
    esac
    if [ -z "$ok" ] || [ -n "$extra" ]; then
      echo "build_stamp.sh: SOURCE line $n is not 'commit <hash>' or 'tag v<version>', once each: $line" >&2
      exit 1
    fi
  done <SOURCE
  [ -n "$commit" ] || { echo "build_stamp.sh: SOURCE has no 'commit <hash>' line" >&2; exit 1; }
else
  commit=$(git rev-parse HEAD)
fi
if [ -n "$(git status --porcelain -- . ':(exclude)SOURCE')" ]; then state=changed; else state=clean; fi
echo "$commit $state${tag:+ $tag} $(culebra --version)"
