# sim/: the flight model

Pure computation: no screen, no input devices, no game rules, no clock.
Time is counted in steps of 1/120 s. Tests read only this, `world/` and
`pilots/` (`tests/test_layers.cul` checks it).

| File | What |
|---|---|
| `fdm.cul` | `State`, `Controls`, `Obs`, `Aircraft` (from TOML), `Model.step` and its stages |
| `engine.cul` | the engines a table's `[engine] kind` names: `PistonProp` (a fixed-pitch propeller) and `Turbofan`, behind the same calls |
| `aircraft/*.toml` | an aircraft's coefficients, engine, flaps, contact points: `trainer` (C172 class), `jet` (SF50 class), `amphibian` (ICON A5 class) |
| `env.cul` | ISA density, the wind, flat ground, the lee of buildings and ridges (open air for now) |
| `wind.cul` | the mean wind in its boundary layer and the Dryden turbulence (MIL-F-8785C) it makes, turbulence aloft, from a seed |
| `trim.cul` | steady flight solved on the model's own step; linearisation and the five modes |
| `snapshot.cul` | saving and restoring objects as plain data |
| `judge.cul` | how a flight ends, and the touchdowns and scrapes kept for the debrief |
| `debrief.cul` | the landing's good points and fixes, by rules, with ids and numbers only; the wording is `ui/i18n/en.toml` |
| `sound.cul` | what the cockpit hears, as values for `audio/` to play: what the aircraft's engine and stall warning sound of (a piston's periods from its table, a turbofan), the numbers that steer its layers (the engine, the wind, the warning, the ground), what of them to send, and the contact sound a step makes |

## Shape

- Frames: world x east, y grid north, z up (metres, `world/geo.cul`);
  body x forward, y right, z down.
- One step reads `State` and `Controls`, asks `Env`, writes the next
  `State` and an `Obs`. It depends on those alone: `Model` and `Env` hold
  only the aircraft's table and the weather, and the step writes every
  field of `Obs` and reads none. What one step leaves for the next (the
  tyres' deflections, the steps since a wheel last touched, the
  turbulence's filters) is in `State`.
- The step's stages, in order: the flow through the body, `actuate` (the
  flap), `gear` (a retractable gear only), `air_forces` (lift, drag, side
  force, moments, with `stalled` and `ground_effect`, and the engine's
  `run`: its rpm, which for a propeller the air along it sets, then its
  thrust and moments),
  `contacts` (wheels, structure and a hull's stations, near the ground
  only), `integrate`
  (semi-implicit Euler), then the report. The stages take what they need
  as arguments and return the forces and moments in the body frame, each
  adding its own in the order the sums were always made, so splitting the
  step changed no result in its last digit. The tuples they return are
  freed at once by reference counting and never reach the cycle collector
  (a loop returning one per call costs the same with two million live
  objects as with none).
- Pilots see `Obs` only. Keyboard, autopilot, replay and bots all take the
  same `fly(o, c)` slot. `Obs.wheel_h` is the lowest wheel over the ground
  below the CG, as a radio altimeter set to the wheels reads it.
  `Obs.nz` and `Obs.ny` are the load factor from everything but gravity,
  up and to the right, as an accelerometer (or the ball, for `ny`) reads
  it. `Obs.touchdown` is true on the step a wheel touches after more than
  half a second in the air, with `touchdown_sink` the sink rate then.
- Saving: `State`, `Controls` and `Obs` `save()` to plain data and
  `restore()` from it; `pilots/flight.cul`'s `Flight` saves them and the
  pilot as one value. Restored into a flight built the same way, it flies
  on bit for bit (`tests/flights/test_full_flight.cul`).
- Aerodynamics: coefficient build-up (lift with a blended post-stall curve,
  drag, side force, the three moments with damping and control terms; lift
  and pitching moment on the chordwise flow only), ground effect
  (Prandtl-Wieselsberger), flap actuator, and the engine the table names
  (`engine.cul`). For a fixed-pitch propeller on a piston engine the rpm
  lags toward the one where the propeller takes the engine's torque
  (`PistonProp.balanced_rpm`): the air turns it faster as it flows
  faster along the disc, so a closed throttle in a glide still reads over
  1000 rpm, while the power and the thrust follow the engine's torque, not
  the rpm the air gives.
- The propeller's left-turning tendencies: the engine's torque rolls left;
  the slipstream's swirl on the fin yaws left with the torque above
  idling's, P-factor with the thrust. Fixed tabs (fin and aileron) balance them in cruise;
  there is no rudder trim. A pusher's propeller (the amphibian's) turns
  the other way and sits behind the wing, so its torque rolls right and
  P-factor yaws right, and its table has `torque_roll = 1.0` (the whole of
  the engine's torque rolls the airframe). Its swirl on the fin yaws left,
  as a tractor's does: the fin stands across the slipstream's axis, more
  of it below, where the swirl pushes the fin the other way (a negative
  `swirl_at_fin`, from the POH's side view).
- The slipstream over the tail: momentum theory gives it T / A more
  dynamic pressure than the free stream's (the engine's `tail_dq`), on
  the table's `tail_in_slipstream` of the elevator and the rudder, so they
  bite harder with the power, and standing still too (`Obs.slip_q`
  reports it; the auto rudder takes it off the rudder it ties to the
  aileron). A jet's exhaust passes the tail by. Only the controls' terms
  take it: the tail's share of the stability and the damping is inside
  coefficients of the whole aircraft and stays at the free stream's.
- Aileron trim: a table with an `[aileron_trim]` section has a trim the
  pilot moves (the jet's electric tab). `Controls.aileron_trim` floats the
  ailerons off their centre, `cl` (its roll coefficient at full trim)
  over `cl_aileron` of their travel, and `Controls.aileron` is held off
  there, as the elevator is off the elevator trim's; the ailerons stand
  where `ailerons` says, within their travel, and yaw as they roll.
  Without the section the trim is the rigging's tab and the command does
  nothing.
- Wind: the air's velocity at the aircraft is the mean wind (1/7 power
  law near the ground) and the turbulence (four filters in `State`,
  driven by noise that is a hash of the seed and the tick), plus the
  turbulence's roll gust on the roll damping. Below 1000 ft the
  turbulence is the wind's own (its intensity follows the wind at 20 ft;
  a METAR's gusts are its peaks), above 2000 ft the turbulence aloft.
  Steady air has none. The same seed gives the same flight, and a
  restored `State` blows on bit for bit.
- Contacts: the wheels (spring, damper, nose-wheel steering by the rudder
  or a castering nose wheel (`caster`, the amphibian's) that carries no
  side force, brakes shared out left and right by `Controls.brake_diff`,
  tyres with a contact-patch deflection in `State`) and strike points
  that scrape (the trainer's: tail, prop, wingtips). The table names at most
  `MAX_CONTACTS`, among them a 'nose', a 'left main' and a 'right main'
  wheel and a part behind the mains. A strike point marked `belly` is what
  the aircraft rests on with its gear up (its belly or hull): the kind of
  the ground under the wheels and the belly (world/kinds.cul) is
  `Obs.ground`, and the tyres roll and brake by it (the wheels' alone is
  `Obs.wheel_ground`); a scrape of the tail, a wingtip or the prop is no
  landing on that ground (the kind under it, when asked, is
  `Obs.strike_ground`). A contact marked `water = false` meets no ground
  in the water: it passes into it, a part that does not rest there told
  as a scrape.
- Hull: a table with a `[hull]` section floats. Its stations follow the
  contacts in the one loop of `contacts` (no tyre to keep: `MAX_CONTACTS`
  counts the contacts alone) and meet the water alone, where world/
  terrain.cul's kind is the water and under its height, asked only while
  the ground under the CG is water. Each carries buoyancy over its
  waterplane, planing lift and drag with the square of the speed and the
  depth, and heave damping, bounded as the contacts' are, along the
  water's level normal; the stern steers with the rudder (the water
  rudder). `Obs.afloat` counts the stations the water carries, and a hull
  afloat counts as wheels down (`supported`: a touchdown, no flight).
  `Model.afloat` places it at rest on the water, the gear up.
- Gear: a table with a `[gear]` section retracts its wheels. `State.gear`
  (0 up, 1 down and locked) moves toward `Controls.gear_down` over its
  `transit_s` and adds its `cd`; only a gear down and locked puts its
  wheels on the ground, so with it up a belly point touches instead. Down
  and locked, it does not rise until no wheel has touched for more than
  half a second (a squat switch: `flown`, the rule that also makes a
  wheel's touch a touchdown); a gear not locked rises whenever the lever
  says. It does not lock down while a wheel would be below the ground or
  the water. Without
  `[gear]` the wheels are fixed and `State.gear` stays 1. The heights in
  `Obs` that count from the wheels (`agl`, `wheel_h`, `nose_h`, `main_h`)
  count from them down, whatever the gear's position: on its belly, an
  aircraft with the gear up reads below 0.
- Trim: `Trimmer.solve(fixed, free, gamma:)` runs Newton's method on the
  accelerations one `Model.step` reports, so a trimmed state uses the same
  physics as the flight. `modes()` linearises the step around it. Both
  step a model of their own state and leave the model as it was.
- Coefficients: one TOML table per aircraft, flattened into fields when
  loaded, so the step reads plain Floats.
