# Handoff: start a new chat/session from here

Long chats get slower and use more of a free plan, because every reply re-reads the whole thread. Start a **fresh chat per task**, attach/point to this repo, and paste the prompt at the bottom.

## What this is
A top-down taxi driving game in LÖVE 11.5 (Lua). You look through the windshield of a worn 1971 Checker-style cab; the cab interior (dash bays, gauges, wheel, mirror, GPS, switches) is the main visual attraction. The city is NYC-inspired (5 boroughs, rivers, bridges, avenues/streets/alleys, parks). Everything is placeholder art that real PNGs can replace piece by piece.

## Run and test
`love .` in the repo root. Controls are in `AGENTS.md`. F3 collision boxes, F4 component overlay, P demo passengers in the mirror.

## Where things are
- `AGENTS.md` rules and layout; `docs/ROADMAP.md` task list; `docs/LOG.md` history (read the last 5 entries).
- `docs/WORLD.md` the city (map, roads, districts, signals, textures, "where to change what").
- `docs/INTERIOR_COMPONENTS.md` every cab part, its status and texture name; `docs/DESIGN.md` decisions.
- `src/units.lua` pixel/metre scale; `src/car.lua` driving model; `src/world/` city; `src/interior/` cab.

## Current state (2026-12-02)
Cab layout done and tuned. City skeleton done (map, roads, bridges, parks, buildings, collisions, corner plates). Traffic lights/stop signs exist with a HUD view under the sun visor. Real-units driving model. Not done: traffic cars, pedestrians using crosswalks, missions/fares, sound, CRT shader and wear overlay, most dash devices (radio, CB, climate, rollers do nothing yet), real textures.

## Cheap-to-run habits (free plan)
- One task per chat; paste only the prompt below, not the history.
- Ask for **one patch** per task, not a zip, unless you need the whole project.
- Ask for headless checks instead of screenshots unless the look is the point (an image costs far more than a test).
- Batch related tweaks into one message. Small edits to one file can go to a free coding assistant (Copilot/Codex) following `AGENTS.md`.

## Prompt to paste in a new chat
> Read AGENTS.md and docs/HANDOFF.md in the attached repo, then do: <ONE TASK>. Follow the rules in AGENTS.md, keep the game runnable, update docs/LOG.md and the roadmap, and give me a single git patch against my latest commit. Run headless checks; only take a screenshot if the look matters.
