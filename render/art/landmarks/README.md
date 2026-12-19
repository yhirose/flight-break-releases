# render/art/landmarks

Every landmark, bridges too, one TOML file each: where it
stands and its shape. `render/landmarks.cul` reads them all and
builds them with the landmark tool (`render/landmark.cul`) and the kinds of
bridge (`render/bridges.cul`). The file's name is the landmark's key. A
player's scenery package holds its own in the same form (below).
A file is only read: nothing in it runs,
and no value is a formula. Write each number as it is measured, and say
where it is from in a comment beside it.

The loader reads every key of a table by its type, and a key nothing read
(a misspelt one), a value of the wrong type, a word a key does not take or a
shape that is two shapes is an error naming the file, the part and the key.

## Where it stands

| Key | |
|---|---|
| `name` | its name |
| `at` | `[lat, lon]`: where to look for its footprint, or where it stands |
| `bins` | the footprints of the data (their BIN) it stands on and in place of; the frame is the first's |
| `angle` | degrees counter-clockwise from east its x runs: a footprint's own sides unless given; needed without `bins` |
| `ground` | without `bins`, the height of its ground, measured once from the terrain there; a bridge has none (the water) |
| `kind` | a bridge's kind (below); a landmark that is not a bridge has none |
| `replaces` | in a scenery package, `<id>/<key>` of the landmark it stands in place of (below) |

A landmark's frame: metres, the origin at the middle of its footprint (or at
`at`), x along `angle`, z up from its ground. In Manhattan a footprint's x
runs crosstown to the east, y uptown.

## Parts

A landmark that is not a bridge is a list of `[[part]]` tables, built in
their order. Each has a `kind`:

| kind | keys | |
|---|---|---|
| `prism` | `ring`, `z` = [z0, z1], `look`, `tint`, `cap`, `ground`, `roof` | walls straight up from a ring: a box when it is a rectangle |
| `loft` | `ring`, `upper`, `z`, `look`, `tint`, `cap` | from one ring to another of the same count: smaller, moved, turned |
| `tapers` | `rings`, `z` (a height a ring), `look`, `tint` | lofts from each ring to the next |
| `setbacks` | `ring`, `z` (where it starts), `tiers`, `look`, `tint` | tiers of `[height, inset]`, each inset from the one under it by one distance or one a side (from the ring's first side on, counter-clockwise; on a rectangle -y, +x, +y, -x) |
| `struts` | `members` (`from`, `to`, `radius` each), `radius`, `look`, `polar` | thin members, kept 1.5 pixels wide from afar; `radius` a number or `[r0, r1]`; a point is `[x, y, z]`, or with `polar = true` `[r, degrees, z]` |
| `mast` | `z`, `radius` = [r0, r1], `look` | an upright member at the part's place: a spire, an antenna |
| `stands` | `ring`, `tiers` (`scale` = [inner, outer], `height`, `look` each), `field`, `low` | stands round a field, the bands between scaled copies of the ring; `low = { beyond = [[x, y], [x, y]], rise }` makes those beyond the line through the two points (from the origin) `rise` times as high (an outfield) |
| `lights` | `points`, `ring` and `z`, `line`, `colour`, `width` | lights at night (below), no part of its shape |
| `group` | `[[part.part]]` | parts placed together |

Any part may also have:

- `at = [x, y]`: moved there; `at = [[x, y], ...]`: one copy at each, in
  turn. A mast stands at its part's place.
- `around = n` and `start` (degrees): n copies turned round the origin,
  the first `start` from x.
- `preset = "<name>"`: its keys from the file's `[preset.<name>]` table, its
  own over them.

A prism's height may instead be `storeys` of `storey` metres from its
`floor` (0 by default). With `ground = "terrain"` it stands on the terrain
read as the landmark is built, never a height written in: the mean of it
along its outline, or at `ground_at`, a point of the part (`[x, y]`, moving
with the part) or a list of them, where the sources say the building stands
(its middle on a graded yard whose outline reaches down a bank). The point
is in the part's frame, which its own `at` moves, not its ring's `at`: put a
building's place in the part's `at` and `[0, 0]` is its middle. Its walls
reach down to the lowest of the terrain along its outline either way. Its
`roof`:

- `{ gable = rise, ridge = width, look }`: a gable roof rising `rise` m to a
  ridge `width` wide (0 by default) along its longer sides, over a ring of
  four corners; with `over = "ends"`, over the pavilions at the ends of an
  H-shaped ring instead;
- `{ dome = rise, look }`: a dome from its ring's corners.

A `lights` part is what the landmark lights after sunset (twilight and night),
drawn at every distance in its own colour, never in the time's light: a
floodlit crown, a lit spire. It has any of

- `points = [[x, y, z], ...]`: a dot of light at each;
- `ring` (as a prism's) and `z = [z, ...]`: a closed line of light round
  the ring at each height;
- `line = [[x, y, z], ...]`: a line of light from point to point;

in `colour`, a palette index or a mix of two, `{ mix = [a, b], t }` (as
`render/art/lights.toml`'s colours), `width` pixels of the standard's frame across
(`render/art/lights.toml`'s `[landmark]` by default). Put a light a little
off the wall or member it lights, so the wall does not hide it close up.
The red obstruction lights are not written: every landmark whose top is
200 ft (61 m) or more over its ground carries them by rule
(`render/obstruction.cul`), at the top of each tower, mast or spire.

## Rings

A ring is `"footprint"` (the outline of the footprint it stands on), the
name of one of the file's `[rings]`, or a table of one shape:

| shape | |
|---|---|
| `rect = [w, d]` | a rectangle about the origin; `"footprint"` for the footprint's extent |
| `square = s` | a square; `"footprint"` for the footprint's width |
| `box = [x0, x1, y0, y1]` | a rectangle by its extent |
| `ngon = n`, `radius`, `start` | a regular polygon, its first corner `start` degrees from x |
| `oval = [rx, ry]`, `corners` (32) | an oval |
| `notched = [s, n]` | a square with a square notch out of each corner |
| `points = [[x, y], ...]` | the corners, counter-clockwise from above |
| `latlon = [[lat, lon], ...]` | the corners where they are on the earth (an outline from OpenStreetMap) |
| `midpoints = <ring>` | the ring through the midpoints of another's sides |
| `ring = <name>` | a named ring (or `"footprint"`), to change it |

and what changes it, in this order: `scale` (a number, or `[sx, sy]`),
`turn` (degrees), `at` = [x, y], and `split = true`, which puts a corner at
each side's middle (a square lofted to the square on its midpoints, One
World Trade Center).

## Looks

`look` is a facade style of `render/art/facades.toml` (`glass`, `masonry`,
`ashlar`...), whose tiles the walls wear, under `tint` (the index of one of
the style's `tints`, from 0), or one colour by its name (`render/landmark.cul`'s `COLOURS`:
`stone`, `steel`, `copper`, `white`...). `cap` colours a textured part's top
and underside in place of the roof's tile.

A steel lattice is never a look: it is built of its members, thin struts the
eye sees through. Its members are given as
`posts` (`true`: a post at each panel point; else at the ends only),
`diagonals` (none, `"v"`: one a panel, taking turns from each end; `"x"`:
both; `"lattice"`: from each panel point both ways across `span` panels),
`radius = { chord, web }` and `look` (one colour). A `loft` part with
`[...lattice]` (those keys and `panel`, about how high each panel is) is a
lattice column of its shape: a member up each corner and a truss on each
face (a steel pier's tower).

## Bridges

A bridge's frame is its own: the origin at the middle of its main span on
the water, x along it. Its `kind` and its measurements:

| kind | keys |
|---|---|
| `suspension` | `main` (between the towers), `side` (each side span, or `[-x, +x]`), `[deck]`, `[lower]`, `[truss]`, `[tower]`, `[cables]`, `[anchorage]`, `[stays]`, `[approach]`, `[lights]` |
| `cable_stayed` | `main`, `side`, `[deck]`, `[tower]`, `[stays]`, `[approach]`, `[lights]` |
| `cantilever` | `piers` (x ascending, the anchor piers at the ends), `[deck]`, `[pier]`, `[truss]`, `[tower]`, `[approach]`, `[lights]` |
| `arch` | `span` (between the springs), `end` (how far the deck runs each way), `[deck]`, `[upper]`, `[rib]`, `[hangers]`, `[bracing]`, `[abutment]`, `[approach]`, `[lights]` |

- `[deck]`: `width`, `z`, `look`, `tint`, `road`, `open`, `roadways`,
  `strips`. `[upper]` (an arch's second deck over the first) and `[lower]` (a
  suspension bridge's under it): `z`, `look`, `tint`, `road`, `open`,
  `roadways`, `strips`. `road` is how the
  deck's top looks, as a road on the ground does (`render/ground_art.cul`'s
  road roles: `highway`, `street`, `track_gravel` for a railway's ballast
  and the rest, or `sidewalk` for a footway); a highway's when it says none.
  The underside is the deck's own colour. `roadways` (none when it says
  none): the carriageways whose lanes are marked as a road's on the ground,
  each `{ y, width, lanes, way }`, its middle
  `y` metres to the left of x, `width` its lanes' carriageway, `lanes`
  marked, `way` 1 going along x, -1 against it, 0 both ways (traffic keeps
  right: on a deck with both ways, the roadway along x is on its -y side);
  each on the deck. Each roadway's lines run along it, and on down the
  approach's ramp under it (`[approach]`). `open`: the width of the deck's
  middle left open (the Manhattan Bridge's upper deck, over the lower), no
  roadway or strip in it. `strips` (none when it says none): what stands on
  the deck's top along it, as the lines run, a barrier at an edge, a median,
  a raised walk, each `{ y, width, z, look, road, ends }` (`ends` only for a
  raised one, below), its middle `y` metres to the left of x, `width`
  across, from `z[0]` to `z[1]` over the deck's top, its sides `look` (one
  colour) and its top `road` (a road role) or its look; each on the deck, or
  past its edge from it with `z[0]` under 0 (a walk carried out beside the
  deck, beyond its trusses or its cables), and over a roadway only 3 m or
  more over it (a walk over the roadway). A strip raised off the top (`z[0]`
  over 0) has its own `ends` (as the approach's, each station's height its
  top's: a walk over the roadways coming down on its own way, kept 3 m or
  more over the ramps it crosses), or stands on another (its bottom that
  one's top, its middle across within it: a railing on a wall or a walk) and
  runs along it; one over a roadway comes down its own `ends` or stands on
  one that does.
- `[tower]`, `type = "legged"`: `legs` (their y), `foot` and `head` (each
  `[along, across]`), `top`, `struts` (`[z0, z1, thickness]` each, across
  the legs), `lean` (metres in at the top) or `lean_deg` (degrees in; out is
  negative), `look`, `tint`, `cap`, `pier = { top, look }` (a masonry pier
  under the legs), and `[tower.braces]`: `crosses` (`[z0, z1]` panels, an X
  each) or `arms` (lines of `[u, z]`, u from -1 at the leg at -y to 1 at the
  other, mirrored across the middle), `radius`, `look`. Stays leave from the
  legs where they lean. `[tower.lattice]`: `of` (`"legs"`, lattice columns
  from foot to head, and `"struts"`, lattice walls between the legs in
  square panels along their longer side), `panel` (the legs'), and the
  members (Looks).
- `[tower]`, `type = "arched"` (masonry the roadway passes through):
  `foot`, `waist`, `neck` (each `[along, across]`), `floor`, `spring`,
  `apex`, `cornice`, `top`, `arches`, `opening`, `look`, `tint`, `cap`.
- `[cables]`: `y`, `top` (at the saddles), `low` (mid-span), `anchor` (the
  height at each end, or `[-x, +x]`), `back` (anchored this far behind the
  towers, not at the deck's ends), `segments`, `radius`, `look`.
- `[anchorage]`: `length`, `width`, `look`, `tint`, `cap`.
- `[stays]`: `y`, `count` (a side of each leg), `from` (`[lo, hi]` up the
  tower), `main` and `side` (`[near, far]` along the deck), `radius`, `look`.
- `[pier]`: `block = [length, width]` or `bent = { size, apart }`, and
  `look`; or its own `[[pier.part]]`, whose heights may be `"top"` (the
  lower chord there, or the deck's underside).
- A suspension bridge's `[truss]` (its stiffening trusses: the deck is then
  a slab at the road): `y` (by default the deck's edges), `z` (`[lower
  chord, upper chord]`), `chords` (of `"lo"` and `"hi"`, the members; both
  by default), `panel` (a panel point at each tower), and the members
  (Looks).
- A cantilever's `[truss]`: `y`, `upper` and `lower` (the chords: from
  anchor pier to anchor pier, each knot `[x, z]` or a curve `{ curve = [[x,
  z], [x, z], [x, z]], from, to }`, the parabola through three points from
  x `from` to `to`, by default its first point's and its last's; an upper
  chord no higher than the deck's top is the deck's underside), `panel`,
  and the members (Looks). `[tower]` (posts on up over the piers): `top`,
  `radius`, `finial = [height, radius]`, `look`.
- `[rib]`: `y`, `spring`, `crown`, `depth` (`[at the crown, at the
  springs]`), `flare`, `panel`, `diagonals`, `radius`, `look`. `[hangers]`:
  `radius`, `look`. `[bracing]`: `every`, `clear`, `radius`, `look`.
  `[abutment]`: `length`, `width`, `top`, `look`, or an arched tower
  (`type = "arched"`), its inner face where the arch springs.
- `[approach]`: `ends` (west, then east: a list of stations each, `[beyond
  the deck's end, across, height]` or with its depth after), one ramp the
  deck's width; or in its place `[[approach.ramps]]`, ramps each a band of
  the deck's end, `{ y, width, ends }` (the band `width` across about `y`,
  its own `ends` as above, `[]` at an end it does not leave), none over
  another where both leave an end, every roadway on one at an end ramps
  leave. Each roadway's lane markings, and each strip on the deck's top,
  run on down the ramp whose band holds its middle (a strip past the
  deck's edge, the ramp at that edge's), and stop at the deck's end where
  none does. `look`,
  `tint`, `depth` (`[at the deck, at the ground]`), `truss = { panel, ... }`
  (the ramp a slab the deck's depth, a truss along each side under it down to
  `depth`, its members as in Looks), `piers = { every, size, look }`.
- `[lights]` (any kind; at night, as the `lights` part): `deck = { every,
  colour, width }`, dots `every` metres apart along both edges of the deck
  from end to end, as high over its top as the street lamps stand over the
  ground; and on a suspension bridge `cables = { every, colour, width }`,
  lamps along the outermost main cable on each side from anchorage to
  anchorage (an inner one, behind them from beside the bridge, has none), over its top,
  where it hides them as little however thick it is drawn afar (the
  necklace lights), and `towers = { colour, strength, across }`, its towers
  lit by floodlights on the deck aimed along the span: their light,
  `strength` times as strong as the sun's white light, added to the night's
  on the towers' faces, all of it on a face toward a span and `across` (0 to
  1, 1 if not given) of it on a side, and none on a face facing up; a part of
  a tower under the deck less the lower, all of it at the deck and none at
  the ground. `colour` and
  `width` as the `lights` part's.

## In a scenery package

A player's scenery package holds landmarks in the same form, one file each
under its `landmarks/`, beside its `package.toml`:

```toml
id = "acme-nyc-churches"   # its name: a to z, 0 to 9 and hyphens, 3 to 64
title = "NYC Churches"
author = "acme"
version = "1.0.0"
format = 1                  # the form of what it holds
location = "ny"
license = "CC-BY-4.0"
```

The built-in landmarks are the package `system-ny`, under every player's
one. A landmark is called `<id>/<key>` outside its package
(`system-ny/liberty`). One with `replaces = "<id>/<key>"` stands in place of
that landmark of a package under it, built-in ones too.

A package may add facade styles for its landmarks to wear, in its
`facades.toml`: `[style.<name>]` tables in the form of
`render/art/facades.toml`'s (`rows`, `roles`, `tints`, and `afar`,
`sky_keep`, `roof`, `stones` if it likes), each colour an index of the
palette (`render/art/palette.toml`; a package adds no colour). `stones` is
one letter of `roles` or more, and `windows.role` the one letter of the
windows. `rows` may
name another style, the package's own or a built-in one, whose rows it
wears in its own colours. A style whose windows light at night says which
and how many in `windows`, as `render/art/lights.toml`'s `[windows.style]`
does for the built-in ones; one without stays dark at night.

```toml
[style.panes]
rows = ['wwwwwwww', 'wggwwggw', 'wggwwggw', 'wggwwggw',
        'wggwwggw', 'wwwwwwww', 'wwwwwwww', 'wwwwwwww']
roles = {w = 23, g = 15}
tints = [[255, 255, 255]]
windows = {role = 'g', share = 0.5, kind = 'office'}
```

A style is called `<id>/<name>` outside its package. A `look` with a name
alone is the package's own style of that name, else a built-in one; another
package's style is named whole.

A package may add visual checkpoints in its `checkpoints.toml`, each a
`[[checkpoint]]` table: its `name` (up to 40 characters), its short `code`
(2 to 5 of A to Z and 0 to 9) and where it is, `at` as a landmark's. The
flight's map shows each, a small triangle and its name, over the area's
picture, and the start's search finds it by its name or its code, as it
finds the package's landmarks by their names. A checkpoint is called
`<id>/<code>` outside its package; of two packages with one code, the
higher one's is read.

```toml
[[checkpoint]]
name = "Kensico Dam"
code = "KNSCO"
at = [41.0712, -73.7688]
```

`format` is the form of the files a package holds: these, as this file
describes them, are format 1. A change that leaves a file of an older format
reading as it did (a key added, with a default that keeps its look) keeps
the number; one that does not raises it. A game reads every format up to its
own and passes over a package of a newer one, saying so.

What a package holds the game reads as each flight starts. A file that does
not read, a style that does not read and the landmarks that wear it, a
checkpoint that does not read or stands outside the area, one whose code a
package above it has, a
landmark on a footprint the data does not have, one that
replaces what a package above it replaces too or stands on a footprint a
package above it stands on, and what is past the most the packages may add
is passed over and told, by the package, the file, the part and the key;
the game starts and flies on. `--check-scenery PATH` checks a package, a
folder or a zip, so and quits.

## Sources

The landmarks' heights and massing are from published heights and
photographs; the bridges' from published spans, heights and clearances. Each
file says what is from OpenStreetMap or New York State's orthophoto, and
`world/data/README.md` lists those sources and their licences.
