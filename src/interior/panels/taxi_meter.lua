-- Interactive dashboard fare meter with trip counters and three operating modes.
local Component = require("src.interior.component")
local TaxiMeter = Component.extend("taxi_meter", { status = "working" })

local BASE_FARE = 3.50
local FARE_PER_UNIT = 0.25
local WORLD_UNITS_PER_MILE = 1000
local DISTANCE_PER_UNIT = 0.1
local WAIT_SECONDS_PER_UNIT = 30
local IDLE_SPEED = 24

local function parts(bounds)
  local pad = math.max(6, bounds.h * 0.055)
  local statsH = bounds.h * 0.32
  local controlsW = bounds.w * 0.40
  local controlsY = bounds.y + statsH + pad * 0.3
  local rowH = (bounds.h - statsH - pad * 1.5) / 3
  local buttons = {}
  for i = 1, 3 do
    buttons[i] = {
      x = bounds.x + pad,
      y = controlsY + (i - 1) * rowH,
      w = controlsW - pad,
      h = rowH - pad * 0.12,
    }
  end
  return pad, statsH, buttons, {
    x = bounds.x + controlsW + pad * 0.25,
    y = controlsY,
    w = bounds.w - controlsW - pad * 1.4,
    h = bounds.h - statsH - pad * 1.1,
  }
end

function TaxiMeter.new()
  return setmetatable({
    mode = "off",
    trips = 0,
    units = 0,
    miles = 0,
    waiting = 0,
    fare = 0,
    fonts = {},
  }, TaxiMeter)
end

function TaxiMeter:font(size)
  local roundedSize = math.max(8, math.floor(size))
  if not self.fonts[roundedSize] then
    self.fonts[roundedSize] = love.graphics.newFont(roundedSize)
  end
  return self.fonts[roundedSize]
end

function TaxiMeter:setMode(mode)
  if mode == self.mode then return end
  if self.mode == "off" and mode ~= "off" then
    self.trips = self.trips + 1
    self.units = 0
    self.miles = 0
    self.waiting = 0
    self.fare = BASE_FARE
  end
  self.mode = mode
end

function TaxiMeter:update(dt, state)
  local car = state.car
  if self.mode == "off" then return end

  self.miles = self.miles + math.abs(car.speed) * dt / WORLD_UNITS_PER_MILE
  if self.mode == "time_distance" and math.abs(car.speed) < IDLE_SPEED then
    self.waiting = self.waiting + dt
  end

  local distanceUnits = math.floor(self.miles / DISTANCE_PER_UNIT)
  local timeUnits = self.mode == "time_distance"
    and math.floor(self.waiting / WAIT_SECONDS_PER_UNIT) or 0
  self.units = distanceUnits + timeUnits
  self.fare = BASE_FARE + self.units * FARE_PER_UNIT
end

function TaxiMeter:mousepressed(x, y, button, bounds)
  if button ~= 1 then return false end
  local _, _, buttons = parts(bounds)
  local modes = { "time_distance", "distance_only", "off" }
  for i, rect in ipairs(buttons) do
    if x >= rect.x and x <= rect.x + rect.w and y >= rect.y and y <= rect.y + rect.h then
      self:setMode(modes[i])
      return true
    end
  end
  return false
end

function TaxiMeter:draw(g, bounds, state)
  local previousFont = g.getFont()
  local pad, statsH, buttons, fareBox = parts(bounds)
  local scale = math.max(0.65, math.min(1.2, bounds.h / 160))
  local smallFont = self:font(10 * scale)
  local digitFont = self:font(13 * scale)
  local fareFont = self:font(math.min(fareBox.h * 0.45, fareBox.w * 0.13))

  -- Layered housing gives the panel the same recessed, metal-trimmed look as the gauges.
  g.setColor(0, 0, 0, 0.55)
  g.rectangle("fill", bounds.x + 7, bounds.y + 9, bounds.w, bounds.h, 10, 10)
  g.setColor(0.24, 0.25, 0.27)
  g.rectangle("fill", bounds.x, bounds.y, bounds.w, bounds.h, 10, 10)
  g.setColor(0.11, 0.09, 0.09)
  g.rectangle("fill", bounds.x + 4, bounds.y + 4, bounds.w - 8, bounds.h - 8, 8, 8)
  g.setColor(0.25, 0.17, 0.16)
  g.rectangle("fill", bounds.x + 8, bounds.y + 8, bounds.w - 16, bounds.h - 16, 6, 6)

  local labels = { "TRIPS", "UNITS", "MILES" }
  local values = { tostring(self.trips), tostring(self.units), ("%.2f"):format(self.miles) }
  local statW = (bounds.w - pad * 2) / 3
  for i = 1, 3 do
    local sx = bounds.x + pad + (i - 1) * statW
    g.setFont(smallFont)
    g.setColor(0.82, 0.83, 0.78)
    g.printf(labels[i], sx, bounds.y + pad * 0.2, statW, "center")
    g.setColor(0.025, 0.025, 0.03)
    g.rectangle("fill", sx + pad * 0.2, bounds.y + pad + smallFont:getHeight(), statW - pad * 0.4,
      statsH - pad - smallFont:getHeight(), 3, 3)
    g.setFont(digitFont)
    g.setColor(0.83, 0.88, 0.68)
    g.printf(values[i], sx + pad * 0.2, bounds.y + pad + smallFont:getHeight() + 2,
      statW - pad * 0.4, "center")
  end

  local buttonLabels = { "TIME + DIST", "DIST ONLY", "OFF" }
  local modes = { "time_distance", "distance_only", "off" }
  local buttonColors = {
    { 0.08, 0.62, 0.39 },
    { 0.83, 0.69, 0.08 },
    { 0.75, 0.12, 0.13 },
  }
  for i, rect in ipairs(buttons) do
    local active = self.mode == modes[i]
    local color = buttonColors[i]
    g.setColor(0.025, 0.025, 0.03)
    g.rectangle("fill", rect.x + 2, rect.y + 3, rect.w, rect.h, 4, 4)
    g.setColor(0.16, 0.16, 0.17)
    g.rectangle("fill", rect.x, rect.y, rect.w, rect.h, 4, 4)
    g.setColor(color[1] * (active and 1 or 0.58), color[2] * (active and 1 or 0.58),
      color[3] * (active and 1 or 0.58))
    g.rectangle("fill", rect.x + 3, rect.y + 3, rect.w - 6, rect.h - 6, 3, 3)
    g.setColor(1, 1, 1, 0.9)
    g.setFont(smallFont)
    g.printf(buttonLabels[i], rect.x + 5, rect.y + (rect.h - smallFont:getHeight()) / 2,
      rect.w - 10, "center")
  end

  g.setColor(0.82, 0.83, 0.78)
  g.setFont(smallFont)
  g.printf("FARE", fareBox.x, fareBox.y - smallFont:getHeight(), fareBox.w, "center")
  g.setColor(0.025, 0.018, 0.016)
  g.rectangle("fill", fareBox.x, fareBox.y, fareBox.w, fareBox.h, 5, 5)
  g.setColor(0.3, 0.12, 0.055)
  g.rectangle("fill", fareBox.x + 4, fareBox.y + 4, fareBox.w - 8, fareBox.h - 8, 3, 3)
  g.setFont(fareFont)
  g.setColor(1, 0.48, 0.16)
  g.printf(("$%05.2f"):format(self.fare), fareBox.x + 4, fareBox.y + (fareBox.h - fareFont:getHeight()) / 2,
    fareBox.w - 8, "center")
  g.setFont(previousFont)
  g.setColor(1, 1, 1)
end

return TaxiMeter
