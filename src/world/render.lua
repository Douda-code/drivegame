-- World drawing, in two passes so cars and people sit correctly under tall buildings:
--   drawGround: water, land, roads, markings, crosswalks, trees, alleys
--   drawSkyline: buildings and bridge pylons with parallax (they cover whatever is below them)
local Grid = require("src.world.grid")
local hash = Grid.hash

local Render = {}

local PARALLAX = 1 / 2000   -- how strongly roofs are pushed away from the camera per height unit

local COLOR = {
  water = { 0.09, 0.19, 0.29 }, ripple = { 0.22, 0.38, 0.52, 0.55 },
  asphalt = { 0.17, 0.18, 0.20 }, alley = { 0.14, 0.15, 0.17 },
  seawall = { 0.36, 0.37, 0.39 }, deck = { 0.30, 0.31, 0.33 }, rail = { 0.55, 0.56, 0.58 },
  yellow = { 0.92, 0.78, 0.22 }, white = { 0.88, 0.88, 0.84 }, curb = { 0.28, 0.28, 0.30, 0.9 },
  shadow = { 0, 0, 0, 0.28 },
}
local FILL = {
  manhattan = { 0.46, 0.46, 0.47 }, bronx = { 0.45, 0.45, 0.44 }, brooklyn = { 0.47, 0.44, 0.42 },
  queens = { 0.48, 0.48, 0.46 }, nj = { 0.44, 0.45, 0.46 }, staten = { 0.34, 0.45, 0.30 },
  li = { 0.38, 0.47, 0.33 }, park = { 0.22, 0.42, 0.24 }, forest = { 0.11, 0.26, 0.15 },
}
local URBAN = { manhattan = true, bronx = true, brooklyn = true, queens = true, nj = true }

-- ---------------------------------------------------------------- helpers
local function strip(g, axis, coord, start, a, b, o1, o2)
  if b <= a or o2 <= o1 then return end
  if axis == "v" then g.rectangle("fill", coord + o1, start + a, o2 - o1, b - a)
  else g.rectangle("fill", start + a, coord + o1, b - a, o2 - o1) end
end

local function segFrame(grid, seg)
  if seg.axis == "v" then return seg.line * grid.cw, seg.index * grid.ch, grid.ch end
  return seg.line * grid.ch, seg.index * grid.cw, grid.cw
end

local function nodeOf(seg, atEnd)
  if seg.axis == "v" then return seg.line, seg.index + (atEnd and 1 or 0) end
  return seg.index + (atEnd and 1 or 0), seg.line
end

local function visibleRange(grid, cam, vw, vh, margin)
  local cw, ch = grid.cw, grid.ch
  return math.floor((cam.x - vw / 2) / cw) - margin, math.floor((cam.y - vh / 2) / ch) - margin,
         math.floor((cam.x + vw / 2) / cw) + margin, math.floor((cam.y + vh / 2) / ch) + margin
end

-- ---------------------------------------------------------------- roads
local function drawBase(g, grid, seg)      -- bridge deck / seawall under the asphalt
  local coord, start, len = segFrame(grid, seg)
  local w = seg.width
  if seg.bridge then
    g.setColor(COLOR.shadow)
    strip(g, seg.axis, coord + 10, start + 12, 0, len, -w / 2 - 8, w / 2 + 8)
    g.setColor(COLOR.deck)
    strip(g, seg.axis, coord, start, 0, len, -w / 2 - 8, w / 2 + 8)
  elseif seg.shore then
    g.setColor(COLOR.seawall)
    strip(g, seg.axis, coord, start, 0, len, -w / 2 - 10, w / 2 + 10)
  end
end

local function drawAsphalt(g, grid, seg)
  local coord, start, len = segFrame(grid, seg)
  g.setColor(COLOR.asphalt)
  strip(g, seg.axis, coord, start, 0, len, -seg.width / 2, seg.width / 2)
  if seg.bridge then
    g.setColor(COLOR.rail)
    strip(g, seg.axis, coord, start, 0, len, -seg.width / 2 - 8, -seg.width / 2 - 3)
    strip(g, seg.axis, coord, start, 0, len, seg.width / 2 + 3, seg.width / 2 + 8)
  end
end

local function drawMarkings(g, grid, seg)
  local coord, start, len = segFrame(grid, seg)
  local axis, w = seg.axis, seg.width
  local perp = axis == "v" and "h" or "v"
  local k0, m0 = nodeOf(seg, false)
  local k1, m1 = nodeOf(seg, true)
  local pw0, pw1 = grid:nodeWidth(perp, k0, m0), grid:nodeWidth(perp, k1, m1)
  local d0, d1 = pw0 / 2 + 4, pw1 / 2 + 4
  local zebra = seg.class ~= "bridge"

  -- crosswalk (zebra) and stop line at each real intersection
  if zebra then
    g.setColor(COLOR.white[1], COLOR.white[2], COLOR.white[3], 0.85)
    for _, e in ipairs({ { pw0, d0, false }, { pw1, d1, true } }) do
      if e[1] > 0 then
        local a = e[3] and (len - e[2] - 20) or e[2]
        for o = -w / 2 + 5, w / 2 - 15, 20 do strip(g, axis, coord, start, a, a + 20, o, o + 10) end
        -- stop line across the incoming half of the road (traffic keeps right)
        local pos = e[3] and (len - e[2] - 20 - 8 - 5) or (e[2] + 20 + 8)
        local o1, o2
        if axis == "v" then
          if e[3] then o1, o2 = -w / 2, 0 else o1, o2 = 0, w / 2 end
        else
          if e[3] then o1, o2 = 0, w / 2 else o1, o2 = -w / 2, 0 end
        end
        strip(g, axis, coord, start, pos, pos + 5, o1, o2)
      end
    end
  end

  -- centre line and lane dashes between the intersection zones
  local a0 = (pw0 > 0 and zebra) and (d0 + 41) or 8
  local a1 = len - ((pw1 > 0 and zebra) and (d1 + 41) or 8)
  g.setColor(COLOR.yellow)
  strip(g, axis, coord, start, a0, a1, -4, -2)
  strip(g, axis, coord, start, a0, a1, 2, 4)
  if seg.lanes >= 2 then
    g.setColor(COLOR.white[1], COLOR.white[2], COLOR.white[3], 0.8)
    for a = a0, a1 - 26, 48 do
      strip(g, axis, coord, start, a, a + 26, -Grid.LANE - 1.5, -Grid.LANE + 1.5)
      strip(g, axis, coord, start, a, a + 26, Grid.LANE - 1.5, Grid.LANE + 1.5)
    end
  end
end

-- ---------------------------------------------------------------- trees
local function drawTrees(g, trees)
  for _, t in ipairs(trees) do
    g.setColor(0, 0, 0, 0.25)
    g.circle("fill", t.x + 3, t.y + 4, t.r)
    g.setColor(0.10 + t.tone * 0.08, 0.30 + t.tone * 0.18, 0.13 + t.tone * 0.08)
    g.circle("fill", t.x, t.y, t.r)
    g.setColor(0.28, 0.55 + t.tone * 0.1, 0.25, 0.55)
    g.circle("fill", t.x - t.r * 0.25, t.y - t.r * 0.25, t.r * 0.55)
  end
end

-- ---------------------------------------------------------------- ground pass
function Render.drawGround(g, grid, cam, vw, vh)
  local c0, r0, c1, r1 = visibleRange(grid, cam, vw, vh, 1)
  local cw, ch = grid.cw, grid.ch
  local time = (love.timer and love.timer.getTime and love.timer.getTime()) or 0

  -- water everywhere first, with slow ripples
  g.setColor(COLOR.water)
  g.rectangle("fill", cam.x - vw / 2 - 4, cam.y - vh / 2 - 4, vw + 8, vh + 8)
  for r = r0, r1 do
    for c = c0, c1 do
      if grid:typeAt(c, r) == "water" then
        g.setColor(COLOR.ripple)
        for i = 1, 5 do
          local hx, hy = hash(c, r, i), hash(c, r, i + 9)
          local x = c * cw + ((hx * cw + time * (5 + hy * 9)) % cw)
          g.rectangle("fill", x, r * ch + hy * ch, 24 + hx * 40, 2)
        end
      end
    end
  end

  -- land, curbs
  for r = r0, r1 do
    for c = c0, c1 do
      local t = grid:typeAt(c, r)
      local fill = FILL[t]
      if fill then
        g.setColor(fill)
        g.rectangle("fill", c * cw, r * ch, cw + 1, ch + 1)
      end
    end
  end

  -- roads in three passes so neighbouring segments never overpaint each other's surface
  local segs = {}
  for m = r0, r1 + 1 do
    for c = c0, c1 do local s = grid:segH(m, c); if s then segs[#segs + 1] = s end end
  end
  for k = c0, c1 + 1 do
    for r = r0, r1 do local s = grid:segV(k, r); if s then segs[#segs + 1] = s end end
  end
  for _, s in ipairs(segs) do drawBase(g, grid, s) end
  for _, s in ipairs(segs) do drawAsphalt(g, grid, s) end
  for _, s in ipairs(segs) do drawMarkings(g, grid, s) end

  -- curbs, alleys, trees
  g.setLineWidth(2)
  for r = r0, r1 do
    for c = c0, c1 do
      local b = grid:block(c, r)
      if URBAN[b.type] or b.type == "staten" or b.type == "li" then
        g.setColor(COLOR.curb)
        g.rectangle("line", b.rect.x, b.rect.y, b.rect.w, b.rect.h)
      end
      if b.alley then
        g.setColor(COLOR.alley)
        g.rectangle("fill", b.alley.x, b.alley.y, b.alley.w, b.alley.h)
      end
    end
  end
  g.setLineWidth(1)
  for r = r0, r1 do
    for c = c0, c1 do
      local b = grid:block(c, r)
      if b.trees then drawTrees(g, b.trees) end
    end
  end
  g.setColor(1, 1, 1)
end

-- ---------------------------------------------------------------- skyline pass
local function shade(c, f) return c[1] * f, c[2] * f, c[3] * f end

local function drawBuilding(g, b, cx, cy)
  local k = b.h * PARALLAX
  local x1, y1, x2, y2 = b.x, b.y, b.x + b.w, b.y + b.d
  local function lift(px, py) return px + (px - cx) * k, py + (py - cy) * k end
  local rx1, ry1 = lift(x1, y1)
  local rx2, ry2 = lift(x2, y1)
  local rx3, ry3 = lift(x2, y2)
  local rx4, ry4 = lift(x1, y2)
  local floors = math.min(14, math.floor(b.h / 55))

  local function wall(ax, ay, bx, by, rax, ray, rbx, rby, f)
    g.setColor(shade(b.color, f))
    g.polygon("fill", ax, ay, bx, by, rbx, rby, rax, ray)
    if floors > 1 then
      g.setColor(0, 0, 0, 0.18)
      for i = 1, floors - 1 do
        local t = i / floors
        g.line(ax + (rax - ax) * t, ay + (ray - ay) * t, bx + (rbx - bx) * t, by + (rby - by) * t)
      end
    end
  end

  if cy < y1 then wall(x1, y1, x2, y1, rx1, ry1, rx2, ry2, 0.72) end       -- north wall faces the camera
  if cy > y2 then wall(x1, y2, x2, y2, rx4, ry4, rx3, ry3, 0.72) end       -- south
  if cx < x1 then wall(x1, y1, x1, y2, rx1, ry1, rx4, ry4, 0.56) end       -- west
  if cx > x2 then wall(x2, y1, x2, y2, rx2, ry2, rx3, ry3, 0.56) end       -- east
  g.setColor(shade(b.color, b.tower and 1.0 or 1.06))
  g.polygon("fill", rx1, ry1, rx2, ry2, rx3, ry3, rx4, ry4)
end

function Render.drawSkyline(g, grid, cam, vw, vh)
  local c0, r0, c1, r1 = visibleRange(grid, cam, vw, vh, 1)
  local list = {}
  for r = r0, r1 do
    for c = c0, c1 do
      for _, lot in ipairs(grid:block(c, r).lots) do list[#list + 1] = lot end
    end
  end
  local left, right = cam.x - vw / 2 - 200, cam.x + vw / 2 + 200
  local top, bottom = cam.y - vh / 2 - 200, cam.y + vh / 2 + 200
  for _, t in ipairs(grid.towers) do
    if t.x > left and t.x < right and t.y > top and t.y < bottom then list[#list + 1] = t end
  end
  local function dist(b) return (b.x + b.w / 2 - cam.x) ^ 2 + (b.y + b.d / 2 - cam.y) ^ 2 end
  for _, b in ipairs(list) do b.dist = dist(b) end
  table.sort(list, function(a, b) return a.dist > b.dist end)   -- far first
  for _, b in ipairs(list) do drawBuilding(g, b, cam.x, cam.y) end
  g.setColor(1, 1, 1)
end

-- Debug: building footprints.
function Render.drawCollisionRects(g, grid, cam, vw, vh)
  local c0, r0, c1, r1 = visibleRange(grid, cam, vw, vh, 1)
  g.setColor(1, 0.2, 0.2, 0.9)
  g.setLineWidth(2)
  for r = r0, r1 do
    for c = c0, c1 do
      for _, lot in ipairs(grid:block(c, r).lots) do g.rectangle("line", lot.x, lot.y, lot.w, lot.d) end
    end
  end
  g.setLineWidth(1)
  g.setColor(1, 1, 1)
end

Render.visibleRange = visibleRange
return Render
