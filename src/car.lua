-- Arcade car model. angle 0 = facing +x. Units: px, px/s.
local Car = {}
Car.__index = Car

local MAX_SPEED, ACCEL, BRAKE, DRAG = 520, 300, 520, 0.6
local GEAR_COUNT = 5
local GEAR_RATIOS = { 1.00, 0.82, 0.66, 0.52, 0.40 }
local GEAR_MAX_SPEEDS = { 95, 185, 285, 395, MAX_SPEED }
local DOWNSHIFT_HYSTERESIS = 0.78
local RPM_RISE_RATE, RPM_FALL_RATE = 0.75, 1.3
local RPM_SHIFT_POINTS = { 0.30, 0.45, 0.60, 0.75 }

local function updateGear(car, accelerating)
  local absSpeed = math.abs(car.speed)
  local shiftedUp = false

  if accelerating then
    while car.gear < GEAR_COUNT and car.rpm >= RPM_SHIFT_POINTS[car.gear] do
      car.gear = car.gear + 1
      shiftedUp = true
    end
  else
    while car.gear > 1 and absSpeed < GEAR_MAX_SPEEDS[car.gear - 1] * DOWNSHIFT_HYSTERESIS do
      car.gear = car.gear - 1
    end
  end

  return shiftedUp
end

local function updateRPM(car, dt, accelerating, shiftedUp)
  -- Engine revs respond to throttle input, while speed remains a separate reading.
  if shiftedUp then
    car.rpm = 0.08
  end

  if accelerating then
    car.rpm = math.min(1, car.rpm + RPM_RISE_RATE * dt)
  else
    car.rpm = math.max(0.08, car.rpm - RPM_FALL_RATE * dt)
  end
end

local function brakeToStop(speed, dt)
  local amount = BRAKE * dt
  if speed > 0 then return math.max(0, speed - amount) end
  if speed < 0 then return math.min(0, speed + amount) end
  return 0
end

function Car.new(x, y)
  return setmetatable({
    x = x, y = y, angle = -math.pi / 2, speed = 0, steer = 0,
    gear = 1, rpm = 0.08,
  }, Car)
end

function Car:update(dt, kb, world, driveState)
  local up    = kb.isDown("w", "up")
  local down  = kb.isDown("s", "down")
  local left  = kb.isDown("a", "left")
  local right = kb.isDown("d", "right")
  local gearRatio = GEAR_RATIOS[self.gear]
  local manualSelector = driveState and driveState.mode == "M"
  local accelerating = up and not down
  local acceleratingInGear = accelerating

  if manualSelector then
    local direction = (driveState.selector == "P" and 1)
      or (driveState.selector == "R" and -1)
      or 0
    acceleratingInGear = accelerating and direction ~= 0

    if up and direction ~= 0 then
      if self.speed * direction < 0 then
        self.speed = brakeToStop(self.speed, dt)
      else
        self.speed = self.speed + direction * ACCEL * gearRatio * dt
      end
    elseif down then
      self.speed = brakeToStop(self.speed, dt)
    else
      self.speed = self.speed * (1 - DRAG * dt)
    end
  elseif up then
    self.speed = self.speed + ACCEL * gearRatio * dt
  elseif down then
    self.speed = self.speed - (self.speed > 0 and BRAKE or ACCEL * 0.6) * dt
  else
    self.speed = self.speed * (1 - DRAG * dt)
  end
  self.speed = math.max(-MAX_SPEED * 0.3, math.min(MAX_SPEED, self.speed))

  local target = (right and 1 or 0) - (left and 1 or 0)
  self.steer = self.steer + (target - self.steer) * (1 - math.exp(-8 * dt))

  -- steering authority drops a little at high speed
  local grip = 1 - 0.5 * math.abs(self.speed) / MAX_SPEED
  self.angle = self.angle + self.steer * 2.2 * grip * (self.speed / MAX_SPEED) * dt * 2

  local previousX, previousY = self.x, self.y
  local dx = math.cos(self.angle) * self.speed * dt
  local dy = math.sin(self.angle) * self.speed * dt
  local hitX, hitY = false, false

  self.x = self.x + dx
  if world and world:collidesOrientedBox(self.x, self.y, self.angle, 22, 12) then
    self.x = previousX
    hitX = true
  end

  self.y = self.y + dy
  if world and world:collidesOrientedBox(self.x, self.y, self.angle, 22, 12) then
    self.y = previousY
    hitY = true
  end

  -- Stop rather than reversing at a corner, preventing repeated frame hits.
  if hitX or hitY then
    self.speed = 0
  end

  local shiftedUp = updateGear(self, acceleratingInGear)
  updateRPM(self, dt, accelerating, shiftedUp)
end

-- Placeholder top-down car sprite (swap for assets/sprites/car.png later)
function Car:draw()
  love.graphics.push()
  love.graphics.translate(self.x, self.y)
  love.graphics.rotate(self.angle)
  love.graphics.setColor(0, 0, 0, 0.3)
  love.graphics.rectangle("fill", -26, -14, 56, 32, 8)
  love.graphics.setColor(0.8, 0.15, 0.15)
  love.graphics.rectangle("fill", -28, -16, 56, 32, 8)
  love.graphics.setColor(0.15, 0.2, 0.28)
  love.graphics.rectangle("fill", -6, -12, 20, 24, 4)
  love.graphics.setColor(1, 1, 1)
  love.graphics.pop()
end

function Car:drawCollision()
  love.graphics.push()
  love.graphics.translate(self.x, self.y)
  love.graphics.rotate(self.angle)
  love.graphics.setColor(0.2, 1, 0.2, 0.9)
  love.graphics.setLineWidth(2)
  love.graphics.rectangle("line", -22, -12, 44, 24)
  love.graphics.setLineWidth(1)
  love.graphics.pop()
  love.graphics.setColor(1, 1, 1)
end

return Car
