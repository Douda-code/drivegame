-- Separate heat/air controls mounted directly to the lower dashboard.
local Component = require("src.interior.component")
local DashboardControls = Component.extend("dashboard_controls", { skin = "dashboard_controls", status = "placeholder" })

local function drawRoller(g, x, y, radius)
  g.setColor(0.02, 0.02, 0.025, 0.65)
  g.circle("fill", x + 2, y + 3, radius + 2)
  g.setColor(0.7, 0.7, 0.66)
  g.circle("fill", x, y, radius + 1)
  g.setColor(0.16, 0.17, 0.17)
  g.circle("fill", x, y, radius - 2)
  for tick = 0, 7 do
    local angle = tick * math.pi / 4
    g.setColor(0.59, 0.6, 0.57)
    g.line(x + math.cos(angle) * radius * 0.62, y + math.sin(angle) * radius * 0.62,
      x + math.cos(angle) * radius * 0.9, y + math.sin(angle) * radius * 0.9)
  end
  g.setColor(0.9, 0.88, 0.76)
  g.circle("fill", x - radius * 0.15, y - radius * 0.16, radius * 0.2)
end

function DashboardControls:draw(g, panel, state)
  local x, y, w, h = panel.x, panel.y, panel.w, panel.h

  -- Rollers and slider tracks sit directly on the wood with no shared backing box.
  local radius = h * 0.16
  drawRoller(g, x + w * 0.13, y + h * 0.30, radius)
  drawRoller(g, x + w * 0.13, y + h * 0.70, radius)

  local left, right = x + w * 0.29, x + w * 0.94
  local thumbPosition = { 0.27, 0.58, 0.78 }
  for i = 1, 3 do
    local trackY = y + h * (0.22 + (i - 1) * 0.28)
    g.setColor(0.015, 0.016, 0.018)
    g.setLineWidth(math.max(3, h * 0.09))
    g.line(left, trackY, right, trackY)
    g.setColor(0.58, 0.59, 0.56)
    g.setLineWidth(1)
    g.line(left + 2, trackY - 1, right - 2, trackY - 1)

    local thumbX = left + (right - left) * thumbPosition[i]
    local thumbW, thumbH = math.max(7, w * 0.055), math.max(6, h * 0.22)
    g.setColor(0.025, 0.025, 0.03)
    g.rectangle("fill", thumbX - thumbW / 2 + 1, trackY - thumbH / 2 + 2,
      thumbW, thumbH, 2, 2)
    g.setColor(0.79, 0.79, 0.75)
    g.rectangle("fill", thumbX - thumbW / 2, trackY - thumbH / 2,
      thumbW, thumbH, 2, 2)
  end

  g.setLineWidth(1)
  g.setColor(1, 1, 1)
end

return DashboardControls
