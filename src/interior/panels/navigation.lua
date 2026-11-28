-- Small dash-mounted navigation unit with a simple route map and side buttons.
local Component = require("src.interior.component")
local Navigation = Component.extend("navigation", { skin = "navigation", status = "placeholder" })

function Navigation:draw(g, unit, state)
  local x, y, w, h = unit.x, unit.y, unit.w, unit.h
  local buttonX = x + w * 0.84
  local buttonRadius = h * 0.075
  local screen = {
    x = x + w * 0.07,
    y = y + h * 0.13,
    w = w * 0.69,
    h = h * 0.74,
  }

  -- Raised dark case echoes the compact navigation device in the reference.
  g.setColor(0, 0, 0, 0.5)
  g.rectangle("fill", x + 3, y + 4, w, h, h * 0.12, h * 0.12)
  g.setColor(0.35, 0.36, 0.37)
  g.rectangle("fill", x, y, w, h, h * 0.12, h * 0.12)
  g.setColor(0.07, 0.075, 0.08)
  g.rectangle("fill", x + 3, y + 3, w - 6, h - 6, h * 0.1, h * 0.1)

  -- Muted map field, street grid, and bright route make the screen readable at small size.
  g.setColor(0.12, 0.18, 0.17)
  g.rectangle("fill", screen.x, screen.y, screen.w, screen.h, 3, 3)
  g.setColor(0.42, 0.45, 0.4, 0.85)
  g.setLineWidth(math.max(1, h * 0.018))
  for i = 1, 3 do
    local roadX = screen.x + screen.w * (i / 4)
    local roadY = screen.y + screen.h * (i / 4)
    g.line(roadX, screen.y, roadX, screen.y + screen.h)
    g.line(screen.x, roadY, screen.x + screen.w, roadY)
  end
  g.setColor(0.38, 0.8, 0.68)
  g.setLineWidth(math.max(2, h * 0.045))
  g.line(screen.x + screen.w * 0.18, screen.y + screen.h * 0.78,
    screen.x + screen.w * 0.42, screen.y + screen.h * 0.58,
    screen.x + screen.w * 0.54, screen.y + screen.h * 0.38,
    screen.x + screen.w * 0.84, screen.y + screen.h * 0.22)
  g.setLineWidth(1)

  g.setColor(0.9, 0.78, 0.43)
  g.circle("fill", screen.x + screen.w * 0.18, screen.y + screen.h * 0.78, h * 0.045)
  g.setColor(0.92, 0.38, 0.32)
  g.circle("fill", screen.x + screen.w * 0.84, screen.y + screen.h * 0.22, h * 0.045)

  -- Four tactile controls and one status light line the right edge.
  for i = 1, 4 do
    local buttonY = y + h * (0.19 + (i - 1) * 0.20)
    g.setColor(0.025, 0.025, 0.03)
    g.circle("fill", buttonX + 1, buttonY + 2, buttonRadius + 1)
    g.setColor(0.65, 0.66, 0.65)
    g.circle("fill", buttonX, buttonY, buttonRadius)
    g.setColor(0.22, 0.23, 0.23)
    g.circle("fill", buttonX, buttonY, buttonRadius * 0.55)
  end
  g.setColor(0.8, 0.18, 0.14)
  g.circle("fill", x + w * 0.82, y + h * 0.08, h * 0.035)
  g.setColor(1, 1, 1)
end

return Navigation
