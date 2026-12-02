-- Big rear-view mirror hanging from the right wall. It is a gameplay surface: passengers (clients) appear
-- in it as dark silhouettes on the back seat, so pickups, moods and stories can play out here.
-- API: setPassengers({ {id="mrs-k", seat="left"|"center"|"right"}, ... }), cycleDemo()
-- Silhouette style (hat / long hair / cap / plain) is derived from the passenger id, so each
-- client keeps a recognisable shape. Replace the drawing later with a skin or per-client art.
local Component = require("src.interior.component")
local P = require("src.interior.palette")
local Mount = require("src.interior.mount")

local Mirror = Component.extend("rearview_mirror", { status = "working" })

local SEAT_X = { left = 0.27, center = 0.50, right = 0.73 }
local DEMO = {
  { id = "demo-a", seat = "center" },
  { id = "demo-b", seat = "left" },
  { id = "demo-c", seat = "right" },
}

function Mirror:init()
  self.passengers = {}
  self.demoCount = 0
  self.sway, self.bob = 0, 0
end

function Mirror:setPassengers(list)
  self.passengers = list or {}
end

-- Debug helper (P key): 0 -> 1 -> 2 -> 3 -> 0 demo passengers.
function Mirror:cycleDemo()
  self.demoCount = (self.demoCount + 1) % (#DEMO + 1)
  local list = {}
  for i = 1, self.demoCount do list[i] = DEMO[i] end
  self.passengers = list
  return self.demoCount
end

function Mirror:update(dt, state)
  local k = 1 - math.exp(-6 * dt)
  local steer, speed = state.steer or 0, state.speedNeedle or 0
  self.sway = self.sway + ((-steer * speed) - self.sway) * k
  self.bob = math.sin((state.t or 0) * 9) * math.min(1, speed * 1.5)
end

local function styleOf(id)
  local sum = 0
  for i = 1, #tostring(id) do sum = sum + tostring(id):byte(i) end
  return sum % 4
end

local function silhouette(g, px, base, gh, gw, style)
  local r = gh * 0.19
  local headY = base - gh * 0.50
  g.setColor(0.02, 0.025, 0.03, 0.97)
  if style == 2 then   -- long hair behind the head, down to the shoulders
    g.ellipse("fill", px, headY + r * 0.5, r * 1.3, r * 1.7)
  end
  g.ellipse("fill", px, base + gh * 0.02, gw * 0.12, gh * 0.38)      -- shoulders
  g.rectangle("fill", px - r * 0.38, headY + r * 0.6, r * 0.76, r * 1.1) -- neck
  g.circle("fill", px, headY, r)                                       -- head
  if style == 1 then   -- hat: brim + crown
    g.ellipse("fill", px, headY - r * 0.55, r * 1.6, r * 0.3)
    g.rectangle("fill", px - r * 0.85, headY - r * 1.5, r * 1.7, r * 1.0, r * 0.3, r * 0.3)
  elseif style == 3 then -- cap with a small peak
    g.arc("fill", px, headY - r * 0.15, r * 1.08, math.pi, math.pi * 2)
    g.rectangle("fill", px - r * 0.2, headY - r * 0.35, r * 1.5, r * 0.22, r * 0.1, r * 0.1)
  end
  -- faint rim light on the head so it reads as a reflection, not a hole
  g.setColor(0.45, 0.55, 0.6, 0.30)
  g.setLineWidth(math.max(1, gh * 0.012))
  g.arc("line", "open", px, headY, r, math.rad(200), math.rad(290))
  g.setLineWidth(1)
end

function Mirror:draw(g, rect, state)
  local x, y, w, h = rect.x, rect.y, rect.w, rect.h
  local cx = x + w / 2
  local r = h * 0.16

  -- bracket to the right wall: the same arm and screwed plate as the GPS, turned sideways
  g.push()
  g.translate(x + w, y + h * 0.5)
  g.rotate(math.pi / 2)
  Mount.draw(g, 0, 0, rect.armLength or w * 0.03, h * 0.10, h * 0.62, math.max(6, h * 0.07))
  g.pop()

  -- housing
  g.setColor(0, 0, 0, 0.5)
  g.rectangle("fill", x + 5, y + 7, w, h, r, r)
  g.setColor(P.steel_dark)
  g.rectangle("fill", x, y, w, h, r, r)
  g.setColor(P.panel)
  g.rectangle("fill", x + 3, y + 3, w - 6, h - 6, r * 0.85, r * 0.85)

  -- glass
  local b = h * 0.09
  local gx, gy, gw, gh = x + b, y + b, w - 2 * b, h - 2 * b
  g.setColor(0.12, 0.16, 0.19)
  g.rectangle("fill", gx, gy, gw, gh, r * 0.6, r * 0.6)
  g.setScissor(gx, gy, gw, gh)
  g.setColor(0.21, 0.27, 0.32)                       -- sky-lit upper half
  g.rectangle("fill", gx, gy, gw, gh * 0.55)
  g.setColor(0.44, 0.54, 0.58, 0.55)                 -- the bright rear window
  g.polygon("fill", gx + gw * 0.22, gy + gh * 0.10, gx + gw * 0.78, gy + gh * 0.10,
                    gx + gw * 0.72, gy + gh * 0.52, gx + gw * 0.28, gy + gh * 0.52)
  g.setColor(0.07, 0.08, 0.09)                       -- back seat
  g.rectangle("fill", gx, gy + gh * 0.64, gw, gh * 0.4)
  g.setColor(0.2, 0.22, 0.24)
  g.line(gx, gy + gh * 0.64, gx + gw, gy + gh * 0.64)

  local sway = self.sway * gw * 0.03
  for _, p in ipairs(self.passengers) do
    local px = gx + gw * (SEAT_X[p.seat] or SEAT_X.center) + sway
    silhouette(g, px, gy + gh * 0.98 + self.bob * gh * 0.015, gh, gw, styleOf(p.id))
  end

  g.setColor(1, 1, 1, 0.06)                          -- diagonal sheen across the glass
  g.polygon("fill", gx + gw * 0.55, gy, gx + gw * 0.68, gy, gx + gw * 0.45, gy + gh, gx + gw * 0.32, gy + gh)
  g.setScissor()

  g.setColor(P.steel_light[1], P.steel_light[2], P.steel_light[3], 0.5)
  g.rectangle("line", gx, gy, gw, gh, r * 0.6, r * 0.6)
  g.setColor(1, 1, 1)
end

return Mirror
