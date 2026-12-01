-- Road surfaces in three passes (bases, asphalt, markings) so neighbouring pieces never overpaint each
-- other. Intersections and corners get a full square "plate" so no notch is left where a road turns.
local Theme = require("src.world.theme")
local Skin = require("src.world.skin")

local C, M = Theme.colors, Theme.markings
local Roads = {}

local function rectOf(axis, coord, start, a, b, o1, o2)
  if axis == "v" then return coord + o1, start + a, o2 - o1, b - a end
  return start + a, coord + o1, b - a, o2 - o1
end

local function strip(g, axis, coord, start, a, b, o1, o2)
  if b <= a or o2 <= o1 then return end
  local x, y, w, h = rectOf(axis, coord, start, a, b, o1, o2)
  g.rectangle("fill", x, y, w, h)
end

-- Fill with the texture when there is one, else the placeholder colour.
local function paint(g, texName, color, x, y, w, h)
  if texName then
    g.setColor(1, 1, 1, 1)
    if Skin.tile(g, texName, x, y, w, h, Theme.tileSize) then return end
  end
  g.setColor(color)
  g.rectangle("fill", x, y, w, h)
end

local function roadTex(class) return string.format(Theme.textures.road, class) end

local function segFrame(grid, seg)
  if seg.axis == "v" then return seg.line * grid.cw, seg.index * grid.ch, grid.ch end
  return seg.line * grid.ch, seg.index * grid.cw, grid.cw
end

local function nodeOf(seg, atEnd)
  if seg.axis == "v" then return seg.line, seg.index + (atEnd and 1 or 0) end
  return seg.index + (atEnd and 1 or 0), seg.line
end

-- ---------------------------------------------------------------- segments
local function segBase(g, grid, seg)
  local coord, start, len = segFrame(grid, seg)
  local w = seg.width
  if seg.bridge then
    local e = Theme.deckExtra
    g.setColor(C.shadow)
    strip(g, seg.axis, coord + 10, start + 12, 0, len, -w / 2 - e, w / 2 + e)
    paint(g, nil, C.deck, rectOf(seg.axis, coord, start, 0, len, -w / 2 - e, w / 2 + e))
  elseif seg.shore then
    local e = Theme.seawallExtra
    paint(g, Theme.textures.seawall, C.seawall, rectOf(seg.axis, coord, start, 0, len, -w / 2 - e, w / 2 + e))
  end
end

local function segAsphalt(g, grid, seg)
  local coord, start, len = segFrame(grid, seg)
  local w = seg.width
  paint(g, roadTex(seg.class), C.asphalt, rectOf(seg.axis, coord, start, 0, len, -w / 2, w / 2))
  if seg.bridge then
    g.setColor(C.rail)
    strip(g, seg.axis, coord, start, 0, len, -w / 2 - Theme.deckExtra, -w / 2 - 3)
    strip(g, seg.axis, coord, start, 0, len, w / 2 + 3, w / 2 + Theme.deckExtra)
  end
end

local function segMarkings(g, grid, seg)
  local coord, start, len = segFrame(grid, seg)
  local axis, w = seg.axis, seg.width
  local perp = axis == "v" and "h" or "v"
  local k0, m0 = nodeOf(seg, false)
  local k1, m1 = nodeOf(seg, true)
  local pw0, pw1 = grid:nodeWidth(perp, k0, m0), grid:nodeWidth(perp, k1, m1)
  local d0, d1 = pw0 / 2 + 4, pw1 / 2 + 4
  local zebra = seg.class ~= "bridge"
  local depth, step = M.crosswalkDepth, M.stripe + M.stripeGap

  if zebra then
    g.setColor(C.white[1], C.white[2], C.white[3], 0.85)
    for _, e in ipairs({ { pw0, d0, false }, { pw1, d1, true } }) do
      if e[1] > 0 then
        local a = e[3] and (len - e[2] - depth) or e[2]
        for o = -w / 2 + M.stripeGap / 2, w / 2 - M.stripe - M.stripeGap / 2, step do
          strip(g, axis, coord, start, a, a + depth, o, o + M.stripe)
        end
        -- stop line across the incoming half of the road (traffic keeps right)
        local pos = e[3] and (len - e[2] - depth - M.stopGap - M.stopLine) or (e[2] + depth + M.stopGap)
        local o1, o2
        if axis == "v" then
          if e[3] then o1, o2 = -w / 2, 0 else o1, o2 = 0, w / 2 end
        else
          if e[3] then o1, o2 = 0, w / 2 else o1, o2 = -w / 2, 0 end
        end
        strip(g, axis, coord, start, pos, pos + M.stopLine, o1, o2)
      end
    end
  end

  local clear = depth + M.stopGap + M.stopLine + M.stopGap
  local a0 = (pw0 > 0 and zebra) and (d0 + clear) or 8
  local a1 = len - ((pw1 > 0 and zebra) and (d1 + clear) or 8)
  g.setColor(C.yellow)
  strip(g, axis, coord, start, a0, a1, -M.centreGap, -M.centreGap / 2)
  strip(g, axis, coord, start, a0, a1, M.centreGap / 2, M.centreGap)
  if seg.lanes >= 2 then
    g.setColor(C.white[1], C.white[2], C.white[3], 0.8)
    for a = a0, a1 - M.dashLength, M.dashPeriod do
      strip(g, axis, coord, start, a, a + M.dashLength, -M.laneOffset - 1.5, -M.laneOffset + 1.5)
      strip(g, axis, coord, start, a, a + M.dashLength, M.laneOffset - 1.5, M.laneOffset + 1.5)
    end
  end
end

-- ---------------------------------------------------------------- node plates (intersections and corners)
local function nodePlate(grid, k, m)
  local vw, hw = grid:nodeWidth("v", k, m), grid:nodeWidth("h", k, m)
  if vw == 0 or hw == 0 then return nil end
  local a, b, c, d = grid:segH(m, k - 1), grid:segH(m, k), grid:segV(k, m - 1), grid:segV(k, m)
  local shore = (a and a.shore) or (b and b.shore) or (c and c.shore) or (d and d.shore)
  local bridge = (a and a.bridge) or (b and b.bridge) or (c and c.bridge) or (d and d.bridge)
  local widest
  for _, s in ipairs({ a or false, b or false, c or false, d or false }) do
    if s and (not widest or s.width > widest.width) then widest = s end
  end
  return { x = k * grid.cw, y = m * grid.ch, vw = vw, hw = hw, shore = shore, bridge = bridge, class = widest and widest.class or "street" }
end

local function plateBase(g, p)
  if p.bridge then
    local e = Theme.deckExtra
    paint(g, nil, C.deck, p.x - p.vw / 2 - e, p.y - p.hw / 2 - e, p.vw + 2 * e, p.hw + 2 * e)
  elseif p.shore then
    local e = Theme.seawallExtra
    paint(g, Theme.textures.seawall, C.seawall, p.x - p.vw / 2 - e, p.y - p.hw / 2 - e, p.vw + 2 * e, p.hw + 2 * e)
  end
end

local function plateAsphalt(g, p)
  paint(g, roadTex(p.class), C.asphalt, p.x - p.vw / 2, p.y - p.hw / 2, p.vw, p.hw)
end

-- ---------------------------------------------------------------- public
function Roads.draw(g, grid, v)
  local segs, plates = {}, {}
  for m = v.r0, v.r1 + 1 do
    for c = v.c0, v.c1 do local s = grid:segH(m, c); if s then segs[#segs + 1] = s end end
  end
  for k = v.c0, v.c1 + 1 do
    for r = v.r0, v.r1 do local s = grid:segV(k, r); if s then segs[#segs + 1] = s end end
  end
  for m = v.r0, v.r1 + 1 do
    for k = v.c0, v.c1 + 1 do
      local p = nodePlate(grid, k, m)
      if p then plates[#plates + 1] = p end
    end
  end
  for _, s in ipairs(segs) do segBase(g, grid, s) end
  for _, p in ipairs(plates) do plateBase(g, p) end
  for _, s in ipairs(segs) do segAsphalt(g, grid, s) end
  for _, p in ipairs(plates) do plateAsphalt(g, p) end
  for _, s in ipairs(segs) do segMarkings(g, grid, s) end
end

return Roads
