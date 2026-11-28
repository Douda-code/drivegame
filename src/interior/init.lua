-- Interior façade. Shared layout and ordered component rendering.
local Layout = require("src.interior.layout")
local Dashboard = require("src.interior.dashboard")
local Speedometer = require("src.interior.gauges.speedometer")
local RPM = require("src.interior.gauges.rpm")
local Fuel = require("src.interior.gauges.fuel")
local Wheel = require("src.interior.wheel")
local StickShift = require("src.interior.sticks.stick_shift")
local TurnSignal = require("src.interior.sticks.turn_signal")
local DriveMode = require("src.interior.sticks.drive_mode")

local Interior = {}
Interior.__index = Interior
local STOPPED_SPEED = 1.5

function Interior.new()
  return setmetatable({
    t = 0,
    needle = 0,
    rpmNeedle = 0.08,
    wheelRotation = 0,
    dashboard = Dashboard.new(),
    wheel = Wheel.new(),
    turnSignal = TurnSignal.new(),
    shifter = StickShift.new("N"),
    driveMode = DriveMode.new(),
    selectorMode = "A",
  }, Interior)
end

function Interior:toggleSelectorMode()
  self.selectorMode = (self.selectorMode == "A") and "M" or "A"
end

function Interior:shiftSelector(step)
  if self.selectorMode == "M" then
    self.shifter:shift(step)
  end
end

function Interior:toggleTurnSignal(side)
  self.turnSignal:toggle(side)
end

function Interior:driveState()
  return { mode = self.selectorMode, selector = self.shifter:gear() }
end

function Interior:windshieldRect(w, h)
  local layout = Layout.new(w, h)
  return layout:windshield()
end

function Interior:update(dt, car)
  self.t = self.t + dt
  self.needle = self.needle + ((math.abs(car.speed) / 520) - self.needle) * (1 - math.exp(-8 * dt))
  self.rpmNeedle = self.rpmNeedle + ((car.rpm or 0.08) - self.rpmNeedle) * (1 - math.exp(-6 * dt))
  self.wheelRotation = self.wheelRotation
    + (car.steer * 1.4 - self.wheelRotation) * (1 - math.exp(-10 * dt))

  self.turnSignal:update(dt)
  if self.selectorMode == "A" then
    if car.speed > STOPPED_SPEED then
      self.shifter:setGear("P")
    elseif car.speed < -STOPPED_SPEED then
      self.shifter:setGear("R")
    else
      self.shifter:setGear("N")
    end
  end
  self.shifter:update(dt)
end

function Interior:draw(w, h, car)
  local layout = Layout.new(w, h)
  local g = love.graphics

  self.dashboard:draw(g, w, h, layout)
  Speedometer.draw(g, layout.gauge, self.needle)
  RPM.draw(g, layout.rpmGauge, self.rpmNeedle)
  Fuel.draw(g, layout.fuelGauge, car.fuel or 1)
  self.shifter:draw(g, layout.wheel)
  self.turnSignal:draw(g, layout.wheel)
  self.wheel:draw(g, layout.wheel, self.wheelRotation)
  self.shifter:drawIndicator(g, layout.shiftIndicator.x, layout.shiftIndicator.y, layout.shiftIndicator.size)
  local mode = layout.driveModeIndicator
  self.driveMode:draw(g, mode.x, mode.y, mode.size, self.selectorMode)

  g.setColor(1, 1, 1)
end

return Interior
