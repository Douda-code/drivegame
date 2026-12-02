-- Traffic lights and stop signs at intersection corners (placeholder art; textures optional, see
-- theme.lua: signal_<state>.png and stop_sign.png). One head per approach, on its near-right corner.
local Theme = require("src.world.theme")
local Skin = require("src.world.skin")

local S = Theme.signals
local Signals = {}

-- which corner serves which approach (traffic keeps right): sx/sy are corner directions from the node
local APPROACHES = {
  { axis = "v", sx = 1, sy = 1 },     -- northbound, coming from the south
  { axis = "v", sx = -1, sy = -1 },   -- southbound
  { axis = "h", sx = -1, sy = 1 },    -- eastbound
  { axis = "h", sx = 1, sy = -1 },    -- westbound
}
local LAMP_ORDER = { "red", "yellow", "green" }

local function drawHead(g, x, y, axis, state)
  g.setColor(1, 1, 1)
  local rotation = axis == "h" and math.pi / 2 or 0
  if Skin.sprite(g, string.format(Theme.textures.signal, state or "red"), x, y, S.headH, rotation) then return end

  local w, h = S.headW, S.headH
  if axis == "h" then w, h = h, w end
  g.setColor(0, 0, 0, 0.3)
  g.rectangle("fill", x - w / 2 + 3, y - h / 2 + 4, w, h, 3, 3)
  g.setColor(S.pole)
  g.circle("fill", x, y, 6)
  g.setColor(S.housing)
  g.rectangle("fill", x - w / 2, y - h / 2, w, h, 3, 3)
  for i, name in ipairs(LAMP_ORDER) do
    local off = (i - 2) * (S.headH / 3)
    local lx, ly = x, y + off
    if axis == "h" then lx, ly = x + off, y end
    if name == state then
      g.setColor(S[name][1], S[name][2], S[name][3], 0.3)
      g.circle("fill", lx, ly, S.lampRadius * 2)
      g.setColor(S[name])
    else
      g.setColor(S.off)
    end
    g.circle("fill", lx, ly, S.lampRadius)
  end
end

local function drawStop(g, x, y)
  g.setColor(1, 1, 1)
  if Skin.sprite(g, Theme.textures.stopSign, x, y, S.stopRadius * 2.2) then return end
  local pts, ring = {}, {}
  for i = 0, 7 do
    local a = math.rad(22.5 + i * 45)
    pts[#pts + 1] = x + math.cos(a) * S.stopRadius
    pts[#pts + 1] = y + math.sin(a) * S.stopRadius
    ring[#ring + 1] = x + math.cos(a) * (S.stopRadius + 1.5)
    ring[#ring + 1] = y + math.sin(a) * (S.stopRadius + 1.5)
  end
  g.setColor(0, 0, 0, 0.3)
  g.circle("fill", x + 3, y + 4, S.stopRadius)
  g.setColor(S.signWhite)
  g.polygon("fill", ring)
  g.setColor(S.signRed)
  g.polygon("fill", pts)
  g.setColor(S.signWhite)
  g.rectangle("fill", x - S.stopRadius * 0.55, y - 1.5, S.stopRadius * 1.1, 3)
end

function Signals.draw(g, grid, signals, v)
  if not signals then return end
  for m = v.r0, v.r1 + 1 do
    for k = v.c0, v.c1 + 1 do
      local kind = signals:control(k, m)
      if kind then
        local vw, hw = grid:nodeWidth("v", k, m), grid:nodeWidth("h", k, m)
        local nx, ny = k * grid.cw, m * grid.ch
        for _, a in ipairs(APPROACHES) do
          local x = nx + a.sx * (vw / 2 + S.cornerOffset)
          local y = ny + a.sy * (hw / 2 + S.cornerOffset)
          if not grid:terrainBlocked(x, y) then
            if kind == "signal" then drawHead(g, x, y, a.axis, signals:stateAt(k, m, a.axis))
            else drawStop(g, x, y) end
          end
        end
      end
    end
  end
  g.setColor(1, 1, 1)
end

return Signals
