# AGENTS.md — read this first (any AI model / human)

Project: small top-down driving game in **LÖVE 11.5 (Lua)**.
Core idea: world is seen from above *through the windshield of a car interior*.
The interior (dashboard, wheel, gauges, mirror, pillars) is the main visual attraction:
immersive and vivid, NOT realistic. Buildings may be real 3D or faked (parallax roofs).

## Run
`love .` from repo root (install LÖVE 11.5 from love2d.org).

## Layout
- `main.lua`         wiring only, keep thin
- `conf.lua`         window config
- `src/car.lua`      car physics + top-down sprite
- `src/world/`       the city. Data: `map_data.lua` (ASCII map), `config.lua`, `districts.lua`, `theme.lua` (all colours + texture names). Logic: `grid.lua`. Drawing: `render/` (terrain, roads, skyline). Optional art: `skin.lua` + `assets/sprites/world/`. See `docs/WORLD.md` ("Where to change what")
- `src/interior/` the cab. `init.lua` (components + shared state + draw order), `layout.lua` (all positions),
  `component.lua` (base class), `skin.lua` (optional PNG skins), and folders `cabin/` `gauges/` `controls/` `sticks/` `panels/`
- `src/camera.lua`   follow cam
- `assets/`          sprites/ audio/ fonts/ (placeholders are procedural shapes)
- `docs/DESIGN.md` vision + decisions | `docs/ROADMAP.md` task list | `docs/LOG.md` handoff log

## Controls
W/A/S/D or arrows drive. M = auto/manual selector, Z/C = P/N/R in manual. Q/E = turn signals. V = driver sun visor. P = demo passengers in the mirror.
Mouse = taxi meter buttons and the left switch bank (click to latch). F3 = collision boxes, F4 = component overlay (green working / orange placeholder).

## Rules for any contributor
1. Read `docs/ROADMAP.md` and the last 5 entries of `docs/LOG.md` before changing anything.
2. One task at a time. Pick the top unchecked item unless told otherwise.
3. Small modules in `src/`, one responsibility each. No globals. `require("src.x")` style.
4. Keep the game runnable at the end of every change. If you can't test, say so in the log.
5. When done: tick the roadmap item and append a LOG entry (date, which model, what changed, what's next, known issues).
6. Targeted edits, don't rewrite whole files for small changes.
7. Record decisions (and why) in `docs/DESIGN.md`.
8. Style: 2-space indent, `local` everything, comments explain *why*.
9. Interior parts follow the contract in `src/interior/component.lua` and are listed in `docs/INTERIOR_COMPONENTS.md`. Keep that table's status column honest (working vs placeholder).
10. Speeds/accelerations are written in real units via `src/units.lua`; signals live in `src/world/signals.lua`. For a fresh chat/session read `docs/HANDOFF.md` first.
