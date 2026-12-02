-- Everything visual in one place: colors, shading, marking sizes, and the names of optional textures.
-- To restyle the city edit this file; to use real art drop PNGs in assets/sprites/world/ (see skin.lua
-- and docs/WORLD.md). Missing textures fall back to the colors below.
local Config = require("src.world.config")

local Theme = {}

Theme.parallax = 1 / 2000      -- how far roofs are pushed away from the camera per height unit
Theme.tileSize = 128           -- world px covered by one repeat of a tiling texture

Theme.colors = {
  water = { 0.09, 0.19, 0.29 }, ripple = { 0.22, 0.38, 0.52, 0.55 },
  asphalt = { 0.17, 0.18, 0.20 }, alley = { 0.14, 0.15, 0.17 },
  seawall = { 0.36, 0.37, 0.39 }, deck = { 0.30, 0.31, 0.33 }, rail = { 0.55, 0.56, 0.58 },
  yellow = { 0.92, 0.78, 0.22 }, white = { 0.88, 0.88, 0.84 },
  curb = { 0.28, 0.28, 0.30, 0.9 }, shadow = { 0, 0, 0, 0.28 },
}

-- Sidewalk / ground colour per district (the block interior around the buildings).
Theme.ground = {
  manhattan = { 0.46, 0.46, 0.47 }, bronx = { 0.45, 0.45, 0.44 }, brooklyn = { 0.47, 0.44, 0.42 },
  queens = { 0.48, 0.48, 0.46 }, nj = { 0.44, 0.45, 0.46 }, staten = { 0.34, 0.45, 0.30 },
  li = { 0.38, 0.47, 0.33 }, park = { 0.22, 0.42, 0.24 }, forest = { 0.11, 0.26, 0.15 },
}

-- Building colours: a palette per district; each building picks one by its random "tone".
Theme.buildings = {
  manhattan = { { 0.42, 0.48, 0.56 }, { 0.58, 0.62, 0.66 }, { 0.66, 0.60, 0.52 }, { 0.30, 0.36, 0.44 }, { 0.72, 0.70, 0.64 } },
  bronx     = { { 0.55, 0.40, 0.32 }, { 0.50, 0.48, 0.44 }, { 0.45, 0.42, 0.40 } },
  brooklyn  = { { 0.50, 0.33, 0.26 }, { 0.58, 0.38, 0.30 }, { 0.46, 0.30, 0.28 }, { 0.62, 0.32, 0.26 } },
  queens    = { { 0.66, 0.62, 0.54 }, { 0.58, 0.60, 0.56 }, { 0.70, 0.64, 0.52 } },
  nj        = { { 0.52, 0.54, 0.58 }, { 0.60, 0.58, 0.54 } },
  staten    = { { 0.72, 0.62, 0.52 }, { 0.60, 0.68, 0.62 }, { 0.74, 0.70, 0.58 } },
  li        = { { 0.74, 0.70, 0.60 }, { 0.62, 0.66, 0.72 }, { 0.70, 0.60, 0.56 } },
}
Theme.pylon = { 0.55, 0.22, 0.16 }    -- bridge towers

-- Wall shading (north/south walls, east/west walls, roof) applied to the building colour.
Theme.shade = { ns = 0.72, ew = 0.56, roof = 1.06, pylonRoof = 1.0 }

Theme.markings = {
  crosswalkDepth = 20, stripe = 10, stripeGap = 10, stopLine = 5, stopGap = 8,
  dashLength = 26, dashPeriod = 48, centreGap = 4, laneOffset = Config.LANE,
}

Theme.signals = {
  housing = { 0.06, 0.06, 0.07 }, pole = { 0.14, 0.14, 0.15 }, off = { 0.17, 0.12, 0.12 },
  red = { 0.95, 0.20, 0.18 }, yellow = { 0.98, 0.78, 0.18 }, green = { 0.25, 0.90, 0.45 },
  signRed = { 0.78, 0.12, 0.12 }, signWhite = { 0.95, 0.95, 0.92 },
  headW = 14, headH = 38, lampRadius = 5, cornerOffset = 18, stopRadius = 11,
}

Theme.seawallExtra = 10       -- how far the seawall sticks out past a shore road
Theme.deckExtra = 8           -- bridge deck beyond the asphalt

-- Optional textures (assets/sprites/world/<name>.png). "%s" is replaced by the district/road class.
-- Tiling ones should be seamless. Walls/roofs are tinted by the building colour, so grey textures work best.
Theme.textures = {
  water = "water",              -- tiling, scrolls slowly
  seawall = "seawall",          -- tiling
  ground = "ground_%s",         -- tiling; ground_manhattan, ground_park, ...
  road = "road_%s",             -- tiling; road_avenue, road_street, road_bridge
  alley = "road_alley",
  wall = "wall_%s",             -- tiling (u across, v up); wall_manhattan, ...
  roof = "roof_%s",             -- tiling
  tree = "tree",                -- single sprite, drawn centred
  signal = "signal_%s",         -- sprite per state: signal_red / signal_yellow / signal_green (drawn per approach)
  stopSign = "stop_sign",       -- sprite
}

function Theme.buildingColor(district, tone)
  local palette = Theme.buildings[district] or Theme.buildings.manhattan
  return palette[math.min(#palette, math.floor(tone * #palette) + 1)]
end

return Theme
