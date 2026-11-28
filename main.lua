-- Entry point. Keep this thin: wiring only. Logic lives in src/.
local Car      = require("src.car")
local World    = require("src.world")
local Interior = require("src.interior")
local Camera   = require("src.camera")

local car, world, interior, cam

function love.load()
  love.graphics.setDefaultFilter("linear", "linear")
  car      = Car.new(0, 0)
  world    = World.new()
  interior = Interior.new()
  cam      = Camera.new()
end

function love.update(dt)
  car:update(dt, love.keyboard)
  cam:follow(car, dt)
  interior:update(dt, car)
end

function love.draw()
  local w, h = love.graphics.getDimensions()
  love.graphics.clear(0.08, 0.09, 0.11)

  -- 1) World, clipped to the windshield
  local wx, wy, ww, wh = interior:windshieldRect(w, h)
  love.graphics.setScissor(wx, wy, ww, wh)
  love.graphics.push()
  love.graphics.translate(wx + ww / 2, wy + wh / 2)
  love.graphics.scale(cam.zoom)
  love.graphics.translate(-cam.x, -cam.y)
  world:draw(cam, ww / cam.zoom, wh / cam.zoom)
  car:draw()
  love.graphics.pop()
  love.graphics.setScissor()

  -- 2) Interior drawn over the world (the main visual attraction)
  interior:draw(w, h, car)

  love.graphics.setColor(1, 1, 1, 0.6)
  love.graphics.print(("FPS %d  speed %.0f"):format(love.timer.getFPS(), car.speed), 8, 8)
end

function love.keypressed(k)
  if k == "escape" then love.event.quit() end
end
