# world/data

The map data of the game, converted by the tools in `tools/` from downloads
kept outside the repository (`~/Projects/.cache/flight-break/raw/`). The
same downloads and the same tool give the same file byte for byte.
`world/data.cul` reads all of it (`load(name)` and one decoder per layer);
`culebra tools/preview.cul` draws it as one picture.

| File | Tool | What |
|---|---|---|
| `terrain.bin` | `tools/terrain.cul` | heights as the source has them: 100 m grid of the area, a 30 m grid around each airport one can land at |
| `heights.bin` | `tools/heights.cul` | the heights the game uses: the same grids with the sea at 0 m, the lakes at their surface and the airports flat |
| `surfaces.bin` | `tools/surfaces.cul` | the water whose surface is flat: the sea, at 0 m, and the lakes and reservoirs 500 m long or longer (the amphibian lands on them), each with its surface |
| `terrain/<tile>.bin` | `tools/mesh.cul` | the terrain of each tile as meshes, one per distance, with the walls in them apart, drawn concrete (gzip) |
| `benches.bin` | `tools/benches.cul` | the sections of the roads across a steep slope, each a bench whose top lies level across (`world/benches.cul`): its middle line and the road's height along it, and the pads of the buildings on slopes (`world/footings.cul`): an outline and its level top's height, each in every tile its ground reaches |
| `cut_cells.bin` | `tools/mesh.cul` | the cells of the finest mesh a shore of `surfaces.bin` or a bench of `benches.bin` cuts, for the ground's height there |
| `landcover.bin` | `tools/landcover.cul` | NLCD class per 30 m cell |
| `land.bin` | `tools/land.cul` | the cells put over `landcover.bin` (`world/data.cul` `land`): the water on the land made the shore's land, a pier's deck or a marsh, and an airport's grounds its mown grass (its built-up land only in the object free areas and OpenStreetMap's grass, `airport_osm.toml`); the ground images and `cover.bin` read the land through it |
| `cover.bin` | `tools/cover.cul` | whether each 30 m cell of the land is an obstacle (the woods, built-up land, a deck), for the kind of the ground (`world/ground.cul`) |
| `grounds.toml` | `tools/land.cul` | the airports' outlines `land.bin` mows the land of (plane metres), for the tests to tell the grounds as the bake did |
| `airport_osm.toml` | `tools/land.cul` | the areas OpenStreetMap maps as grass or meadow and the taxiways' centre lines it maps, with their object free areas' half widths (ODbL), that `land.bin` mows some of an airport's built-up land by (plane metres), for the tests |
| `places.toml` | by hand | the places a flight starts in the air from at a press: the places' published coordinates, the height and heading each starts at (`world/places.cul`) |
| `rofa.toml` | by hand | the Runway Object Free Area by the runway's design code (FAA AC 150/5300-13B; `world/runways.cul` `rofa`), and the Taxiway Object Free Area of its design group |
| `far_heights.bin`, `far_classes.bin` | `tools/far.cul` | the heights and land cover of the ground beyond the area, seen only |
| `buildings.bin` | `tools/buildings.cul`, `tools/footings.cul` | footprints, heights, use, floors, year (the five boroughs); the ground each stands on, set by `tools/footings.cul` once the terrain is cut |
| `buildings_out.bin` | `tools/overture.cul`, `tools/footings.cul` | the same for the rest of the area, from Overture (ODbL) |
| `solids.bin` | `tools/solids.cul` | the buildings as the aircraft meets them (`world/solids.cul`): each footprint's box from its ground to its roof as the city draws it (a canopy's and a skybridge's too, though the city draws them off the ground, `render/art/facades.toml` `[raised]`: the aircraft does not fly under them), in pieces fitted to its outline and filed by cells of 62.5 m, for the collision with the buildings |
| `solids_landmarks.bin` | `tools/solids_landmarks.cul` | the landmarks and the bridges as the aircraft meets them (`world/landmark_solids.cul`): each landmark's shape in pieces with a floor (the air under a deck is open), for the collision with them, beside `solids.bin` |
| `blocks.bin` | `tools/blocks.cul` | each building's block (the ground the roads and the water leave) and each block's way, for the boxes afar (`render/city.cul`) |
| `obstructions.bin` | `tools/obstructions.cul` | the buildings tall enough to carry a red obstruction light at night (`render/obstruction.cul`), so the start reads a few thousand, not every footprint |
| `boxes/<tile>.bin`, `boxes/index.json` | `tools/boxes.cul` | each tile's boxes afar at every tier of boxes, summed up from its buildings ahead, with a roof's colour for each light a flight can have (`render/boxes.cul`): the buildings' thread draws them without reading the buildings again, so a start covers the city in seconds (not in git: a bake git does not keep, taken from the store of bakes or made when they are not of the checkout as it is, `just boxes`) |
| `keepouts.bin` | `tools/keepouts.cul` | what the ground images keep off, as rings: the bridges built as landmarks (no road is painted under a deck) and each airport's flat ground (the towns keep off it), baked apart so that the ground follows the rings and not the landmarks' and the airports' code (`tools/lib/keepouts.cul`) |
| `roads.bin` | `tools/roads.cul` | road polylines |
| `lamp_heights.bin` | `tools/lamp_heights.cul` | the ground under each street lamp and each car of `roads.bin` (`render/street_lamps.cul`), so the lamps' thread holds no terrain |
| `water.bin`, `streams.bin` | `tools/water.cul` | water polygons and stream lines; the islands TIGER has no hole for (the land `landcover.bin` has round a point GNIS names an island) are holes in their water |
| `water_strips.bin` | `tools/water_strips.cul` | the edges of `water.bin`'s polygons filed by strips of each tile, for whether a point is in the water (`world/ground.cul`) |
| `parks.bin` | `tools/parks.cul` | park polygons (the five boroughs) |
| `trees.bin` | `tools/trees.cul` | the street trees: place and trunk (the five boroughs) |
| `runways.toml` | `tools/runways.cul` | runway ends of the seven airports one can land at |
| `airports.toml` | `tools/runways.cul` | the seven airports' own NASR fields: the colours of each one's rotating beacon (`world/airport_lights.cul` lights it at night, where `airport_lights.toml` puts it) |
| `ils.toml` | `tools/ils.cul` | the ILS of those ends that have one: each localizer and its glide slope as NASR gives them (`world/ils.cul` reads it) |
| `pavement.bin` | `tools/pavement.cul` | taxiways and aprons of the airports built (JFK, LGA, EWR, TEB) |
| `ground/<tile>.png` | `tools/ground.cul` | the ground of each tile as an image (made from the layers above; not in git) |
| `ground_near/<tile>.png` | `tools/ground.cul` | the same without the roads and the street trees, for a tile near the eye, which draws those from the next (not in git) |
| `ground_roads/<tile>s.png`, `<tile>o.png`, `<tile>t.png`, `<tile>c.png` | `tools/ground.cul` | the distance to the edges of a tile's sidewalks, of its streams, of its street trees' crowns, and of its carriageways, in the alpha (render/road_field.cul; not in git) |
| `ground_far/<f>_<I>_<J>.png`, `ground_far.png` | `tools/ground_far.cul` | the ground seen from afar, each tile's image shrunk, at four levels (not in git) |
| `ground_beyond/<n>.png` | `tools/ground_far.cul` | the ground beyond the area, node by node (not in git) |
| `gazetteer.bin` | `tools/gazetteer.cul` | the names and addresses the start's map finds: the game's landmarks and airports, GNIS's names, TIGER's landmarks and address ranges |
| `map.png` | `tools/map.cul` | the map of the whole area: the water and its shore, the roads, the airports and the landmarks, as `render/art/map.toml` draws them |
| `*.meta.toml` | each tool | source, version where the source has one (in a key ending in `version`, `release`, `cycle` or `year`; never the day of the download, which differs between machines), counts of the file it sits beside |

```bash
tools/data.sh              # every tool with a ledger, each after what it reads
tools/data.sh --verify     # twice, and fail if any file differs
just bake <tool> [args]    # one tool (tools/<tool>.cul)
just stale                 # the bakes not made of the code and inputs as they are
just update                # bake the stale ones again, in order
```

Every tool runs through `tools/bake.cul`, which runs it
under culebra's `--record-io` and keeps what that run
read and wrote in `tools/bakes/<tool>.toml` (not here: `world/data/` is
handed out as the game's ny package): the part of each module the tool reaches
(`tests/lib/reach.cul`), each file of the checkout it read by git's hash (one
it found listing a folder and did not read, such as the folder's README.md,
by being a file),
the downloads it read the same (checked with `--deep` only), and
the files it wrote, and the machine it ran on. A file it wrote is its output,
whatever it also read of it. The same code and inputs give the same bytes on
any machine (`docs/development.md`). `just stale`
names each bake whose code, inputs or outputs moved, and each asset whose notes no
ledger has as an output;
`tests/dev/test_bakes.cul` fails on either, `just update` bakes the stale
ones again, and `just bake <tool>` gives an asset its first ledger
(`docs/development.md`). Nothing lists the tools or what each follows: a
tool baked through `tools/bake.cul` has a ledger, and its record says what
it read.

Add `--refresh` to download again (but for the FAA's airport diagrams,
kept in git in `tools/faa/`). The downloads are `GET`s only. The area
and its tiles are `world/area.cul`. Counts (footprints, vertices, polygons)
are in the `*.meta.toml` files.

Some sources keep only their latest version: NYC Open Data (parks, building
footprints, street centerlines), MapPLUTO and OurAirports' runways.csv
(updated daily, with no version). Their files here are a copy of the
version they were made from, and no machine can download that version
again once the source updates it. A machine without those downloads cached
(a new one, or a cache made under another query) gets the latest, so its
assets can differ from the ones in git. `tools/data.sh` ends by listing the
notes whose version moved from the commit; OurAirports has no version to
list, and a change of it shows in the diff of `runways.toml` itself. Take
the new version in on purpose (look at the assets' diff and the views it
changes), or restore those files with `git checkout`. OpenStreetMap's
extracts (the roads outside the City, the airports' grass) are Geofabrik's
of one day, `VERSION` in `tools/lib/osm.cul`: Geofabrik keeps each month's
first for some months, so every machine fetches the same bytes. Moving it
to a later month's first takes new data in, as above. The sources with a
fixed version (NLCD,
TIGER/Line, an Overture release, the terrain tiles) give the same bytes on
every machine, as do the FAA's NASR editions (nfdc.faa.gov keeps them for
years); the FAA's airport diagrams, whose editions leave its server within
two months, are kept in git (`tools/faa/`, `tools/pavement.toml`).

## Size, and whether it is in git

About 351 M in git: `terrain/` 76 M, `buildings_out.bin` 71 M,
`buildings.bin` 45 M, `solids.bin` 38 M, `cut_cells.bin` 34 M,
`gazetteer.bin` 15 M, `landcover.bin` 14 M, `roads.bin` 10 M, `blocks.bin`
7 M, `lamp_heights.bin` 7 M, `terrain.bin` and `heights.bin` 6 M each, `water_strips.bin` 5 M,
`trees.bin` 3 M, `cover.bin` 2 M, the rest about 1 M or under.

The assets are committed, but for the ground images. Making them from nothing
is a download of about a gigabyte (the buildings alone are 50 pages of
GeoJSON) and half an hour, so the machine that has the cache makes them and
the others pull. gzip would save about a fifth of the buildings (the vertices
are noise), so the files stay raw. Each commit that changes `buildings.bin`
adds about 40 M to the history: change the data or the format rarely, and in
one commit.

The ground images (`ground/` about 143 M, `ground_near/` about as much,
`ground_roads/` a few hundred M, `ground_far/` 145 M, `ground_far.png` 2 M,
`ground_beyond/` 3 M) are not in git: they follow from the layers above byte for byte, every change of their
colours would add about 290 M to the history, and a bake of them all takes
about seven minutes on every core (three when the tiles' bases are kept). A checkout has none until it makes them:

```bash
just ground     # every tile, the far images, and their checks
```

They are bakes git does not keep (`tools/bake.cul`, `tools/ground.cul` and
`tools/ground_far.cul`): their ledgers are the checkout's
(`tools/bakes/here/`), and a store all the worktrees share
(`~/Projects/.cache/flight-break/store/`) keeps each set with its ledger, so a
checkout whose code and inputs some other has baked copies the images in
seconds; only a new one bakes, under `dev/heavy.sh`. `just ground --fresh`
bakes whatever the store holds and fails when the store holds other bytes
for the same ledger. The boxes afar (`boxes/`) are kept the same way.

The game, `dev/look.cul` and a build need them; the tests do not (their
checks are `tools/ground_check.cul`, which each bake of them runs). The `just`
recipes that draw the ground take the set of the checkout as it is from the
store first (`tools/bake.cul --fetch ground ground_far`).

## Coordinates

The local plane of `world/geo.cul`: x east, y grid north, metres, origin near
JFK. The area (`world/area.cul`) is the 2 km tiles that a polygon (New York
up the Hudson to Poughkeepsie and the Shawangunk Ridge) or a disc of 15 km
round a runway's touchdown point covers, on the grid of the box round them:
`area.NX` x `area.NY` cells from (`area.X0`, `area.Y0`). Cell
`k = j * NX + i` (south row first) has its south-west corner at
`(X0 + 2000 i, Y0 + 2000 j)`; a cell outside the area is no tile
(`area.TILES` lists the tiles). Now 2315 tiles of 42 x 77 cells from
(-66000, -17000); `tests/world/test_area.cul` pins those counts.

## Formats

All little-endian. `dm` is a tenth of a metre.

**Grids** (`terrain.bin`, `landcover.bin`, `cover.bin`): row `j` is `y = y0 + step * j`,
south first; column `i` is `x = x0 + step * i`.

- `terrain.bin`: `u32 grids`, then per grid `u32 nx, u32 ny, f32 x0, f32 y0,
  f32 step`, `nx * ny` `f32` heights in metres above mean sea level. The first
  grid is the 100 m grid of the whole area, then 201 x 201 grids of 30 m around
  each airport one can land at (6 km squares; `terrain.meta.toml` has their corners). The sea is what the source says
  (0 to 2 m, with some channel depths), a lake its surface; the water polygons
  decide what is water.
- `heights.bin`: the layout of `terrain.bin`, and the file every reader uses:
  `terrain.bin` is the source's raw heights and only `tools/heights.cul` (and
  the preview's shading) reads it. A node in a body of `surfaces.bin` (the
  sea, a lake) is its surface. A node of other water (a river above the tide,
  a pond) is the lowest source height of its polygon within 300 m (a shore
  node samples the land beside it); land is never below 0 m; a node off the
  water of `surfaces.bin` within 200 m of its shore climbs from it no steeper
  than `world/surfaces.cul` `BANK_SLOPE` (`nodes_banked` were lowered or raised to
  it); a node off the water of `surfaces.bin` within
  `flat_margin_m` of what an airport draws flat on the terrain (each of its
  runways' grids, the runway and the ground cut round it, and each taxiway
  and apron; the margin is a cell of the finest mesh and grid across, so no
  mesh cell under them rises over them), a ditch in it too, is that
  airport's field elevation (the mean of its runway ends'), easing into the
  land round it over `flat_ramp_m` more (`world/airports.cul` `flat_at`).
  The airports built (`world/runways.cul` `BUILT`) are flat at the mean of
  their ends' elevations (SWF's ends are 53 ft apart). `world/terrain.cul` reads it (`height(x, y)`, the 30 m grid
  blended in over 300 m inside its edge).
- `landcover.bin`: `u32 nx, u32 ny, f32 x0, f32 y0, f32 step`, then `nx * ny`
  `u8` NLCD classes at 30 m: 11 water, 21 to 24 developed (open space, low,
  medium, high intensity), 31 barren, 41 deciduous, 42 evergreen, 43 mixed
  forest, 52 shrub, 71 grass, 81 pasture, 82 crops, 90 woody wetland, 95
  herbaceous wetland, and 0 where NLCD has no data (out at sea, beyond its
  extent; `tools/ground_check.cul` checks that every such cell is under the
  water polygons). A cell takes the class of the source cell its centre is in.
- `cover.bin`: the header of `landcover.bin` (its grid), then `ceil(nx * ny
  / 64)` `i64` words: cell `k = j * nx + i` is an obstacle when bit `k % 64`
  of word `k / 64` is set (the bits past the last cell are clear);
  `world/ground.cul` reads the bits from the bytes as they are. Which
  classes are obstacles is `tools/cover.toml` (the woods, the wetland woods,
  scrub, marsh and developed land but its open space, and the decks), read
  of the land, `landcover.bin` with `land.bin` over it; `0` and `11` are
  not, as the water polygons say what is there. NLCD calls the grass
  between the runways developed, so on an airport's grounds `land.bin`
  makes some of it mown grass (`tools/land.toml` [rofa] and [airports]),
  which is open: a cell whose centre is in a runway's Runway Object Free
  Area (FAA AC 150/5300-13B, `rofa.toml`; at every airport) where it is
  developed land, and one inside an airport's outline (TIGER's area
  landmarks of class K2457, Airport or Airfield, that hold a runway of
  `runways.toml`: `grounds.toml`; 4N1 and N89 have none) where it is open
  or low intensity developed land (21, 22), grass, pasture, crops or
  barren, and
  where it is medium or high intensity (23, 24) only inside an area
  OpenStreetMap maps as grass or meadow, or inside the Taxiway Object Free
  Area round a taxiway's centre line it maps (`rofa.toml` taxiway_ofa_ft;
  both in `airport_osm.toml`): the rest is the terminals' forecourts, the
  car parks and the cargo yards. The land's
  cells mown are counted in `land.meta.toml`. `world/ground.cul` reads it for
  the kind of the ground: a runway or a piece of `pavement.bin` is
  pavement, a water polygon of `water.bin` water, and then an obstacle cell
  an obstacle, any other open land.
- `water_strips.bin` (`tools/water_strips.cul` has the layout): each tile's
  edges of `water.bin`, a word an edge (its ends in dm from the tile's
  corner), filed by the strips of 20 m they cross, each polygon's run of
  them together, so the even-odd rule tests a strip's few edges, each
  polygon's own (some overlap). Read whole by `world/ground.cul`.

- `lamp_heights.bin` (a tile container): each tile's records an `f32`, the
  ground in metres under each of its lamps, then under each of its cars,
  in the order `render/street_lamps.cul`'s `placed` gives them of its
  pieces of `roads.bin` (every share's), as `world/terrain.cul` has it. The
  lamps' thread reads a tile's as it is asked for, and finds the counts its
  roads give or stops.

**Tile containers** (`buildings.bin`, `roads.bin`, `water.bin`, `streams.bin`,
`parks.bin`, `trees.bin`, `benches.bin`, `cut_cells.bin`, `lamp_heights.bin`): `u32 cell count` (`area.NX * area.NY`, a slot per cell of the grid, empty for a cell outside the area), then per cell `u32 offset, u32 count`
(offset in bytes from the first record), then the records. The records of the
cells that have any follow one another with nothing between or after them, and
no two such cells begin at the same byte (`tools/lib/tiled.cul`'s `pack`), so a
cell's records can be read alone, from its offset to the next cell's
(`world/data.cul`'s `Tiled`: the buildings' files). Coordinates inside a
record are `i16` dm from the tile's south-west corner. Features that cross
tiles are cut at the tile's edge (roads and streams a little beyond it, so a
wide line does not end short), so a tile holds everything drawn in it.
Buildings are not cut: a building belongs to the tile its vertex average is in.

- `buildings.bin` record: `u32 bin` (the City's building id), `u16
  feature_code`, `u16 year` built (0 unknown), `i16 ground` (dm above sea
  level: the highest the game's terrain comes under its outline,
  `world/footings.cul`, which `tools/footings.cul` writes over the 0 the
  buildings' tools leave), `u16 height` (dm, roof above ground, 0 unknown), `u8 landuse` (MapPLUTO
  LandUse 1 to 11, 0 unknown), `u8 floors` (0 unknown), `u8 u8` the two
  characters of the building class (0 none), `u16 n`, `n` x (`i16 x`, `i16 y`):
  the outer ring, counter-clockwise, the closing point dropped. No point is
  farther than 3,276 m east or north of its tile's middle, or west or south
  of it: the buildings' meshes hold their vertices about that middle in an
  `i16` of 10 cm (`render/city.cul`), and a vertex past it ends the making
  of its tile with an error. The format alone lets a point lie 4,277 m west
  or south of the middle; the farthest of today's 2,763,871 buildings is
  1,295 m from it.
- `blocks.bin` record, one per tile that has buildings: `u16 n` (the tile's
  buildings, `buildings.bin`'s then `buildings_out.bin`'s, as
  `world/data.cul`'s BuildingReader reads them; checked against them as it is
  read), `u16 m` (its blocks), `n` x `u16 block` (each building's, in that
  order), `m` x `u16 way` (the way each block's buildings' edges run, a
  quarter turn in 65536 steps: their angles mod 90 degrees, each edge weighted
  by its length), `m` x `i16 u0, u1, v0, v1` (each block's span: the bounds of
  its buildings' corners along its way, u = x cos + y sin, and across it,
  v = y cos - x sin, x and y from the tile's south-west corner, whole metres
  round them; render/city.cul cuts a block into pieces by it as it reads the
  buildings). A block is a 4-connected piece of the ground images' pixels
  that no road but a tunnel (each in a band of its width, at least half a
  pixel's diagonal to a side) and no water covers; a building is in the block
  under its vertex average, or the nearest within 64 pixels when that lies on
  a road or the water, or in a block of its own when none does. The blocks are
  numbered as their first building comes. Made of `roads.bin`, `water.bin` and
  the two buildings' files, so it is made after them.
- `roads.bin` record: `u8 class` (the road's rank: 1 highway, 2 major road,
  3 street, 4 ramp, 5 track), `u8 flags` (2 on a bridge, 4 in a tunnel,
  bits 3-4 the surface: 0 paved, 1 dirt, 2 gravel, 3 grass, a track's alone;
  32 one way, 64 against the line's direction: `world/data.cul` `ROAD_*`),
  `u8 lanes` (the lanes with markings, 0 none), `u8 place` (the land cover
  its sidewalks are made for, the NLCD class 22, 23 or 24 of most of the
  developed land it runs on, 22 on none: `render/art/ground.toml`
  `[roads.sidewalk]`; 0 for a road with no sidewalk), `u16 width` (dm, the carriageway), `f32 along` (m, how far along the whole
  road the piece begins), `f32 length` (m, the whole road's), `u16 n`, `n` x
  (`i16 x`, `i16 y`). Simplified to 0.5 m, then cut, so every tile's piece
  of a road has the same shape and measures along it the same way (the
  ground's houses lie on lots along the whole road). Outside the five
  boroughs the class, width, flags, surface, direction and marked lanes are
  OpenStreetMap's tags read by `tools/roads.toml`; in them, the City's class,
  width, traffic direction (`trafdir`) and travel lanes, and a sidewalk on
  its streets (none on its highways and ramps). A bridge or a tunnel of the City carries the road
  it joins (`world/structures.cul`): that road's class, the City's width
  or else that road's, no sidewalk, its own direction and lanes; one that
  joins no road is left out.
- `streams.bin` record: `u16 mtfcc` (Census feature class: 3010 stream or river,
  3020 canal or ditch, ...), `u16 n`, `n` x (`i16 x`, `i16 y`).
- `water.bin` and `parks.bin` record, one polygon per tile it touches: `u16
  kind`, `u16 rings`, then per ring `u16 n`, `n` x (`i16 x`, `i16 y`). Fill a
  record's rings even-odd. For water `kind` is the Census MTFCC number (2030 lake
  or pond, 2040 reservoir, 2051 bay or sound, 2053 ocean, 3010 river, 3020 canal,
  2025 marsh, ...); for parks it is the index + 1 of the property's category in
  `parks.meta.toml`. TIGER cuts its water at the county lines, and the ocean
  (2053) is what of a tile no county covers; the water keeps its vertices on
  the county lines and its pieces however small, so the pieces and the ocean
  meet along the lines with no seam (`tools/water.cul` checks it).

- `surfaces.bin` record, one per piece of a body in a tile: `f32 level` (its
  surface, m above mean sea level), `u16 body` (0 the sea, then the lakes;
  its pieces in every tile share it), `u16 rings`, then the rings as
  `water.bin`'s. The pieces are `water.bin`'s. Two are neighbours when they
  share an edge along a tile's border or a vertex elsewhere (a county line).
  A piece's floor is the lowest of `terrain.bin` at the nodes inside it and
  every `lattice_m`. The sea is the pieces of `sea_kinds` (bays, sounds, the
  ocean) and those whose floor is `sea_max_m` or under, and from them every
  neighbour whose floor is `flood_m` or under, on (the tide's coves and
  creek mouths, which the source blends with their banks); `sea_pieces` of
  them. The lakes are the other pieces of `kinds` (2030 and 2040): pieces
  across a tile's cut are one lake, pieces that touch are one lake when
  their own surfaces are `join_m` or less apart, and a lake is kept when it
  is `min_length_m` long or longer. Its surface is the median of
  `terrain.bin`'s nodes inside it `clear_m` or more from its shore, or for a
  lake with fewer than `min_nodes` of them (`narrow_lakes`) the lowest of the
  source inside it every `lattice_m`. A lake the source has at two surfaces
  (TIGER draws some polygons on through a dam) is parted at a dam (`dams` of
  them): the shortest chord of `max_dam_m` or less between two shore
  vertices `dam_step_m` apart that parts it into two sides of `dam_nodes`
  clear nodes whose medians are `dam_m` or more apart; each side is a lake.
  A narrow lake (no clear node) `creek_length_m` or longer, no wider than
  `creek_width_m`, whose lowest source height in each 100 m along it falls
  `creek_slope` m a km or more is a creek TIGER draws as a lake: it is not in
  the table (`creeks` of them) and comes down its valley as a river does.
  Pieces of one body in a tile that meet along an edge with their insides on
  opposite sides (a county line across water; `world/polygon.cul` `seams`)
  have no shore there.
- `benches.bin` record, one per section of a road across a steep slope and
  one per pad of a building on a slope (`tools/benches.cul`), whole in every
  tile whose ground its bench can reach (a piece of it within its top's half
  width and `world/benches.cul` `REACH_M` of the tile, `reaches`): `u16
  half` (dm, the half width of its top: the road's and its sidewalks'; a
  pad's 0), `u16 n`, `u16 flags` (1: a pad, its points its lot's
  ring round the building, `world/footings.cul` `box`, closed, its top the
  ring's inside), `n` x (`i32 x`, `i32 y`,
  dm from the tile's south-west corner), `n` `f32` heights (m, the road's at
  each point, a pad's top at all). The points are on whole decimetres of the plane, so every
  tile that holds a section has the same ones, draws the same lines round
  it and gives the ground there the same height. `benches.meta.toml` has the
  thresholds the sections were picked by and their count and length.
- `cut_cells.bin` record, one per cell of a tile's finest terrain mesh that a
  shore of `surfaces.bin` or a bench of `benches.bin` cuts, and every cell
  whose ground the grids give otherwise than it is drawn (inside an
  airport's 30 m grid, a cell all water, and a cell on its flat ground that
  the 30 m grid blends with the water beside it): `u16 cell` (`j * 20 + i`
  from the tile's south-west corner), `u16 n` points, `u16 t` triangles,
  `2 n` `f32` (x, y, metres from the tile's south-west corner), `n` `f32`
  heights, `3 t` `u16` indices, counter-clockwise: the cell exactly as the
  mesh draws it. `world/terrain.cul` reads the ground there from it, a tile
  at a time (`world/cut.cul` `CutCells`); `terrain_mesh.meta.toml` has
  `cut_rise` and `cut_wall_m`, what its triangles rise for `Terrain.rise`.

**Pavement** (`pavement.bin`): `u32 airports`, then per airport its name in
4 bytes (ASCII, NUL padded), `u32 pieces`, and per piece `u32 n`, `n` x (`f32 x,
f32 y`): metres in the plane, absolute, counter-clockwise, simple, the closing
point dropped; then `u32 t`, `3 t` `u16` indices into the piece's corners: its
`n - 2` triangles, counter-clockwise. A piece is one grey fill of the FAA
diagram (or a loop of one, where it passed a corner twice): pieces meet along
shared seams with every corner of a seam in both (no corner lies inside a
side), and a piece that reaches a runway goes `overlap_m` under its
pavement.

**Terrain meshes** (`terrain/<tile>.bin`, the tile index as four digits, gzip):
`u32 mesh count` (3), per mesh `u32 stride, u32 vertices, u32 indices`, then per
mesh the `f32` positions (x, y, z), `f32` normals, `f32` uvs and `u16` indices,
packed as Scene's `Mesh.load` takes them (`world/data.cul` `terrain_mesh` gives
each as a string). The heights are `world/terrain.cul`'s, so the mesh is the
ground the wheels touch. Stride 1 is every node of the 100 m grid, 2 every other
(200 m), 4 every fourth (400 m); `terrain_mesh.meta.toml` has the strides and the
skirt's depth (deeper than the largest step between a fine border and a
coarse one). The coarse meshes sample the flat airports at every 2nd or 4th
node and round them off: use stride 1 wherever the camera can see a runway.
A mesh is two triangles a cell and a skirt, a wall hanging down
from the tile's border, so a coarse tile
beside a finer one shows ground in the gap, not sky. A cell a lake's shore
or a bench (`benches.bin`) crosses is cut along it instead (`world/cut.cul`
`cut_tile`): the lake's side flat at its surface to the shore, the land's
side climbing from the shore to the nodes, or, on an airport's flat ground,
at the field to the shore, a wall over the water (a pier's or a sea wall's
edge); a road's top level across, its banks going to the ground, a
retaining wall where they cannot within reach. Only the finest mesh is cut
along the benches; the coarse ones' nodes on a bench's ground are at its
height. The cut cells' points beyond the nodes come after the grid's
vertices, and the skirt hangs from every point of the border. Vertices are in Scene's
axes (x east, y up, z south) relative to the tile's centre at height 0: put the
node at the centre's place and nothing is far from its origin. The uvs lay the
tile's ground image over it, north up; the normals are smooth from the grid,
so tiles agree on their border, up on a lake and its shore, and a bench's
points' are its triangles'.

**Street trees** (`trees.bin`, a tile container): one record a living tree of
the 2015 Street Tree Census in every tile within its reach (`reach` of
`trees.meta.toml`, metres from the tile's edge: as far as its shadow can
fall, `render/standing_trees.cul`'s `REACH`): `u8 dbh` (the trunk's
diameter at breast height, inches, 0 unknown), `i16 x`, `i16 y`.

**Obstruction lights** (`obstructions.bin`): the buildings of both
buildings' files that carry a red obstruction light at night,
`render/obstruction.cul`'s `record` (their height, from their floors when the
data has none, `min_m` of `render/art/light_places.toml`'s `[obstruction]` or
more: `obstructions.meta.toml` says which `min_m`, and the game refuses a
file made for another), in the order the tiles and then the files hold
them: `u32 n`, `n` x `u32 bin`, then `n` x (`f32 x`, `f32 y`, the average of
the outline's corners in plane metres; `f32 ground`, m above sea level;
`f32 height`, m). The game lights them all but those a landmark stands in
place of, over the roof the city draws.

**The buildings as the aircraft meets them** (`solids.bin`, little-endian):
every footprint of both buildings' files as the box round it along the way
its edges run (`world/polygon.cul`'s `edge_sums`), from its ground to its
roof as the city draws it (`render/facade.cul`'s whole floors, or its height
where that is higher), cut into pieces no longer than a cell either way,
and those the outline leaves much of uncovered halved again until they fit
it (`world/solids.cul`'s `pieces`: a curved terminal claims its own ground,
not the apron round it).
The cells are `PER_TILE` x `PER_TILE` to a tile of `world/area.cul`'s grid
(62.5 m), and a piece is filed in the cell its middle is in, a cell's pieces
highest roof first:

- `u32 tiles` (the grid's, `NX * NY`), `u32 per_tile`;
- `tiles` x `i32`: each tile's slot, -1 for a tile with no pieces;
- `u32 slots`, `slots` x `u32`: each slot's first piece;
- `slots` x (`per_tile`^2 + 1) x `u16`: where each cell's pieces start, from
  the slot's first (cell (i, j) of the tile at `j * per_tile + i`, the south
  row first), and where the last ends;
- `u32 levels`, then for each level L from 1: (`GX` >> L) x (`GY` >> L) `u16`,
  the highest roof (dm, 0 where none) of the pieces filed in each block of
  2^L x 2^L cells of the whole grid (`GX`, `GY` the cells across and up it),
  the south row first;
- `u32 pieces`, then 7 bytes a piece: `u16 roof` (dm above sea level), `u8 x`,
  `u8 y` (its middle, in 256 steps of the cell from its south-west corner, at
  the middle of the step), `u8` the half lengths along the way and across it
  (eighths of a metre, over the error of the middle's step), `u8 way` (in 256
  steps of a quarter turn from east);
- 16 pieces' bytes of zero, so a read of 16 pieces from the last stays in the
  file.

The game holds the tiles' slots and the blocks' roofs and reads a tile's
cells' starts and its pieces when a question first comes to it
(`world/solids.cul`): a slot's pieces follow one another from its first, as
many as its last start says.

`solids.meta.toml` says what buildings it was made of (`made_of`, which the
game checks) and the floor's height (`tile_m`, which the tests check).

**The landmarks and the bridges as the aircraft meets them**
(`solids_landmarks.bin`, little-endian): every landmark of
`render/art/landmarks/` placed as the scenery places it, its shape
(`render/landmark.cul`'s `Landmark.solids`) cut into pieces fitted as a
building's are, each from a floor to a roof (`world/landmark_solids.cul`: a
loft in bands over which it moves no more than a metre, a ramp along its
path, a lattice of members, a truss's panel or a steel tower, as the hull of
what of it each metre of height holds; a lone strut, a cable or a spire, is
not met). `u32 pieces`, then 10 x `u16` a piece: its cell (`i`, `j` of the
whole grid), `floor` and `roof` (dm above sea level), the middle, half
lengths and way as a building's piece has them, and its flags (1: a
bridge's, 2: one the lee counts: of a bridge only what stands on its own
ground, its towers' legs and its piers). The game holds them all (`world/solids.cul`).
What it was made of (the landmarks' files, the code, the buildings and the
terrain's notes) is in its bake's ledger (`tools/bakes/solids_landmarks.toml`,
below).

**Ground images** (`ground/<tile>.png`, the tile index as four digits): 512 x 512
pixels for the 2 km of the tile (3.9 m a pixel), north up (row 0 is the tile's
north edge), indexed PNGs (`tools/lib/png.cul`) of a few dozen colours, every
one a colour of `render/art/ground.toml` (palette colours of
`render/art/palette.toml` and shades of two). Under it all is the land cover,
each class painted in a material: a base colour shaded in a few steps by
noise of a hundred metres or two, clumps (of trees, of paving, of bare
ground) where finer noise is under a share, and single pixels of grain. The
noise is fixed to the plane, so tiles meet without a seam, and the 30 m
cells are looked up where noise moves them, so their edges wander. Then rows
of roofs along the streets where no footprint stands (of either file) (not near a
footprint, an airport, a stream or the water), the parks with a scatter of
tree clumps, the water polygons, the sidewalk bands, the streams and the
street trees (a crown each, its size from the trunk) where
there is no water, then the carriageways over all of them (tunnels not
drawn), in the
order of `render/road_field.cul`'s `PAINTED`: the roads with no sidewalk,
those with one, the roads on bridges. A pixel is water
when its centre is inside a water polygon: the shore never comes from the
terrain's 0 to 2 m, and `tools/ground_check.cul` checks it against the
polygons. The NYC bridges are there, but not under a bridge built as a
landmark (`render/landmarks.cul`), whose deck is its road: a bridge road is
left out where its centre line comes within half its width of the landmark's
plan. Outside the City the bridges are OpenStreetMap's ways tagged a
bridge. A road with no sidewalk (`roads.bin`'s place 0) is drawn with no
sidewalk band; a road on a bridge without a band. Every carriageway is in
its role's colour (`render/ground_art.cul`'s `road_role`).

**The ground afar** (`ground_far/`, `ground_far.png`): every tile's ground
image shrunk by the mean of each block, at four levels: 128, 64, 32 and 16
pixels a tile (15.6, 31, 62 and 125 m a pixel), laid where the tiles lie on
the grid, north up (`world/area.cul` `far_place`). Levels 1 to 3 are cut into
nodes of 256 x 256 pixels, `ground_far/<f>_<I>_<J>.png` for the node in
column `I` and row `J` (south first): 2, 4 and 8 tiles a side, only the nodes
that hold a tile (now 600, 162 and 49). Level 4 is one image of the whole
grid, `ground_far.png` (`16 NX` x `16 NY`, now 672 x 1232;
`tests/world/test_area.cul` keeps it under the 8192 a side every GPU takes).
A cell of a node that is no tile is the mean colour of the tiles round it (of
all the tiles, if none touches it; past the grid's edge, that of the edge's
cell), so an image's smaller levels do not darken the area's edge. The mean
of a block is what the GPU's mip levels of the tile's own image make of it,
so a tile that changes from its own image to a level, or from one level to
the next, keeps its colours.

**The map** (`map.png`, in git: about 60 K, made in seconds): one indexed
PNG of the whole grid and a ring of one cell round it, `MAP_PX` (16)
pixels a tile (125 m a pixel), north up, tile `k`'s top-left corner at
`corner(k)` and plane point (x, y) at `texel(x, y)` of `render/map_view.cul`. A
cell that is no tile, the ring's too, is beyond the area, so a cut past the
grid's edge reads that. Each pixel's index is its kind, the palette entry
the kind's colour of `render/art/map.toml` (two kinds may share one): the land, the water and its shore (of `water.bin`, counted at
4 x 4 points in the pixel: all water is water, some is the shore), the
airports' pavement (`pavement.bin`, a quarter of the pixel or more), the
roads of `roads.bin` by class and the bridges built as landmarks (a pixel
whose centre is within half a line's width of it, half a pixel at least),
the runways (`runways.toml`) and a dot where each landmark stands.
`map.meta.toml` counts the pixels of each kind. The flight's screen cuts it
round the aircraft (`render/map.cul`, `render/map_view.cul`).

**Beyond the area** (`world/far.cul`): square nodes of 16 km on the tiles'
lattice, every one that comes within 87 km of the area (the
sides of the view at the far plane) and holds ground that is
none of its tiles' (`far.meta.toml` has their count).

- `far_heights.bin`: `u32 n`, `n` x (`f32 x0, f32 y0`) (each node's south-west
  corner), then per node 43 x 43 `i16` dm above sea level, south row first:
  every 400 m, one more all round the node for the slopes at its border. A
  place on a tile (its edges too) has the height of `heights.bin`, so the two
  meet; elsewhere the source's (z10), 0 below the sea and where NLCD has no
  data.
- `far_classes.bin` (gzip): per node 128 x 128 `u8` NLCD classes, row 0 north,
  the class at each 125 m pixel's centre.
- `ground_beyond/<n>.png` (indexed, not in git): node `n`'s image, each pixel
  in one of the colours its class shows in the ground afar of the area
  (level 4's pixels over the area's cells of that class on its side of the
  water, cut to 12 by median cut), drawn by a hash of its place as often as
  those pixels have it, so it has their mottle and mean and looks the same
  on both sides of the area's edge.
- `gazetteer.bin`: the layout is in `world/gazetteer.cul`'s head, which
  reads it; every table is a column of one type, so a table is one unpack.
  Names are the game's landmarks and airports, GNIS's names (New York, New
  Jersey, Connecticut) and TIGER's area and point landmarks, the first of
  two alike (the same name and kind within 2 km) kept, in that order. A
  name's label in another language is its English label's in that
  language's table, `tools/names/<code>.toml` (its head says where its
  labels come from), and `gazetteer.meta.toml` counts the names with one.
  An address is a TIGER address range (`ADDRFEAT`) of a block, a street in
  one ZIP code and county.

## Licences

What a tool bakes is under the licence of the downloads it is made of, near
or far: a database made of any download under the ODbL is
under the ODbL too, while an image drawn of it (a `.png`) is a work produced
from it, ours, all rights reserved, as is anything made of no such download.
Which licence each download is under is the table of the next section;
`dev/licences.cul` works out each file's from the bakes' ledgers and lists
them in `NOTICE.md`. The files written by hand:

| Files | Licence |
|---|---|
| `places.toml`, `rofa.toml`, `airport_lights.toml` | `reserved` |

## Sources, licences and the credit to carry

All of it may be processed and redistributed. The credits go in the game's
credits screen. "NYC" is a City trademark: it is not used as a name or brand.

| Data | Licence | Credit | Downloads |
|---|---|---|---|
| Terrain: AWS Terrain Tiles (terrarium), z10, z12 and z13 | `public-domain`: Public domain (USGS 3DEP, GMTED2010, SRTM), NOAA ETOPO1 for bathymetry | "Terrain Tiles: Mapzen. United States 3DEP (formerly NED) and global GMTED2010 and SRTM terrain data courtesy of the U.S. Geological Survey. ETOPO1 terrain data U.S. National Oceanic and Atmospheric Administration." | `raw/terrarium` |
| Buildings: NYC Building Footprints (`5zhs-2jue`) | `open`: No restriction on use (NYC Admin Code §23-502(d)); the City may ask the reuser to name the source and version and describe the modifications | "Contains NYC Open Data from the NYC Office of Technology and Innovation: Building Footprints, version of the day in `buildings.meta.toml`. Converted to a local map projection, feet to metres, simplified to outer rings, joined to MapPLUTO." | `raw/nyc/5zhs-2jue` |
| Buildings outside the five boroughs (`buildings_out.bin`): Overture Maps Foundation, buildings theme (OpenStreetMap, Microsoft's ML building footprints, Esri Community Maps; the release in `buildings_out.meta.toml`) | `ODbL-1.0`: ODbL 1.0: the converted file is a derived database, offered under the ODbL as well, with the credit wherever it or a picture made from it is shown | "© OpenStreetMap contributors, Overture Maps Foundation. Buildings outside New York City from the Overture Maps buildings theme, available under the Open Database License (ODbL 1.0), with footprints from Microsoft's Global ML Building Footprints (licensed by Microsoft under the ODbL) and from Esri Community Maps contributors (CC BY 4.0); converted to a local map projection, simplified to outer rings, heights estimated where missing. The converted data, world/data/buildings_out.bin, is available under the ODbL." | `raw/overture` |
| Lots: MapPLUTO (NYC Department of City Planning, ArcGIS FeatureServer of the DCP Mapping Portal) | `open`: Same law; the service states no restriction | "MapPLUTO, NYC Department of City Planning, version `26v2`" (the version is in `buildings.meta.toml`) | `raw/mappluto` |
| Roads in the five boroughs: NYC Street Centerline (`inkn-q76z`) | `open`: Same law | "Contains NYC Open Data from the NYC Office of Technology and Innovation: Street Centerline. Converted to a local map projection, feet to metres, road classes, simplified." | `raw/nyc/inkn-q76z` |
| Parks: NYC Parks Properties (`enfh-gkve`) | `open`: Same law | "Contains NYC Open Data from the NYC Department of Parks and Recreation: Parks Properties." | `raw/nyc/enfh-gkve` |
| Street trees: 2015 Street Tree Census - Tree Data (`uvpi-gqnh`) | `open`: Same law | "Contains NYC Open Data from the NYC Department of Parks and Recreation: 2015 Street Tree Census - Tree Data. Living trees only, converted to a local map projection." | `raw/nyc/uvpi-gqnh` |
| Roads outside the five boroughs (`roads.bin`): OpenStreetMap, Geofabrik's extracts of New York, New Jersey and Connecticut of one day (the URL and Last-Modified of each in `roads.meta.toml`) | `ODbL-1.0`: ODbL 1.0: the converted file is a derived database, offered under the ODbL as well, with the credit wherever it or a picture made from it is shown | "© OpenStreetMap contributors. Roads outside New York City from OpenStreetMap, available under the Open Database License (ODbL 1.0); converted to a local map projection, classes, widths and sidewalks read from the tags, simplified." | `raw/osm` |
| The airports' grass and taxiways (`airport_osm.toml`, and the mown grass of `land.bin` and `cover.bin` they decide): OpenStreetMap's areas tagged landuse grass or meadow and ways tagged aeroway taxiway, Geofabrik's extracts of New York, New Jersey and Connecticut of one day (the URL and Last-Modified of each in `land.meta.toml`) | `ODbL-1.0`: ODbL 1.0: the converted file is a derived database, offered under the ODbL as well, with the credit wherever it or a picture made from it is shown | "© OpenStreetMap contributors. The grass and the taxiways of the airports from OpenStreetMap, available under the Open Database License (ODbL 1.0); converted to a local map projection. The converted data, world/data/airport_osm.toml, is available under the ODbL." | `raw/osm` |
| Water, streams, the airports' outlines (area landmarks, `cover.bin`): TIGER/Line 2025 (US Census Bureau) | `public-domain`: US Government work, no copyright | "Source: U.S. Census Bureau, TIGER/Line Shapefiles 2025" | `raw/tiger` |
| Names (`gazetteer.bin`), and the islands `water.bin` takes out of the water: USGS Geographic Names Information System, domestic names (the states in `gazetteer.meta.toml`); TIGER/Line 2025 area and point landmarks and address ranges (US Census Bureau) | `public-domain`: US Government works, no copyright | "Names: U.S. Geological Survey, Geographic Names Information System. Addresses and landmarks: U.S. Census Bureau, TIGER/Line Shapefiles 2025" | `raw/gnis` |
| Land cover: NLCD 2021 (USGS, served by MRLC); `landcover.bin` and `cover.bin` | `public-domain`: Public domain | "Land cover: U.S. Geological Survey, National Land Cover Database 2021 (MRLC)" | `raw/nlcd` |
| Runways: OurAirports | `public-domain`: Public domain | "OurAirports (ourairports.com)" | `ourairports` |
| Runway marking types: FAA NASR airport data (the edition in `tools/lib/nasr.cul`) | `public-domain`: US Government work, no copyright | "Federal Aviation Administration, NASR. Not for navigation." | `raw/faa/nasr` |
| The ILS (`ils.toml`): FAA NASR ILS data (the edition in `tools/lib/nasr.cul`, named in `ils.toml`) | `public-domain`: US Government work, no copyright | "Federal Aviation Administration, NASR. Not for navigation." | `raw/faa/nasr` |
| Taxiways and aprons: FAA airport diagrams (d-TPP, the cycle in `pavement.meta.toml`) | `public-domain`: US Government work, no copyright | "Airport diagrams: Federal Aviation Administration, Aeronautical Information Services. Not for navigation." |  |
| The Tappan Zee Bridge's towers and the curves of its approaches (`render/art/landmarks/`): ten features of OpenStreetMap, read once by hand (2026-11-21) | `ODbL-1.0`: ODbL 1.0; so few features are an insubstantial extract, which carries the credit and nothing else | "© OpenStreetMap contributors" |  |
| Where the Hell Gate and Bayonne Bridges stand and their line (`render/art/landmarks/`): the centres of their towers' and abutments' outlines, four features of OpenStreetMap, read once by hand (2026-11-21) | `ODbL-1.0`: The same | "© OpenStreetMap contributors" |  |
| Where the Goethals, Henry Hudson and Pulaski Skyway bridges stand, and the curves of their approaches (`render/art/landmarks/`): the carriageways of the three bridges, about thirty ways of OpenStreetMap, read once by hand (2026-11-21) | `ODbL-1.0`: The same | "© OpenStreetMap contributors" |  |
| Where the Bear Mountain and Mid-Hudson Bridges stand and their line (`render/art/landmarks/`): the bridges' outlines and carriageways, five ways of OpenStreetMap, read once by hand (2026-11-22) | `ODbL-1.0`: The same | "© OpenStreetMap contributors" |  |
| Where the Newburgh-Beacon Bridge's two spans and the Walkway Over the Hudson stand, and the curves of their approaches (`render/art/landmarks/`): the bridge's carriageways, the Walkway's footway and its four piers in the river, seven ways of OpenStreetMap, read once by hand (2026-11-22) | `ODbL-1.0`: The same | "© OpenStreetMap contributors" |  |
| Where the New Jersey landmarks stand and their line (`render/art/landmarks/`): the outlines of 30 Hudson Street and MetLife Stadium and the node of the Armstrong Tower, three features of OpenStreetMap, read once by hand (2026-11-21) | `ODbL-1.0`: The same | "© OpenStreetMap contributors" |  |
| The plans of the Hudson Valley landmarks and where they stand (`render/art/landmarks/`): the outlines of the Cadet Chapel at West Point, Mohonk Mountain House and the Sky Top tower, three features of OpenStreetMap, read once by hand (2026-11-21) | `ODbL-1.0`: The same | "© OpenStreetMap contributors" |  |
| Where Indian Point's domes stand and how wide Unit 1's is (`render/art/landmarks/`): New York State's orthoimagery (NYS GIS Program Office, the latest of its WMS), read once by hand (2026-11-21) | `open`: Free to use from the State's GIS Clearinghouse | "Orthoimagery: New York State GIS Program Office" |  |

## How the layers are made

- **Terrain**: the tiles are sampled bilinearly at each node (z12 for the 100 m
  grid, z13 for the 30 m grids). The tiles carry one-pixel lines of bogus values
  (-695 m in the Upper Bay): a sample more than 40 m from the median of its 8
  neighbours is replaced by that median, once per tile and once more on each grid.
- **Land cover**: the MRLC WCS cannot cut its Web Mercator coverage, so the WMS
  is asked for pixel-aligned chunks drawn 1:1 and the class is read back from the
  legend colour (the service's palette is the NLCD legend within a few steps per
  channel; any other colour stops the tool).
- **Buildings**: footprints are converted from feet, each outer ring made
  counter-clockwise and simplified to 0.25 m (the source is good to about 0.3 m;
  it takes 8.1 M vertices down to 6.0 M). Only the outer ring is kept: a
  courtyard is covered by the building's roof. An outline that simplifies to
  nothing is dropped and counted (`degenerate_outlines` in the meta); a MultiPolygon is several buildings with the same `bin`. The
  lot's attributes come from the footprint's `base_bbl`.
- **Buildings outside the five boroughs** (`buildings_out.bin`): Overture's
  buildings theme, a release (in the meta) cut to the area's box by duckdb
  from its GeoParquet on S3 (`brew install duckdb`), the buildings whose
  outline's centroid is in a borough (TIGER's county outlines) or under
  ground left out, each outline part a line of text in the cache. Each part
  is a building, its outer ring simplified to 0.25 m as the city's, in the
  tile its vertex average is in. Its record is `buildings.bin`'s: `bin` is
  2^31 and up (from the first hex digits of the Overture id, the next free
  number on a clash; `number_clashes` in the meta), `feature_code` the
  City's for a class the scenery draws off the ground (`tools/overture.toml`
  `[code]`: a roof on posts and a carport are a canopy's 1001, `canopies` in
  the meta), else 0, `year` 0, `floors` Overture's, the land use and
  building class MapPLUTO's for Overture's class (`tools/overture.toml`; an
  unclassed outline of
  `house_m2` or less is a one family house, `unclassed_houses`, but on the
  grounds of an airport built, `world/airport_grounds.cul`, where it stays
  unclassed, `unclassed_on_grounds`), the height
  Overture's, or 0 (unknown: the scenery stacks the floors) where it gives
  only the floors (`floors_only`), or else (`estimated`) the median of the heights it
  gives buildings of the same size (area within a power of two) on the same
  NLCD class (or of that size alone where fewer than `min_known` have one),
  and the ground the lowest `heights.bin` comes at the corners and the
  middle. An outline whose vertex average lies inside a footprint of
  `buildings.bin` is that building of the City's, and is left out
  (`inside_city`: the county lines and the City's footprints part by a few
  metres). `world/data.cul` `Buildings` (`load_buildings`) answers for the
  two files together, a tile's city records first.
- **Roads, water**: lines and rings are simplified (Douglas-Peucker, 0.5 m for
  roads, 1 m for water and parks) and cut to the tiles (Liang-Barsky for lines,
  Sutherland-Hodgman for rings, columns first so a coastline is not walked once
  per tile). Water polygons whose biggest ring is under 100 m2 are dropped.
- **Runways** (`runways.toml`, not a binary): one `[[end]]` per runway end of
  JFK, LGA, EWR, TEB, 4N1, SWF and N89 (the airports one can land at, all
  built: `world/runways.cul` `BUILT`), with its threshold position (lat, lon), the far end, field
  elevation (ft), true heading, length and width (ft) and surface, and from the
  FAA's NASR airport data (`APT_RWY_END.csv`, the edition in
  `tools/lib/nasr.cul`) its displaced threshold (ft, `DISPLACED_THR_LEN`) and its
  marking type (PIR precision, NPI non-precision, NSTD non-standard), which
  `world/markings.cul` paints by. (OurAirports' displaced thresholds lag the
  FAA's: JFK 22R 2,696 ft against the FAA's 3,424, which the Chart Supplement
  and the declared distances agree with; SWF 27 and N89 22 none.)
  The ends of 4N1, SWF and N89 are placed, with their elevations, by NASR too
  (`tools/runways.cul` `NASR_PLACED`: OurAirports' N89 is 124 m off).
  Where the two ends of an OurAirports row are more than 1% from
  the listed length, the far end is moved along the runway's line to the length
  (OurAirports' JFK 22R is about 200 m short of the FAA's polygon for 04L/22R;
  the FAA runway layer, public domain, was the check). The tool prints each
  move.
- **Airports** (`airports.toml`): one `[[airport]]` per airport of
  `runways.toml`, from NASR's `APT_BASE.csv` (the same edition): `beacon`, its
  rotating beacon's lens colour code (`BCN_LENS_COLOR`: WG white and green, a
  civil land airport's; '' none). NASR has no place for a beacon:
  `airport_lights.toml` gives each by hand.
- **Taxiways and aprons** (`tools/pavement.cul`, `tools/pavement.toml`): an
  FAA airport diagram is a PDF drawn to scale and north up (JFK's a quarter
  turned), its pavement one grey fill per piece, its runways black bars of
  their true length and width. The page's fills of that grey are read
  (`tools/lib/pdf.cul`, curves cut into 8 lines; the tool stops at a fill
  with a hole). On the page, corners closer than `weld_points` are made one
  and every corner that lies on a side is put into it. The runways' ends on the
  page (measured once, in `pavement.toml`) are fitted to `runways.toml` by a
  similarity in least squares (the tool stops past 25 m; JFK's worst end is
  16 m off, TEB's under 1 m). Near each runway the plane is then bent so the
  diagram's bar lands on the runway's own rectangle, fading out `reach_m`
  from it, its sides and ends pushed `overlap_m` into the runway and the
  `edge_m` outside them stretched to follow, so a piece that met the bar
  goes under the runway; the bend is continuous, so corners shared stay
  shared. Then a piece that passes a corner twice is cut there into loops,
  and each is cut into triangles in f32, as the file holds it. `cycle` in
  `pavement.toml` is the edition: aeronav.faa.gov keeps the current one and
  the one before only, so the diagrams of `cycle` are kept in git
  (`tools/faa/d-tpp/<cycle>/`) and `--refresh` does not download them again.
  To take a new edition, `pavement.toml` says how (the tool then checks the
  ends against it).
- **ILS** (`ils.toml`, not a binary; `tools/ils.cul`): `nasr`, the NASR
  edition it was made of (`tools/lib/nasr.cul`), then one `[[ils]]` per
  runway end of `runways.toml` that has a localizer NASR lists in service
  (`ILS_BASE.csv`; 20 now, none at 4N1 and N89), in the order of (airport,
  runway): `airport`, `runway` (its end as `runways.toml` names it: TEB's
  `6`, NASR's `06`), `id` (the localizer's identifier, I-`id` on a chart),
  `kind` (ILS, ILS/DME, LOC/DME, LDA, ...: NASR's system type), `freq_mhz`,
  `bearing_mag` (the approach bearing NASR charts, magnetic by its
  facility's variation), `magvar` (that variation, degrees, west
  negative), `lat`, `lon` and `elevation_ft` (the antenna and the ground
  there). A `[ils.gs]` table follows where the end has a glide slope in
  service (`ILS_GS.csv`; all but LGA 31's LOC/DME): `lat`, `lon`,
  `elevation_ft` and `angle_deg`. The values are NASR's as it gives them;
  `world/ils.cul` puts them on the plane, the course of a localizer that
  stands on its runway's extended centre line and charts its runway's
  course being that centre line (the charted bearing is rounded), an
  offset one's its charted bearing from its antenna (JFK 22R, LGA 31 and
  EWR 11).
