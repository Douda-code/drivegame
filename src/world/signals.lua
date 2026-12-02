-- Traffic control at intersections: which nodes have a light or a stop sign, and what each light
-- shows right now. Pure logic (no drawing): render/signals.lua draws it, the HUD and later traffic read it.
--   signals:control(k, m)        -> "signal" | "stop" | nil
--   signals:stateAt(k, m, axis)  -> "green" | "yellow" | "red" | "stop" | nil   (axis "v" = N-S traffic, "h" = E-W)
--   signals:ahead(x, y, angle)   -> the nearest control in front of a vehicle, or nil (used by the HUD view)
local Config = require("src.world.config")
local Grid = require("src.world.grid")

local Signals = {}
Signals.__index = Signals

function Signals.new(grid)
  return setmetatable({ grid = grid, time = 0, controls = {} }, Signals)
end

function Signals:update(dt)
  self.time = self.time + dt
end

function Signals:classify(k, m)
  local g = self.grid
  local a, b, c, d = g:segH(m, k - 1), g:segH(m, k), g:segV(k, m - 1), g:segV(k, m)
  local legs = (a and 1 or 0) + (b and 1 or 0) + (c and 1 or 0) + (d and 1 or 0)
  if legs < 3 or not (a or b) or not (c or d) then return nil end   -- corners and dead ends need nothing
  local widest = math.max(g:nodeWidth("v", k, m), g:nodeWidth("h", k, m))
  if widest >= Config.roadClasses.avenue.width then return "signal" end
  return "stop"
end

function Signals:control(k, m)
  local key = k * 1000 + m
  local kind = self.controls[key]
  if kind == nil then
    kind = self:classify(k, m) or false
    self.controls[key] = kind
  end
  return kind or nil
end

function Signals:stateAt(k, m, axis)
  local kind = self:control(k, m)
  if kind == "stop" then return "stop" end
  if kind ~= "signal" then return nil end
  local T = Config.signals
  local half = T.green + T.yellow + T.allRed          -- one road's turn, including the all-red gap
  local cycle = half * 2
  local t = (self.time + Grid.hash(k, m, 99) * cycle + (axis == "h" and half or 0)) % cycle
  if t < T.green then return "green" end
  if t < T.green + T.yellow then return "yellow" end
  return "red"
end

-- Nearest control straight ahead of a vehicle at (x, y) heading `angle`, within the HUD range.
function Signals:ahead(x, y, angle)
  local T = Config.signals
  local cw, ch = self.grid.cw, self.grid.ch
  local fx, fy = math.cos(angle), math.sin(angle)
  local axis = (math.abs(fx) > math.abs(fy)) and "h" or "v"
  local best
  for k = math.floor((x - T.range) / cw), math.ceil((x + T.range) / cw) do
    for m = math.floor((y - T.range) / ch), math.ceil((y + T.range) / ch) do
      local kind = self:control(k, m)
      if kind then
        local dx, dy = k * cw - x, m * ch - y
        local along = dx * fx + dy * fy
        local side = math.abs(-dx * fy + dy * fx)
        if along > 30 and along < T.range and side < 120 and (not best or along < best.distance) then
          best = { kind = kind, state = self:stateAt(k, m, axis), distance = along, range = T.range, k = k, m = m, axis = axis }
        end
      end
    end
  end
  return best
end

return Signals
