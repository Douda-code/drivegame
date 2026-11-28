-- Arcade car model. angle 0 = facing +x. Units: px, px/s.
local Car = {}
Car.__index = Car

local MAX_SPEED, ACCEL, BRAKE, DRAG = 520, 300, 520, 0.6

function Car.new(x, y)
  return setmetatable({ x = x, y = y, angle = -math.pi / 2, speed = 0, steer = 0 }, Car)
end

function Car:update(dt, kb)
  local up    = kb.isDown("w", "up")
  local down  = kb.isDown("s", "down")
  local left  = kb.isDown("a", "left")
  local right = kb.isDown("d", "right")

  if up then self.speed = self.speed + ACCEL * dt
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
  self.x = self.x + math.cos(self.angle) * self.speed * dt
  self.y = self.y + math.sin(self.angle) * self.speed * dt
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

return Car
