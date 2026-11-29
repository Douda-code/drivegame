-- Passenger-side glovebox door with a cab badge. Placeholder: does not open yet.
local Component = require("src.interior.component")
local P = require("src.interior.palette")
local Kit = require("src.interior.draw_kit")

local Glovebox = Component.extend("glovebox", { skin = "glovebox", status = "placeholder" })

function Glovebox:draw(g, rect, state)
  local x, y, w, h = rect.x, rect.y, rect.w, rect.h
  local r = math.max(4, h * 0.05)

  g.setColor(0, 0, 0, 0.5)
  g.rectangle("fill", x + 3, y + 4, w, h, r, r)
  g.setColor(P.steel_dark)
  g.rectangle("fill", x, y, w, h, r, r)
  g.setColor(P.panel_light)
  g.rectangle("fill", x + 4, y + 4, w - 8, h - 8, r * 0.7, r * 0.7)
  g.setColor(P.steel_dark[1], P.steel_dark[2], P.steel_dark[3], 0.8)
  g.rectangle("line", x + w * 0.04, y + h * 0.08, w * 0.92, h * 0.84, r * 0.5, r * 0.5)

  -- chrome push knob
  local kx, ky, kr = x + w * 0.88, y + h * 0.2, h * 0.07
  g.setColor(0, 0, 0, 0.5);          g.circle("fill", kx + 2, ky + 3, kr + 2)
  g.setColor(P.steel_light);         g.circle("fill", kx, ky, kr + 1)
  g.setColor(0.75, 0.76, 0.78);      g.circle("fill", kx, ky, kr - 2)
  g.setColor(1, 1, 1, 0.6);          g.circle("fill", kx - kr * 0.3, ky - kr * 0.3, kr * 0.25)

  -- oval cab badge
  local bx, by, rx, ry = x + w * 0.5, y + h * 0.62, math.min(w * 0.30, h * 0.55), h * 0.16
  g.setColor(0, 0, 0, 0.45);         g.ellipse("fill", bx + 2, by + 3, rx + 2, ry + 2)
  g.setColor(0.86, 0.86, 0.80);      g.ellipse("fill", bx, by, rx, ry)
  g.setColor(0.82, 0.30, 0.18);      g.ellipse("fill", bx, by, rx * 0.92, ry * 0.86)
  local previous = g.getFont()
  g.setFont(Kit.font(ry * 0.62))
  g.setColor(0.96, 0.93, 0.85)
  g.printf("CITY CAB", bx - rx, by - ry * 0.3, rx * 2, "center")
  g.setFont(previous)
  g.setColor(1, 1, 1)
end

return Glovebox
