-- Dashboard structure, pillars, windshield frame, and rear-view mirror.
local Component = require("src.interior.component")
local Dashboard = Component.extend("dashboard", { skin = "dash_base", status = "placeholder", debug = false })

local function drawShadeBands(g, x, y, w, height, steps, top, bottom)
  local bandHeight = height / steps
  for i = 0, steps - 1 do
    local t = i / math.max(1, steps - 1)
    local shade = top + (bottom - top) * t
    g.setColor(shade, shade, shade + 0.02, 1)
    g.rectangle("fill", x, y + i * bandHeight, w, bandHeight + 1)
  end
end

local function drawWoodBands(g, x, y, w, height, steps)
  local bandHeight = height / steps
  for i = 0, steps - 1 do
    local t = i / math.max(1, steps - 1)
    local grain = math.sin(i * 1.7) * 0.012 + math.sin(i * 0.43) * 0.009
    local r = 0.39 - t * 0.13 + grain
    local green = 0.22 - t * 0.105 + grain * 0.58
    local b = 0.12 - t * 0.06 + grain * 0.32
    g.setColor(r, green, b)
    g.rectangle("fill", x, y + i * bandHeight, w, bandHeight + 1)
  end

  -- Fine irregular streaks suggest wood grain without using a texture image.
  for i = 1, 10 do
    local lineY = y + height * (i / 11)
    local points = {}
    for step = 0, 16 do
      local t = step / 16
      points[#points + 1] = x + w * t
      points[#points + 1] = lineY + math.sin(t * 11 + i * 1.6) * height * 0.006
    end
    local light = i % 2 == 0
    if light then
      g.setColor(0.75, 0.48, 0.25, 0.16)
    else
      g.setColor(0.08, 0.035, 0.02, 0.18)
    end
    g.setLineWidth(i % 3 == 0 and 2 or 1)
    g.line(points)
  end
  g.setLineWidth(1)
end

function Dashboard.new()
  return setmetatable({}, Dashboard)
end

function Dashboard:windshieldRect(layout)
  return layout:windshield()
end

function Dashboard:draw(g, screen, state)
  local w, h, layout = screen.w, screen.h, state.layout
  local clipX, wy, clipW, wh, topX, topW, bottomX, bottomW = layout:windshield()
  topX, topW = topX or clipX, topW or clipW
  bottomX, bottomW = bottomX or clipX, bottomW or clipW
  local bottomY = wy + wh
  local topRightX = topX + topW
  local bottomRightX = bottomX + bottomW
  local bodyR, bodyG, bodyB = 0.11, 0.11, 0.13

  -- Keep the roof and pillars dark so the warm wood dashboard reads as a separate surface.
  g.setColor(bodyR, bodyG, bodyB)
  g.rectangle("fill", 0, 0, w, wy)
  g.polygon("fill", 0, 0, topX, wy, bottomX, bottomY, 0, h)
  g.polygon("fill", w, 0, topRightX, wy, bottomRightX, bottomY, w, h)

  -- Gentle roof shading and warm wood grain give the two cabin planes different finishes.
  drawShadeBands(g, 0, 0, w, wy, 12, 0.095, 0.12)
  drawWoodBands(g, 0, bottomY, w, h - bottomY, 24)

  -- Dark inner pillar edges add depth around the windshield opening.
  local pillarShade = math.max(5, h * 0.012)
  g.setColor(0.045, 0.045, 0.055, 0.62)
  g.polygon("fill", topX, wy, topX + pillarShade, wy,
    bottomX + pillarShade, bottomY, bottomX, bottomY)
  g.polygon("fill", topRightX, wy, topRightX - pillarShade, wy,
    bottomRightX - pillarShade, bottomY, bottomRightX, bottomY)

  -- Thin bevels define the windshield borders without changing the shared cabin color.
  g.setColor(0.17, 0.17, 0.19, 0.75)
  g.setLineWidth(math.max(2, h * 0.004))
  g.line(topX + 2, wy, bottomX + 2, bottomY)
  g.line(topRightX - 2, wy, bottomRightX - 2, bottomY)
  g.setLineWidth(1)

  g.setColor(0.16, 0.16, 0.19)
  g.rectangle("fill", bottomX, bottomY - 6, bottomW, 10)

  local mirrorW = math.min(w * 0.16, 160)
  local mirrorH = math.max(20, h * 0.045)
  local mirrorX = w / 2 - mirrorW / 2
  local mirrorY = wy + h * 0.045

  -- The stem visibly hangs the mirror from the lowered roof edge.
  g.setColor(0.025, 0.025, 0.03)
  g.rectangle("fill", w / 2 - 5, wy - 1, 10, mirrorY - wy + 4, 3, 3)
  g.setColor(0.16, 0.16, 0.18)
  g.rectangle("fill", w / 2 - 3, wy, 6, mirrorY - wy + 2, 2, 2)

  g.setColor(0.025, 0.025, 0.03)
  g.rectangle("fill", mirrorX + 4, mirrorY + 5, mirrorW, mirrorH, 8, 8)
  g.setColor(0.05, 0.05, 0.06)
  g.rectangle("fill", mirrorX, mirrorY, mirrorW, mirrorH, 8, 8)
  g.setColor(0.25, 0.3, 0.38)
  g.rectangle("fill", mirrorX + 5, mirrorY + 4, mirrorW - 10, mirrorH - 8, 5, 5)
  g.setColor(0.55, 0.68, 0.72, 0.45)
  g.line(mirrorX + 12, mirrorY + 7, mirrorX + mirrorW - 12, mirrorY + 7)
  g.setColor(1, 1, 1)
end

return Dashboard
