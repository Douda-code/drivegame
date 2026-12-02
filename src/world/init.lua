-- World facade used by main.lua, the car and pedestrians. See docs/WORLD.md.
--   world:drawGround / world:drawSkyline   two render passes (entities are drawn between them)
--   world:collidesOrientedBox(...)         terrain (water/parks/woods off-road) + building footprints
--   world:spawn(), world:districtAt(x, y), world:visibleBlocks(cam, vw, vh)
local Grid = require("src.world.grid")
local Render = require("src.world.render.init")
local Signals = require("src.world.signals")

local World = {}
World.__index = World

function World.new()
  local grid = Grid.new()
  return setmetatable({ grid = grid, signals = Signals.new(grid) }, World)
end

function World:update(dt) self.signals:update(dt) end

-- Nearest traffic light / stop sign straight ahead of a vehicle (nil when none is near).
function World:controlAhead(x, y, angle) return self.signals:ahead(x, y, angle) end

function World:spawn() return self.grid:spawn() end
function World:districtAt(x, y) return self.grid:districtAt(x, y) end
function World:isRoad(x, y) return self.grid:isRoad(x, y) end

function World:drawGround(cam, vw, vh) Render.drawGround(love.graphics, self.grid, cam, vw, vh, self.signals) end
function World:drawSkyline(cam, vw, vh) Render.drawSkyline(love.graphics, self.grid, cam, vw, vh) end
function World:drawCollisionRects(cam, vw, vh) Render.drawCollisionRects(love.graphics, self.grid, cam, vw, vh) end

-- Blocks in view (with their sidewalk rectangles), for pedestrians and later systems.
function World:visibleBlocks(cam, vw, vh)
  local c0, r0, c1, r1 = Render.visibleRange(self.grid, cam, vw, vh, 1)
  local out = {}
  for r = r0, r1 do
    for c = c0, c1 do out[#out + 1] = self.grid:block(c, r) end
  end
  return out
end

-- Oriented box (the car) against an axis-aligned rectangle, separating-axis test.
local function obbOverlapsRect(cx, cy, cosA, sinA, hw, hh, rx, ry, rw, rh)
  local bhx, bhy = rw / 2, rh / 2
  local dx, dy = rx + bhx - cx, ry + bhy - cy
  local ac, as = math.abs(cosA), math.abs(sinA)
  if math.abs(dx) > bhx + hw * ac + hh * as then return false end
  if math.abs(dy) > bhy + hw * as + hh * ac then return false end
  if math.abs(dx * cosA + dy * sinA) > hw + bhx * ac + bhy * as then return false end
  if math.abs(-dx * sinA + dy * cosA) > hh + bhx * as + bhy * ac then return false end
  return true
end

local PROBES = { { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 }, { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }

function World:collidesOrientedBox(x, y, angle, halfWidth, halfHeight)
  local grid = self.grid
  local cosA, sinA = math.cos(angle), math.sin(angle)

  for _, p in ipairs(PROBES) do
    local lx, ly = p[1] * halfWidth, p[2] * halfHeight
    if grid:terrainBlocked(x + lx * cosA - ly * sinA, y + lx * sinA + ly * cosA) then return true end
  end

  local reach = halfWidth + halfHeight
  local c0, r0 = grid:cellAt(x - reach, y - reach)
  local c1, r1 = grid:cellAt(x + reach, y + reach)
  for r = r0, r1 do
    for c = c0, c1 do
      for _, lot in ipairs(grid:block(c, r).lots) do
        if obbOverlapsRect(x, y, cosA, sinA, halfWidth, halfHeight, lot.x, lot.y, lot.w, lot.d) then
          return true
        end
      end
    end
  end
  return false
end

return World
