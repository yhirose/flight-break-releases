# render/art/aircraft

How each aircraft looks from outside: one file a model,
`<aircraft>.toml`, which `render/aircraft.cul` builds into meshes and
`render/own_ship.cul` puts on screen. A scenery package adds a look of its
own in the same form; the look changes nothing of how the
aircraft flies, which is its table in `sim/aircraft/`.

`tests/render/test_aircraft.cul` holds every built-in model to the rules
below.

## The frame

Metres, in the aircraft's body axes about its centre of gravity, as the
flight model's: **x forward, y right, z down**. A model's wheels sit where
the flight model's wheels touch (the `contacts` of `sim/aircraft/<name>.toml`):
the lowest point of each wheel at its contact's z.

## The file

```toml
aircraft = "trainer"     # which aircraft this is the look of

[colours]                # role = a palette index of render/art/palette.toml,
body = 27                # or { mix = [a, b], t = 0.3 }
stripe = 23
glass = 7
```

Every part names a colour role from `[colours]`. Every face is of one
colour, facing the mean way of its points, lit by the sun as a landmark's
one-colour face is (in shade it keeps the sky's light, in the sun the
sun's), so a model takes the time of day and the film look the scenery
takes.

Each part below may also have:

| Key | What |
|---|---|
| `mirror = true` | a copy across the centre line (y to -y): a wing, a wheel |
| `paint = [{ bands, edges, colour }]` | colours other than the part's: of the bands from station k to k + 1 listed in `bands`, the edges listed in `edges` (all of either when left out), each rule over the ones before it |
| `moves`, `pivot`, `axis`, `up` | a part that moves: `moves = "flap"` turns it down by the flaps' angle, `moves = "gear"` turns it `up` degrees as the gear comes up, both about the line through `pivot` along `axis` (right-handed; y when left out). A mirrored copy turns the mirror way |

### `[[body]]`: a fuselage, a nacelle, a wheel pant

`stations = [[x, half width, top z, bottom z], ...]`, nose to tail, about
the centre line at `y` (0 if left out). Each station is a ring of ten
points, round from the top left, clockwise seen from behind; its edges, for
`paint`:

| Edge | Where |
|---|---|
| 0 | the top |
| 1, 9 | the upper chamfers (a cabin's windows) |
| 2, 8 | the side's upper band |
| 3, 7 | the side's lower band (a stripe) |
| 4, 6 | the lower chamfers |
| 5 | the bottom |

`keel` (0 to 1) narrows the bottom to a V (a hull).

### `[[surface]]`: a wing, a tail plane, a fin, a V-tail, a sponson

`stations = [[leading edge x, trailing edge x, y, z, thickness], ...]`
along its span. Each section is a diamond, thickest 30% back from the
leading edge, its thickness across both the span and the chord: a fin is
a surface whose stations climb in z. Its edges: 0 from the leading edge to
the upper side, 1 from there to the trailing edge, 2 and 3 back under it.
A wing with flaps is three surfaces: the panel ahead of the flap, the flap
(`moves = "flap"`, its pivot and axis along the hinge), the panel outboard.

### `[[beam]]`: a strut, a leg

`from` and `to` (x, y, z), `width`: a beam of square section.

### `[[wheel]]`: a tyre

`at` (its axle's middle), `radius`, `width`: an octagon turning about y.

### `[disc]`: the propeller turning

`at`, `radius`, `colour`, `opacity` (0 to 255): a faint disc facing along x.

### `[[light]]`: its own lights

`kind` (one of `render/art/ship_lights.toml`'s `[kind]`: `nav`, `tail`,
`beacon`, `strobe`, `landing`) and `at`, where it stands; `mirror = true`
puts a copy across the centre line. What each kind looks like (its colour,
how it flashes, which way it is seen from) is `ship_lights.toml`'s: a `nav`
light is green on the right and red on the left. The position lights and
the strobes stand a few centimetres out of the wingtips, the tail light at
the tail's end, so the faces there do not hide them
(`tests/render/test_aircraft.cul` holds those of the wingtips to the
model's span). At a
time with lamps they are drawn as the scenery's lights are (dots of the
frame's pixels), and light the faces near them a little; the city's light
from below lights the faces too (`render/city_glow.cul`).

## The shadow

The model's top view at rest (the flaps up, the gear down) is filled at
5 cm, laid in the plane through the centre of gravity, and cast along the
sun onto the ground, every piece of it on the ground under it. It
multiplies the ground by what the ground under it keeps in shade. Nothing
in the file sets it.

It is cast from that one plane, not from each part's own height: pieces
cast from different heights would overlap on the ground and darken twice
where they do. So under a low sun the shadow of a high wing lies a little
short of where it falls, and a parked aircraft's shadow begins a metre or
two from its wheels.
