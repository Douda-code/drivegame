-- Car model in real units (see src/units.lua). angle 0 = facing +x; speed is px/s internally,
-- shown to the player in mph. A 1971 taxi: heavy, slow to build speed, 100 mph flat out.
local Units = require("src.units")

local Car = {}
Car.__index = Car

Car.TOP_SPEED_MPH = 100
local TOP_SPEED = Units.mphToPx(Car.TOP_SPEED_MPH)
local REVERSE_TOP = Units.mphToPx(12)
local ACCEL = Units.metersToPx(2.4)         -- m/s^2 from rest: 0-60 mph in ~13 s, ~95 mph after ~35 s
local BRAKE = Units.metersToPx(7.0)         -- hard braking: 60 mph to a stop in ~4 s
local ROLLING = Units.metersToPx(0.4)       -- rolling resistance while coasting
local WHEELBASE = Units.metersToPx(3.05)
local STEER_LOCK = math.rad(32)             -- front wheel angle at a crawl
local LOCK_SPEED = Units.mphToPx(35)        -- steering lock halves around here
local LATERAL_MAX = Units.metersToPx(8.0)   -- about 0.8 g of cornering grip

local GEAR_COUNT = 5
local GEAR_TOP = { 0.18, 0.36, 0.55, 0.76, 1.00 }   -- fraction of top speed where each gear runs out
local UPSHIFT_AT, DOWNSHIFT_HYSTERESIS = 0.85, 0.78
local RPM_RISE, RPM_FALL = 4.0, 3.0

local function clamp(v, lo, hi) return math.max(lo, math.min(hi, v)) end

-- Gear and revs follow the road speed (engine speed is road speed divided by the gear's range).
local function updateGearAndRPM(car, dt, accelerating)
  local speed = math.abs(car.speed)
  local function ratio() return speed / (GEAR_TOP[car.gear] * TOP_SPEED) end
  if accelerating or ratio() > 1 then
    while car.gear < GEAR_COUNT and ratio() >= UPSHIFT_AT do car.gear = car.gear + 1 end
  end
  while car.gear > 1 and speed < GEAR_TOP[car.gear - 1] * TOP_SPEED * DOWNSHIFT_HYSTERESIS do
    car.gear = car.gear - 1
  end
  local target = clamp(0.12 + 0.88 * math.min(1, ratio()) + (accelerating and 0.05 or 0), 0.08, 1)
  local rate = target > car.rpm and RPM_RISE or RPM_FALL
  car.rpm = car.rpm + (target - car.rpm) * (1 - math.exp(-rate * dt))
end

-- Throttle: push shrinks to nothing at top speed (drag). Reverse is slower and limited.
local function driveForward(speed, dt)
  return speed + math.max(0, ACCEL * (1 - (speed / TOP_SPEED) ^ 2)) * dt
end

local function driveReverse(speed, dt)
  return speed - math.max(0, ACCEL * 0.7 * (1 - (math.abs(speed) / REVERSE_TOP) ^ 2)) * dt
end

local function coast(speed, dt)
  local magnitude = math.abs(speed)
  magnitude = math.max(0, magnitude - (ROLLING + ACCEL * (magnitude / TOP_SPEED) ^ 2) * dt)
  return speed < 0 and -magnitude or magnitude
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

-- Speed in mph (always positive).
function Car:mph() return Units.pxToMph(math.abs(self.speed)) end

function Car:update(dt, kb, world, driveState)
  local up    = kb.isDown("w", "up")
  local down  = kb.isDown("s", "down")
  local left  = kb.isDown("a", "left")
  local right = kb.isDown("d", "right")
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
      elseif direction > 0 then
        self.speed = driveForward(self.speed, dt)
      else
        self.speed = driveReverse(self.speed, dt)
      end
    elseif down then
      self.speed = brakeToStop(self.speed, dt)
    else
      self.speed = coast(self.speed, dt)
    end
  elseif up then
    if self.speed < 0 then self.speed = brakeToStop(self.speed, dt) else self.speed = driveForward(self.speed, dt) end
  elseif down then
    if self.speed > 0 then self.speed = brakeToStop(self.speed, dt) else self.speed = driveReverse(self.speed, dt) end
  else
    self.speed = coast(self.speed, dt)
  end
  self.speed = clamp(self.speed, -REVERSE_TOP, TOP_SPEED)

  local target = (right and 1 or 0) - (left and 1 or 0)
  self.steer = self.steer + (target - self.steer) * (1 - math.exp(-8 * dt))

  -- Bicycle model: yaw rate = speed / wheelbase * tan(wheel angle). The lock shrinks with speed and
  -- cornering is capped at ~0.8 g, so high speed means wide, slow turns.
  local lock = STEER_LOCK / (1 + (self.speed / LOCK_SPEED) ^ 2)
  local yaw = (self.speed / WHEELBASE) * math.tan(self.steer * lock)
  local maxYaw = LATERAL_MAX / math.max(math.abs(self.speed), 1)
  self.angle = self.angle + clamp(yaw, -maxYaw, maxYaw) * dt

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

  updateGearAndRPM(self, dt, acceleratingInGear)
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
