# Flight Break in NY

A pixel-art flight simulator over New York and the Hudson Valley, written in
[Culebra](https://github.com/yhirose/culebra) and drawn with its `Scene` 3D
renderer.

A flight sim for people who fly Microsoft Flight Simulator, for the days they
want something lighter: no checklists, no engine start, no radios. A few
seconds after launch you are on the runway or on final, and a retry is one key
away. The screen is low resolution, but the place is real (the coastline, the
river, the streets and the buildings are where they are), and the physics is
honest enough that what you practise here carries over. Each flight ends with
a debrief, not a score.

You fly from JFK, LaGuardia, Newark and Teterboro, past Manhattan and up the
Hudson to Stewart, Greenwood Lake and Ellenville under the Shawangunk Ridge,
in a high-wing trainer, a light jet or an amphibian.

## Download

The game is handed out as a folder for each system, on the
[Releases](https://github.com/yhirose/flight-break-releases/releases) of
`flight-break-releases`: macOS 15 or later on Apple Silicon, Linux on x86-64
and arm64 with glibc 2.39 or later (Ubuntu 24.04 and later), and Windows on
x86-64. Unpack it anywhere and start the game from it; the map data is the
`ny` folder inside, which the game finds by itself.

- **macOS**: `Flight Break in NY.app`. It is not registered with
  Apple, so the first time macOS says it could not verify it: click Done (not
  Move to Trash), then in System Settings, Privacy & Security, scroll down to
  Security and click Open Anyway. After that it opens as any other app.

  If there is no Open Anyway, take the mark the browser put on the app off
  in the Terminal, from the folder the app is in:

  ```bash
  xattr -dr com.apple.quarantine "Flight Break in NY.app"
  ```

  A folder downloaded with `gh release download` has no such mark.
- **Linux**: `./flight-break`.
- **Windows**: `flight-break.exe`. SmartScreen may hold it back the first
  time: More info, then Run anyway.
- **An arm64 Linux handheld** whose menu starts games from a Ports folder:
  `flight-break-handheld-arm64.zip`. Unpack it into the Ports folder (on
  the SD card, `roms/ports`) as it is, a script and a `flight-break` folder:
  `Flight Break in NY` appears among the Ports, and quitting the game goes
  back to the menu.

The game takes options (`--help`): `--fullscreen`, `--scale 2` (a bigger
window), `--mute`, `--seed N`, `--bot` (the bot flies from the start; 6
takes over or hands it back), and `--at 40.701,-74.023 --alt 1500
--heading 20` to fly first in the air over a point a map app copies (feet
above sea level, degrees from true north).

## Play

The menus take I/J/K/L or the arrow keys, Enter to choose, Esc to go back; the title and the flight settings take the mouse too (click a row, or its < and >). In flight, Esc pauses, Backspace starts the flight again and 7 shows or hides
the approach guide (off to start). A keyboard,
a gamepad or a joystick all work; their keys and buttons are in
`input/devices/`. The mouse flies too: a left click takes it as the stick and
another lets it go, and its wheel turns the elevator's trim (rolled toward
you, nose up; if your system turns it round, as macOS's natural scrolling
does, reverse it under Settings, Controls, Mouse).

## Build from source

On macOS (Apple Silicon) or Linux (x86-64; WSL2 works, its windows through
WSLg):

1. **Culebra**, the full build (the game needs `Scene` and `--jit`):

   ```bash
   curl -fsSL https://raw.githubusercontent.com/yhirose/culebra/master/install.sh | sh
   ```

   The game follows Culebra's `master`, not a release. When it needs
   something newer than the latest release, build Culebra from source
   (its `CONTRIBUTING.md`) and put that `culebra` on the `PATH`.

2. **just** 1.27 or later, which runs the game and the tools:

   ```bash
   brew install just              # macOS
   sudo dev/install_just.sh       # Linux
   ```

3. **The ground images.** The map data is in git, but the ground images and
   the boxes afar made from it are not. Bake them once:

   ```bash
   just ground
   just boxes
   ```

   The ground takes every core for some minutes. The result is kept in
   `~/Projects/.cache/flight-break/` and shared by every checkout, so another
   checkout, or this one after a `git pull` that does not change the ground,
   copies it in seconds. The recipes that draw the ground check it before
   they start and say when it needs baking again.

Then:

```bash
just play                  # the game from its sources, with the options above
just build                 # build/flight-break, its data in build/ny
just dist                  # build/dist/<os>-<arch>: the folder to hand out
```

`just build` compiles the game ahead of time (`culebra build`) for the
machine it runs on. The small assets (the palette, the fonts, the texts,
the aircraft) are baked in; the map data, the ground images and the boxes
afar are the ny package beside it, `build/ny/`, a link to `world/data/`.
`just dist` makes the folder the game is handed out as: the executable and
a copy of the package (about 1.2 GB), an app on macOS. The build takes some
seven minutes, waits for the other heavy jobs of the machine
(`dev/heavy.sh`) and needs the platform's linker: on Linux `g++` and
`zlib1g-dev`, on macOS the Xcode Command Line Tools (`culebra toolchain
status` says what is missing). `just` lists the recipes.

## The code

`sim/` (the flight model), `world/` (places, terrain, airports) and `pilots/`
(the autopilot, the bots) are pure computation and never import the screen
side, so a whole flight runs without a window. `render/`, `input/`, `ui/` and
`audio/` use them, never the other way round. `tools/` fetches and converts
the map data, and `dev/` holds the scripts that build the game and its
folders. Where the data comes from is in the `README.md` of each `data/` and
`art/` folder.

## Licence

The code is under the MIT License (`LICENSE`); the art, the sounds and the
game's own data are all rights reserved; the data from others is under its
source's licence. `NOTICE.md` lists which file is under which, with the
credits the data asks for, and `dev/licences.cul` writes it:
from the bakes' ledgers for what a tool bakes (`world/data/README.md`), and
for every other file from the `Files` tables of the `README.md` files, this
one's for the files no folder's README says:

| Files | Licence |
|---|---|
| `**/*.cul`, `**/*.sh`, `justfile`, `.github/**`, `.gitignore`, `.gitattributes` | `MIT` |
| `**/README.md`, `LICENSE`, `NOTICE.md` | `MIT` |
| `tools/*.toml`, `tools/bakes/*`, `tests/**`, `dev/**` | `MIT` |
| `sim/aircraft/*.toml`, `input/devices/*.toml`, `ui/i18n/*.toml`, `tools/names/*.toml` | `reserved` |
| `tools/faa/**` | `public-domain` |
