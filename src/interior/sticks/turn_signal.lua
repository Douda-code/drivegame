-- Turn signal stalk: chrome stick poking out LEFT of the steering column.
-- Up = right signal, down = left signal (like a real car). Does not rotate with the wheel.
-- API: new(), set("left"|"right"|"off"), toggle("left"|"right"), side(), update(dt),
--      isLit(side) -> true only while that side's blinker is in its "on" phase, draw(g, wheel)
-- `steer` is a normalized vehicle-turn direction; `wheel` = { x, y, radius }.
local Component = require("src.interior.component")
local TurnSignal = Component.extend("turn_signal", { status = "working", debug = false })

local BLINK_PERIOD = 0.7      -- seconds per full on/off cycle
local TILT_DEG = 45           -- match the shifter's full tilt range

local C = {
  shadow = { 0, 0, 0, 0.45 },
  dark   = { 0.03, 0.03, 0.035 },
  mid    = { 0.45, 0.47, 0.50 },
  chrome = { 0.78, 0.80, 0.84 },
  glint  = { 1, 1, 1, 0.85 },
  tip    = { 0.06, 0.06, 0.07 },
}

function TurnSignal.new()
  return setmetatable({ mode = "off", tilt = 0, t = 0 }, TurnSignal)
end

function TurnSignal:side() return self.mode end

function TurnSignal:set(mode)
  if mode ~= "left" and mode ~= "right" then mode = "off" end
  if mode ~= self.mode then self.t = 0 end -- Each new signal begins in its lit phase.
  self.mode = mode
end

function TurnSignal:toggle(mode)
  self:set(self.mode == mode and "off" or mode)
end

function TurnSignal:update(dt)
  if self.mode ~= "off" then
    self.t = self.t + dt
  end
  local target = (self.mode == "right" and 1) or (self.mode == "left" and -1) or 0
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
  local px, py = wheel.x, wheel.y
  -- The selected signal controls the stalk independently from wheel movement.
  local angle = math.pi + self.tilt * math.rad(TILT_DEG)
  local len = r * 1.18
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
