-- Shared interior geometry. Everything is placed relative to the windshield and four dash BAYS:
--   switches (left door side) | driver cluster | center stack | taxi side
-- Components get rects from here; nothing else positions itself with raw screen percentages.
local Layout = {}
Layout.__index = Layout

local function windshieldGeometry(w, h)
  local top, bottom = h * 0.135, h * 0.625
  -- Wide, near wrap-around opening: only slim A-pillars on the sides, no dead space.
  return w * 0.04, top, w * 0.92, bottom - top
end

local function inset(r, p)
  return { x = r.x + p, y = r.y + p, w = r.w - 2 * p, h = r.h - 2 * p }
end

function Layout.new(w, h)
  local wsX, wsY, wsW, wsH = windshieldGeometry(w, h)
  local wy, wh = wsY, wsH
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
  local wheelRadius = h * 0.25
  local wheelX = D.x + D.w * 0.46
  local wheelY = bayTop + wheelRadius * 1.07 + h * 0.012
  -- Gauges sit symmetrically in the wheel's upper opening (between hub and rim):
  -- speedo centred, rpm left, fuel right (kept clear of the shift lever's path).
  local wr = wheelRadius
  local plateSize = math.max(12, math.floor(h * 0.022))
  local plateY = bayTop + pad + h * 0.004

  -- Center stack: nav (hero) over radio over A/C.
  local C = inner.center
  local cbRowH, radioH = C.h * 0.36, C.h * 0.22
  local cbW = C.w * 0.66
  local cbH = math.min(cbRowH, cbW / 2.0)   -- keep the CB's original proportions
  local micZoneX = C.x + cbW + rowGap
  local micZoneW = C.x + C.w - micZoneX

  -- Taxi side: fare meter (hero) over glovebox.
  local T = inner.taxi
  local meterH = T.h * 0.44

  -- GPS: bolted to the left wall (A-pillar) by a short arm. The unit is turned -90 degrees so its
  -- mount side faces the wall; the arm length is measured in the unit's own (unrotated) frame.
  local gpsW, gpsH, gpsTilt = w * 0.10, h * 0.13, -90
  local ga = math.rad(gpsTilt)
  local gpsBoxH = math.abs(gpsW * math.sin(ga)) + math.abs(gpsH * math.cos(ga))
  local wallX = wsX * 0.55                       -- middle of the pillar strip
  local gpsArm = gpsH * 0.30
  local gpsCX = wallX + gpsArm + gpsH / 2
  local gpsCY = wsY + wsH - h * 0.035 - gpsBoxH / 2

  -- Rear-view mirror: bracketed to the middle of the right pillar, hanging over the right of the glass.
  local mirrorW, mirrorH, mirrorArm = w * 0.28, h * 0.18, w * 0.03
  local plateT = math.max(6, mirrorH * 0.07)
  local wallRightX = wsX + wsW + (w - (wsX + wsW)) * 0.45
  local mirrorX = wallRightX - mirrorArm - plateT / 2 - mirrorW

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
    gauge = { x = wheelX, y = wheelY - wr * 0.585, radius = wr * 0.265 },
    rpmGauge = { x = wheelX - wr * 0.53, y = wheelY - wr * 0.46, radius = wr * 0.16 },
    fuelGauge = { x = wheelX + wr * 0.50, y = wheelY - wr * 0.55, radius = wr * 0.125 },
    -- turn arrows flank the top of the wheel, above the rim
    turnIndicators = { x = wheelX, y = bayTop + h * 0.030, size = h * 0.022, spacing = wr * 0.55 },
    driveModeIndicator = { x = D.x + pad + w * 0.006, y = plateY, size = plateSize },
    shiftIndicator = { x = D.x + D.w - pad - plateSize * 5 - w * 0.004, y = plateY, size = plateSize },
    -- GPS is bolted to the left wall, lower left of the windshield (hero screen).
    navigation = {
      x = gpsCX - gpsW / 2, y = gpsCY - gpsH / 2, w = gpsW, h = gpsH,
      mount = "wall", armLength = gpsArm, tilt = gpsTilt, flipX = true,   -- tilt in degrees; negative = turned left
    },
    -- Center stack: CB (handset on its hook beside it), FM radio, A/C.
    cbRadio = {
      x = C.x, y = C.y + (cbRowH - cbH) / 2, w = cbW, h = cbH,
      micX = micZoneX + micZoneW * 0.12, micY = C.y + cbRowH * 0.14,
      micW = micZoneW * 0.76, micH = cbRowH * 0.72,
    },
    radio = { x = C.x, y = C.y + cbRowH + rowGap, w = C.w, h = radioH },
    climateControl = {
      x = C.x, y = C.y + cbRowH + radioH + rowGap * 2, w = C.w, h = C.h - cbRowH - radioH - rowGap * 2,
    },
    taxiMeter = { x = T.x, y = T.y, w = T.w, h = meterH },
    glovebox = { x = T.x, y = T.y + meterH + rowGap, w = T.w, h = T.h - meterH - rowGap },
    -- the mirror hangs from the right wall on a short bracket (like the GPS) and covers part of the street
    mirror = { x = mirrorX, y = h * 0.115, w = mirrorW, h = mirrorH, armLength = mirrorArm },
    -- The signal ahead, glimpsed through the top-left of the glass, right under the sun visor's reach.
    signalView = { x = wsX + w * 0.07, y = wsY + h * 0.035, w = h * 0.045, h = h * 0.115 },
    switches = { x = S.x, y = S.y, w = S.w, h = S.h - controlsH - rowGap },
    dashboardControls = { x = S.x, y = S.y + S.h - controlsH, w = S.w, h = controlsH },
  }, Layout)
end

function Layout:windshield()
  local x, top, width, height = windshieldGeometry(self.w, self.h)
  -- Both edges stay aligned so the opening reads as a rectangle.
  return x, top, width, height, x, width, x, width
end

return Layout
