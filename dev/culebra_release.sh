#!/usr/bin/env bash
# Fetch culebra's release <version> for this machine into <dir>, checked
# against the release's SHA256SUMS, and print the folder its executable is
# in, whole (on Windows as Windows writes it, for a CI's PATH): how the public repository's build (.github/workflows/build.yml) takes
# the culebra it builds with, a release's executable on every OS, none of
# them built. The full one, as culebra build needs it (on Windows a build
# needs its kit too: culebra toolchain install takes the release's).
#
#   dev/culebra_release.sh <version> <dir>    # e.g. v0.10.0 build/culebra
set -euo pipefail
cd "$(dirname "$0")/.."
. dev/lib/platform.sh
version=$1
dir=$2
say() { echo "culebra_release.sh: $*" >&2; }
os=$(host_os) || { say "no culebra for $(uname -s)"; exit 1; }
arch=$(host_arch) || { say "no culebra for $(uname -m)"; exit 1; }
case "$os" in
  windows) asset=culebra-$os-$arch.zip ;;
  *) asset=culebra-$os-$arch.tar.gz ;;
esac
url=https://github.com/yhirose/culebra/releases/download/$version
mkdir -p "$dir"
fetch() {
  curl --proto '=https' --tlsv1.2 -sSfL --retry 3 --retry-delay 5 -o "$dir/$1" "$url/$1"
}
fetch SHA256SUMS
fetch "$asset"
want=$(awk -v a="$asset" '$2 == a || $2 == "*" a { print $1 }' "$dir/SHA256SUMS")
[ -n "$want" ] || { say "$version's SHA256SUMS names no $asset"; exit 1; }
if command -v sha256sum >/dev/null; then
  got=$(sha256sum "$dir/$asset" | cut -d' ' -f1)
else
  got=$(shasum -a 256 "$dir/$asset" | cut -d' ' -f1)
fi
[ "$got" = "$want" ] || { say "$asset is $got, not $want as SHA256SUMS says"; exit 1; }
case "$asset" in
  *.tar.gz) tar -xzf "$dir/$asset" -C "$dir" ;;
  # Git Bash may have no unzip; a Windows runner has 7-Zip
  *) if command -v unzip >/dev/null; then unzip -q -o "$dir/$asset" -d "$dir"; else 7z x -y -bd -o"$dir" "$dir/$asset" >/dev/null; fi ;;
esac
bin=$dir/culebra-$version-$os-$arch
exe=$bin/$(exe_name "$os" culebra)
[ -f "$exe" ] || { say "$asset holds no $(basename "$exe") in $(basename "$bin")/"; exit 1; }
"$exe" --version >&2
bin=$(cd "$bin" && pwd)
if [ "$os" = windows ]; then cygpath -w "$bin"; else echo "$bin"; fi
