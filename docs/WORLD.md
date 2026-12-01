# World (NYC-inspired demo city)

A skeleton, not a finished city: everything is data-driven so mechanics (traffic, signals, pickups, GPS routing) can be built on top without touching the renderer, and real art can replace the placeholders piece by piece.

Space: world px. Car 56x32, lane 56, sidewalk 36. One block (cell) is 760 x 420 px including half the roads around it; the demo map is 20 x 28 cells = 15200 x 11760 px. North is up. Traffic keeps right.

## Where to change what
| I want to... | Edit |
|---|---|
| reshape the city (land, water, parks, bridges, spawn, named areas) | `src/world/map_data.lua` (ASCII map) |
| change road widths, lane size, sidewalk, which lines are avenues | `src/world/config.lua` |
| change how a district is built (heights, lot sizes, alleys, trees, people per block) | `src/world/districts.lua` |
| change any colour, shading, marking size, parallax strength | `src/world/theme.lua` |
| use real art instead of flat colours | drop PNGs in `assets/sprites/world/` (names in `theme.lua`, loader in `skin.lua`) |
| change how roads / terrain / buildings are drawn | `src/world/render/roads.lua`, `terrain.lua`, `skyline.lua` |
| add queries for traffic, GPS, missions | `src/world/grid.lua` (pure logic, no drawing) and `init.lua` (facade) |

```
src/world/
  map_data.lua   the map            config.lua   geometry/road rules     districts.lua  generation numbers
  theme.lua      colours + texture names           skin.lua     optional PNG loader
  grid.lua       roads, blocks, lots, queries (no drawing)
  render/        init.lua (two passes) terrain.lua roads.lua skyline.lua
  init.lua       World facade used by main.lua, the car and pedestrians
```

## The map
ASCII, one character per block (north up): `~` water, `M X K Q S` Manhattan/Bronx/Brooklyn/Queens/Staten Island, `J L` New Jersey/Long Island (low density outskirts), `p` park, `F` forest. Roads run on the lines between blocks. `bridges` are straight road pieces over water (`axis h`: columns from..to on a horizontal line; `axis v`: rows from..to on a vertical line). `areas` are named rectangles for the HUD/GPS. Neighbouring park blocks merge into one park.

## Roads
Every road segment connects two intersections (a ready-made graph: `grid.roadV[k][r]`, `grid.roadH[m][c]`).

| class | lanes | width | where |
|---|---|---|---|
| avenue | 2 each way | 224 | N-S lines in Manhattan/Bronx, every 3rd N-S line elsewhere, every 4th E-W line |
| street | 1 each way | 112 | everything else |
| bridge | 2 each way | 224 | the listed bridges (deck, rails, pylons) |
| alley | 1 | 64 | N-S cut through some blocks |

Drawn: asphalt, double-yellow centre, white lane dashes, zebra crosswalks and stop lines at intersections, seawalls on shore roads, bridge decks. Intersections and corners are filled by a full square plate so no notch is left where a road turns (also true for collision). Lane centres for traffic: avenue lanes sit at +-28 and +-84 from the centre line.

## Districts
| district | heights | lots | notes |
|---|---|---|---|
| Manhattan | 420-1100 (few very tall) | 150-260 wide towers | alleys 30% |
| Bronx | 140-380 | 140-240 | |
| Brooklyn | 120-300 | 110-190 | alleys 45% |
| Queens | 70-220 | 200-340 | |
| Staten Island / Long Island | 40-90 detached houses | | woods inside |
| NJ | 60-220 | 200-320 | |

## Rendering
Two passes so things sit correctly under tall buildings: `world:drawGround` (water, land, roads, trees), then entities (people, cars), then `world:drawSkyline` (buildings and bridge pylons with parallax, far to near, only the walls facing the camera). Collision: water, forest and parks are solid unless a road/bridge covers the point; buildings are solid; sidewalks are drivable.

## Textures (all optional)
Every drawable has a flat-colour placeholder in `theme.lua`. If a PNG with the right name exists in `assets/sprites/world/` it is used instead, per piece, no code changes. Missing file = placeholder.

| file | used for | notes |
|---|---|---|
| `water.png` | water | seamless tile, scrolls slowly |
| `ground_<district>.png` | sidewalks/ground (`ground_manhattan`, `ground_park`, `ground_forest`, ...) | seamless tile |
| `road_avenue.png`, `road_street.png`, `road_bridge.png`, `road_alley.png` | road surfaces and intersections | seamless tile; markings stay vector |
| `seawall.png` | shore edge under shore roads | seamless tile |
| `wall_<district>.png` | building walls | seamless; u across, v up; tinted by the building colour, so greyscale works best |
| `roof_<district>.png` | roofs | seamless tile, tinted |
| `tree.png` | park/forest trees | single sprite with alpha, drawn centred |

One repeat covers `Theme.tileSize` world px (128). Tiles are aligned to world coordinates, so they continue seamlessly across blocks. Moving parts (cars, people) are not covered here.

## API
`world:spawn()`, `world:districtAt(x,y)` (bridge, area or district name), `world:isRoad(x,y)`, `world:visibleBlocks(cam,vw,vh)`, `world:collidesOrientedBox(...)`, `world.grid:block(c,r)`, `grid:segH/segV`, `grid:nodeWidth`.

## Checks to run after editing the map
Every bridge joins land at both ends; every road intersection is reachable from the spawn (420 today); no building lot touches a road; every intersection/corner square is road; bridges are drivable end to end; water, parks and buildings block the car.

## Next
1. Traffic lights and signs at intersections (stop lines and crosswalks are already painted).
2. Light traffic on the lane graph, stopping at signals and behind other cars.
3. Pedestrians crossing at crosswalks on the walk signal.
4. Street names/addresses for GPS routing and missions.
5. Skyline detail (setbacks, rooftops), night lighting, weather.
6. Highways/tunnels, one-way streets, parking, landmarks.
