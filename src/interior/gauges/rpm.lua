-- RPM gauge rendering, kept separate so its scale can evolve independently.
local Component = require("src.interior.component")
local RPM = Component.extend("rpm", { status = "working" })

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

function RPM:draw(g, gauge, state)
  local fill = state.rpmNeedle
  local cx, cy, r = gauge.x, gauge.y, gauge.radius
  drawHousing(g, cx, cy, r)

  for i = 1, 5 do
    local angle = math.pi * 0.75 + (i * 0.15) * math.pi * 1.5
    g.setColor(i >= 5 and 1 or 0.4, i >= 5 and 0.35 or 0.9, i >= 5 and 0.22 or 0.6, 0.9)
    g.line(cx + math.cos(angle) * r * 0.82, cy + math.sin(angle) * r * 0.82,
           cx + math.cos(angle) * r * 0.95, cy + math.sin(angle) * r * 0.95)
    g.setColor(0.7, 0.75, 0.7, 0.9)
    g.print(tostring(i), cx + math.cos(angle) * r * 0.59 - r * 0.08,
      cy + math.sin(angle) * r * 0.59 - 4, 0, 0.7, 0.7)
  end

  local needleAngle = math.pi * 0.75 + math.max(0, math.min(1, fill or 0)) * math.pi * 1.5
  g.setColor(1, 0.4, 0.3)
  g.setLineWidth(2)
  g.line(cx, cy,
    cx + math.cos(needleAngle) * r * 0.78,
    cy + math.sin(needleAngle) * r * 0.78)

  g.setColor(0.7, 0.92, 0.75)
  g.setLineWidth(1)
  g.print("RPM", cx - r * 0.43, cy + r * 0.12, 0, 0.8, 0.8)
end

return RPM
