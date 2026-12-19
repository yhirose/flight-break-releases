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
#            one instead of the app failing to open; signed as a whole, ad
#            hoc (no Apple account), so macOS lets a player open a downloaded
#            one from System Settings: with the executable's own signature
#            alone it calls the app damaged and offers no way in. Only macOS
#            has codesign: one put together elsewhere is left without, said so
#   linux    flight-break and ny/
#   windows  flight-break.exe and ny/
#   handheld <NAME>.sh, and flight-break/ with Linux's flight-break and ny/
#            in it: unpacked into an arm64 Linux handheld's Ports folder,
#            whose menu lists the scripts at its top and runs the one chosen,
#            coming back when it ends. The script starts the game beside it
#            fullscreen at the handheld's profile (render/art/profiles.toml),
#            what it is given passed on.
#
# where world/data_dir.cul finds the package, and made-of.txt beside them,
# what each part was made of, so a pair made of different commits shows:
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
  macos | linux | windows | handheld) ;;
  *) say "$target: the OS is macos, linux, windows or handheld, then - and the arch (macos-arm64)"; exit 2 ;;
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

# the folder the executable, the package and made-of.txt go in, and what
# this lays out, taken away first when it is there: <out> whole, or on the
# handheld its script and that folder alone, so a Ports folder it is laid
# out in keeps the other games there
game=$out
made=("$out")
if [ "$os" = handheld ]; then
  game=$out/flight-break
  made=("$game" "$out/$name.sh")
fi
if [ -e "$game" ]; then
  case "$out" in
    build/dist/?*) ;;
    *) [ -f "$game/made-of.txt" ] || { say "$game is there and not a folder this made: take it away first"; exit 1; } ;;
  esac
fi
rm -rf "${made[@]}"
mkdir -p "$game"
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
  bin="$game/$(exe_name "$os" flight-break)"
  pkg="$game/ny"
fi
if [ "$os" = handheld ]; then
  cat >"$out/$name.sh" <<'SCRIPT'
#!/bin/bash
# The game in the folder beside this, from a handheld's Ports: fullscreen, at
# the handheld's profile. A folder copied over from another system may have
# lost the executable's mode.
cd "$(dirname "$(readlink -f "$0")")/flight-break" || exit 1
[ -x flight-break ] || chmod +x flight-break
export FLIGHT_PROFILE=handheld
exec ./flight-break --fullscreen "$@"
SCRIPT
  chmod +x "$out/$name.sh"
fi
cp "$exe" "$bin"
# an executable from elsewhere (a CI's artifact) may have lost its mode
chmod +x "$bin"
share_tree "$ny" "$pkg"
# last in the app: the signature covers every file in it
if [ "$os" = macos ]; then
  if [ "$(host_os || true)" = macos ]; then
    codesign --force --sign - "$out/$name.app" 2>&1 | sed 's/^/assemble.sh: /' >&2
    codesign --verify --strict "$out/$name.app"
  else
    say "$name.app is not signed (codesign is macOS's): macOS will call a downloaded one damaged"
  fi
fi
printf 'folder %s\nexecutable %s\nny %s\n' "$target" "$built" "$version" >"$game/made-of.txt"
# the package's version is [<tag>+]<commit's first 12>[-changed]
of=${version##*+}
of=${of%-changed}
if [ "${built:0:${#of}}" != "$of" ]; then
  say "the executable and the package are of different commits ($game/made-of.txt):"
  sed 's/^/  /' "$game/made-of.txt" >&2
fi
echo "$out"
