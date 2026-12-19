#!/usr/bin/env bash
# Make every asset under world/data/ from the cached downloads (they are
# fetched on the first run; `--refresh` downloads them again, but for the
# FAA's airport diagrams kept in git, tools/faa/).
#
#   tools/data.sh              convert everything
#   tools/data.sh --verify     convert twice and fail if any file differs: the
#                              same downloads must give the same assets
#
# Either way it then names the assets in git whose bytes differ from the
# commit's, and the sources whose version moved, which explain some of
# them.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"

# Every tool with a ledger (tools/bakes/), each after what its ledger says it
# reads (tools/bake.cul --update --all --fresh); a new tool joins with its
# first `just bake <tool>`. The bakes git does not keep (the ground images,
# the boxes afar) are baked afresh too, not taken from the store of bakes: a
# bake of a set the store holds fails if it differs from it, so --verify
# bakes them twice and the second fails if it differs from the first.

convert() {
  nice culebra --vm tools/bake.cul --update --all --fresh "$@"
}

# every file the bakes made, as their ledgers keep it
sums() {
  culebra --vm tools/bake.cul --outputs
}

# The notes whose source version differs from the commit's: a source that
# keeps only its latest version (world/data/README.md) gave newer data.
moved_sources() {
  local moved
  moved="$(git diff -U0 HEAD -- 'world/data/*.meta.toml' |
    awk '/^diff --git a\// { sub(/ b\/.*/, ""); file = substr($0, 14) }
         /^[-+][a-z_]*(version|release|cycle|year) = / { print "  " file ": " $0 }')"
  if [[ -n "$moved" ]]; then
    echo "source versions moved from the commit (world/data/README.md says what to do):"
    echo "$moved"
  fi
}

# The assets in git that came out other bytes than the commit's:
# the same code and inputs give the same bytes
# on every machine, so each is a difference between machines come back, but
# where its source's version moved (moved_sources, printed after).
other_bytes() {
  local other
  other="$(git status --porcelain --untracked-files=all -- world/data render/art | cut -c4-)"
  if [[ -n "$other" ]]; then
    echo "assets in git whose bytes this machine made otherwise:"
    echo "$other" | sed 's/^/  /'
  fi
}

if [[ "${1:-}" == "--verify" ]]; then
  convert
  first="$(sums)"
  convert
  second="$(sums)"
  if [[ "$first" != "$second" ]]; then
    diff <(echo "$first") <(echo "$second") || true
    echo "the assets differ between two runs" >&2
    exit 1
  fi
  echo "two runs agree on $(echo "$first" | wc -l) files, together $(echo "$first" | md5sum | cut -d' ' -f1)"
else
  convert "$@"
fi
other_bytes
moved_sources
