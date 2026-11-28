-- Turn signal stalk: chrome stick poking out LEFT of the steering column.
-- Up = right signal, down = left signal (like a real car). Does not rotate with the wheel.
-- API: new(), set("left"|"right"|"off"), toggle("left"|"right"), side(), update(dt, steer),
--      isLit(side) -> true only while that side's blinker is in its "on" phase, draw(g, wheel)
-- `steer` is -1..1 (negative = left). `wheel` = { x, y, radius }.
local TurnSignal = {}
TurnSignal.__index = TurnSignal

local BLINK_PERIOD = 0.7      -- seconds per full on/off cycle
local TILT_DEG = 13           -- how far the stalk flicks

local C = {
  shadow = { 0, 0, 0, 0.45 },
  dark   = { 0.03, 0.03, 0.035 },
  mid    = { 0.45, 0.47, 0.50 },
  chrome = { 0.78, 0.80, 0.84 },
  glint  = { 1, 1, 1, 0.85 },
  tip    = { 0.06, 0.06, 0.07 },
}

function TurnSignal.new()
  return setmetatable({ mode = "off", tilt = 0, t = 0, armed = false }, TurnSignal)
end

function TurnSignal:side() return self.mode end

function TurnSignal:set(mode)
  if mode ~= "left" and mode ~= "right" then mode = "off" end
  if mode ~= self.mode then self.t = 0; self.armed = false end   -- blinker starts "on" immediately
  self.mode = mode
end

function TurnSignal:toggle(mode)
  self:set(self.mode == mode and "off" or mode)
end

-- Auto-cancel: once you've turned the wheel into the signaled direction and then
-- straightened it again, the stalk springs back like a real one.
function TurnSignal:update(dt, steer)
  if self.mode ~= "off" then
    self.t = self.t + dt
    local dir = (self.mode == "right") and 1 or -1
    local s = (steer or 0) * dir
    if s > 0.5 then self.armed = true end
    if self.armed and math.abs(steer or 0) < 0.1 then self:set("off") end
  end
  local steering = math.max(-1, math.min(1, steer or 0))
  local target = (self.mode == "right" and 1) or (self.mode == "left" and -1) or steering
  self.tilt = self.tilt + (target - self.tilt) * (1 - math.exp(-20 * dt))
end

function TurnSignal:isLit(side)
  if self.mode ~= side then return false end
  return (self.t % BLINK_PERIOD) < (BLINK_PERIOD / 2)
end

local function stickLine(g, x1, y1, x2, y2, width, color)
  g.setColor(color)
  g.setLineWidth(width)
  g.line(x1, y1, x2, y2)
end

function TurnSignal:draw(g, wheel)
  local r = wheel.radius
  local px, py = wheel.x - r * 0.20, wheel.y + r * 0.10       -- pivot on the column, left side
  -- pointing left with a slight droop; right signal raises the tip, left lowers it
  local angle = math.pi - math.rad(6) + self.tilt * math.rad(TILT_DEG)
  local len = r * 0.60
  local dx, dy = math.cos(angle), math.sin(angle)
  local ex, ey = px + dx * len, py + dy * len
  local tx, ty = px + dx * len * 0.72, py + dy * len * 0.72     -- where the rubber tip starts

  stickLine(g, px + 5, py + 7, ex + 5, ey + 7, r * 0.04, C.shadow)
  stickLine(g, px, py, tx, ty, r * 0.040, C.dark)
  stickLine(g, px, py, tx, ty, r * 0.028, C.mid)
  stickLine(g, px - 1, py - 1, tx - 1, ty - 1, r * 0.012, C.chrome)
  stickLine(g, px - 2, py - 2, tx - 2, ty - 2, math.max(1, r * 0.004), C.glint)
  stickLine(g, tx, ty, ex, ey, r * 0.050, C.tip)               -- black rubber end

  g.setColor(C.dark); g.circle("fill", px, py, r * 0.050)
  g.setColor(C.mid);  g.circle("fill", px, py, r * 0.034)

  g.setLineWidth(1)
  g.setColor(1, 1, 1)
end

return TurnSignal
