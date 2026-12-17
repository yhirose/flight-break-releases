#!/usr/bin/env bash
# Put together the folder the game is handed out as on one OS
# from an executable and an ny package made apart, on
# this machine or on others (a CI makes the package once, on Linux x64,
# and the executable on each OS): the last of just dist's steps, and the
# only one that knows each OS's folder. <out>, build/dist/<os>-<arch>
# unless given, holds
#
#   macos    <NAME>.app (world/app.cul's NAME, as the player's data is named):
#            Contents/MacOS/flight-break, the package in Contents/Resources/ny,
#            and the oldest macOS the executable starts on, as it says
#            (dev/lib/macho.cul), in Info.plist, so Finder says so on an older
#            one instead of the app failing to open
#   linux    flight-break and ny/
#   windows  flight-break.exe and ny/
#
# where world/data_dir.cul finds the package, and made-of.txt, what each
# part was made of, so a pair made of different commits shows:
#
#   folder <os>-<arch>
#   executable <its stamp: what <exe>.from beside it says (dev/build_stamp.sh)>
#   ny <the package's version (its package.toml)>
#
# <exe> is a build of dev/aot_build.sh for that OS, its stamp beside it;
# <ny> a package dev/ny_package.sh laid out with --copy (a package whose
# data/ is a link would leave the machine as a link). Neither is changed.
# Paths are from the checkout's top. A folder <out> that is there goes first
# when it is under build/dist/ or this made it (it has made-of.txt).
#
#   dev/assemble.sh <os>-<arch> <exe> <ny> [<out>]    # prints the folder it made
set -euo pipefail
cd "$(dirname "$0")/.."
. dev/lib/platform.sh
say() { echo "assemble.sh: $*" >&2; }
if [ $# -lt 3 ] || [ $# -gt 4 ]; then
  say "dev/assemble.sh <os>-<arch> <exe> <ny> [<out>]"
  exit 2
fi
target=$1
exe=$2
ny=$3
out=${4:-build/dist/$target}
os=${target%%-*}
arch=${target#*-}
case "$os" in
  macos | linux | windows) ;;
  *) say "$target: the OS is macos, linux or windows, then - and the arch (macos-arm64)"; exit 2 ;;
esac
case "$arch" in
  '' | "$target" | */*) say "$target: no arch after the OS (macos-arm64, linux-x64)"; exit 2 ;;
esac
[ -f "$exe" ] || { say "no executable $exe"; exit 1; }
stamp_file=$(stamp_of "$exe")
[ -f "$stamp_file" ] || { say "no $stamp_file, what $exe is built of (dev/aot_build.sh writes it beside it)"; exit 1; }
built=$(cat "$stamp_file")
# the package as the game will read it (world/data_dir.cul's check), and its
# version
version=$(culebra --vm dev/lib/ny.cul check "$ny" 2>&1) || { say "$version (dev/ny_package.sh lays it out)"; exit 1; }
if [ -L "$ny/data" ] || [ ! -d "$ny/data" ]; then
  say "$ny/data is not a folder: lay the package out with dev/ny_package.sh <dir> --copy"
  exit 1
fi
name=$(sed -n "s/^let NAME = '\(.*\)'$/\1/p" world/app.cul)
[ -n "$name" ] || { say "no let NAME = '...' line in world/app.cul"; exit 1; }

if [ -e "$out" ]; then
  case "$out" in
    build/dist/?*) ;;
    *) [ -f "$out/made-of.txt" ] || { say "$out is there and not a folder this made: take it away first"; exit 1; } ;;
  esac
  rm -rf "$out"
fi
mkdir -p "$out"
if [ "$os" = macos ]; then
  minos=$(culebra --vm dev/lib/macho.cul minos "$exe" 2>&1) || { say "$minos"; exit 1; }
  app="$out/$name.app/Contents"
  bin="$app/MacOS/flight-break"
  pkg="$app/Resources/ny"
  mkdir -p "$app/MacOS" "$app/Resources"
  cat >"$app/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key><string>$name</string>
  <key>CFBundleDisplayName</key><string>$name</string>
  <key>CFBundleExecutable</key><string>flight-break</string>
  <key>CFBundleIdentifier</key><string>io.github.yhirose.flight-break</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleVersion</key><string>$version</string>
  <key>LSMinimumSystemVersion</key><string>$minos</string>
  <key>NSHighResolutionCapable</key><true/>
</dict>
</plist>
EOF
else
  bin="$out/$(exe_name "$os" flight-break)"
  pkg="$out/ny"
fi
cp "$exe" "$bin"
# an executable from elsewhere (a CI's artifact) may have lost its mode
chmod +x "$bin"
share_tree "$ny" "$pkg"
printf 'folder %s\nexecutable %s\nny %s\n' "$target" "$built" "$version" >"$out/made-of.txt"
# the package's version is [<tag>+]<commit's first 12>[-changed]
of=${version##*+}
of=${of%-changed}
if [ "${built:0:${#of}}" != "$of" ]; then
  say "the executable and the package are of different commits ($out/made-of.txt):"
  sed 's/^/  /' "$out/made-of.txt" >&2
fi
echo "$out"
