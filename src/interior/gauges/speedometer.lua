-- Recessed speedometer rendering.
local Component = require("src.interior.component")
local Speedometer = Component.extend("speedometer", { status = "working" })

local function drawHousing(g, cx, cy, r)
  g.push()
  g.translate(5, 7)
  g.setColor(0.025, 0.025, 0.03)
  g.circle("fill", cx, cy, r + 8)
  g.pop()

  g.setColor(0.16, 0.17, 0.19)
  g.circle("fill", cx, cy, r + 7)
  g.setColor(0.03, 0.03, 0.04)
  g.circle("fill", cx, cy, r + 2)
  g.setColor(0.1, 0.14, 0.12)
  g.circle("fill", cx, cy, r)
end

function Speedometer:draw(g, gauge, state)
  local needle = state.speedNeedle
  local cx, cy, r = gauge.x, gauge.y, gauge.radius
  drawHousing(g, cx, cy, r)

  g.setColor(0.4, 0.9, 0.6, 0.8)
  for i = 0, 10 do
    local a = math.pi * 0.75 + (i / 10) * math.pi * 1.5
    g.line(cx + math.cos(a) * r * 0.82, cy + math.sin(a) * r * 0.82,
           cx + math.cos(a) * r * 0.95, cy + math.sin(a) * r * 0.95)
    g.setColor(0.7, 0.75, 0.7, 0.9)
    g.print(tostring(i * 10), cx + math.cos(a) * r * 0.65 - r * 0.1,
      cy + math.sin(a) * r * 0.65 - 4, 0, 0.75, 0.75)
    g.setColor(0.4, 0.9, 0.6, 0.8)
  end

  local needleAngle = math.pi * 0.75 + needle * math.pi * 1.5
  g.setColor(1, 0.4, 0.3)
  g.setLineWidth(2)
  g.line(cx, cy,
         cx + math.cos(needleAngle) * r * 0.82,
         cy + math.sin(needleAngle) * r * 0.82)
  g.setLineWidth(1)
  g.setColor(0.7, 0.92, 0.75)
  g.print("SPEED", cx - r * 0.4, cy + r * 0.28, 0, 0.8, 0.8)
end

return Speedometer
