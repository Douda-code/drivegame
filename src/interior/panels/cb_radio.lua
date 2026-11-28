-- Decorative CB radio and hanging handset mounted below the left sun visor.
local Component = require("src.interior.component")
local CBRadio = Component.extend("cb_radio", { skin = "cb_radio", status = "placeholder" })
local fonts = {}

local function font(size)
  local key = math.max(8, math.floor(size))
  if not fonts[key] then fonts[key] = love.graphics.newFont(key) end
  return fonts[key]
end

local function drawKnob(g, x, y, radius)
  g.setColor(0.025, 0.025, 0.03)
  g.circle("fill", x + 2, y + 3, radius + 2)
  g.setColor(0.46, 0.47, 0.48)
  g.circle("fill", x, y, radius + 1)
  g.setColor(0.12, 0.13, 0.14)
  g.circle("fill", x, y, radius - 2)
  g.setColor(0.7, 0.71, 0.72)
  g.line(x - radius * 0.2, y - radius * 0.45, x + radius * 0.18, y - radius * 0.62)
end

local function drawHandset(g, x, y, w, h)
  local speakerX, speakerY = x + w * 0.5, y + h * 0.24
  local speakerR = w * 0.32

  g.setColor(0, 0, 0, 0.48)
  g.rectangle("fill", x + 3, y + 4, w, h, w * 0.22, w * 0.22)
  g.setColor(0.72, 0.69, 0.62)
  g.rectangle("fill", x, y, w, h, w * 0.22, w * 0.22)
  g.setColor(0.91, 0.88, 0.8)
  g.rectangle("fill", x + 3, y + 3, w - 6, h - 6, w * 0.2, w * 0.2)
  g.setColor(0.16, 0.17, 0.17)
  g.circle("fill", speakerX, speakerY, speakerR)
  g.setColor(0.42, 0.44, 0.43)
  for row = -2, 2 do
    for col = -2, 2 do
      if row * row + col * col <= 5 then
        g.circle("fill", speakerX + col * speakerR * 0.29,
          speakerY + row * speakerR * 0.29, math.max(1, w * 0.017))
      end
    end
  end
  g.setColor(0.52, 0.14, 0.1)
  g.rectangle("fill", x + w * 0.82, y + h * 0.48, w * 0.09, h * 0.15, 2, 2)
  g.setColor(0.25, 0.24, 0.22)
  g.printf("CB", x, y + h * 0.76, w, "center")
end

function CBRadio:draw(g, panel, state)
  local x, y, w, h = panel.x, panel.y, panel.w, panel.h
  local micX, micY = panel.micX, panel.micY
  local micW, micH = panel.micW, panel.micH
  local previousFont = g.getFont()
  local labelFont = font(h * 0.14)
  g.setFont(labelFont)

  -- A short hanging hook visually mounts the handset beneath the visor.
  g.setColor(0.08, 0.085, 0.09)
  g.rectangle("fill", micX + micW * 0.38, micY - h * 0.11, micW * 0.24, h * 0.14, 3, 3)
  g.setColor(0.37, 0.38, 0.39)
  g.rectangle("fill", micX + micW * 0.43, micY - h * 0.08, micW * 0.14, h * 0.1, 2, 2)

  drawHandset(g, micX, micY, micW, micH)

  -- A wavy cord links the handset to the radio without leaving the upper-left area.
  local startX, startY = micX + micW * 0.5, micY + micH
  local endX, endY = x + w * 0.18, y + h * 0.42
  local cord = {}
  local steps = 28
  for i = 0, steps do
    local t = i / steps
    local coil = math.sin(t * math.pi * 12) * w * 0.012
    cord[#cord + 1] = startX + (endX - startX) * t + coil
    cord[#cord + 1] = startY + (endY - startY) * t
  end
  g.setColor(0.025, 0.025, 0.03)
  g.setLineWidth(math.max(3, h * 0.055))
  g.line(cord)
  g.setColor(0.28, 0.29, 0.3)
  g.setLineWidth(math.max(1, h * 0.018))
  g.line(cord)
  g.setLineWidth(1)

  -- Raised case, dark face, speaker grille, and channel read as an old CB base unit.
  g.setColor(0, 0, 0, 0.42)
  g.rectangle("fill", x + 5, y + 6, w, h, 7, 7)
  g.setColor(0.52, 0.53, 0.51)
  g.rectangle("fill", x, y, w, h, 7, 7)
  g.setColor(0.13, 0.14, 0.15)
  g.rectangle("fill", x + 3, y + 3, w - 6, h - 6, 5, 5)
  g.setColor(0.78, 0.77, 0.7)
  g.rectangle("fill", x + w * 0.23, y + h * 0.14, w * 0.53, h * 0.72, 4, 4)
  g.setColor(0.17, 0.18, 0.18)
  for i = 0, 5 do
    local yy = y + h * (0.27 + i * 0.09)
    g.line(x + w * 0.30, yy, x + w * 0.68, yy)
  end
  g.setColor(0.12, 0.14, 0.14)
  g.rectangle("fill", x + w * 0.35, y + h * 0.17, w * 0.3, h * 0.15, 2, 2)
  g.setColor(0.57, 0.9, 0.48)
  g.printf("CH 19", x + w * 0.35, y + h * 0.17, w * 0.3, "center")
  g.setColor(0.35, 0.14, 0.1)
  g.circle("fill", x + w * 0.84, y + h * 0.25, h * 0.055)
  g.setColor(0.15, 0.52, 0.27)
  g.circle("fill", x + w * 0.84, y + h * 0.25, h * 0.028)
  g.setColor(0.65, 0.66, 0.64)
  g.printf("CB RADIO", x + w * 0.28, y + h * 0.68, w * 0.5, "center")
  drawKnob(g, x + w * 0.12, y + h * 0.5, h * 0.19)
  drawKnob(g, x + w * 0.88, y + h * 0.5, h * 0.19)

  g.setFont(previousFont)
  g.setColor(1, 1, 1)
end

return CBRadio
