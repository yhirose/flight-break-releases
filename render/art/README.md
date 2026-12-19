# render/art

What the scenery looks like, as data the renderer reads. The colours are art:
change the files and run again, the code stays.

| File | What |
|---|---|
| `palette.toml` | the 32 colours of the palette, by index |
| `facades.toml` | the facade styles as 8 x 8 letter tiles, the roof tile, the share of the light a face in shade keeps, a wall's gradient, the tints of a style, and how a style's windows stay dots afar |
| `ground.toml` | what `tools/ground.cul` paints into the ground images: the colour of each land class and road role, the water's ripples, the sidewalks, the lane markings, the street trees and the houses where the city has no footprints (`render/ground_art.cul` reads it) |
| `lights.toml` | the lights the scenery gives off at the times that have them: the street lamps, the lit windows near and afar, the obstruction lights, the cars' lights, as they look (`render/lamps.cul` reads it when they are first drawn, so no asset kept in git is made of it; the far boxes, not kept, take their night colours from it) |
| `light_places.toml` | where the lights stand, as far as a baked asset is made of it: the height a structure carries an obstruction light from, which `world/data/obstructions.bin` keeps the buildings of (`render/obstruction.cul` reads it) |
| `clouds.toml` | the kinds of sky a flight may have and their weights: the cumulus and the high layers of each (`render/cloudscape.cul` picks one) |
| `profiles.toml` | the machines' profiles and the levels of detail: how far and how fine each level draws the scenery, the frame sizes, and what a frame may cost on each machine (`render/profile.cul` reads it) |
| `daytime.toml` | the times of day: the day and the clock times the sun is worked out for (`world/sun.cul`), each time's weight and whether the scenery draws it yet, and by the sun's elevation the light the faces are baked in and the sky's colours (`render/daytime.cul` reads it) |
| `film.toml` | the film looks of the outside view: each look's colour formula (`render/film.cul` makes it a 3D LUT) and how strongly the picture takes it, its vignette and its grain; the first look, none, leaves the picture as it is |
| `map.toml` | what the map is drawn in: the land, the water and its shore, the airports, the kinds of line in their order, the landmarks' dots, each a palette colour (`tools/map.cul` bakes it) |
| `ripples.toml` | the fine ripples over the water near the eye: their size and strength, which `render/ripples.cul` makes them from when the terrain starts (no image is kept) |
| `fonts/B612-Bold.ttf` | the title's and the menus' lettering: B612 Bold, the font the B612 Project (Airbus, ONERA, ENAC) made for cockpit screens, from google/fonts (`ofl/b612`, 2026-11-28), under the SIL Open Font License 1.1 (`fonts/OFL.txt`) |
| `fonts/fusion-pixel/` | the Japanese lettering in flight, beside the built-in letters: Fusion Pixel Font's 10 px proportional Japanese build, by TakWolf, from its GitHub release of 2026-11-09 (`fusion-pixel-font-10px-proportional-ttf.zip`), under the SIL Open Font License 1.1 (`OFL.txt`; the fonts its glyphs come from, under theirs, in `LICENSES/`) |
| `fonts/ibm-plex-sans-jp/` | the Japanese lettering before a flight: IBM Plex Sans JP Bold, from google/fonts (`ofl/ibmplexsansjp`, 2026-12-14), under the SIL Open Font License 1.1 (`OFL.txt`) |
| `aircraft/` | how each aircraft looks from outside: one low-poly model a file, its parts in the body's axes and its colours (the form in its README.md) |
| `landmarks/` | every landmark and bridge, one file each: where it stands and its shape (the form in its README.md); their sources are in `world/data/README.md` |

All of it is ours, all rights reserved, but the fonts,
whose licences are their own:

| Files | Licence | Credit |
|---|---|---|
| `*.toml`, `aircraft/*.toml`, `landmarks/*.toml` | `reserved` | |
| `fonts/B612-Bold.ttf`, `fonts/OFL.txt` | `OFL-1.1` | "B612: Copyright 2012 The B612 Project Authors (https://github.com/polarsys/b612), under the SIL Open Font License 1.1" |
| `fonts/fusion-pixel/**` | `OFL-1.1` | "Fusion Pixel Font: Copyright (c) 2022, TakWolf (https://takwolf.com), under the SIL Open Font License 1.1" |
| `fonts/ibm-plex-sans-jp/**` | `OFL-1.1` | "IBM Plex Sans JP: Copyright © 2017 IBM Corp. with Reserved Font Name Plex, under the SIL Open Font License 1.1" |

Some landmarks' outlines and places are read by hand from OpenStreetMap and
the State's orthoimagery: `world/data/README.md` credits them.

## The palette

`palette.toml` holds the 32 colours and is where they are changed. A
pattern names a colour by its index.

`render/palette.cul` reads it for the facades, the runways, the sky and the
haze (`render/sky.cul`), and `tools/ground.cul` bakes the ground from it too,
with `render/art/ground.toml` saying which colour paints what.

## Facades

A style is one bay by one floor (4 m x 4 m), one letter a pixel, each letter a
role naming a palette colour. `render/facade.cul` makes the colours of it:

- up close the tile is the texture;
- farther, a style with an `afar` cell keeps its windows as dots a pixel
  apart, their colours gone `dots_mix` of the way to its far colour (a whole
  window colour a pixel apart blinks as the view moves); the far outlines'
  walls `far_dots_m` high and more wear these dots too;
- from afar it shrinks to the most common colour of each block (never an
  average, which would turn a far city grey): a lower wall, a footprint or a
  box in the distance wears the 1 x 1 level, the style's far colour.

The vertex colours of every set multiply in the same light, tint and
gradient, so a building keeps its colour at every distance
(`tests/render/test_city.cul`).
