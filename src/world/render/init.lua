-- World drawing, in two passes so cars and people sit correctly under tall buildings:
--   drawGround  : terrain.lua (water, land, curbs/alleys/trees) + roads.lua (surface, markings, corners)
--   drawSkyline : skyline.lua (buildings and bridge pylons with parallax)
-- Colors/sizes live in theme.lua, optional textures in skin.lua.
local Terrain = require("src.world.render.terrain")
local Roads = require("src.world.render.roads")
local Skyline = require("src.world.render.skyline")
local RoadSignals = require("src.world.render.signals")

local Render = {}

function Render.visibleRange(grid, cam, vw, vh, margin)
  local cw, ch = grid.cw, grid.ch
  return math.floor((cam.x - vw / 2) / cw) - margin, math.floor((cam.y - vh / 2) / ch) - margin,
         math.floor((cam.x + vw / 2) / cw) + margin, math.floor((cam.y + vh / 2) / ch) + margin
end

local function view(grid, cam, vw, vh)
  local c0, r0, c1, r1 = Render.visibleRange(grid, cam, vw, vh, 1)
  return {
    cam = cam, vw = vw, vh = vh, c0 = c0, r0 = r0, c1 = c1, r1 = r1,
    time = (love.timer and love.timer.getTime and love.timer.getTime()) or 0,
  }
end

function Render.drawGround(g, grid, cam, vw, vh, signals)
  local v = view(grid, cam, vw, vh)
  Terrain.drawWater(g, grid, v)
  Terrain.drawLand(g, grid, v)
  Roads.draw(g, grid, v)
  Terrain.drawDecor(g, grid, v)
  RoadSignals.draw(g, grid, signals, v)
  g.setColor(1, 1, 1)
end

function Render.drawSkyline(g, grid, cam, vw, vh)
  Skyline.draw(g, grid, view(grid, cam, vw, vh))
end

function Render.drawCollisionRects(g, grid, cam, vw, vh)
  Skyline.drawCollisionRects(g, grid, view(grid, cam, vw, vh))
end

return Render
