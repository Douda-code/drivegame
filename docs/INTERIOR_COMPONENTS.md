# Interior components

Status: **working** = reacts to the game; **placeholder** = procedural drawing only (needs real behavior and/or art).
Press **F4** in-game to outline every component (green = working, orange = placeholder).
Art drops into `assets/sprites/interior/<skin>.png`; if the file exists it replaces the procedural drawing, otherwise nothing changes. Components marked "layered" have moving parts and need several PNGs later (skin loader doesn't cover them yet).

| Component | File | Status | Skin PNG | Missing |
|---|---|---|---|---|
| Bay bezels (4 dash bays) | `cabin/bays.lua` | placeholder | `bays` (later) | art: bezel/panel textures; labels |
| Dashboard, pillars, roof | `cabin/dashboard.lua` | placeholder | `dash_base` (full screen, transparent windshield hole) | real art; tied to windshield layout |
| Signal view (light/sign ahead, top-left under the visor) | `cabin/signal_view.lua` | working | none yet | real art; only appears near a controlled intersection |
| Rear-view mirror (bracketed to the right wall like the GPS; passenger silhouettes) | `cabin/rearview_mirror.lua` | working | none yet | no client system feeds it yet (P = demo); eye glints, reactions, per-client art |
| Driver sun visor (V, beige) | `cabin/sun_visors.lua` | working | none yet | art; colours are `visor*` in `palette.lua` |
| Speedometer | `gauges/speedometer.lua` | working | layered (face + needle) | art |
| RPM gauge | `gauges/rpm.lua` | working | layered | art |
| Fuel gauge | `gauges/fuel.lua` | placeholder | layered | **car has no fuel**: needle always full |
| Turn arrows | `sticks/turn_indicator.lua` | working | none yet | bigger / brighter, art |
| Column shifter (P/N/R, Z / C in M mode) | `sticks/stick_shift.lua` | working | layered | art; D gear if wanted |
| Turn stalk (Q / E) | `sticks/turn_signal.lua` | working | layered | art, tick sound |
| P/N/R plate | `sticks/shift_indicator.lua` | working | none yet | art |
| A/M plate (M toggles) | `sticks/drive_mode.lua` | working | none yet | art |
| Steering wheel | `controls/wheel.lua` | working | `wheel` (rotates with steering) | art |
| Switch bank (HEAD WIPE FAN DEF DOME RADIO HAZ LOCK) | `controls/button_bank.lua` | working | none yet | click latches + lamp; real effects for RADIO (dims radio), DOME (warm tint) and WIPE (wipers); the rest are lamp-only |
| Wipers (tandem, driven by WIPE) | `cabin/wipers.lua` | working | none yet | no rain/streaks yet, single speed, art |
| A/C unit | `controls/climate_control.lua` | placeholder | `climate_control` | dials/buttons do nothing |
| Rollers + sliders | `controls/dashboard_controls.lua` | placeholder | `dashboard_controls` | not draggable; no effect |
| FM radio | `panels/radio.lua` | placeholder | `radio` | no tuning, no audio |
| CB radio + mic (center stack) | `panels/cb_radio.lua` | placeholder | `cb_radio` | no interaction/audio |
| GPS (bolted to the left wall, flipped left-right, hero) | `panels/navigation.lua` | placeholder | `navigation` | route is fake; should become the real city map + CRT look |
| Glovebox + cab badge | `panels/glovebox.lua` | placeholder | `glovebox` | does not open |
| Taxi fare meter (mouse) | `panels/taxi_meter.lua` | working | none yet | no passengers/trips in the world yet |

## Adding or changing a component
1. File in the matching folder, built with `Component.extend(name, { skin=..., status=... })` (see `src/interior/component.lua`).
2. Implement `draw(g, rect, state)`; optionally `update(dt, state)` and `mousepressed(x, y, btn, rect, state)`.
3. Add its rectangle to `layout.lua`, construct it in `Interior.new()`, add one line to `ORDER` in `init.lua`.
4. Add a row above and a LOG entry.

`state` (built each frame in `init.lua`): `car, layout, switches, t, speedNeedle, rpmNeedle, fuel, steer, wheelRotation, mode, gear, signalLeft, signalRight`. Add new shared values there instead of passing extra arguments.
