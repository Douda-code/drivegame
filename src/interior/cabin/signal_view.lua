-- The traffic light or stop sign ahead, as a driver would glimpse it through the top of the windshield.
-- It sits just under the sun visor (so a lowered visor hides it) and only appears when the car is near
-- a controlled intersection: state.control comes from world:controlAhead(). Placeholder art; fades with distance.
local Component = require("src.interior.component")
local P = require("src.interior.palette")
local Kit = require("src.interior.draw_kit")

local SignalView = Component.extend("signal_view", { status = "working" })

local FADE_BAND = 150   -- px of approach over which it fades fully in

function SignalView:init()
  self.alpha = 0
  self.control = nil
end

function SignalView:update(dt, state)
  local c = state.control
  local target = 0
  if c then
    self.control = c
    target = math.max(0, math.min(1, (c.range - c.distance) / FADE_BAND))
  end
  local rate = target > self.alpha and 7 or 4
  self.alpha = self.alpha + (target - self.alpha) * (1 - math.exp(-rate * dt))
end

local LAMPS = { "red", "yellow", "green" }
local LAMP_COLOR = {
  red = { 0.95, 0.20, 0.18 }, yellow = { 0.98, 0.78, 0.18 }, green = { 0.25, 0.90, 0.45 },
}

function SignalView:draw(g, rect, state)
  local a, c = self.alpha, self.control
  if a < 0.02 or not c then return end
  local x, y, w, h = rect.x, rect.y, rect.w, rect.h
  local cx = x + w / 2
  local _, wy = state.layout:windshield()

  -- hanging cable from the top of the glass
  g.setColor(0.04, 0.04, 0.045, a)
  g.setLineWidth(2)
  g.line(cx, wy, cx, y)
  g.setLineWidth(1)

  if c.kind == "signal" then
    g.setColor(0, 0, 0, 0.35 * a)
    g.rectangle("fill", x + 3, y + 4, w, h, w * 0.25, w * 0.25)
    g.setColor(P.steel_dark[1], P.steel_dark[2], P.steel_dark[3], a)
    g.rectangle("fill", x, y, w, h, w * 0.25, w * 0.25)
    g.setColor(P.panel[1], P.panel[2], P.panel[3], a)
    g.rectangle("line", x + 2, y + 2, w - 4, h - 4, w * 0.22, w * 0.22)
    local r = w * 0.30
    for i, name in ipairs(LAMPS) do
      local ly = y + h * (0.2 + 0.3 * (i - 1))
      if name == c.state then
        local col = LAMP_COLOR[name]
        g.setColor(col[1], col[2], col[3], 0.30 * a)
        g.circle("fill", cx, ly, r * 2.2)
        g.setColor(col[1], col[2], col[3], a)
        g.circle("fill", cx, ly, r)
        g.setColor(1, 1, 1, 0.5 * a)
        g.circle("fill", cx - r * 0.3, ly - r * 0.3, r * 0.3)
      else
        g.setColor(0.17, 0.12, 0.12, a)
        g.circle("fill", cx, ly, r)
      end
    end
  else   -- stop sign
    local R = w * 0.62
    local cy = y + h * 0.38
    local pts, ring = {}, {}
    for i = 0, 7 do
      local ang = math.rad(22.5 + i * 45)
      pts[#pts + 1], pts[#pts + 2] = cx + math.cos(ang) * R, cy + math.sin(ang) * R
      ring[#ring + 1], ring[#ring + 2] = cx + math.cos(ang) * (R + 3), cy + math.sin(ang) * (R + 3)
    end
    g.setColor(0, 0, 0, 0.35 * a)
    g.circle("fill", cx + 3, cy + 4, R)
    g.setColor(0.95, 0.95, 0.92, a)
    g.polygon("fill", ring)
    g.setColor(0.78, 0.12, 0.12, a)
    g.polygon("fill", pts)
    local previous = g.getFont()
    g.setFont(Kit.font(R * 0.5))
    g.setColor(0.95, 0.95, 0.92, a)
    g.printf("STOP", cx - R, cy - R * 0.3, R * 2, "center")
    g.setFont(previous)
  end
  g.setColor(1, 1, 1)
end

return SignalView
