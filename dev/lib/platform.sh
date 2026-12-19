# The operating systems the game is built for and handed out on,
# as the dev/ scripts that build it and lay its folders
# out name them: macos, linux, windows (Git Bash, whose uname says MINGW or
# MSYS). Sourced; it defines functions and sets nothing. Each runs under the
# bash of macOS (3.2, BSD tools), of Linux (GNU) and of Git Bash (GNU).

# This machine's OS, or status 1 when it is none of them.
host_os() {
  case "$(uname -s)" in
    Darwin) echo macos ;;
    Linux) echo linux ;;
    MINGW* | MSYS* | CYGWIN*) echo windows ;;
    *) return 1 ;;
  esac
}

# This machine's architecture as the folders and culebra's downloads name it:
# x64 or arm64 (uname says x86_64 or amd64, and arm64 on macOS, aarch64 on
# Linux), or status 1 when it is neither.
host_arch() {
  case "$(uname -m)" in
    x86_64 | amd64) echo x64 ;;
    arm64 | aarch64) echo arm64 ;;
    *) return 1 ;;
  esac
}

# The file an executable named <name> is on <os>: <name>.exe on Windows.
#   exe_name <os> <name>
exe_name() {
  if [ "$1" = windows ]; then echo "$2.exe"; else echo "$2"; fi
}

# What executable <exe> was built of (dev/build_stamp.sh's line), as
# dev/aot_build.sh writes it beside it: <exe>.from, the .exe left out, so a
# build is <out>.from on every OS (dev/startup.cul and dev/shots.cul read it so).
stamp_of() {
  echo "${1%.exe}.from"
}

# Copy folder <from> to <to>, which is not there yet: each file a clone where
# the file system has them (APFS; btrfs and XFS on Linux), else a copy.
#   copy_tree <from> <to>
copy_tree() {
  case "$(host_os || true)" in
    macos) cp -cR "$1" "$2" ;;
    linux) cp -R --reflink=auto "$1" "$2" ;;
    *) cp -R "$1" "$2" ;;
  esac
}

# Lay folder <from> out at <to>, which is not there yet, sharing its files
# where it can: a clone on APFS, a hard link on one file system elsewhere,
# else a copy. Only for a folder whose files are never written in place (an
# ny package: dev/ny_package.sh lays a new one out each time, and swaps its
# package.toml in whole), as a hard link is the same file.
#   share_tree <from> <to>
share_tree() {
  [ "$(host_os || true)" != macos ] || { copy_tree "$1" "$2"; return; }
  cp -Rl "$1" "$2" 2>/dev/null || { rm -rf "$2"; copy_tree "$1" "$2"; }
}
