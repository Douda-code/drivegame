-- Small dash-mounted navigation unit with a simple route map and side buttons.
local Component = require("src.interior.component")
local Kit = require("src.interior.draw_kit")
local Navigation = Component.extend("navigation", { skin = "navigation", status = "placeholder" })

function Navigation:drawUnit(g, unit, state)
  local x, y, w, h = unit.x, unit.y, unit.w, unit.h
  if unit.mount == "wall" then   -- arm and bolted plate holding the unit to the wall
    local cx = x + w * 0.5
    local arm = unit.armLength or h * 0.3
    local plateW, plateT = w * 0.62, math.max(6, h * 0.07)
    g.setColor(0, 0, 0, 0.4)
    g.rectangle("fill", cx - w * 0.045 + 2, y - arm + 3, w * 0.09, arm + 2)
    g.setColor(0.05, 0.05, 0.055)
    g.rectangle("fill", cx - w * 0.045, y - arm, w * 0.09, arm + 3, 2, 2)
    g.setColor(0.30, 0.32, 0.34, 0.8)
    g.line(cx - w * 0.03, y - arm, cx - w * 0.03, y)
    g.setColor(0, 0, 0, 0.45)
    g.rectangle("fill", cx - plateW / 2 + 2, y - arm - plateT + 3, plateW, plateT, 2, 2)
    g.setColor(0.24, 0.25, 0.26)
    g.rectangle("fill", cx - plateW / 2, y - arm - plateT, plateW, plateT, 2, 2)
    Kit.screw(g, cx - plateW * 0.34, y - arm - plateT / 2, plateT * 0.27)
    Kit.screw(g, cx + plateW * 0.34, y - arm - plateT / 2, plateT * 0.27)
  elseif unit.mount then   -- suction cup and arm holding the unit to the glass
    local cx = x + w * 0.5
    g.setColor(0.05, 0.05, 0.055)
    g.rectangle("fill", cx - w * 0.03, y - h * 0.16, w * 0.06, h * 0.2, 3, 3)
    g.setColor(0, 0, 0, 0.4)
    g.ellipse("fill", cx + 2, y - h * 0.16 + 3, w * 0.14, h * 0.05)
    g.setColor(0.10, 0.11, 0.12)
    g.ellipse("fill", cx, y - h * 0.17, w * 0.14, h * 0.05)
    g.setColor(0.30, 0.32, 0.34, 0.8)
    g.ellipse("line", cx, y - h * 0.17, w * 0.14, h * 0.05)
  end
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

-- The whole assembly (cup, arm, unit) is rotated about the unit's centre by unit.tilt degrees.
function Navigation:draw(g, unit, state)
  local tilt = unit.tilt or 0
  if tilt == 0 then return self:drawUnit(g, unit, state) end
  local cx, cy = unit.x + unit.w / 2, unit.y + unit.h / 2
  g.push()
  g.translate(cx, cy)
  g.rotate(math.rad(tilt))
  g.translate(-cx, -cy)
  self:drawUnit(g, unit, state)
  g.pop()
end

function Navigation:skinRotation(state)
  return math.rad(state.layout.navigation.tilt or 0)
end

-- Axis-aligned box of the rotated unit (the suction cup is not included).
function Navigation:bounds(rect)
  local a = math.rad(rect.tilt or 0)
  local bw = math.abs(rect.w * math.cos(a)) + math.abs(rect.h * math.sin(a))
  local bh = math.abs(rect.w * math.sin(a)) + math.abs(rect.h * math.cos(a))
  local cx, cy = rect.x + rect.w / 2, rect.y + rect.h / 2
  return cx - bw / 2, cy - bh / 2, bw, bh
end

return Navigation
