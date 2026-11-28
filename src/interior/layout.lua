-- Shared interior geometry. Components receive positions from this module.
local Layout = {}
Layout.__index = Layout

function Layout.new(w, h)
  local wheelRadius = h * 0.20
  local wheelX = w * 0.31
  local wheelY = h * 0.88
  local speedRadius = h * 0.065
  local fuelRadius = h * 0.028
  local rpmRadius = h * 0.052
  local gaugeGap = h * 0.025
  local speedX = wheelX + wheelRadius * 0.38
  local fuelX = speedX - speedRadius - fuelRadius - gaugeGap
  local rpmX = fuelX - fuelRadius - rpmRadius - gaugeGap
  local gaugeY = wheelY - wheelRadius * 0.42
  local shiftSize = math.max(12, math.floor(h * 0.025))
  local shiftX = wheelX + wheelRadius + h * 0.045
  local shiftY = wheelY - wheelRadius * 0.52

  return setmetatable({
    w = w,
    h = h,
    screen = { x = 0, y = 0, w = w, h = h },
    wheel = {
      x = wheelX,
      y = wheelY,
      radius = wheelRadius,
    },
    gauge = {
      x = speedX,
      y = gaugeY,
      radius = speedRadius,
    },
    rpmGauge = {
      x = rpmX,
      y = gaugeY,
      radius = rpmRadius,
    },
    fuelGauge = {
      x = fuelX,
      y = gaugeY,
      radius = fuelRadius,
    },
    turnIndicators = {
      x = fuelX,
      y = gaugeY - fuelRadius - h * 0.025,
      size = h * 0.014,
      spacing = h * 0.024,
    },
    shiftIndicator = {
      x = shiftX,
      y = shiftY,
      size = shiftSize,
    },
    navigation = {
      x = shiftX,
      y = shiftY - shiftSize * 3.6 - h * 0.004,
      w = shiftSize * 5,
      h = shiftSize * 3.6,
    },
    climateControl = {
      x = w * 0.425,
      y = h * 0.90,
      w = w * 0.17,
      h = h * 0.09,
    },
    dashboardControls = {
      x = w * 0.02,
      y = h * 0.90,
      w = w * 0.15,
      h = h * 0.09,
    },
    driveModeIndicator = {
      x = math.max(8, wheelX - wheelRadius - h * 0.1),
      y = wheelY - wheelRadius * 0.52,
      size = math.max(12, math.floor(h * 0.025)),
    },
    taxiMeter = {
      x = w * 0.60,
      y = h * 0.88,
      w = w * 0.37,
      h = h * 0.10,
    },
    radio = {
      x = w * 0.60,
      y = h * 0.775,
      w = w * 0.37,
      h = h * 0.09,
    },
    cbRadio = {
      x = w * 0.62,
      y = h * 0.66,
      w = w * 0.22,
      h = h * 0.105,
      micX = w * 0.85,
      micY = h * 0.46,
      micW = w * 0.055,
      micH = h * 0.14,
    },
  }, Layout)
end

function Layout:windshield()
  local roofDrop = self.h * 0.15
  local windshieldTop = self.h * 0.10 + roofDrop
  local bottomY = self.h * 0.05 + roofDrop + self.h * 0.52 * 1.30 * 0.85
  local windshieldHeight = bottomY - windshieldTop
  -- Keep both edges aligned so the windshield opening reads as a rectangle.
  local topX, topWidth = self.w * 0.14, self.w * 0.72
  local bottomX, bottomWidth = topX, topWidth
  return topX, windshieldTop, topWidth, windshieldHeight,
    topX, topWidth, bottomX, bottomWidth
end

return Layout
