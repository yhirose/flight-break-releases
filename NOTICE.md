# Notice

What each file is under, and the credits its data asks for.
`dev/licences.cul` writes this file from the README.md tables and the
bakes' ledgers.

## `MIT`

The MIT License, in `LICENSE`.

- `**/*.cul`
- `**/*.sh`
- `**/README.md`
- `.gitattributes`
- `.github/**`
- `.gitignore`
- `LICENSE`
- `NOTICE.md`
- `dev/**`
- `justfile`
- `tests/**`
- `tools/*.toml`
- `tools/bakes/*`

## `reserved`

All rights reserved: our own art, sounds and data, and the pictures we drew of the data. Copy them only to run or share the game as it is.

- `audio/data/voice/en/*.wav`
- `audio/data/voice/en/voice.toml`
- `audio/data/voice/ja/*.wav`
- `audio/data/voice/ja/voice.toml`
- `input/devices/*.toml`
- `render/art/*.toml`
- `render/art/aircraft/*.toml`
- `render/art/landmarks/*.toml`
- `sim/aircraft/*.toml`
- `tools/names/*.toml`
- `ui/i18n/*.toml`
- `world/data/airport_lights.toml`
- `world/data/places.toml`
- `world/data/rofa.toml`
- `world/data/airports.toml`
- `world/data/buildings.meta.toml`
- `world/data/far.meta.toml`
- `world/data/far_classes.bin`
- `world/data/far_heights.bin`
- `world/data/heights.bin`
- `world/data/heights.meta.toml`
- `world/data/ils.toml`
- `world/data/landcover.bin`
- `world/data/landcover.meta.toml`
- `world/data/map.png`
- `world/data/parks.bin`
- `world/data/parks.meta.toml`
- `world/data/pavement.bin`
- `world/data/pavement.meta.toml`
- `world/data/runways.toml`
- `world/data/streams.bin`
- `world/data/surfaces.bin`
- `world/data/surfaces.meta.toml`
- `world/data/terrain.bin`
- `world/data/terrain.meta.toml`
- `world/data/water.bin`
- `world/data/water.meta.toml`
- `world/data/water_strips.bin`
- `world/data/water_strips.meta.toml`

## `ODbL-1.0`

The Open Database License 1.0 (https://opendatacommons.org/licenses/odbl/1-0/): databases made from OpenStreetMap and Overture data, offered under it, with the credits below.

- `world/data/airport_osm.toml`
- `world/data/benches.bin`
- `world/data/benches.meta.toml`
- `world/data/blocks.bin`
- `world/data/blocks.meta.toml`
- `world/data/buildings.bin`
- `world/data/buildings_out.bin`
- `world/data/buildings_out.meta.toml`
- `world/data/cover.bin`
- `world/data/cover.meta.toml`
- `world/data/cut_cells.bin`
- `world/data/footings.meta.toml`
- `world/data/gazetteer.bin`
- `world/data/gazetteer.meta.toml`
- `world/data/grounds.toml`
- `world/data/keepouts.bin`
- `world/data/keepouts.meta.toml`
- `world/data/lamp_heights.bin`
- `world/data/lamp_heights.meta.toml`
- `world/data/land.bin`
- `world/data/land.meta.toml`
- `world/data/map.meta.toml`
- `world/data/obstructions.bin`
- `world/data/obstructions.meta.toml`
- `world/data/roads.bin`
- `world/data/roads.meta.toml`
- `world/data/solids.bin`
- `world/data/solids.meta.toml`
- `world/data/solids_landmarks.bin`
- `world/data/solids_landmarks.meta.toml`
- `world/data/terrain/*.bin`
- `world/data/terrain_mesh.meta.toml`
- `world/data/trees.bin`
- `world/data/trees.meta.toml`

## `OFL-1.1`

The SIL Open Font License 1.1, in `render/art/fonts/OFL.txt`.

- `render/art/fonts/B612-Bold.ttf`
- `render/art/fonts/OFL.txt`
- `render/art/fonts/fusion-pixel/**`
- `render/art/fonts/ibm-plex-sans-jp/**`

## `public-domain`

In the public domain: works of the US Government.

- `tools/faa/**`

## Credits

- The voice: Piper's en_US-mike-medium, trained on the mike dataset of Nabu Casa's voice datasets (https://github.com/OHF-Voice/voice-datasets)
- The Japanese voice: Piper's ja_JP-kokoro-medium, trained on the Kokoro Speech Dataset (https://github.com/kaiidams/Kokoro-Speech-Dataset)
- B612: Copyright 2012 The B612 Project Authors (https://github.com/polarsys/b612), under the SIL Open Font License 1.1
- Fusion Pixel Font: Copyright (c) 2022, TakWolf (https://takwolf.com), under the SIL Open Font License 1.1
- IBM Plex Sans JP: Copyright © 2017 IBM Corp. with Reserved Font Name Plex, under the SIL Open Font License 1.1
- Terrain Tiles: Mapzen. United States 3DEP (formerly NED) and global GMTED2010 and SRTM terrain data courtesy of the U.S. Geological Survey. ETOPO1 terrain data U.S. National Oceanic and Atmospheric Administration.
- Contains NYC Open Data from the NYC Office of Technology and Innovation: Building Footprints, version of the day in `buildings.meta.toml`. Converted to a local map projection, feet to metres, simplified to outer rings, joined to MapPLUTO.
- © OpenStreetMap contributors, Overture Maps Foundation. Buildings outside New York City from the Overture Maps buildings theme, available under the Open Database License (ODbL 1.0), with footprints from Microsoft's Global ML Building Footprints (licensed by Microsoft under the ODbL) and from Esri Community Maps contributors (CC BY 4.0); converted to a local map projection, simplified to outer rings, heights estimated where missing. The converted data, world/data/buildings_out.bin, is available under the ODbL.
- MapPLUTO, NYC Department of City Planning, version `26v2`
- Contains NYC Open Data from the NYC Office of Technology and Innovation: Street Centerline. Converted to a local map projection, feet to metres, road classes, simplified.
- Contains NYC Open Data from the NYC Department of Parks and Recreation: Parks Properties.
- Contains NYC Open Data from the NYC Department of Parks and Recreation: 2015 Street Tree Census - Tree Data. Living trees only, converted to a local map projection.
- © OpenStreetMap contributors. Roads outside New York City from OpenStreetMap, available under the Open Database License (ODbL 1.0); converted to a local map projection, classes, widths and sidewalks read from the tags, simplified.
- © OpenStreetMap contributors. The grass and the taxiways of the airports from OpenStreetMap, available under the Open Database License (ODbL 1.0); converted to a local map projection. The converted data, world/data/airport_osm.toml, is available under the ODbL.
- Source: U.S. Census Bureau, TIGER/Line Shapefiles 2025
- Names: U.S. Geological Survey, Geographic Names Information System. Addresses and landmarks: U.S. Census Bureau, TIGER/Line Shapefiles 2025
- Land cover: U.S. Geological Survey, National Land Cover Database 2021 (MRLC)
- OurAirports (ourairports.com)
- Federal Aviation Administration, NASR. Not for navigation.
- Airport diagrams: Federal Aviation Administration, Aeronautical Information Services. Not for navigation.
- © OpenStreetMap contributors
- Orthoimagery: New York State GIS Program Office
