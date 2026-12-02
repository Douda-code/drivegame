# Design

## Vision
Small city driving game. Top-down world seen through a windshield; vivid stylized car interior is the hero.

## Decisions
- Engine: LÖVE 11.5 (Lua). Text-only project, fast iteration, easy for AI to edit.
- Buildings: fake-3D via parallax roofs (cheap, reads as 3D from above). Revisit if needed.
- Windshield: centered rectangular opening, widened to 72% of screen width with its top edge at 25% of screen height; the rear-view mirror hangs below the roof edge. The roof, pillars, and lower dash share one cabin material.
- Camera: north-up, car rotates, slight look-ahead. Alternative: rotate world with car (try later).
- Sidewalks: 36-pixel inset around every building block, twice the original width, keeps pedestrians separate from buildings.
- Pedestrians: procedural and deterministic by city cell, with simple looping sidewalk movement and randomized colors/speeds.
- Dashboard: speedometer is smaller and recessed behind a larger foreground steering wheel; offset shadows and rim highlights create fake 3D depth.
- Gauges: speed and RPM use separate dials; RPM rises while the accelerator is held, falls after release, and resets near idle on each upshift before rising again. Automatic shifts happen at 30%, 45%, 60%, and 75% of the RPM dial for gears 2 through 5; RPM dial ticks are labeled 1 through 5.
- Gauge components live in `src/interior/gauges/` as separate speedometer and RPM modules. The RPM dial sits left of the speedometer with enough gap to keep the housings apart.
- A smaller fuel gauge sits between RPM and speed. It displays full until a fuel value is added to the car model.
- Speedometer has ten labeled divisions from 0 to 100 in steps of 10 and a `SPEED` caption to match the other dials.
- RPM dial shows RPM only; it does not display the changing gear number.
- Interior sticks are separate modules under `src/interior/sticks/`: the right-side P/N/R selector is decorative, and the left-side turn-signal stalk mirrors its centered shape and leans with steering input.
- P/N/R positions sit higher in a recessed black panel with shaded trim and a marker line for the selected position.
- A matching A/M panel sits left of the wheel, aligned vertically with the P/N/R panel. The five-speed gearbox remains automatic. M switches only the P/N/R selector between movement-based automatic positioning and manual positioning; in manual mode Q moves the stick up and E moves it down. In M, W accelerates forward in P, backward in R, and does not propel the car in N; S brakes.
- The shifter selects N below 1.5 speed units, P while moving forward, and R while reversing. Its stalk eases to 0° for N, −45° for P, and +45° for R.
- Turn-signal stalk is manual: E toggles right (up 45°) and Q toggles left (down 45°); pressing the same key again cancels it. Z/C move the P/N/R selector up/down in M mode.
- Paired left/right arrows sit above the fuel gauge and blink green for the active manual turn signal.
- A clickable taxi meter sits on the right dashboard with time+distance, distance-only, and off buttons; it shows trip count, billed units, game-scaled miles, and fare. Fare starts at $3.50 and adds $0.25 per billing unit.
- Dashboard components restore the active graphics font after drawing so the taxi meter's large fare font cannot enlarge later gauge labels.
- Dashboard controls use a more compact layout to make room for a compact retro radio above the taxi meter on the right side.
- Dark roof shading and inner-pillar bevels contrast with a warm brown lower dashboard that uses subtle procedural wood-grain bands.
- Paired padded sun visors sit along the roof edge with same-color layered panels and a visible roof mounting bar; V folds the left visor and B folds the right visor straight down 90% of their height.
- A compact CB radio sits on the upper-right dashboard beneath the right visor, with its handset on the outer edge and a coiled cord.
- A small navigation unit with a route screen and side controls sits on the dash directly above the P/N/R selector.
- A compact A/C panel sits along the lower dashboard between the steering wheel and passenger-side controls, with two dials, center louvers, and mode buttons.
- Two rollers and three horizontal sliders sit directly on the lower-left dashboard without a shared backing box.
- Both sticks pivot at the wheel center, rest horizontally in neutral, and extend beyond the rim.
- Interior architecture: dashboard, wheel, gauge, and shared layout are separate modules under `src/interior/`, loaded through `src/interior/init.lua`.

## Open questions
- Goal/loop? (delivery, time trial, free roam, chill?)
- Art direction: flat vector, pixel, painterly?
- Interior: fixed view or slight sway/parallax on turns?

## Art direction (decided)
Worn, analog, physical: a 1971 Checker cab interior with the density and tactile feel of HighFleet's cockpit panels (reference only, no copying). Desaturated gunmetal/olive with cream and amber accents (`src/interior/palette.lua`), one cold CRT glow for the hero screens, visible screws/seams/hazard stripes/stencil labels, wear and grime. No floating HUD: every readout is a physical thing in the cab. Procedural placeholders now; real textures later through `skin.lua`.

## Game
It is a taxi game (fare meter, trips, CB, navigation screen). Still open: what a "job" is and how the nav screen shows pickups.

## Cab layout (decided)
- Roof strip 0-13.5%: big sun visors at the outer edges; the **rear-view mirror hangs in the air** on a long stem, is tall (0.18h) and overlaps the top of the glass by about 170px at 1080p, so it blocks part of the street, like a real car. It sits on the right (toward the middle of the car, as seen from the driver's seat). Only the **driver's sun visor** remains: big (0.46w x 0.20h), centered over the wheel.
- Windshield 13.5%-62.5% of screen height and **92% of the width** (slim A-pillars only, no dead space on the sides). More city is visible left and right.
- The **GPS is bolted to the left wall** (A-pillar) by a short arm and plate, lower left of the windshield. It is small and turned 90 degrees to the left (`tilt` in `layout.lua`; the wall mount assumes -90). Tandem **wipers** sweep over the glass when the WIPE switch is on and park along the bottom when off. It is the hero map screen and blocks a little street on purpose.
- Dash 62.5%-100% is four framed bays, left to right: **switches** (left door side: button bank + sliders), **driver cluster** (wheel, gauges, stalks, A/M and P/N/R plates, turn arrows), **center stack** (CB radio with handset, FM radio, A/C), **taxi side** (fare meter = hero screen, glovebox).
- Gauges sit **symmetrically in the wheel's upper opening**: speedo centered, rpm left, fuel right. The shift lever rests tilted up-right (P/N/R between -32 and -8 degrees) so it clears the fuel gauge and never lines up with the turn stalk.
- All positions come from `layout.lua`; components never position themselves.

## Rear-view mirror = story surface (decided)
The mirror is big on purpose. Clients riding in the back seat appear in it as dark silhouettes (position left/center/right, a stable shape per client id: hat, long hair, cap or plain). This is where pickups, moods and small stories show up while you drive. API: `interior:setPassengers({ {id="mrs-k", seat="left"}, ... })`. Press **P** in game to cycle 0-3 demo passengers. Next: hook it to a real client/pickup system, add eye glints, reactions to driving, and per-client art through `skin.lua`.

## The city (decided)
New York inspired, five boroughs as districts (Manhattan, Bronx, Brooklyn, Queens, Staten Island) plus New Jersey and Long Island at the edges, separated by rivers and joined by bridges. High-rises in Manhattan, brownstones in Brooklyn, low-rise Queens, houses and woods on Staten Island. Avenues (multi-lane) and streets on a grid, alleys through some blocks, parks and forest. Taxi game first; traffic, signs and crosswalks come next. Details in `docs/WORLD.md`.

## Driving model and units (decided)
`src/units.lua` ties pixels to metres (10 px per metre; one constant). Speed is shown in mph and the model is in real units: a heavy 1971 taxi, 0-60 mph in about 13 s, 100 mph top speed reached only after about 50 s, hard braking 60 to 0 in about 4 s, cornering capped at about 0.8 g with steering lock shrinking at speed. Gears and revs follow road speed. Retune in `src/car.lua` (top of the file) or change the scale in `units.lua`.

## Traffic signals in the cab (decided)
You cannot see overhead lights from a top-down view, so the light or stop sign ahead appears at the top-left of the glass under the sun visor (like glimpsing it through the upper windshield) when you are near it. The sun visor hides it when lowered. The in-world signal heads are separate placeholder art (see docs/WORLD.md).

