-- City model derived from map_data.lua. Pure logic (no drawing), so it is easy to test and reuse
-- for traffic, GPS routing and missions later.
--
-- Space: world px. Cell (c, r) is one block. Vertical road lines run at x = k * cellW,
-- horizontal road lines at y = m * cellH, so a road segment connects two intersections.
--   roadV[k][r] = segment on vertical line k, row r      (N-S "avenues")
--   roadH[m][c] = segment on horizontal line m, column c (E-W "streets")
local Data = require("src.world.map_data")

local Grid = {}
Grid.__index = Grid

Grid.LANE = 56        -- one traffic lane (the car is 32 px wide)
Grid.SIDEWALK = 36
Grid.ALLEY = 64

local CLASSES = {
  avenue = { lanes = 2, width = 56 * 4 },   -- 2 lanes each way
  street = { lanes = 1, width = 56 * 2 },   -- 1 lane each way
  alley  = { lanes = 1, width = 64 },
  bridge = { lanes = 2, width = 56 * 4 },
}
Grid.CLASSES = CLASSES

local TYPES = {
  ["~"] = "water", M = "manhattan", X = "bronx", K = "brooklyn", Q = "queens",
  S = "staten", J = "nj", L = "li", p = "park", F = "forest",
}
local HAS_ROADS = {
  manhattan = true, bronx = true, brooklyn = true, queens = true,
  staten = true, nj = true, li = true, park = true,
}

local function hash(a, b, c)
  local n = math.sin(a * 127.1 + b * 311.7 + (c or 0) * 74.7) * 43758.5453
  return n - math.floor(n)
end
Grid.hash = hash

local function lerp(a, b, t) return a + (b - a) * t end
local function pick(list, t) return list[math.min(#list, math.floor(t * #list) + 1)] end

-- Building style per district. heights are "height units" (the renderer turns them into parallax).
local PROFILES = {
  manhattan = {
    heights = { 420, 1100 }, bias = 2.0, lotW = { 150, 260 }, alley = 0.30,
    colors = { { 0.42, 0.48, 0.56 }, { 0.58, 0.62, 0.66 }, { 0.66, 0.60, 0.52 }, { 0.30, 0.36, 0.44 }, { 0.72, 0.70, 0.64 } },
  },
  bronx = {
    heights = { 140, 380 }, bias = 1.4, lotW = { 140, 240 }, alley = 0.20,
    colors = { { 0.55, 0.40, 0.32 }, { 0.50, 0.48, 0.44 }, { 0.45, 0.42, 0.40 } },
  },
  brooklyn = {
    heights = { 120, 300 }, bias = 1.2, lotW = { 110, 190 }, alley = 0.45,
    colors = { { 0.50, 0.33, 0.26 }, { 0.58, 0.38, 0.30 }, { 0.46, 0.30, 0.28 }, { 0.62, 0.32, 0.26 } },
  },
  queens = {
    heights = { 70, 220 }, bias = 1.3, lotW = { 200, 340 }, alley = 0.10,
    colors = { { 0.66, 0.62, 0.54 }, { 0.58, 0.60, 0.56 }, { 0.70, 0.64, 0.52 } },
  },
  nj = {
    heights = { 60, 220 }, bias = 1.5, lotW = { 200, 320 }, alley = 0,
    colors = { { 0.52, 0.54, 0.58 }, { 0.60, 0.58, 0.54 } },
  },
  staten = {
    houses = true, houseSize = 70, heights = { 40, 90 },
    colors = { { 0.72, 0.62, 0.52 }, { 0.60, 0.68, 0.62 }, { 0.74, 0.70, 0.58 } },
  },
  li = {
    houses = true, houseSize = 76, heights = { 36, 80 },
    colors = { { 0.74, 0.70, 0.60 }, { 0.62, 0.66, 0.72 }, { 0.70, 0.60, 0.56 } },
  },
}
Grid.PROFILES = PROFILES

function Grid.new()
  local self = setmetatable({}, Grid)
  self.data = Data
  self.cw, self.ch = Data.cellW, Data.cellH
  self.rowsData = Data.rows
  self.rows, self.cols = #Data.rows, #Data.rows[1]
  self.width, self.height = self.cols * self.cw, self.rows * self.ch
  self.bridgeSet = {}
  for _, b in ipairs(Data.bridges) do
    for i = b.from, b.to do self.bridgeSet[b.axis .. ":" .. b.line .. ":" .. i] = b.name end
  end
  self:buildRoads()
  self:buildPylons()
  self.blocks = {}
  return self
end

-- ---------------------------------------------------------------- cells & roads
function Grid:typeAt(c, r)
  if r < 0 or r >= self.rows or c < 0 or c >= self.cols then return "water" end
  return TYPES[self.rowsData[r + 1]:sub(c + 1, c + 1)] or "water"
end

function Grid:cellAt(x, y)
  return math.floor(x / self.cw), math.floor(y / self.ch)
end

-- Prefer a real district over a park so a road beside a park keeps its neighbour's class.
local function roadType(a, b)
  if a == "park" and b == "park" then return nil end   -- neighbouring park blocks merge into one big park
  if HAS_ROADS[a] and a ~= "park" then return a end
  if HAS_ROADS[b] and b ~= "park" then return b end
  if HAS_ROADS[a] or HAS_ROADS[b] then return "park" end
  return nil
end

local function pickClass(axis, line, district)
  if axis == "v" then                              -- N-S lines are avenues
    if district == "manhattan" or district == "bronx" then return "avenue" end
    if line % 3 == 0 then return "avenue" end
    return "street"
  end
  if line % 4 == 0 then return "avenue" end        -- every 4th cross street is a main street
  return "street"
end

function Grid:makeSegment(axis, line, index, a, b)
  local bridgeName = self.bridgeSet[axis .. ":" .. line .. ":" .. index]
  local district = roadType(a, b)
  if not district and not bridgeName then return nil end
  local class = bridgeName and "bridge" or pickClass(axis, line, district)
  local info = CLASSES[class]
  return {
    axis = axis, line = line, index = index, class = class,
    width = info.width, lanes = info.lanes,
    bridge = bridgeName ~= nil, name = bridgeName,
    shore = (a == "water" or b == "water") and not bridgeName,
    district = district,
  }
end

function Grid:buildRoads()
  self.roadH, self.roadV = {}, {}
  for m = 0, self.rows do
    local line = {}
    for c = 0, self.cols - 1 do
      line[c] = self:makeSegment("h", m, c, self:typeAt(c, m - 1), self:typeAt(c, m))
    end
    self.roadH[m] = line
  end
  for k = 0, self.cols do
    local line = {}
    for r = 0, self.rows - 1 do
      line[r] = self:makeSegment("v", k, r, self:typeAt(k - 1, r), self:typeAt(k, r))
    end
    self.roadV[k] = line
  end
end

function Grid:segH(m, c) local line = self.roadH[m]; return line and line[c] end
function Grid:segV(k, r) local line = self.roadV[k]; return line and line[r] end

-- Widest road of `axis` touching the intersection of vertical line k and horizontal line m.
function Grid:nodeWidth(axis, k, m)
  local a, b
  if axis == "h" then a, b = self:segH(m, k - 1), self:segH(m, k)
  else a, b = self:segV(k, m - 1), self:segV(k, m) end
  return math.max(a and a.width or 0, b and b.width or 0)
end

-- ---------------------------------------------------------------- blocks, lots, trees
local ZERO = { width = 0 }

function Grid:blockRect(c, r)
  local wl = (self:segV(c, r) or ZERO).width
  local wr = (self:segV(c + 1, r) or ZERO).width
  local wt = (self:segH(r, c) or ZERO).width
  local wb = (self:segH(r + 1, c) or ZERO).width
  return {
    x = c * self.cw + wl / 2, y = r * self.ch + wt / 2,
    w = self.cw - (wl + wr) / 2, h = self.ch - (wt + wb) / 2,
  }
end

function Grid:scatterTrees(rect, count, c, r)
  local trees = {}
  for i = 1, count do
    trees[i] = {
      x = rect.x + 12 + hash(c * 13 + i, r * 7 + i * 3, 40) * (rect.w - 24),
      y = rect.y + 12 + hash(c * 5 + i * 2, r * 11 + i, 41) * (rect.h - 24),
      r = lerp(10, 22, hash(c + i, r * 3 + i, 42)),
      tone = hash(c * 3 + i, r + i * 5, 43),
    }
  end
  return trees
end

function Grid:buildBlock(c, r)
  local t = self:typeAt(c, r)
  local rect = self:blockRect(c, r)
  local S = Grid.SIDEWALK
  local inner = { x = rect.x + S, y = rect.y + S, w = rect.w - 2 * S, h = rect.h - 2 * S }
  local info = { c = c, r = r, type = t, rect = rect, inner = inner, lots = {} }
  local profile = PROFILES[t]

  if t == "forest" then
    info.trees = self:scatterTrees(rect, 150, c, r)
  elseif t == "park" then
    -- keep a sidewalk only on sides that actually have a road; merged parks run edge to edge
    local function inset(seg) return seg and S or 0 end
    local l, rt = inset(self:segV(c, r)), inset(self:segV(c + 1, r))
    local tp, bt = inset(self:segH(r, c)), inset(self:segH(r + 1, c))
    info.trees = self:scatterTrees({ x = rect.x + l, y = rect.y + tp, w = rect.w - l - rt, h = rect.h - tp - bt }, 34, c, r)
  elseif profile and inner.w > 0 and inner.h > 0 then
    if profile.houses then self:buildHouses(info, profile) else self:buildRows(info, profile) end
  end
  return info
end

-- Rows of towers/walk-ups along the block, optionally split by a N-S alley.
function Grid:buildRows(info, profile)
  local inner, c, r = info.inner, info.c, info.r
  local x0, x1 = inner.x, inner.x + inner.w
  local spans
  if profile.alley and hash(c, r, 7) < profile.alley and inner.w > 380 then
    local ax = (x0 + x1) / 2
    info.alley = { x = ax - Grid.ALLEY / 2, y = info.rect.y, w = Grid.ALLEY, h = info.rect.h }
    spans = { { x0, ax - Grid.ALLEY / 2 - 8 }, { ax + Grid.ALLEY / 2 + 8, x1 } }
  else
    spans = { { x0, x1 } }
  end
  for si, span in ipairs(spans) do
    local width = span[2] - span[1]
    local target = lerp(profile.lotW[1], profile.lotW[2], hash(c, r, 10 + si))
    local n = math.max(1, math.floor(width / target + 0.5))
    local gap = 8
    local lw = (width - gap * (n - 1)) / n
    for i = 1, n do
      local hr = hash(c * 7 + i, r * 5 + si, 20)
      info.lots[#info.lots + 1] = {
        x = span[1] + (i - 1) * (lw + gap), y = inner.y, w = lw, d = inner.h,
        h = lerp(profile.heights[1], profile.heights[2], hr ^ profile.bias),
        color = pick(profile.colors, hash(c + i, r + si, 30)),
        district = info.type,
      }
    end
  end
end

-- Small detached houses on a loose grid (Staten Island, Long Island).
function Grid:buildHouses(info, profile)
  local inner, c, r = info.inner, info.c, info.r
  local size, pitch = profile.houseSize, profile.houseSize + 30
  local nx, ny = math.floor(inner.w / pitch), math.floor(inner.h / pitch)
  local ox = inner.x + (inner.w - nx * pitch) / 2
  local oy = inner.y + (inner.h - ny * pitch) / 2
  for j = 0, ny - 1 do
    for i = 0, nx - 1 do
      if hash(c * 31 + i, r * 17 + j, 50) > 0.15 then
        local w = size * lerp(0.7, 1.0, hash(c + i, r + j, 51))
        local d = size * lerp(0.7, 1.0, hash(c + i, r * 2 + j, 52))
        info.lots[#info.lots + 1] = {
          x = ox + i * pitch + (pitch - w) / 2, y = oy + j * pitch + (pitch - d) / 2, w = w, d = d,
          h = lerp(profile.heights[1], profile.heights[2], hash(c * 3 + i, r + j * 5, 53)),
          color = pick(profile.colors, hash(c + i * 3, r + j, 54)), district = info.type,
        }
      end
    end
  end
end

function Grid:block(c, r)
  local key = c * 1000 + r
  local info = self.blocks[key]
  if not info then
    info = self:buildBlock(c, r)
    self.blocks[key] = info
  end
  return info
end

-- Tall pylons for the bridges (visual only): two on each side of the deck, at 30% and 70% of the span.
function Grid:buildPylons()
  self.towers = {}
  for _, b in ipairs(Data.bridges) do
    local width = CLASSES.bridge.width
    local len = (b.to - b.from + 1)
    for _, f in ipairs({ 0.3, 0.7 }) do
      for _, side in ipairs({ -1, 1 }) do
        local cx, cy
        if b.axis == "h" then
          cx = (b.from + len * f) * self.cw
          cy = b.line * self.ch + side * (width / 2 + 22)
        else
          cx = b.line * self.cw + side * (width / 2 + 22)
          cy = (b.from + len * f) * self.ch
        end
        self.towers[#self.towers + 1] = { x = cx - 14, y = cy - 14, w = 28, d = 28, h = 520, color = { 0.55, 0.22, 0.16 }, tower = true }
      end
    end
  end
end

-- ---------------------------------------------------------------- queries
function Grid:isRoad(x, y)
  local cw, ch = self.cw, self.ch
  local k = math.floor(x / cw + 0.5)
  local seg = self:segV(k, math.floor(y / ch))
  if seg and math.abs(x - k * cw) <= seg.width / 2 then return true, seg end
  local m = math.floor(y / ch + 0.5)
  seg = self:segH(m, math.floor(x / cw))
  if seg and math.abs(y - m * ch) <= seg.width / 2 then return true, seg end
  local c, r = math.floor(x / cw), math.floor(y / ch)
  local alley = self:block(c, r).alley
  if alley and x >= alley.x and x <= alley.x + alley.w and y >= alley.y and y <= alley.y + alley.h then
    return true, { class = "alley", width = alley.w, axis = "v" }
  end
  return false
end

-- Water, parks and woods are solid unless a road (or bridge) crosses them.
function Grid:terrainBlocked(x, y)
  local t = self:typeAt(self:cellAt(x, y))
  if t == "water" or t == "forest" or t == "park" then
    return not self:isRoad(x, y)
  end
  return false
end

function Grid:districtAt(x, y)
  local c, r = self:cellAt(x, y)
  local onRoad, seg = self:isRoad(x, y)
  if onRoad and seg and seg.bridge then return seg.name, "bridge" end
  for _, a in ipairs(Data.areas) do
    if c >= a.c0 and c <= a.c1 and r >= a.r0 and r <= a.r1 then return a.name, "area" end
  end
  return Data.names[self:typeAt(c, r)] or "", "district"
end

function Grid:spawn()
  local s = Data.spawn
  return s.line * self.cw + s.lane, (s.row + 0.5) * self.ch, -math.pi / 2
end

return Grid
