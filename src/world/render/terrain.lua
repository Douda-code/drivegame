-- Water, land, and block decoration (curbs, alleys, trees).
local Theme = require("src.world.theme")
local Skin = require("src.world.skin")
local Districts = require("src.world.districts")
local Grid = require("src.world.grid")

local hash = Grid.hash
local C = Theme.colors
local Terrain = {}

function Terrain.drawWater(g, grid, v)
  local x, y, w, h = v.cam.x - v.vw / 2 - 4, v.cam.y - v.vh / 2 - 4, v.vw + 8, v.vh + 8
  g.setColor(C.water)
  g.rectangle("fill", x, y, w, h)
  g.setColor(1, 1, 1)
  if Skin.tile(g, Theme.textures.water, x, y, w, h, Theme.tileSize, v.time * 6, v.time * 3) then return end

  -- placeholder: slow ripples
  local cw, ch = grid.cw, grid.ch
  g.setColor(C.ripple)
  for r = v.r0, v.r1 do
    for c = v.c0, v.c1 do
      if grid:typeAt(c, r) == "water" then
        for i = 1, 5 do
          local hx, hy = hash(c, r, i), hash(c, r, i + 9)
          local rx = c * cw + ((hx * cw + v.time * (5 + hy * 9)) % cw)
          g.rectangle("fill", rx, r * ch + hy * ch, 24 + hx * 40, 2)
        end
      end
    end
  end
end

function Terrain.drawLand(g, grid, v)
  local cw, ch = grid.cw, grid.ch
  for r = v.r0, v.r1 do
    for c = v.c0, v.c1 do
      local t = grid:typeAt(c, r)
      local fill = Theme.ground[t]
      if fill then
        g.setColor(1, 1, 1)
        if not Skin.tile(g, string.format(Theme.textures.ground, t), c * cw, r * ch, cw + 1, ch + 1, Theme.tileSize) then
          g.setColor(fill)
          g.rectangle("fill", c * cw, r * ch, cw + 1, ch + 1)
        end
      end
    end
  end
end

local function drawTrees(g, trees)
  for _, t in ipairs(trees) do
    g.setColor(0, 0, 0, 0.25)
    g.circle("fill", t.x + 3, t.y + 4, t.r)
    g.setColor(1, 1, 1)
    if not Skin.sprite(g, Theme.textures.tree, t.x, t.y, t.r * 2.4) then
      g.setColor(0.10 + t.tone * 0.08, 0.30 + t.tone * 0.18, 0.13 + t.tone * 0.08)
      g.circle("fill", t.x, t.y, t.r)
      g.setColor(0.28, 0.55 + t.tone * 0.1, 0.25, 0.55)
      g.circle("fill", t.x - t.r * 0.25, t.y - t.r * 0.25, t.r * 0.55)
    end
  end
end

function Terrain.drawDecor(g, grid, v)
  g.setLineWidth(2)
  for r = v.r0, v.r1 do
    for c = v.c0, v.c1 do
      local b = grid:block(c, r)
      local profile = Districts[b.type]
      if profile and profile.curb then
        g.setColor(C.curb)
        g.rectangle("line", b.rect.x, b.rect.y, b.rect.w, b.rect.h)
      end
      if b.alley then
        g.setColor(1, 1, 1)
        if not Skin.tile(g, Theme.textures.alley, b.alley.x, b.alley.y, b.alley.w, b.alley.h, Theme.tileSize) then
          g.setColor(C.alley)
          g.rectangle("fill", b.alley.x, b.alley.y, b.alley.w, b.alley.h)
        end
      end
    end
  end
  g.setLineWidth(1)
  for r = v.r0, v.r1 do
    for c = v.c0, v.c1 do
      local b = grid:block(c, r)
      if b.trees then drawTrees(g, b.trees) end
    end
  end
end

return Terrain
