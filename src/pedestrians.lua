-- Procedural pedestrians walking around the city sidewalks.
local Pedestrians = {}
Pedestrians.__index = Pedestrians

local CELL, ROAD = 240, 80
local BLOCK = CELL - ROAD
local SIDEWALK = 36

local function hash(a, b)
  local n = math.sin(a * 127.1 + b * 311.7) * 43758.5453
  return n - math.floor(n)
end

function Pedestrians.new()
  return setmetatable({ people = {} }, Pedestrians)
end

local function personKey(ix, iy, index)
  return ix .. ":" .. iy .. ":" .. index
end

function Pedestrians:update(dt, cam, viewWidth, viewHeight)
  local x0 = math.floor((cam.x - viewWidth / 2) / CELL) - 1
  local x1 = math.floor((cam.x + viewWidth / 2) / CELL) + 1
  local y0 = math.floor((cam.y - viewHeight / 2) / CELL) - 1
  local y1 = math.floor((cam.y + viewHeight / 2) / CELL) + 1

  local visible = {}
  for iy = y0, y1 do
    for ix = x0, x1 do
      local blockX = ix * CELL + ROAD / 2
      local blockY = iy * CELL + ROAD / 2

      for index = 1, 2 do
        local key = personKey(ix, iy, index)
        visible[key] = true

        local person = self.people[key]
        if not person then
          local r1, r2, r3 = hash(ix + index * 3, iy), hash(ix, iy + index * 5), hash(ix + 8, iy + index)
          local side = math.floor(r1 * 4)
          local speed = 18 + r2 * 24
          local lane = SIDEWALK / 2

          if side == 0 then
            local position = blockX + lane + r3 * (BLOCK - SIDEWALK)
            person = { x = position, y = blockY + lane, dx = speed, dy = 0, min = blockX + lane, max = blockX + BLOCK - lane }
          elseif side == 1 then
            local position = blockX + lane + r3 * (BLOCK - SIDEWALK)
            person = { x = position, y = blockY + BLOCK - lane, dx = -speed, dy = 0, min = blockX + lane, max = blockX + BLOCK - lane }
          elseif side == 2 then
            local position = blockY + lane + r3 * (BLOCK - SIDEWALK)
            person = { x = blockX + lane, y = position, dx = 0, dy = speed, min = blockY + lane, max = blockY + BLOCK - lane }
          else
            local position = blockY + lane + r3 * (BLOCK - SIDEWALK)
            person = { x = blockX + BLOCK - lane, y = position, dx = 0, dy = -speed, min = blockY + lane, max = blockY + BLOCK - lane }
          end

          local palette = {
            { 0.95, 0.55, 0.25 },
            { 0.3, 0.65, 0.95 },
            { 0.75, 0.35, 0.85 },
            { 0.95, 0.85, 0.35 },
            { 0.45, 0.85, 0.55 },
          }
          person.color = palette[math.floor(hash(ix + index, iy + 12) * #palette) + 1]
          self.people[key] = person
        end

        person.x = person.x + person.dx * dt
        person.y = person.y + person.dy * dt

        if person.dy ~= 0 then
          if person.y >= person.max then
            person.y = person.max
            person.dy = -math.abs(person.dy)
          elseif person.y <= person.min then
            person.y = person.min
            person.dy = math.abs(person.dy)
          end
        else
          if person.x >= person.max then
            person.x = person.max
            person.dx = -math.abs(person.dx)
          elseif person.x <= person.min then
            person.x = person.min
            person.dx = math.abs(person.dx)
          end
        end
      end
    end
  end

  for key in pairs(self.people) do
    if not visible[key] then
      self.people[key] = nil
    end
  end
end

function Pedestrians:draw()
  for _, person in pairs(self.people) do
    love.graphics.setColor(person.color)
    love.graphics.circle("fill", person.x, person.y, 5)
    love.graphics.setColor(1, 1, 1, 0.8)
    love.graphics.circle("fill", person.x, person.y - 5, 3)
  end
  love.graphics.setColor(1, 1, 1)
end

return Pedestrians
