-- Two tandem windshield wipers. They sweep while the WIPE switch is on and park lying along the
-- bottom of the glass when it is off (a started sweep always finishes before parking).
-- Drawn before the dashboard so the cowl hides the pivots, and clipped to the glass.
local Component = require("src.interior.component")
local P = require("src.interior.palette")

local Wipers = Component.extend("wipers", { status = "working", debug = false })

local PARK_DEG, END_DEG = 177, 68   -- 180 = pointing left along the glass, 90 = straight up
local CYCLE_SECONDS = 1.3           -- one full out-and-back sweep
local PIVOTS = { 0.30, 0.64 }       -- pivot positions as fractions of the windshield width

function Wipers:init()
  self.phase = 0   -- 0 .. 2*pi; blade angle follows (1 - cos(phase)) / 2
end

function Wipers:update(dt, state)
  local on = state.switches and state.switches.wiper
  if not on and self.phase == 0 then return end
  local nextPhase = self.phase + dt * 2 * math.pi / CYCLE_SECONDS
  if not on and nextPhase >= 2 * math.pi then
    self.phase = 0                      -- finished the sweep: park
  else
    self.phase = nextPhase % (2 * math.pi)
  end
end

function Wipers:draw(g, screen, state)
  local wx, wy, ww, wh = state.layout:windshield()
  local t = (1 - math.cos(self.phase)) / 2
  local a = math.rad(PARK_DEG + (END_DEG - PARK_DEG) * t)
  local dx, dy = math.cos(a), -math.sin(a)
  local length = wh * 0.78                      -- shorter, so the wipers work the lower part of the glass
  local baseY = wy + wh + 10                    -- pivots sit lower, hidden behind the cowl
  local armW, bladeW = math.max(9, wh * 0.024), math.max(14, wh * 0.036)

  g.setScissor(wx, wy, ww, wh)
  for _, fraction in ipairs(PIVOTS) do
    local px = wx + ww * fraction
    local ex, ey = px + dx * length, baseY + dy * length
    local bx, by = px + dx * length * 0.32, baseY + dy * length * 0.32

    g.setColor(0, 0, 0, 0.35)                                   -- shadow on the glass
    g.setLineWidth(bladeW)
    g.line(bx + 4, by + 5, ex + 4, ey + 5)
    g.setLineWidth(armW)
    g.setColor(P.steel_dark)                                    -- arm
    g.line(px, baseY, bx, by)
    g.setLineWidth(bladeW)
    g.setColor(0.02, 0.02, 0.025)                               -- rubber blade
    g.line(bx, by, ex, ey)
    g.setLineWidth(math.max(1, armW * 0.3))
    g.setColor(P.steel_light[1], P.steel_light[2], P.steel_light[3], 0.7)
    g.line(px, baseY - 1, bx, by - 1)                           -- arm highlight
  end
  g.setScissor()
  g.setLineWidth(1)
  g.setColor(1, 1, 1)
end

return Wipers
