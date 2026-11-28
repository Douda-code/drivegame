-- Steering wheel: thick matte-black retro 3-spoke wheel with a rounded hub pad.
-- Look reference: old-school thick rim, chunky tapered spokes, bevelled center pad.
-- Tweak the SPOKES table to change spoke count/angles (degrees, 0 = right, 90 = down).
local Component = require("src.interior.component")
local Wheel = Component.extend("wheel", { skin = "wheel", status = "working" })

local SPOKES = {
  { angle = 25,  len = 0.94, hub = 0.30, rim = 0.18 },  -- right
  { angle = 155, len = 0.94, hub = 0.30, rim = 0.18 },  -- left
}

local C = {
  shadow = { 0.0,  0.0,  0.0,  0.45 },
  dark   = { 0.025, 0.025, 0.03 },
  body   = { 0.075, 0.075, 0.09 },
  mid    = { 0.115, 0.115, 0.135 },
  light  = { 0.22,  0.22,  0.25 },
}

function Wheel.new()
  return setmetatable({}, Wheel)
end

-- Tapered spoke as a quad from hub to rim.
local function spokeQuad(sr, s)
  local a = math.rad(s.angle)
  local dx, dy = math.cos(a), math.sin(a)
  local px, py = -dy, dx
  local hw, rw = s.hub * sr / 2, s.rim * sr / 2
  local len = s.len * sr
  return {
    px * hw,               py * hw,
    dx * len + px * rw,    dy * len + py * rw,
    dx * len - px * rw,    dy * len - py * rw,
    -px * hw,              -py * hw,
  }
end

local function drawSpokes(g, sr, ox, oy, color)
  g.setColor(color)
  for _, s in ipairs(SPOKES) do
    local q = spokeQuad(sr, s)
    for i = 1, #q, 2 do q[i], q[i + 1] = q[i] + ox, q[i + 1] + oy end
    g.polygon("fill", q)
  end
end

local function drawHub(g, sr, ox, oy, color, grow)
  local w, h = sr * 0.62 + (grow or 0), sr * 0.50 + (grow or 0)
  g.setColor(color)
  g.rectangle("fill", ox - w / 2, oy - h / 2, w, h, sr * 0.14, sr * 0.14)
end

-- wheel = { x, y, radius }, rotation in radians
function Wheel:skinRotation(state) return state.wheelRotation end

function Wheel:draw(g, wheel, state)
  local rotation = state.wheelRotation
  local sx, sy, sr = wheel.x, wheel.y, wheel.radius
  local rimW = sr * 0.12

  -- Drop shadow: fixed offset in screen space (light doesn't rotate with the wheel)
  g.push()
  g.translate(sx + 10, sy + 14)
  g.rotate(rotation)
  g.setColor(C.shadow)
  g.setLineWidth(rimW)
  g.circle("line", 0, 0, sr)
  drawSpokes(g, sr, 0, 0, C.shadow)
  g.pop()

  -- Rotating body
  g.push()
  g.translate(sx, sy)
  g.rotate(rotation)

  -- rim: dark outer, lighter inner for a rounded look
  g.setColor(C.dark);  g.setLineWidth(rimW);        g.circle("line", 0, 0, sr)
  g.setColor(C.body);  g.setLineWidth(rimW * 0.72); g.circle("line", 0, 0, sr)
  g.setColor(C.mid);   g.setLineWidth(rimW * 0.30); g.circle("line", 0, 0, sr - rimW * 0.12)

  -- spokes: dark edge, body, then bevel
  drawSpokes(g, sr, 0, 0, C.dark)
  g.push(); g.scale(0.88, 0.88); drawSpokes(g, sr, 0, 0, C.body); g.pop()
  g.push(); g.scale(0.62, 0.62); drawSpokes(g, sr, -sr * 0.02, -sr * 0.02, C.mid); g.pop()

  -- hub: outer, bevel, recessed pad, thin top highlight
  drawHub(g, sr, 0, 0, C.dark, sr * 0.06)
  drawHub(g, sr, 0, 0, C.mid)
  drawHub(g, sr, 0, sr * 0.01, C.body, -sr * 0.07)
  drawHub(g, sr, 0, sr * 0.02, C.dark, -sr * 0.17)
  g.setColor(C.light)
  g.setLineWidth(2)
  g.line(-sr * 0.24, -sr * 0.235, sr * 0.24, -sr * 0.235)

  g.pop()

  -- Fixed light glint on the upper-left of the rim (stays put as the wheel turns)
  g.setColor(C.light[1], C.light[2], C.light[3], 0.55)
  g.setLineWidth(rimW * 0.18)
  g.arc("line", "open", sx, sy, sr - rimW * 0.18, math.rad(195), math.rad(250), 24)

  g.setLineWidth(1)
  g.setColor(1, 1, 1)
end

return Wheel
