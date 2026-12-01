-- How each kind of block is filled in. Pure gameplay/generation numbers (no colors: see theme.lua).
--   buildings = "rows"   towers/walk-ups along the block, optional N-S alley
--   buildings = "houses" small detached houses on a loose grid
--   trees = N            scattered trees (parks/woods)
--   heights are "height units"; the renderer turns them into parallax (theme.parallax)
--   pedestrians = people per block, curb = draw a curb line round the block
return {
  manhattan = { buildings = "rows", heights = { 420, 1100 }, bias = 2.0, lotW = { 150, 260 }, alley = 0.30, pedestrians = 4, curb = true },
  bronx     = { buildings = "rows", heights = { 140, 380 },  bias = 1.4, lotW = { 140, 240 }, alley = 0.20, pedestrians = 2, curb = true },
  brooklyn  = { buildings = "rows", heights = { 120, 300 },  bias = 1.2, lotW = { 110, 190 }, alley = 0.45, pedestrians = 3, curb = true },
  queens    = { buildings = "rows", heights = { 70, 220 },   bias = 1.3, lotW = { 200, 340 }, alley = 0.10, pedestrians = 2, curb = true },
  nj        = { buildings = "rows", heights = { 60, 220 },   bias = 1.5, lotW = { 200, 320 }, alley = 0,    pedestrians = 1, curb = true },
  staten    = { buildings = "houses", houseSize = 70, heights = { 40, 90 }, pedestrians = 1, curb = true },
  li        = { buildings = "houses", houseSize = 76, heights = { 36, 80 }, pedestrians = 1, curb = true },
  park      = { trees = 34 },
  forest    = { trees = 150 },
}
