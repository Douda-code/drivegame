-- Paired roof visors fold straight down over the upper windshield when toggled.
local Component = require("src.interior.component")
local SunVisors = Component.extend("sun_visors", { status = "working", debug = false })

function SunVisors.new()
  return setmetatable({
    left = { down = false, progress = 0 },
    right = { down = false, progress = 0 },
  }, SunVisors)
end

function SunVisors:toggle(side)
  local visor = self[side]
  if not visor then return end
  visor.down = not visor.down
end

function SunVisors:update(dt)
  local leftTarget = self.left.down and 1 or 0
  local rightTarget = self.right.down and 1 or 0
  local blend = 1 - math.exp(-10 * dt)
  self.left.progress = self.left.progress + (leftTarget - self.left.progress) * blend
  self.right.progress = self.right.progress + (rightTarget - self.right.progress) * blend
end

local function drawVisor(g, x, hingeY, width, height, progress)
  -- Limit the fold travel so most of the visor stays close to the roof edge.
  local y = hingeY - height + (height * 0.90 * progress)

  -- The roof-side mounting strip and the visor leaf share one padded finish.
  g.setColor(0.025, 0.025, 0.03, 0.85)
  g.rectangle("fill", x - 4, hingeY - 9, width + 8, 18, 6, 6)
  g.setColor(0.29, 0.29, 0.31)
  g.rectangle("fill", x, hingeY - 7, width, 14, 5, 5)
  g.setColor(0.12, 0.12, 0.14)
  g.rectangle("fill", x + width * 0.76 - 2, hingeY - 3, 4, 9, 2, 2)

  g.push()
  g.translate(x, y)

  -- A second matching leaf underneath gives the visor a layered, sandwich-like edge.
  g.setColor(0.025, 0.025, 0.03, 0.8)
  g.rectangle("fill", -3, 3, width + 6, height + 7, 7, 7)
  g.setColor(0.29, 0.29, 0.31)
  g.rectangle("fill", 0, 0, width, height, 6, 6)
  g.setColor(0.29, 0.29, 0.31)
  g.rectangle("fill", 3, 3, width - 6, height - 7, 4, 4)
  g.setColor(0.38, 0.38, 0.4, 0.8)
  g.line(8, 4, width - 8, 4)
  g.setColor(0.12, 0.12, 0.14)
  g.line(width * 0.76, 8, width * 0.76, height - 7)
  g.pop()
end

function SunVisors:draw(g, screen, state)
  local layout = state.layout
  local topX, topY, topWidth = layout:windshield()
  local visorWidth = math.min(layout.w * 0.24, topWidth * 0.37)
  local visorHeight = math.max(24, layout.h * 0.10)
  local margin = layout.w * 0.025
  local leftX = topX + margin
  local rightX = topX + topWidth - margin - visorWidth

  drawVisor(g, leftX, topY, visorWidth, visorHeight, self.left.progress)
  drawVisor(g, rightX, topY, visorWidth, visorHeight, self.right.progress)
  g.setColor(1, 1, 1)
end

return SunVisors
