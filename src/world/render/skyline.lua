-- Buildings and bridge pylons, drawn far-to-near with parallax so roofs lean away from the camera.
-- Only the walls facing the camera are drawn. Textured walls/roofs (skin.lua) are tinted by the
-- building colour; without textures the placeholder is a flat colour with floor lines.
local Theme = require("src.world.theme")
local Skin = require("src.world.skin")

local Skyline = {}

local function tinted(c, f) return c[1] * f, c[2] * f, c[3] * f end

local function drawBuilding(g, b, cx, cy)
  local k = b.h * Theme.parallax
  local color = b.tower and Theme.pylon or Theme.buildingColor(b.district, b.tone)
  local x1, y1, x2, y2 = b.x, b.y, b.x + b.w, b.y + b.d
  local function lift(px, py) return px + (px - cx) * k, py + (py - cy) * k end
  local rx1, ry1 = lift(x1, y1)
  local rx2, ry2 = lift(x2, y1)
  local rx3, ry3 = lift(x2, y2)
  local rx4, ry4 = lift(x1, y2)
  local floors = math.min(14, math.floor(b.h / 55))
  local tile = Theme.tileSize
  local wallTex = (not b.tower) and string.format(Theme.textures.wall, b.district) or nil
  local roofTex = (not b.tower) and string.format(Theme.textures.roof, b.district) or nil

  -- one wall: base edge a->b, roof edge ra->rb, length len along the ground
  local function wall(ax, ay, bx, by, rax, ray, rbx, rby, len, f)
    local r, gr, bl = tinted(color, f)
    if wallTex and Skin.quad(g, wallTex, { ax, ay, bx, by, rbx, rby, rax, ray },
        { 0, b.h / tile, len / tile, b.h / tile, len / tile, 0, 0, 0 }, r, gr, bl) then
      return
    end
    g.setColor(r, gr, bl)
    g.polygon("fill", ax, ay, bx, by, rbx, rby, rax, ray)
    if floors > 1 then
      g.setColor(0, 0, 0, 0.18)
      for i = 1, floors - 1 do
        local t = i / floors
        g.line(ax + (rax - ax) * t, ay + (ray - ay) * t, bx + (rbx - bx) * t, by + (rby - by) * t)
      end
    end
  end

  local S = Theme.shade
  if cy < y1 then wall(x1, y1, x2, y1, rx1, ry1, rx2, ry2, b.w, S.ns) end   -- north wall faces the camera
  if cy > y2 then wall(x1, y2, x2, y2, rx4, ry4, rx3, ry3, b.w, S.ns) end   -- south
  if cx < x1 then wall(x1, y1, x1, y2, rx1, ry1, rx4, ry4, b.d, S.ew) end   -- west
  if cx > x2 then wall(x2, y1, x2, y2, rx2, ry2, rx3, ry3, b.d, S.ew) end   -- east

  local f = b.tower and S.pylonRoof or S.roof
  local r, gr, bl = tinted(color, f)
  if roofTex and Skin.quad(g, roofTex, { rx1, ry1, rx2, ry2, rx3, ry3, rx4, ry4 },
      { x1 / tile, y1 / tile, x2 / tile, y1 / tile, x2 / tile, y2 / tile, x1 / tile, y2 / tile }, r, gr, bl) then
    return
  end
  g.setColor(r, gr, bl)
  g.polygon("fill", rx1, ry1, rx2, ry2, rx3, ry3, rx4, ry4)
end

function Skyline.draw(g, grid, v)
  local list = {}
  for r = v.r0, v.r1 do
    for c = v.c0, v.c1 do
      for _, lot in ipairs(grid:block(c, r).lots) do list[#list + 1] = lot end
    end
  end
  local left, right = v.cam.x - v.vw / 2 - 200, v.cam.x + v.vw / 2 + 200
  local top, bottom = v.cam.y - v.vh / 2 - 200, v.cam.y + v.vh / 2 + 200
  for _, t in ipairs(grid.towers) do
    if t.x > left and t.x < right and t.y > top and t.y < bottom then list[#list + 1] = t end
  end
  for _, b in ipairs(list) do b.dist = (b.x + b.w / 2 - v.cam.x) ^ 2 + (b.y + b.d / 2 - v.cam.y) ^ 2 end
  table.sort(list, function(a, b) return a.dist > b.dist end)   -- far first
  for _, b in ipairs(list) do drawBuilding(g, b, v.cam.x, v.cam.y) end
  g.setColor(1, 1, 1)
end

-- Debug: building footprints (F3).
function Skyline.drawCollisionRects(g, grid, v)
  g.setColor(1, 0.2, 0.2, 0.9)
  g.setLineWidth(2)
  for r = v.r0, v.r1 do
    for c = v.c0, v.c1 do
      for _, lot in ipairs(grid:block(c, r).lots) do g.rectangle("line", lot.x, lot.y, lot.w, lot.d) end
    end
  end
  g.setLineWidth(1)
  g.setColor(1, 1, 1)
end

return Skyline
