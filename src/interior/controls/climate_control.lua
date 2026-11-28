-- Compact lower-dashboard A/C panel with dials, vent louvers, and mode buttons.
local Component = require("src.interior.component")
local ClimateControl = Component.extend("climate_control", { skin = "climate_control", status = "placeholder" })

local function drawDial(g, x, y, radius)
  g.setColor(0.025, 0.025, 0.03, 0.6)
  g.circle("fill", x + 2, y + 3, radius + 2)
  g.setColor(0.72, 0.72, 0.68)
  g.circle("fill", x, y, radius + 1)
  g.setColor(0.14, 0.15, 0.15)
  g.circle("fill", x, y, radius - 2)
  g.setColor(0.35, 0.37, 0.36)
  g.circle("line", x, y, radius * 0.6)
  g.setColor(0.9, 0.87, 0.74)
  g.line(x, y, x + radius * 0.25, y - radius * 0.48)
end

function ClimateControl:draw(g, panel, state)
  local x, y, w, h = panel.x, panel.y, panel.w, panel.h

  g.setColor(0, 0, 0, 0.5)
  g.rectangle("fill", x + 4, y + 5, w, h, 6, 6)
  g.setColor(0.68, 0.68, 0.65)
  g.rectangle("fill", x, y, w, h, 6, 6)
  g.setColor(0.055, 0.06, 0.06)
  g.rectangle("fill", x + 3, y + 3, w - 6, h - 6, 4, 4)

  -- Separate temperature and fan dials remain on the A/C unit.
  local dialY, dialRadius = y + h * 0.52, h * 0.23
  drawDial(g, x + w * 0.095, dialY, dialRadius)
  drawDial(g, x + w * 0.22, dialY, dialRadius)

  -- The center air vent keeps its sliding louvers and adjustment tabs.
  local ventLeft, ventRight = x + w * 0.31, x + w * 0.70
  local ventTop, ventBottom = y + h * 0.16, y + h * 0.86
  g.setColor(0.015, 0.018, 0.02)
  g.rectangle("fill", ventLeft, ventTop, ventRight - ventLeft, ventBottom - ventTop, 2, 2)
  for i = 1, 5 do
    local lineY = ventTop + (ventBottom - ventTop) * (i / 6)
    g.setColor(0.31, 0.33, 0.33)
    g.setLineWidth(math.max(2, h * 0.035))
    g.line(ventLeft + 3, lineY, ventRight - 3, lineY)
    g.setColor(0.62, 0.62, 0.59, 0.7)
    g.setLineWidth(1)
    g.line(ventLeft + 4, lineY - 1, ventRight - 4, lineY - 1)
  end
  for _, tabX in ipairs({ ventLeft + 4, ventRight - 7 }) do
    g.setColor(0.83, 0.83, 0.79)
    g.rectangle("fill", tabX, ventTop - 2, 4, ventBottom - ventTop + 4, 2, 2)
    g.setColor(0.35, 0.36, 0.35)
    g.line(tabX + 2, ventTop + 3, tabX + 2, ventBottom - 3)
  end

  -- Airflow mode buttons are part of the A/C panel, separate from the new sliders.
  local buttonLeft, buttonRight = x + w * 0.74, x + w * 0.96
  for row = 1, 3 do
    for col = 1, 3 do
      local buttonW = (buttonRight - buttonLeft) * 0.24
      local buttonH = h * 0.15
      local bx = buttonLeft + (col - 1) * (buttonRight - buttonLeft) * 0.34
      local by = y + h * (0.16 + (row - 1) * 0.25)
      g.setColor(0.025, 0.027, 0.03)
      g.rectangle("fill", bx + 1, by + 2, buttonW, buttonH, 2, 2)
      g.setColor(0.35, 0.37, 0.37)
      g.rectangle("fill", bx, by, buttonW, buttonH, 2, 2)
      g.setColor(0.13, 0.14, 0.14)
      g.rectangle("fill", bx + 2, by + 2, buttonW - 4, buttonH - 4, 1, 1)
      if row == 1 and col == 2 then
        g.setColor(0.71, 0.28, 0.17)
        g.rectangle("fill", bx + buttonW * 0.28, by + buttonH * 0.25,
          buttonW * 0.44, buttonH * 0.24, 1, 1)
      end
    end
  end

  g.setLineWidth(1)
  g.setColor(1, 1, 1)
end

return ClimateControl
