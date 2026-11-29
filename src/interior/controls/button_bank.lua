-- Bank of latching push buttons with indicator lamps and stencil labels (left door-side switch bank).
-- Click to toggle. `values[id]` is the live on/off table (exposed to everything as state.switches).
-- Effects wired so far: RADIO dims the radio, DOME tints the cab. The rest only light their lamp.
local Component = require("src.interior.component")
local P = require("src.interior.palette")
local Kit = require("src.interior.draw_kit")

local ButtonBank = Component.extend("button_bank", { status = "working" })

local COLS = 2
local DEFAULT_DEFS = {
  { id = "head",    label = "HEAD" },
  { id = "wiper",   label = "WIPE" },
  { id = "fan",     label = "FAN" },
  { id = "defrost", label = "DEF" },
  { id = "dome",    label = "DOME" },
  { id = "radio",   label = "RADIO", on = true },
  { id = "haz",     label = "HAZ" },
  { id = "lock",    label = "LOCK", on = true },
}

function ButtonBank:init(defs)
  self.defs = defs or DEFAULT_DEFS
  self.values, self.travel = {}, {}
  for _, d in ipairs(self.defs) do
    self.values[d.id] = d.on or false
    self.travel[d.id] = d.on and 1 or 0
  end
end

local function cell(rect, index, count)
  local rows = math.ceil(count / COLS)
  local cw, ch = rect.w / COLS, rect.h / rows
  local col, row = (index - 1) % COLS, math.floor((index - 1) / COLS)
  return rect.x + col * cw, rect.y + row * ch, cw, ch
end

function ButtonBank:update(dt, state)
  local k = 1 - math.exp(-24 * dt)
  for _, d in ipairs(self.defs) do
    local target = self.values[d.id] and 1 or 0
    self.travel[d.id] = self.travel[d.id] + (target - self.travel[d.id]) * k
  end
end

function ButtonBank:mousepressed(x, y, button, rect, state)
  if button ~= 1 then return false end
  for i, d in ipairs(self.defs) do
    local cx, cy, cw, ch = cell(rect, i, #self.defs)
    if x >= cx and x <= cx + cw and y >= cy and y <= cy + ch then
      self.values[d.id] = not self.values[d.id]
      return true
    end
  end
  return false
end

function ButtonBank:draw(g, rect, state)
  local count = #self.defs
  local previous = g.getFont()
  for i, d in ipairs(self.defs) do
    local cx, cy, cw, ch = cell(rect, i, count)
    local on, t = self.values[d.id], self.travel[d.id]
    local bw, bh = cw * 0.66, ch * 0.40
    local bx, by = cx + (cw - bw) / 2, cy + ch * 0.25
    local depth = bh * 0.14

    Kit.lamp(g, cx + cw / 2, cy + ch * 0.12, math.max(3, ch * 0.06), on, P.amber)

    -- socket, visible side wall, then the cap that sinks when latched
    g.setColor(0, 0, 0, 0.55)
    g.rectangle("fill", bx - 2, by - 1, bw + 4, bh + depth + 3, 4, 4)
    g.setColor(P.steel_dark)
    g.rectangle("fill", bx, by + depth, bw, bh, 3, 3)
    local capY = by + t * depth
    local shade = on and 0.78 or 1.0
    g.setColor(P.steel_light[1] * shade, P.steel_light[2] * shade, P.steel_light[3] * shade)
    g.rectangle("fill", bx, capY, bw, bh, 3, 3)
    g.setColor(1, 1, 1, on and 0.08 or 0.22)
    g.line(bx + 3, capY + 1.5, bx + bw - 3, capY + 1.5)

    g.setFont(Kit.font(ch * 0.17))
    g.setColor(P.cream[1], P.cream[2], P.cream[3], 0.8)
    g.printf(d.label, cx, cy + ch * 0.72, cw, "center")
  end
  g.setFont(previous)
  g.setColor(1, 1, 1)
end

return ButtonBank
