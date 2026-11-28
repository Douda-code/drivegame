-- Recessed A/M selector panel matching the automatic gear indicator.
local Component = require("src.interior.component")
local DriveMode = Component.extend("drive_mode", { status = "working" })

function DriveMode.new()
  return setmetatable({ fonts = {} }, DriveMode)
end

function DriveMode:draw(g, rect, state)
  local x, y, size, mode = rect.x, rect.y, rect.size, state.mode
  local font = self.fonts[size]
  if not font then font = love.graphics.newFont(size); self.fonts[size] = font end
  local previousFont = g.getFont()
  g.setFont(font)
  local pad = size * 0.45
  local slotStep = size * 1.55
  local width = pad * 2 + size + slotStep
  local labelStep = slotStep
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

  local labels = { "A", "M" }
  for i, label in ipairs(labels) do
    local active = label == mode
    local labelX = x + pad + (i - 1) * labelStep + (size - font:getWidth(label)) / 2
    if active then g.setColor(1, 0.75, 0.25) else g.setColor(0.5, 0.5, 0.5, 0.7) end
    g.print(label, labelX, y + pad)
    if active then
      local markerX = labelX + font:getWidth(label) / 2
      g.setLineWidth(math.max(1, size * 0.09))
      g.line(markerX, y + pad + size * 1.35, markerX, y + height - pad * 0.6)
    end
  end

  g.setLineWidth(1)
  g.setFont(previousFont)
  g.setColor(1, 1, 1)
end

function DriveMode:bounds(rect)
  local size = rect.size
  return rect.x, rect.y, size * 0.9 + size + size * 1.55, size * 2.55
end

return DriveMode
