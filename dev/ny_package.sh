#!/usr/bin/env bash
# Lay out the ny package in <dir>/ny, where a game built ahead of time reads
# its location's data (world/data_dir.cul): package.toml and data/, which is
# world/data/ as this checkout has it. A link to it for a build that runs
# where it was built (just build, shots --aot), so nothing is copied; a copy
# with --copy, for a folder that leaves the machine (just package, the first
# of just dist's steps), the same bytes on every OS, which dev/assemble.sh
# puts beside an executable.
#
# A copy is made only of world/data/ as the checkout makes it: every bake as
# it was made, the ground images and the boxes afar (which git does not keep)
# too, as `just stale` says (tools/bake.cul --stale); else it stops before
# it lays anything out.
#
# Beside them, LICENSE and the NOTICE.md that gives each file of data/ its
# licence (dev/licences.cul): it stops here when a file has none.
#
# A game may be running from <dir> while another build lays the package out
# again, so the package is never taken away under it: package.toml is swapped
# in whole, and the link is made again only when it points elsewhere.
#
#   dev/ny_package.sh <dir> [--copy]
set -euo pipefail
cd "$(dirname "$0")/.."
. dev/lib/platform.sh
dir=$1
copy=${2:-}
ny="$dir/ny"
data="$(pwd)/world/data"
if [ "$copy" = --copy ] && ! stale=$(culebra --vm tools/bake.cul --stale 2>&1); then
  echo "$stale" >&2
  echo "ny_package.sh: world/data/ is not as the checkout makes it: just update (the ground images: just ground; the boxes afar: just boxes)" >&2
  exit 1
fi
mkdir -p "$ny"
# the package's mark (dev/lib/ny.cul: the id and format the game reads), its
# version what the data is of (dev/build_stamp.sh's commit and state, after a
# release's tag)
read -r commit state tag _ < <(dev/build_stamp.sh)
case "$tag" in v[0-9]*) ;; *) tag= ;; esac
culebra --vm dev/lib/ny.cul write "$ny" \
  "${tag:+$tag+}${commit:0:12}$([ "$state" = changed ] && echo -changed)"
if [ "$copy" = --copy ]; then
  rm -rf "$ny/data"
  copy_tree world/data "$ny/data"
elif [ "$(readlink "$ny/data" || true)" != "$data" ]; then
  rm -rf "$ny/data"
  # a link where Git Bash can make one (Windows in developer mode), else
  # Git Bash copies the folder, again at each build
  MSYS=winsymlinks:native ln -s "$data" "$ny/data"
fi
culebra --vm dev/licences.cul --package "$ny"
