# How the game is played from its sources, built, packed and baked: the
# engine each recipe runs on, whether it takes the heavy lock, where it runs
# (this directory). What a tool's options mean is the tool's own header; a
# recipe passes them on as typed.
#
#   just                 the recipes
#   just play            the game from its title
#   just dist            the folder the game is handed out as, for this machine

# More recipes where the repository has them: the development's own
import? 'dev/dev.just'

set shell := ["bash", "-cu"]

# a recipe's arguments reach its tool as "$@", each one whole, spaces and all
set positional-arguments := true

# Every recipe names the engine it runs on (--vm, the executor, or --jit), as
# culebra's own justfile makes its lanes do: with this set, culebra aborts a
# launch that names none, so a recipe or a script it runs cannot measure an
# engine it never chose. Only recipes get it; 0 turns it off.
export CULEBRA_REQUIRE_EXPLICIT_ENGINE := env("CULEBRA_REQUIRE_EXPLICIT_ENGINE", "1")

# The folder every checkout of this machine shares (dev/lib/cache.sh)
export FLIGHT_CACHE := `. dev/lib/cache.sh && echo "$FLIGHT_CACHE"`

# What --jit made of a program, kept for every checkout of this
# machine (culebra's object cache, keyed by the program's source, its options
# and the culebra binary): a run of the same sources skips the translation and
# runs the same machine code, so what is measured does not change.
# Outside the repository, as the raw data is; "off"
# turns it off. culebra clears the entries longest unread past the size given
# (a program's entry is some 50 MB, and every edit makes a new one).
export CULEBRA_JIT_CACHE := env("CULEBRA_JIT_CACHE", FLIGHT_CACHE + "/jit")
export CULEBRA_JIT_CACHE_MAX_MB := env("CULEBRA_JIT_CACHE_MAX_MB", "2048")

# The level of detail and the frame the tools draw at (render/profile.cul):
# FLIGHT_DETAIL and FLIGHT_FRAME as given, else empty: the machine's own
# level and the standard's frame, 960 x 540 (the machine's own screen on the
# Mac and the PC is the fine), so that no tool draws at what the player
# chose in the game's settings; only `just play` reads the player's.
# dev/heavy.sh does the same for a job it runs, a recipe's or one by hand.
export FLIGHT_DETAIL := env("FLIGHT_DETAIL", "")
export FLIGHT_FRAME := env("FLIGHT_FRAME", "")

# A heavy job (a bake, a build) waits for any other on this machine, every
# checkout's, and runs at low priority (dev/heavy.sh).
heavy := "dev/heavy.sh"

# List the recipes
default:
    @just --list

# The game from its title (main.cul; --bot, --mute, --fullscreen ...)
[group("fly")]
play *args: _ground _boxes-usable
    env -u FLIGHT_DETAIL -u FLIGHT_FRAME culebra --jit main.cul --shots build/screenshots "$@"

# The game built ahead of time for this machine, to build/flight-break (.exe on Windows), its location's data the ny package beside it, a link to world/data/ laid out first (dev/ny_package.sh, which stops on a file of data/ with no licence; dev/aot_build.sh: options after the recipe's name are culebra build's)
[group("build")]
build *args: _ground boxes
    dev/ny_package.sh build
    {{ heavy }} dev/aot_build.sh main.cul build/flight-break "$@"

# The ny package to hand out, to <dir>/ny: a copy of world/data/ as the checkout makes it, the same on every OS, or a stop that says what is not (dev/ny_package.sh --copy)
[group("build")]
package dir: _ground boxes
    dev/ny_package.sh "$1" --copy

# The folder the game is handed out as on <os>-<arch> (macos-arm64, linux-x64, linux-arm64, windows-x64, handheld-arm64), from an executable and an ny package made on any machine, to build/dist/<os>-<arch> or <out> (dev/assemble.sh)
[group("build")]
assemble target exe ny *out:
    dev/assemble.sh "$@"

# The folder the game is handed out as, for this machine: the ny package, the executable (just build, unless build/ has one of the checkout as it is) and the two put together, an app on macOS, to build/dist/<os>-<arch> (dev/dist.sh)
[group("build")]
dist: _ground boxes
    dev/dist.sh

# This checkout's ground images: from the store of bakes, or baked and checked under the heavy lock (tools/bake.cul); --fresh bakes them whatever the store holds and fails if it holds other bytes
[group("data")]
ground *args:
    #!/usr/bin/env bash
    case "${1:-}" in
      '') culebra --vm tools/bake.cul --fetch ground ground_far || {{ heavy }} culebra --vm tools/bake.cul --update ground ground_far ;;
      --fresh) {{ heavy }} culebra --vm tools/bake.cul --update --fresh ground ground_far ;;
      *) echo "just ground [--fresh]" >&2; exit 2 ;;
    esac

# Before a tool that draws the ground: its images as the checkout is now, from the store, or a stop that says to bake them (FLIGHT_GROUND_STALE=ok draws them as they are)
[private]
_ground:
    #!/usr/bin/env bash
    if [ "${FLIGHT_GROUND_STALE:-}" = ok ]; then
      echo "drawing the ground images as they are (FLIGHT_GROUND_STALE=ok)" >&2
      exit 0
    fi
    culebra --vm tools/bake.cul --fetch ground ground_far || {
      echo "run 'just ground' (it bakes them for some minutes under the heavy lock: world/data/README.md), or FLIGHT_GROUND_STALE=ok to draw the images as they are" >&2
      exit 1
    }

# The boxes afar made ahead, as the checkout is now: from the store of bakes, or made under the heavy lock (tools/bake.cul; about 40 s); --fresh makes them whatever the store holds
[group("data")]
boxes *args:
    #!/usr/bin/env bash
    case "${1:-}" in
      '') culebra --vm tools/bake.cul --fetch boxes || {{ heavy }} culebra --vm tools/bake.cul --update boxes ;;
      --fresh) {{ heavy }} culebra --vm tools/bake.cul --update --fresh boxes ;;
      *) echo "just boxes [--fresh]" >&2; exit 2 ;;
    esac

# Before a tool one looks or plays with: the boxes afar as the checkout is now if the store has them, else none (none is made: a bake waits for the heavy lock)
[private]
_boxes-usable:
    culebra --vm tools/bake.cul --fetch --drop boxes

# Which baked assets are not made of the code and inputs as they are now, and why, those git does not keep too (--git: those in git alone, as the tests do; --deep checks the downloads too)
[group("data")]
stale *args: _devtools
    culebra --vm tools/bake.cul --stale "$@"

# Bake again the stale assets (or those of the tools named), each after what it is made of, and stop where the bytes come out the same; one git does not keep is taken from the store of bakes when it has it (tools/bake.cul)
[group("data")]
update *args: _devtools
    {{ heavy }} culebra --vm tools/bake.cul --update "$@"

# Before stale and update, in the development's checkout (dev/dev.just): say the machine's tools not as wanted (dev/devtools.cul)
_devtools:
    -[ ! -f dev/dev.just ] || culebra --vm dev/devtools.cul

# Make every asset under world/data/ from the downloads (tools/data.sh)
[group("data")]
data *args:
    {{ heavy }} tools/data.sh "$@"

# Bake one asset through its tool, keeping what it was made of in tools/bakes/ (tools/bake.cul)
[group("data")]
bake tool *args:
    {{ heavy }} culebra --vm tools/bake.cul "$@"

# The instructor's callouts as WAVs in audio/data/voice/, those whose text moved (--all every one; tools/voice.cul)
[group("data")]
voice *args:
    culebra --vm tools/voice.cul "$@"

# A top-down picture of world/data/ to build/data_preview.png (tools/preview.cul)
[group("data")]
preview *args:
    culebra --jit tools/preview.cul "$@"

# Each public file's licence: check, and with --write write NOTICE.md
# (dev/licences.cul)
[group("design")]
licences *args:
    culebra --vm dev/licences.cul "$@"
