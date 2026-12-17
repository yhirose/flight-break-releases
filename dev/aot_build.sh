#!/usr/bin/env bash
# Build <in.cul> ahead of time to <out> as the game ships:
# the small assets baked in, the location's data left
# out and read from the ny package beside the executable. It builds and
# needs none of the data: a build that runs where it is has the package laid
# out beside <out> first (dev/ny_package.sh <its folder>: just build, shots
# --aot), and a CI builds on each OS what is put with the one package later
# (dev/assemble.sh). Options after <out> are culebra build's.
#
# It stops when the executable is far larger than the runtime and the small
# assets make it: the data is kept out only because world/data_dir.cul hands
# Dir.embedded no literal, and a build that bakes it in all the same is some
# 1 GB, not some 40 MB. The file's own size is what it weighs, so the guard
# holds whatever culebra build prints.
#
# On Windows the executable is <out>.exe (dev/lib/platform.sh); what it is
# built of is <out>.from on every OS.
#
#   dev/aot_build.sh <in.cul> <out> [culebra build options]
set -euo pipefail
cd "$(dirname "$0")/.."
. dev/lib/platform.sh
in=$1
out=$2
shift 2
exe=$(exe_name "$(host_os || true)" "$out")
mkdir -p "$(dirname "$out")"
# what it is built of, taken before it is built: <out>.from beside it, which
# dev/startup.cul, dev/shots.cul, dev/dist.sh and dev/assemble.sh read
stamp=$(dev/build_stamp.sh)
culebra build "$@" "$in" -o "$exe"
size=$(wc -c <"$exe" | tr -d ' ')
limit=$((256 * 1024 * 1024))
if [ "$size" -gt "$limit" ]; then
  echo "aot_build.sh: $exe is $size bytes, more than $limit: world/data/ must stay out of it (world/data_dir.cul)" >&2
  rm -f "$exe"
  exit 1
fi
echo "$stamp" >"$(stamp_of "$exe")"
