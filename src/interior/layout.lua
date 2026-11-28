-- Shared interior geometry. Components receive positions from this module.
local Layout = {}
Layout.__index = Layout

function Layout.new(w, h)
  local wheelRadius = h * 0.28
  local wheelX = w * 0.34
  local wheelY = h * 0.9

  return setmetatable({
    w = w,
    h = h,
    wheel = {
      x = wheelX,
      y = wheelY,
      radius = wheelRadius,
    },
    gauge = {
      x = wheelX + wheelRadius * 0.4,
      y = wheelY - wheelRadius * 0.4,
      radius = h * 0.075,
    },
    rpmGauge = {
      x = wheelX + wheelRadius * 0.4 - h * (0.075 + 0.035 + 0.035 + 0.06) - 40,
      y = wheelY - wheelRadius * 0.4,
      radius = h * 0.06,
    },
    fuelGauge = {
      x = wheelX + wheelRadius * 0.4 - h * (0.075 + 0.035) - 20,
      y = wheelY - wheelRadius * 0.4,
      radius = h * 0.035,
    },
    shiftIndicator = {
      x = wheelX + wheelRadius + h * 0.045,
      y = wheelY - wheelRadius * 0.52,
      size = math.max(12, math.floor(h * 0.025)),
    },
    driveModeIndicator = {
      x = math.max(8, wheelX - wheelRadius - h * 0.1),
      y = wheelY - wheelRadius * 0.52,
      size = math.max(12, math.floor(h * 0.025)),
    },
  }, Layout)
end

function Layout:windshield()
  local windshieldHeight = self.h * 0.52 * 1.30
  return self.w * 0.14, self.h * 0.05, self.w * 0.72, windshieldHeight
end

return Layout
