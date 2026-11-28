local Camera = {}
Camera.__index = Camera

function Camera.new()
  return setmetatable({ x = 0, y = 0, zoom = 1.0 }, Camera)
end

-- Smooth follow with a bit of look-ahead in driving direction.
function Camera:follow(car, dt)
  local lead = car.speed * 0.25
  local tx = car.x + math.cos(car.angle) * lead
  local ty = car.y + math.sin(car.angle) * lead
  local k = 1 - math.exp(-6 * dt)
  self.x = self.x + (tx - self.x) * k
  self.y = self.y + (ty - self.y) * k
  self.zoom = 1.0 - math.min(math.abs(car.speed) / 1200, 0.25)
end

return Camera
