-- Car interior overlay. ALL procedural placeholder shapes for now.
-- This is the main visual attraction: iterate here the most.
local Interior = {}
Interior.__index = Interior

function Interior.new()
  return setmetatable({ t = 0, needle = 0, wheel = 0 }, Interior)
end

-- Windshield opening as fractions of the screen. Returns x, y, w, h (px).
function Interior:windshieldRect(w, h)
  return w * 0.14, h * 0.05, w * 0.72, h * 0.52
end

function Interior:update(dt, car)
  self.t = self.t + dt
  self.needle = self.needle + ((math.abs(car.speed) / 520) - self.needle) * (1 - math.exp(-8 * dt))
  self.wheel = self.wheel + (car.steer * 1.4 - self.wheel) * (1 - math.exp(-10 * dt))
end

function Interior:draw(w, h, car)
  local wx, wy, ww, wh = self:windshieldRect(w, h)
  local g = love.graphics

  -- roof liner + pillars (frame around the windshield hole)
  g.setColor(0.07, 0.07, 0.08)
  g.rectangle("fill", 0, 0, w, wy)
  g.polygon("fill", 0, 0, wx, wy, wx, wy + wh, 0, h)
  g.polygon("fill", w, 0, wx + ww, wy, wx + ww, wy + wh, w, h)

  -- dashboard
  g.setColor(0.11, 0.11, 0.13)
  g.rectangle("fill", 0, wy + wh, w, h - (wy + wh))
  g.setColor(0.16, 0.16, 0.19)
  g.rectangle("fill", wx, wy + wh - 6, ww, 10)

  -- rear-view mirror
  g.setColor(0.05, 0.05, 0.06)
  g.rectangle("fill", w / 2 - 70, wy + 4, 140, 34, 8)
  g.setColor(0.25, 0.3, 0.38)
  g.rectangle("fill", w / 2 - 64, wy + 8, 128, 26, 6)

  -- speedometer
  local cx, cy, r = w * 0.36, h * 0.8, h * 0.11
  g.setColor(0.03, 0.03, 0.04); g.circle("fill", cx, cy, r + 6)
  g.setColor(0.1, 0.14, 0.12);  g.circle("fill", cx, cy, r)
  g.setColor(0.4, 0.9, 0.6, 0.8)
  for i = 0, 10 do
    local a = math.pi * 0.75 + (i / 10) * math.pi * 1.5
    g.line(cx + math.cos(a) * r * 0.82, cy + math.sin(a) * r * 0.82,
           cx + math.cos(a) * r * 0.95, cy + math.sin(a) * r * 0.95)
  end
  local na = math.pi * 0.75 + self.needle * math.pi * 1.5
  g.setColor(1, 0.4, 0.3); g.setLineWidth(3)
  g.line(cx, cy, cx + math.cos(na) * r * 0.85, cy + math.sin(na) * r * 0.85)
  g.setLineWidth(1)

  -- steering wheel (rotates with steer)
  local sx, sy, sr = w * 0.5, h * 1.0, h * 0.26
  g.push(); g.translate(sx, sy); g.rotate(self.wheel)
  g.setColor(0.05, 0.05, 0.06); g.setLineWidth(18); g.circle("line", 0, 0, sr)
  g.setLineWidth(10); g.line(-sr, 0, sr, 0); g.line(0, 0, 0, sr * 0.9)
  g.setLineWidth(1); g.pop()
  g.setColor(1, 1, 1)
end

return Interior
