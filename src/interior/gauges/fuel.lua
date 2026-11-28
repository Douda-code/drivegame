-- Compact fuel gauge for the center position between RPM and speed.
local Component = require("src.interior.component")
local Fuel = Component.extend("fuel", { status = "placeholder" }) -- car has no fuel yet: always full

local function drawHousing(g, cx, cy, r)
  g.push()
  g.translate(4, 6)
  g.setColor(0.025, 0.025, 0.03)
  g.circle("fill", cx, cy, r + 6)
  g.pop()

  g.setColor(0.16, 0.17, 0.19)
  g.circle("fill", cx, cy, r + 5)
  g.setColor(0.03, 0.03, 0.04)
  g.circle("fill", cx, cy, r + 1)
  g.setColor(0.1, 0.14, 0.12)
  g.circle("fill", cx, cy, r)
end

function Fuel:draw(g, gauge, state)
  local level = state.fuel
  local cx, cy, r = gauge.x, gauge.y, gauge.radius
  drawHousing(g, cx, cy, r)

  g.setColor(0.7, 0.85, 0.72, 0.9)
  for i = 0, 2 do
    local angle = math.pi * 0.75 + (i / 2) * math.pi * 1.5
    g.line(cx + math.cos(angle) * r * 0.68, cy + math.sin(angle) * r * 0.68,
           cx + math.cos(angle) * r * 0.9, cy + math.sin(angle) * r * 0.9)
  end

  local needleAngle = math.pi * 0.75 + math.max(0, math.min(1, level or 1)) * math.pi * 1.5
  g.setColor(1, 0.68, 0.28)
  g.setLineWidth(2)
  g.line(cx, cy,
    cx + math.cos(needleAngle) * r * 0.65,
    cy + math.sin(needleAngle) * r * 0.65)

  g.setColor(0.7, 0.92, 0.75)
  g.setLineWidth(1)
  g.print("FUEL", cx - r * 0.4, cy + r * 0.2, 0, 0.75, 0.75)
end

return Fuel
