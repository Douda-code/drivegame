-- Shared drawing helpers: screws, bezelled bays, hazard stripes, indicator lamps, cached fonts.
local P = require("src.interior.palette")

local Kit = {}
local fonts = {}

function Kit.font(size)
  local key = math.max(8, math.floor(size))
  if not fonts[key] then fonts[key] = love.graphics.newFont(key) end
  return fonts[key]
end

function Kit.screw(g, x, y, r)
  g.setColor(0, 0, 0, 0.5)
  g.circle("fill", x + 1, y + 1.5, r)
  g.setColor(P.steel_light)
  g.circle("fill", x, y, r)
  g.setColor(P.steel_dark)
  g.setLineWidth(math.max(1, r * 0.35))
  g.line(x - r * 0.6, y - r * 0.2, x + r * 0.6, y + r * 0.2)
  g.setLineWidth(1)
end

-- Recessed panel bay: shadow, dark bezel, lighter backing, top highlight, four corner screws.
function Kit.bay(g, rect)
  local r = math.max(4, rect.h * 0.018)
  local b = math.max(3, rect.h * 0.012)
  g.setColor(0, 0, 0, 0.45)
  g.rectangle("fill", rect.x + 3, rect.y + 4, rect.w, rect.h, r, r)
  g.setColor(P.steel_dark)
  g.rectangle("fill", rect.x, rect.y, rect.w, rect.h, r, r)
  g.setColor(P.panel)
  g.rectangle("fill", rect.x + b, rect.y + b, rect.w - 2 * b, rect.h - 2 * b, r * 0.7, r * 0.7)
  g.setColor(P.steel_light[1], P.steel_light[2], P.steel_light[3], 0.45)
  g.line(rect.x + r, rect.y + 1, rect.x + rect.w - r, rect.y + 1)
  local sr, off = math.max(2, rect.h * 0.0045), math.max(6, rect.h * 0.016)
  Kit.screw(g, rect.x + off, rect.y + off, sr)
  Kit.screw(g, rect.x + rect.w - off, rect.y + off, sr)
  Kit.screw(g, rect.x + off, rect.y + rect.h - off, sr)
  Kit.screw(g, rect.x + rect.w - off, rect.y + rect.h - off, sr)
end

-- Yellow/black warning stripe clipped to its own rectangle.
function Kit.hazard(g, x, y, w, h)
  g.setScissor(x, y, w, h)
  g.setColor(P.hazard_yellow)
  g.rectangle("fill", x, y, w, h)
  g.setColor(P.hazard_black)
  local step = h * 1.6
  for sx = x - h, x + w, step do
    g.polygon("fill", sx, y + h, sx + step * 0.5, y + h, sx + step * 0.5 + h, y, sx + h, y)
  end
  g.setScissor()
end

function Kit.lamp(g, x, y, r, on, color)
  color = color or P.amber
  g.setColor(0, 0, 0, 0.6)
  g.circle("fill", x, y + 1, r + 1.5)
  if on then
    g.setColor(color[1], color[2], color[3], 0.25)
    g.circle("fill", x, y, r * 2.4)
    g.setColor(color)
    g.circle("fill", x, y, r)
    g.setColor(1, 1, 1, 0.55)
    g.circle("fill", x - r * 0.3, y - r * 0.3, r * 0.35)
  else
    g.setColor(P.amber_dim)
    g.circle("fill", x, y, r)
  end
end

return Kit
