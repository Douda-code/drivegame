# Design

## Vision
Small city driving game. Top-down world seen through a windshield; vivid stylized car interior is the hero.

## Decisions
- Engine: LÖVE 11.5 (Lua). Text-only project, fast iteration, easy for AI to edit.
- Buildings: fake-3D via parallax roofs (cheap, reads as 3D from above). Revisit if needed.
- Windshield: expanded to 67.6% of screen height, 30% larger than the original 52% opening, with the dashboard barrier lowered proportionally.
- Camera: north-up, car rotates, slight look-ahead. Alternative: rotate world with car (try later).
- Sidewalks: 36-pixel inset around every building block, twice the original width, keeps pedestrians separate from buildings.
- Pedestrians: procedural and deterministic by city cell, with simple looping sidewalk movement and randomized colors/speeds.
- Dashboard: speedometer is smaller and recessed behind a larger foreground steering wheel; offset shadows and rim highlights create fake 3D depth.
- Gauges: speed and RPM use separate dials; RPM rises while the accelerator is held, falls after release, and resets near idle on each upshift before rising again. Automatic shifts happen at 30%, 45%, 60%, and 75% of the RPM dial for gears 2 through 5; RPM dial ticks are labeled 1 through 5.
- Gauge components live in `src/interior/gauges/` as separate speedometer and RPM modules. The RPM dial sits left of the speedometer with enough gap to keep the housings apart.
- A smaller fuel gauge sits between RPM and speed. It displays full until a fuel value is added to the car model.
- Speedometer has ten labeled divisions from 0 to 100 in steps of 10 and a `SPEED` caption to match the other dials.
- RPM dial shows RPM only; it does not display the changing gear number.
- Interior sticks are separate modules under `src/interior/sticks/`: the right-side P/N/R selector is decorative, and the left-side turn-signal stalk leans with steering input.
- Interior architecture: dashboard, wheel, gauge, and shared layout are separate modules under `src/interior/`, loaded through `src/interior/init.lua`.

## Open questions
- Goal/loop? (delivery, time trial, free roam, chill?)
- Art direction: flat vector, pixel, painterly?
- Interior: fixed view or slight sway/parallax on turns?
