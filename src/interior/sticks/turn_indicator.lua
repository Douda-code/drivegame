-- Paired dashboard arrows driven by the manual turn-signal state.
local Component = require("src.interior.component")
local TurnIndicator = Component.extend("turn_indicator", { status = "working" })

local function drawArrow(g, cx, cy, size, direction, lit)
  local shaft = size * 0.3
  local points
  if direction < 0 then
    points = {
      cx - size, cy,
      cx - shaft, cy - size * 0.72,
      cx - shaft, cy - shaft,
      cx + size, cy - shaft,
      cx + size, cy + shaft,
      cx - shaft, cy + shaft,
      cx - shaft, cy + size * 0.72,
    }
  else
    points = {
      cx + size, cy,
      cx + shaft, cy - size * 0.72,
      cx + shaft, cy - shaft,
      cx - size, cy - shaft,
      cx - size, cy + shaft,
      cx + shaft, cy + shaft,
      cx + shaft, cy + size * 0.72,
    }
  end

  if lit then
    g.setColor(0.2, 1, 0.38, 0.22)
    g.circle("fill", cx, cy, size * 1.05)
    g.setColor(0.28, 1, 0.42)
  else
    g.setColor(0.2, 0.27, 0.22, 0.85)
  end
  g.polygon("fill", points)
end

function TurnIndicator:draw(g, position, state)
  local leftLit, rightLit = state.signalLeft, state.signalRight
  drawArrow(g, position.x - position.spacing, position.y, position.size, -1, leftLit)
  drawArrow(g, position.x + position.spacing, position.y, position.size, 1, rightLit)
end

function TurnIndicator:bounds(rect)
  return rect.x - rect.spacing - rect.size, rect.y - rect.size, rect.spacing * 2 + rect.size * 2, rect.size * 2
end

return TurnIndicator
