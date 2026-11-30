# World (NYC-inspired demo city)

A skeleton, not a finished city: everything is data-driven so mechanics (traffic, signals, pickups, GPS routing) can be built on top without touching the renderer. Placeholders are fine; the structure is what matters.

## Scale and units
World px. Car 56x32, lane 56, sidewalk 36. One block (cell) is 760 x 420 px including half the roads around it; the demo map is 20 x 28 cells = 15200 x 11760 px. North is up. Traffic keeps right.

## The map: `src/world/map_data.lua`
ASCII, one character per block. **Edit this file to reshape the city.**

| char | meaning | look |
|---|---|---|
| `~` | water (rivers, bay) | solid unless a bridge/road crosses it |
| `M` `X` `K` `Q` `S` | Manhattan, Bronx, Brooklyn, Queens, Staten Island | see profiles below |
| `J` `L` | New Jersey, Long Island (outer, low density) | |
| `p` | park | trees; no roads between two park cells, roads around it |
| `F` | forest | dense trees, no roads of its own, solid |

`bridges` lists straight road pieces over water (`axis h`: columns from..to on a horizontal line; `axis v`: rows from..to on a vertical line). `areas` are named rectangles for the HUD/GPS (parks, rivers). `spawn` places the player.

## Roads: `src/world/grid.lua`
Roads run on the lines between cells, so every road segment connects two intersections (a ready-made graph: `grid.roadV[k][r]`, `grid.roadH[m][c]`).

| class | lanes | width | where |
|---|---|---|---|
| avenue | 2 each way | 224 | all N-S lines in Manhattan/Bronx, every 3rd N-S line elsewhere, every 4th E-W line (main cross streets) |
| street | 1 each way | 112 | everything else |
| bridge | 2 each way | 224 | the listed bridges (deck, rails, pylons) |
| alley | 1 | 64 | N-S cut through some blocks (Manhattan 30%, Brooklyn 45%, ...) |

Drawn: asphalt, double-yellow centre, white lane dashes (multi-lane), zebra crosswalks and stop lines at real intersections, seawalls on shore roads, bridge decks with shadows.
Lane centres for traffic: avenue lanes are at +-28 and +-84 from the road centre line (northbound on the east side, eastbound on the south side).

## Districts (building profiles)
| district | heights | lots | notes |
|---|---|---|---|
| Manhattan | 420-1100 (few very tall) | 150-260 wide towers | alleys 30% |
| Bronx | 140-380 | 140-240 | |
| Brooklyn | 120-300 brownstone/brick | 110-190 | alleys 45% |
| Queens | 70-220 | 200-340, big footprints | |
| Staten Island | 40-90 detached houses on grass | | woods in the middle |
| NJ / Long Island | low | | outer edge of the world |

## Rendering (`src/world/render.lua`)
Two passes so things sit correctly under tall buildings: `world:drawGround` (water, land, roads, markings, trees), then entities (people, cars), then `world:drawSkyline` (buildings and bridge pylons with parallax, far to near; only walls facing the camera are drawn). Height-to-parallax is `PARALLAX` (1/2000).

## Collision
`world:collidesOrientedBox` = terrain (water, forest, parks are solid unless a road/bridge covers the point) plus building footprints (separating-axis test). Sidewalks are drivable.

## API
`world:spawn()`, `world:districtAt(x,y)` (bridge, area or district name), `world:isRoad(x,y)`, `world:visibleBlocks(cam,vw,vh)`, `world.grid:block(c,r)`, `grid:segH/segV`, `grid:nodeWidth`, `grid:isRoad`.

## Checks (run them after editing the map)
Every bridge joins land at both ends; every road intersection is reachable from the spawn (420 today); no building lot touches a road; bridges are drivable end to end; water, parks and buildings block the car.

## Next
1. Traffic lights and signs at intersections (data already there: stop lines and crosswalks are painted).
2. Light traffic on the lane graph, with stopping at signals and behind other cars.
3. Pedestrians crossing at crosswalks on the walk signal.
4. Street names/addresses for GPS routing and missions.
5. Skyline detail (windows, rooftops, setbacks), night lighting, weather.
6. Highways/tunnels, one-way streets, parking, more landmarks.
