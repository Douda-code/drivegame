-- Driver-side roof visor (the passenger visor was removed). Folds down over the glass when toggled.
local Component = require("src.interior.component")
local P = require("src.interior.palette")
local SunVisors = Component.extend("sun_visors", { status = "working", debug = false })

function SunVisors.new()
  return setmetatable({
    left = { down = false, progress = 0 },   -- the driver's visor; toggle("left")
  }, SunVisors)
end

function SunVisors:toggle(side)
  local visor = self[side]
  if not visor then return end
  visor.down = not visor.down
end

function SunVisors:update(dt)
  local target = self.left.down and 1 or 0
  local blend = 1 - math.exp(-10 * dt)
  self.left.progress = self.left.progress + (target - self.left.progress) * blend
end

local function drawVisor(g, x, hingeY, width, height, progress)
  -- Limit the fold travel so most of the visor stays close to the roof edge.
  local y = hingeY - height + (height * 0.90 * progress)

  -- The roof-side mounting strip and the visor leaf share one padded beige finish.
  g.setColor(0.16, 0.12, 0.08, 0.85)
  g.rectangle("fill", x - 4, hingeY - 9, width + 8, 18, 6, 6)
  g.setColor(P.visor)
  g.rectangle("fill", x, hingeY - 7, width, 14, 5, 5)
  g.setColor(P.visor_edge)
  g.rectangle("fill", x + width * 0.76 - 2, hingeY - 3, 4, 9, 2, 2)

  g.push()
  g.translate(x, y)

  -- A second matching leaf underneath gives the visor a layered, sandwich-like edge.
  g.setColor(0.16, 0.12, 0.08, 0.8)
  g.rectangle("fill", -3, 3, width + 6, height + 7, 7, 7)
  g.setColor(P.visor)
  g.rectangle("fill", 0, 0, width, height, 6, 6)
  g.setColor(P.visor_light[1], P.visor_light[2], P.visor_light[3], 0.35)
  g.rectangle("fill", 3, 3, width - 6, height - 7, 4, 4)
  g.setColor(P.visor_light[1], P.visor_light[2], P.visor_light[3], 0.9)
  g.line(8, 4, width - 8, 4)
  g.setColor(P.visor_edge)
  g.line(width * 0.76, 8, width * 0.76, height - 7)
  g.pop()
end

function SunVisors:draw(g, screen, state)
  local layout = state.layout
  local topX, topY, topWidth = layout:windshield()
  local visorWidth = layout.w * 0.46
  local visorHeight = math.max(24, layout.h * 0.20)
  -- centred over the driver (the wheel), kept inside the glass
  local leftX = math.max(topX, layout.wheel.x - visorWidth / 2)

  drawVisor(g, leftX, topY, visorWidth, visorHeight, self.left.progress)
  g.setColor(1, 1, 1)
end

return SunVisors
