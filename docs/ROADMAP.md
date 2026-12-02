# Roadmap (top unchecked = next)

## M0 Setup
- [x] Repo scaffold, AGENTS.md, stub game
- [ ] Verify it runs on your machine; drop a screenshot in docs/

## M1 Feel
- [ ] Car handling tuning (drift/slide, handbrake)
- [ ] Building/car layering
- [x] Building/car collisions with buildings
- [ ] Windshield stencil with curved shape

## M2 Interior (priority)
- [ ] Interior sway/head-bob on turns & braking
- [ ] Real art: dash texture, wheel sprite, gauge faces, glass reflections
- [ ] Rain/dirt/glare overlay on windshield; wipers
- [ ] Day/night + dashboard glow, headlight cone on world
- [x] Radio/UI widget on dash
- [x] Roof-mounted foldable sun visors
- [x] CB radio and hanging handset on the right dashboard
- [x] Small navigation unit above the P/N/R selector
- [x] Lower-dashboard air-conditioning panel with dials, center vent, and mode buttons
- [x] Two rollers and three sliders mounted directly on the lower dashboard
- [ ] Explore a left door window with a side view of the world

## M3 World
- [ ] Non-grid roads, intersections, traffic lights
- [ ] Traffic
- [x] Sidewalk pedestrians
- [ ] Minimap on dash screen

## M4 Game loop
- [ ] Decide goal (see DESIGN open questions)
- [ ] Audio: engine pitch by speed, ambient, radio
- [ ] Menu / pause / settings

## Interior cleanup (next)
- [x] Shared component interface, shared state table, folder grouping, skin loader, F4 overlay
- [x] Move CB radio and nav screen off the windshield; bays + new layout (see DESIGN.md)
- [x] Switch bank (button bank) in the left bay
- [ ] Fuel system on the car (drain with distance) so the fuel gauge means something
- [ ] Make FM radio and A/C dials/sliders respond to the mouse
- [ ] Turn arrows: bigger and brighter
- [ ] Real effects for the switches: HEAD (headlight cones in the world), WIPE (wipers + rain), FAN/DEF (fog on the glass), HAZ (both blinkers), LOCK
- [ ] CRT shader (scanlines/glow) on nav, fare display and radio display
- [ ] Wear overlay (grain, scratches, vignette) and stencil labels on panels
- [ ] GPS as a real city map with pickup points
- [ ] Client/pickup system feeding the mirror (`interior:setPassengers`), plus reactions to driving
- [ ] Retrofit older components to `palette.lua` / `draw_kit.lua`

## World (see docs/WORLD.md)
- [x] Data-driven NYC-inspired map: 5 boroughs + NJ/Long Island, rivers, 9 bridges, parks, woods, avenues/streets/alleys
- [x] Two-pass rendering (cars/people under tall buildings), terrain + building collision
- [x] World split into data (map/config/districts/theme), logic (grid) and drawing (render/), with optional PNG textures (skin.lua)
- [x] Road corners/intersections filled so no notches next to water
- [x] Traffic lights and stop signs at intersections (placeholder art) + HUD signal view under the visor
- [x] Real-units driving model (mph, slow acceleration, 100 mph top)
- [ ] Light traffic on the lane graph (stop at signals, keep distance)
- [ ] Pedestrians use crosswalks and walk signals
- [ ] Street names/addresses and GPS routing on the road graph
- [ ] Skyline detail, night lighting, weather

