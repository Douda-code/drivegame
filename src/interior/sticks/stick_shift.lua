-- Column gear shifter: chrome stick rising from the steering column, right of the wheel.
-- It does NOT rotate with the wheel. Draw it BEFORE the wheel so the rim passes in front.
-- API: new(), gear(), setGear(name), shift(+1/-1), update(dt), draw(g, wheel), drawIndicator(g, x, y, size)
-- `wheel` = { x, y, radius } (same table the wheel module uses).
local Component = require("src.interior.component")
local Shifter = Component.extend("stick_shift", { status = "working", debug = false })

local GEARS = { "P", "N", "R" }

local C = {
  shadow = { 0, 0, 0, 0.45 },
  dark   = { 0.03, 0.03, 0.035 },
  mid    = { 0.45, 0.47, 0.50 },
  chrome = { 0.78, 0.80, 0.84 },
  glint  = { 1, 1, 1, 0.85 },
}

local function clamp(v, lo, hi) return math.max(lo, math.min(hi, v)) end

function Shifter.new(startGear)
  local self = setmetatable({ gears = GEARS, index = 1, swing = -1, fonts = {} }, Shifter)
  if startGear then self:setGear(startGear) end
  self.swing = self:target()
  return self
end

function Shifter:gear() return self.gears[self.index] end

function Shifter:setGear(name)
  for i, g in ipairs(self.gears) do
    if g == name then self.index = i; return true end
  end
  return false
end

-- +1 = next selector position, -1 = previous
function Shifter:shift(step)
  self.index = clamp(self.index + step, 1, #self.gears)
end

-- -1 (first gear) .. +1 (last gear)
function Shifter:target()
  local n = #self.gears
  if n < 2 then return 0 end
  return (self.index - 1) / (n - 1) * 2 - 1
end

function Shifter:update(dt)
  self.swing = self.swing + (self:target() - self.swing) * (1 - math.exp(-14 * dt))
end

local function stickLine(g, x1, y1, x2, y2, width, color)
  g.setColor(color)
  g.setLineWidth(width)
  g.line(x1, y1, x2, y2)
end

function Shifter:draw(g, wheel)
  local r = wheel.radius
  local px, py = wheel.x, wheel.y
  -- Lever rests tilted up-right so it never lines up with the left turn stalk: P steepest, R nearly level.
  local angle = math.rad(-32) + self.swing * math.rad(22)
  local len = r * 1.18 -- The knob clears the rim with a little extra reach.
  local dx, dy = math.cos(angle), math.sin(angle)
  local ex, ey = px + dx * len, py + dy * len

  -- shadow
  stickLine(g, px + 6, py + 8, ex + 6, ey + 8, r * 0.05, C.shadow)
  -- shaft: dark edge, chrome body, glint
  stickLine(g, px, py, ex, ey, r * 0.050, C.dark)
  stickLine(g, px, py, ex, ey, r * 0.036, C.mid)
  stickLine(g, px - 1, py - 1, ex - 1, ey - 1, r * 0.016, C.chrome)
  stickLine(g, px - 2, py - 2, ex - 2, ey - 2, math.max(1, r * 0.005), C.glint)

  -- knob
  g.setColor(C.dark);   g.circle("fill", ex, ey, r * 0.045)
  g.setColor(C.mid);    g.circle("fill", ex, ey, r * 0.039)
  g.setColor(C.chrome); g.circle("fill", ex - r * 0.01, ey - r * 0.01, r * 0.028)
  g.setColor(C.glint);  g.circle("fill", ex - r * 0.02, ey - r * 0.02, r * 0.010)

  -- collar where it leaves the column
  g.setColor(C.dark); g.circle("fill", px, py, r * 0.065)
  g.setColor(C.mid);  g.circle("fill", px, py, r * 0.048)
  g.setColor(C.dark); g.circle("fill", px, py, r * 0.022)

  g.setLineWidth(1)
  g.setColor(1, 1, 1)
end

-- Recessed selector panel; a short line marks the selected position.
function Shifter:drawIndicator(g, x, y, size)
  size = size or 16
  local font = self.fonts[size]
  if not font then font = love.graphics.newFont(size); self.fonts[size] = font end
  local prev = g.getFont()
  g.setFont(font)

  local pad = size * 0.45
  local step = size * 1.55
  local width = pad * 2 + size + step * (#self.gears - 1)
  local height = size * 2.55
  local radius = size * 0.38

  g.setColor(0, 0, 0, 0.5)
  g.rectangle("fill", x + 4, y + 6, width, height, radius, radius)
  g.setColor(0.19, 0.2, 0.22)
  g.rectangle("fill", x, y, width, height, radius, radius)
  g.setColor(0.07, 0.075, 0.085)
  g.rectangle("fill", x + 2, y + 2, width - 4, height - 4, radius * 0.8, radius * 0.8)
  g.setColor(0.025, 0.027, 0.032)
  g.rectangle("fill", x + 5, y + 5, width - 10, height - 10, radius * 0.55, radius * 0.55)
  g.setColor(0.34, 0.36, 0.39, 0.8)
  g.setLineWidth(math.max(1, size * 0.06))
  g.line(x + radius, y + 4, x + width - radius, y + 4)

  for i, name in ipairs(self.gears) do
    local active = (i == self.index)
    if active then g.setColor(1.0, 0.75, 0.25) else g.setColor(0.5, 0.5, 0.5, 0.7) end
    local labelX = x + pad + (i - 1) * step + (size - font:getWidth(name)) / 2
    g.print(name, labelX, y + pad)
    if active then
      local markerX = labelX + font:getWidth(name) / 2
      g.setColor(1.0, 0.75, 0.25)
      g.setLineWidth(math.max(1, size * 0.09))
      g.line(markerX, y + pad + size * 1.35, markerX, y + height - pad * 0.6)
    end
  end
  g.setLineWidth(1)
  g.setFont(prev)
  g.setColor(1, 1, 1)
end

return Shifter
