-- Compact retro dashboard radio inspired by the reference image.
local Component = require("src.interior.component")
local Radio = Component.extend("radio", { skin = "radio", status = "placeholder" })
local fonts = {}

local function font(size)
  local rounded = math.max(8, math.floor(size))
  if not fonts[rounded] then fonts[rounded] = love.graphics.newFont(rounded) end
  return fonts[rounded]
end

function Radio:draw(g, panel, state)
  local x, y, w, h = panel.x, panel.y, panel.w, panel.h
  local previousFont = g.getFont()
  local scale = math.min(w / 420, h / 82)
  local labelFont = font(10 * scale)
  local screenFont = font(15 * scale)
  local knobR = h * 0.28

  -- Raised bezel and dark face echo the old radio in the reference.
  g.setColor(0, 0, 0, 0.5)
  g.rectangle("fill", x + 5, y + 6, w, h, 8, 8)
  g.setColor(0.3, 0.31, 0.33)
  g.rectangle("fill", x, y, w, h, 8, 8)
  g.setColor(0.055, 0.06, 0.07)
  g.rectangle("fill", x + 3, y + 3, w - 6, h - 6, 6, 6)
  g.setColor(0.14, 0.15, 0.16)
  g.rectangle("fill", x + 7, y + 7, w - 14, h - 14, 4, 4)

  local screen = { x = x + w * 0.19, y = y + h * 0.15, w = w * 0.62, h = h * 0.39 }
  g.setColor(0.015, 0.04, 0.035)
  g.rectangle("fill", screen.x, screen.y, screen.w, screen.h, 3, 3)
  g.setColor(0.09, 0.18, 0.12)
  g.rectangle("fill", screen.x + 2, screen.y + 2, screen.w - 4, screen.h - 4, 2, 2)
  g.setFont(screenFont)
  g.setColor(0.53, 0.9, 0.48)
  g.print("FM 98.5", screen.x + screen.w * 0.06, screen.y + screen.h * 0.12)
  g.setFont(labelFont)
  g.print("CITY RADIO", screen.x + screen.w * 0.57, screen.y + screen.h * 0.3)

  -- Tuning marks sit below the station readout.
  local tickY = screen.y + screen.h * 0.78
  for i = 0, 16 do
    local tickX = screen.x + screen.w * (0.06 + i * 0.055)
    g.setColor(i == 8 and 0.8 or 0.36, i == 8 and 0.85 or 0.55, 0.32, 0.8)
    local tickHeight = (i % 4 == 0) and h * 0.075 or h * 0.04
    g.line(tickX, tickY, tickX, tickY + tickHeight)
  end

  -- Preset keys form a compact lower row.
  local presetY = y + h * 0.68
  local presetW = w * 0.07
  for i = 1, 6 do
    local px = x + w * (0.22 + (i - 1) * 0.083)
    g.setColor(0.025, 0.027, 0.03)
    g.rectangle("fill", px, presetY, presetW, h * 0.18, 2, 2)
    g.setColor(0.42, 0.44, 0.45)
    g.rectangle("line", px, presetY, presetW, h * 0.18, 2, 2)
    g.setFont(labelFont)
    g.setColor(0.72, 0.76, 0.73)
    g.printf(tostring(i), px, presetY + h * 0.015, presetW, "center")
  end

  -- Side knobs use layered circles to read as recessed controls.
  for _, knobX in ipairs({ x + w * 0.09, x + w * 0.91 }) do
    g.setColor(0.025, 0.025, 0.03)
    g.circle("fill", knobX + 2, y + h * 0.5 + 3, knobR + 2)
    g.setColor(0.32, 0.33, 0.34)
    g.circle("fill", knobX, y + h * 0.5, knobR + 2)
    g.setColor(0.08, 0.085, 0.09)
    g.circle("fill", knobX, y + h * 0.5, knobR)
    g.setColor(0.25, 0.26, 0.27)
    g.circle("line", knobX, y + h * 0.5, knobR * 0.72)
    g.setColor(0.6, 0.62, 0.62)
    g.line(knobX - knobR * 0.35, y + h * 0.5 - knobR * 0.42,
      knobX + knobR * 0.12, y + h * 0.5 - knobR * 0.6)
  end

  -- RADIO switch off: dim the whole unit
  if state and state.switches and state.switches.radio == false then
    g.setColor(0, 0, 0, 0.55)
    g.rectangle("fill", x, y, w, h, 4, 4)
  end

  g.setFont(previousFont)
  g.setColor(1, 1, 1)
end

return Radio
