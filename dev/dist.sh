#!/usr/bin/env bash
# The folder the game is handed out as, for this machine,
# in the three steps a CI takes apart, each of which runs alone too:
#   1. the ny package, a copy of world/data/ as the checkout makes it, to
#      build/dist/ny (dev/ny_package.sh --copy; just package)
#   2. this machine's executable, build/flight-break (.exe on Windows): just
#      build, unless build/ has one of the checkout as it is
#      (dev/build_stamp.sh)
#   3. the two put together, to build/dist/<os>-<arch> (dev/assemble.sh;
#      just assemble)
# just dist's recipe brings the ground images and the boxes afar up to date
# first; run alone, this stops at step 1 when they are not.
#
#   dev/dist.sh    # prints the folder it made
set -euo pipefail
cd "$(dirname "$0")/.."
. dev/lib/platform.sh
os=$(host_os) || { echo "dist.sh: no folder for $(uname -s) yet" >&2; exit 1; }
arch=$(host_arch) || { echo "dist.sh: no folder for $(uname -m) yet" >&2; exit 1; }
dev/ny_package.sh build/dist --copy
exe=build/$(exe_name "$os" flight-break)
built=$(cat "$(stamp_of "$exe")" 2>/dev/null || echo 'nothing known')
if [ ! -f "$exe" ] || [ "$built" != "$(dev/build_stamp.sh)" ]; then
  echo "dist.sh: $exe is of $built: building it" >&2
  just --no-deps build
fi
dev/assemble.sh "$os-$arch" "$exe" build/dist/ny
