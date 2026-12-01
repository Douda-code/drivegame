-- City model derived from map_data.lua. Pure logic (no drawing), so it is easy to test and reuse
-- for traffic, GPS routing and missions later.
--
-- Space: world px. Cell (c, r) is one block. Vertical road lines run at x = k * cellW,
-- horizontal road lines at y = m * cellH, so a road segment connects two intersections.
--   roadV[k][r] = segment on vertical line k, row r      (N-S "avenues")
--   roadH[m][c] = segment on horizontal line m, column c (E-W "streets")
local Data = require("src.world.map_data")
local Config = require("src.world.config")
local Districts = require("src.world.districts")

local Grid = {}
Grid.__index = Grid

Grid.LANE = Config.LANE
Grid.SIDEWALK = Config.SIDEWALK
Grid.ALLEY = Config.ALLEY

local CLASSES = Config.roadClasses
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
  if axis == "v" and Config.allAvenueDistricts[district] then return "avenue" end   -- N-S lines are avenues
  if line % Config.avenueEvery[axis] == 0 then return "avenue" end                   -- every Nth line is a main road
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
  local profile = Districts[t]

  if profile and profile.trees and t == "forest" then
    info.trees = self:scatterTrees(rect, profile.trees, c, r)
  elseif profile and profile.trees then
    -- keep a sidewalk only on sides that actually have a road; merged parks run edge to edge
    local function inset(seg) return seg and S or 0 end
    local l, rt = inset(self:segV(c, r)), inset(self:segV(c + 1, r))
    local tp, bt = inset(self:segH(r, c)), inset(self:segH(r + 1, c))
    info.trees = self:scatterTrees({ x = rect.x + l, y = rect.y + tp, w = rect.w - l - rt, h = rect.h - tp - bt }, profile.trees, c, r)
  elseif profile and profile.buildings and inner.w > 0 and inner.h > 0 then
    if profile.buildings == "houses" then self:buildHouses(info, profile) else self:buildRows(info, profile) end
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
        tone = hash(c + i, r + si, 30), district = info.type,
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
          tone = hash(c + i * 3, r + j, 54), district = info.type,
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
        self.towers[#self.towers + 1] = { x = cx - 14, y = cy - 14, w = 28, d = 28, h = 520, tower = true }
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
  local nk, nm = math.floor(x / cw + 0.5), math.floor(y / ch + 0.5)
  local vw, hw = self:nodeWidth("v", nk, nm), self:nodeWidth("h", nk, nm)
  if vw > 0 and hw > 0 and math.abs(x - nk * cw) <= vw / 2 and math.abs(y - nm * ch) <= hw / 2 then
    return true, { class = "node", width = math.max(vw, hw) }       -- intersection / corner square
  end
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
