-- Interior façade. Builds every component, keeps the shared state table, and draws them in order.
-- To add a component: write it with Component.extend (see component.lua), add it to
-- Interior.new(), then add one line to ORDER. Draw order = list order (back to front).
local Layout = require("src.interior.layout")
local Dashboard = require("src.interior.cabin.dashboard")
local SunVisors = require("src.interior.cabin.sun_visors")
local Speedometer = require("src.interior.gauges.speedometer")
local RPM = require("src.interior.gauges.rpm")
local Fuel = require("src.interior.gauges.fuel")
local Wheel = require("src.interior.controls.wheel")
local ClimateControl = require("src.interior.controls.climate_control")
local DashboardControls = require("src.interior.controls.dashboard_controls")
local StickShift = require("src.interior.sticks.stick_shift")
local TurnSignal = require("src.interior.sticks.turn_signal")
local TurnIndicator = require("src.interior.sticks.turn_indicator")
local DriveMode = require("src.interior.sticks.drive_mode")
local ShiftIndicator = require("src.interior.sticks.shift_indicator")
local TaxiMeter = require("src.interior.panels.taxi_meter")
local Glovebox = require("src.interior.panels.glovebox")
local Bays = require("src.interior.cabin.bays")
local RearviewMirror = require("src.interior.cabin.rearview_mirror")
local Wipers = require("src.interior.cabin.wipers")
local SignalView = require("src.interior.cabin.signal_view")
local ButtonBank = require("src.interior.controls.button_bank")
local Radio = require("src.interior.panels.radio")
local CBRadio = require("src.interior.panels.cb_radio")
local Navigation = require("src.interior.panels.navigation")

local Interior = {}
Interior.__index = Interior
local STOPPED_SPEED = 1.5

-- key = field in self.components, rect = key in layout.lua
local ORDER = {
  { key = "wipers",            rect = "screen" },
  { key = "dashboard",         rect = "screen" },
  { key = "bays",              rect = "screen" },
  { key = "mirror",            rect = "mirror" },
  { key = "signalView",        rect = "signalView" },   -- before the visor: a lowered visor hides it
  { key = "sunVisors",         rect = "screen" },
  { key = "cbRadio",           rect = "cbRadio" },
  { key = "navigation",        rect = "navigation" },
  { key = "speedometer",       rect = "gauge" },
  { key = "rpm",               rect = "rpmGauge" },
  { key = "fuel",              rect = "fuelGauge" },
  { key = "turnIndicator",     rect = "turnIndicators" },
  { key = "shifter",           rect = "wheel" },
  { key = "turnSignal",        rect = "wheel" },
  { key = "wheel",             rect = "wheel" },
  { key = "shiftIndicator",    rect = "shiftIndicator" },
  { key = "driveMode",         rect = "driveModeIndicator" },
  { key = "switches",          rect = "switches" },
  { key = "dashboardControls", rect = "dashboardControls" },
  { key = "climate",           rect = "climateControl" },
  { key = "radio",             rect = "radio" },
  { key = "glovebox",          rect = "glovebox" },
  { key = "taxiMeter",         rect = "taxiMeter" },
}

function Interior.new()
  local shifter = StickShift.new("N")
  local components = {
    wipers = Wipers.new(),
    dashboard = Dashboard.new(),
    bays = Bays.new(),
    mirror = RearviewMirror.new(),
    signalView = SignalView.new(),
    switches = ButtonBank.new(),
    glovebox = Glovebox.new(),
    sunVisors = SunVisors.new(),
    cbRadio = CBRadio.new(),
    navigation = Navigation.new(),
    speedometer = Speedometer.new(),
    rpm = RPM.new(),
    fuel = Fuel.new(),
    turnIndicator = TurnIndicator.new(),
    shifter = shifter,
    turnSignal = TurnSignal.new(),
    wheel = Wheel.new(),
    shiftIndicator = ShiftIndicator.new(shifter),
    driveMode = DriveMode.new(),
    climate = ClimateControl.new(),
    dashboardControls = DashboardControls.new(),
    radio = Radio.new(),
    taxiMeter = TaxiMeter.new(),
  }
  return setmetatable({
    t = 0,
    needle = 0,
    rpmNeedle = 0.08,
    wheelRotation = 0,
    selectorMode = "A",
    debug = false,
    components = components,
    -- direct handles kept for callers and tests
    dashboard = components.dashboard,
    wheelPart = components.wheel,
    turnSignal = components.turnSignal,
    shifter = shifter,
    driveMode = components.driveMode,
    sunVisors = components.sunVisors,
    taxiMeter = components.taxiMeter,
    switches = components.switches.values,   -- live on/off table of the switch bank
  }, Interior)
end

-- ---- input-facing API (called from main.lua) ----
function Interior:toggleSelectorMode()
  self.selectorMode = (self.selectorMode == "A") and "M" or "A"
end

function Interior:shiftSelector(step)
  if self.selectorMode == "M" then self.shifter:shift(step) end
end

function Interior:toggleTurnSignal(side) self.turnSignal:toggle(side) end
function Interior:toggleSunVisor(side) self.sunVisors:toggle(side) end
function Interior:toggleDebug() self.debug = not self.debug end

-- Traffic light / stop sign ahead (from world:controlAhead), or nil. Drives the signal view under the visor.
function Interior:setControl(control) self.control = control end

-- Clients riding in the back seat show up as silhouettes in the mirror.
-- list = { { id = "mrs-k", seat = "left" | "center" | "right" }, ... }
function Interior:setPassengers(list) self.components.mirror:setPassengers(list) end
function Interior:cycleDemoPassengers() return self.components.mirror:cycleDemo() end

function Interior:driveState()
  return { mode = self.selectorMode, selector = self.shifter:gear() }
end

function Interior:windshieldRect(w, h)
  return Layout.new(w, h):windshield()
end

-- ---- shared state: the one table every component reads ----
function Interior:buildState(car, layout)
  return {
    car = car,
    layout = layout,
    t = self.t,
    speedNeedle = self.needle,
    rpmNeedle = self.rpmNeedle,
    fuel = car.fuel or 1,
    steer = car.steer,
    wheelRotation = self.wheelRotation,
    mode = self.selectorMode,
    gear = self.shifter:gear(),
    control = self.control,
    signalLeft = self.turnSignal:isLit("left"),
    signalRight = self.turnSignal:isLit("right"),
    switches = self.switches,
  }
end

function Interior:update(dt, car)
  self.t = self.t + dt
  local mph = car.mph and car:mph() or 0           -- the dial reads 0-100 mph
  self.needle = self.needle + (math.min(1, mph / 100) - self.needle) * (1 - math.exp(-8 * dt))
  self.rpmNeedle = self.rpmNeedle + ((car.rpm or 0.08) - self.rpmNeedle) * (1 - math.exp(-6 * dt))
  self.wheelRotation = self.wheelRotation
    + (car.steer * 1.4 - self.wheelRotation) * (1 - math.exp(-10 * dt))

  if self.selectorMode == "A" then
    if car.speed > STOPPED_SPEED then
      self.shifter:setGear("P")
    elseif car.speed < -STOPPED_SPEED then
      self.shifter:setGear("R")
    else
      self.shifter:setGear("N")
    end
  end

  self.state = self:buildState(car)
  for _, entry in ipairs(ORDER) do
    self.components[entry.key]:update(dt, self.state)
  end
end

function Interior:mousepressed(x, y, button, w, h)
  if not self.state then return false end
  local layout = Layout.new(w, h)
  for i = #ORDER, 1, -1 do   -- front-most first
    local entry = ORDER[i]
    if self.components[entry.key]:mousepressed(x, y, button, layout[entry.rect], self.state) then
      return true
    end
  end
  return false
end

function Interior:draw(w, h, car)
  local layout = Layout.new(w, h)
  local g = love.graphics
  local state = self:buildState(car, layout)

  for _, entry in ipairs(ORDER) do
    self.components[entry.key]:render(g, layout[entry.rect], state)
  end
  if self.switches.dome then   -- DOME switch: warm light on the roof and dash
    local _, wy, _, wh = layout:windshield()
    g.setColor(1, 0.82, 0.45, 0.10)
    g.rectangle("fill", 0, 0, layout.w, wy)
    g.rectangle("fill", 0, wy + wh, layout.w, layout.h - wy - wh)
  end
  if self.debug then self:drawDebug(g, layout) end
  g.setColor(1, 1, 1)
end

-- F4 overlay: green = working, orange = placeholder.
function Interior:drawDebug(g, layout)
  g.setLineWidth(1)
  for _, entry in ipairs(ORDER) do
    local comp = self.components[entry.key]
    if comp.debugOutline then
      local x, y, bw, bh = comp:bounds(layout[entry.rect])
      if x then
        if comp.status == "working" then g.setColor(0.2, 1, 0.4, 0.9) else g.setColor(1, 0.6, 0.1, 0.9) end
        g.rectangle("line", x, y, bw, bh)
        g.print(comp.componentName .. " [" .. comp.status .. "]", x + 3, y + 2)
      end
    end
  end
  g.setColor(1, 1, 1)
end

return Interior
