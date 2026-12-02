-- Entry point. Keep this thin: wiring only. Logic lives in src/.
local Car         = require("src.car")
local World       = require("src.world.init")
local Interior    = require("src.interior.init")
local Camera      = require("src.camera")
local Pedestrians  = require("src.pedestrians")

local car, world, interior, cam, pedestrians
local showCollisionDebug = false   -- F3 toggles the red collision boxes

function love.load()
  love.graphics.setDefaultFilter("linear", "linear")
  world    = World.new()
  local spawnX, spawnY, spawnAngle = world:spawn()
  car      = Car.new(spawnX, spawnY)
  car.angle = spawnAngle
  interior = Interior.new()
  cam      = Camera.new()
  cam.x, cam.y = spawnX, spawnY
  pedestrians = Pedestrians.new()
end

function love.update(dt)
  car:update(dt, love.keyboard, world, interior:driveState())
  cam:follow(car, dt)
  world:update(dt)
  interior:setControl(world:controlAhead(car.x, car.y, car.angle))
  interior:update(dt, car)
  local w, h = love.graphics.getDimensions()
  pedestrians:update(dt, cam, w / cam.zoom, h / cam.zoom, world)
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
  world:drawGround(cam, ww / cam.zoom, wh / cam.zoom)
  pedestrians:draw()
  car:draw()
  world:drawSkyline(cam, ww / cam.zoom, wh / cam.zoom)   -- tall buildings cover what is below them
  if showCollisionDebug then
    world:drawCollisionRects(cam, ww / cam.zoom, wh / cam.zoom)
    car:drawCollision()
  end
  love.graphics.pop()
  love.graphics.setScissor()

  -- 2) Interior drawn over the world (the main visual attraction)
  interior:draw(w, h, car)

  love.graphics.setColor(1, 1, 1, 0.6)
  love.graphics.print(("FPS %d  %3.0f mph  %s"):format(love.timer.getFPS(), car:mph(), (world:districtAt(car.x, car.y))), 8, 8)
end

function love.keypressed(k)
  if k == "escape" then
    love.event.quit()
  elseif k == "f3" then
    showCollisionDebug = not showCollisionDebug
  elseif k == "p" then
    interior:cycleDemoPassengers()   -- demo: 0-3 silhouettes in the mirror
  elseif k == "f4" then
    interior:toggleDebug()
  elseif k == "v" then
    interior:toggleSunVisor("left")
  elseif k == "m" then
    interior:toggleSelectorMode()
  elseif k == "q" then
    interior:toggleTurnSignal("left")
  elseif k == "e" then
    interior:toggleTurnSignal("right")
  elseif k == "z" then
    interior:shiftSelector(-1)
  elseif k == "c" then
    interior:shiftSelector(1)
  end
end

function love.mousepressed(x, y, button)
  local w, h = love.graphics.getDimensions()
  interior:mousepressed(x, y, button, w, h)
end
