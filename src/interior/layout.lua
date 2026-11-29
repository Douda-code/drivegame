-- Shared interior geometry. Everything is placed relative to the windshield and four dash BAYS:
--   switches (left door side) | driver cluster | center stack | taxi side
-- Components get rects from here; nothing else positions itself with raw screen percentages.
local Layout = {}
Layout.__index = Layout

local function windshieldGeometry(w, h)
  local top, bottom = h * 0.135, h * 0.625
  return w * 0.14, top, w * 0.72, bottom - top
end

local function inset(r, p)
  return { x = r.x + p, y = r.y + p, w = r.w - 2 * p, h = r.h - 2 * p }
end

function Layout.new(w, h)
  local _, wy, _, wh = windshieldGeometry(w, h)
  local gap = h * 0.014
  local bayTop = wy + wh + gap
  local bayH = h - gap - bayTop
  local pad = h * 0.012
  local function bay(x0, x1) return { x = w * x0, y = bayTop, w = w * (x1 - x0), h = bayH } end

  local bays = {
    switches = bay(0.008, 0.118),
    driver   = bay(0.125, 0.465),
    center   = bay(0.472, 0.690),
    taxi     = bay(0.697, 0.992),
  }
  local inner = {}
  for key, rect in pairs(bays) do inner[key] = inset(rect, pad) end
  local rowGap = h * 0.008

  -- Driver cluster: wheel, gauges (left of the hub so the shifter never crosses them), plates.
  local D = bays.driver
  local wheelRadius = h * 0.235
  local wheelX = D.x + D.w * 0.46
  local wheelY = bayTop + wheelRadius * 1.07 + h * 0.012
  local speedRadius, fuelRadius, rpmRadius = h * 0.062, h * 0.026, h * 0.050
  local gaugeGap = h * 0.018
  local speedX = wheelX - wheelRadius * 0.07
  local fuelX = speedX - speedRadius - fuelRadius - gaugeGap
  local rpmX = fuelX - fuelRadius - rpmRadius - gaugeGap
  local gaugeY = wheelY - wheelRadius * 0.52
  local plateSize = math.max(12, math.floor(h * 0.022))
  local plateY = bayTop + pad + h * 0.004

  -- Center stack: nav (hero) over radio over A/C.
  local C = inner.center
  local navH, radioH = C.h * 0.46, C.h * 0.25

  -- Taxi side: fare meter (hero) over glovebox.
  local T = inner.taxi
  local meterH = T.h * 0.44
  local lowerY, lowerH = T.y + meterH + rowGap, T.h - meterH - rowGap
  local cbW, micZone = T.w * 0.46, T.w * 0.15
  local micX = T.x + cbW + rowGap
  local cbH = math.min(lowerH, cbW / 2.0)   -- keep the CB's original proportions
  local gloveX = micX + micZone + rowGap

  -- Switch bay: button bank over sliders/rollers.
  local S = inner.switches
  local controlsH = h * 0.09

  return setmetatable({
    w = w,
    h = h,
    screen = { x = 0, y = 0, w = w, h = h },
    bays = bays,
    bayInner = inner,
    wheel = { x = wheelX, y = wheelY, radius = wheelRadius },
    gauge = { x = speedX, y = gaugeY, radius = speedRadius },
    rpmGauge = { x = rpmX, y = gaugeY, radius = rpmRadius },
    fuelGauge = { x = fuelX, y = gaugeY, radius = fuelRadius },
    turnIndicators = {
      x = fuelX, y = gaugeY - fuelRadius - h * 0.025, size = h * 0.014, spacing = h * 0.024,
    },
    driveModeIndicator = { x = D.x + pad + w * 0.006, y = plateY, size = plateSize },
    shiftIndicator = { x = D.x + D.w - pad - plateSize * 5 - w * 0.004, y = plateY, size = plateSize },
    navigation = { x = C.x, y = C.y, w = C.w, h = navH },
    radio = { x = C.x, y = C.y + navH + rowGap, w = C.w, h = radioH },
    climateControl = {
      x = C.x, y = C.y + navH + radioH + rowGap * 2, w = C.w, h = C.h - navH - radioH - rowGap * 2,
    },
    taxiMeter = { x = T.x, y = T.y, w = T.w, h = meterH },
    glovebox = { x = gloveX, y = lowerY, w = T.x + T.w - gloveX, h = lowerH },
    mirror = { x = w * 0.36, y = h * 0.016, w = w * 0.28, h = h * 0.105 },
    switches = { x = S.x, y = S.y, w = S.w, h = S.h - controlsH - rowGap },
    dashboardControls = { x = S.x, y = S.y + S.h - controlsH, w = S.w, h = controlsH },
    -- CB sits in the taxi bay next to the glovebox; the handset hangs on its hook in between.
    cbRadio = {
      x = T.x, y = lowerY + (lowerH - cbH) / 2, w = cbW, h = cbH,
      micX = micX + micZone * 0.1, micY = lowerY + lowerH * 0.22, micW = micZone * 0.8, micH = lowerH * 0.58,
    },
  }, Layout)
end

function Layout:windshield()
  local x, top, width, height = windshieldGeometry(self.w, self.h)
  -- Both edges stay aligned so the opening reads as a rectangle.
  return x, top, width, height, x, width, x, width
end

return Layout
