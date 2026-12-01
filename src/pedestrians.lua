-- Pedestrians walking the sidewalks around city blocks. Works with any block rectangle the world
-- provides (world:visibleBlocks), so it follows the city map automatically.
local Pedestrians = {}
Pedestrians.__index = Pedestrians

local Districts = require("src.world.districts")
local SIDEWALK = require("src.world.config").SIDEWALK
local PALETTE = {
  { 0.95, 0.55, 0.25 }, { 0.3, 0.65, 0.95 }, { 0.75, 0.35, 0.85 }, { 0.95, 0.85, 0.35 }, { 0.45, 0.85, 0.55 },
}

local function hash(a, b)
  local n = math.sin(a * 127.1 + b * 311.7) * 43758.5453
  return n - math.floor(n)
end

function Pedestrians.new()
  return setmetatable({ people = {} }, Pedestrians)
end

local function spawn(block, index)
  local rect, c, r = block.rect, block.c, block.r
  local lane = SIDEWALK / 2
  local r1, r2, r3 = hash(c + index * 3, r), hash(c, r + index * 5), hash(c + 8, r + index)
  local side = math.floor(r1 * 4)
  local speed = 18 + r2 * 24
  local x0, y0, x1, y1 = rect.x + lane, rect.y + lane, rect.x + rect.w - lane, rect.y + rect.h - lane
  local person
  if side == 0 then
    person = { x = x0 + r3 * (x1 - x0), y = y0, dx = speed, dy = 0, min = x0, max = x1 }
  elseif side == 1 then
    person = { x = x0 + r3 * (x1 - x0), y = y1, dx = -speed, dy = 0, min = x0, max = x1 }
  elseif side == 2 then
    person = { x = x0, y = y0 + r3 * (y1 - y0), dx = 0, dy = speed, min = y0, max = y1 }
  else
    person = { x = x1, y = y0 + r3 * (y1 - y0), dx = 0, dy = -speed, min = y0, max = y1 }
  end
  person.color = PALETTE[math.floor(hash(c + index, r + 12) * #PALETTE) + 1]
  return person
end

function Pedestrians:update(dt, cam, viewWidth, viewHeight, world)
  local visible = {}
  for _, block in ipairs(world:visibleBlocks(cam, viewWidth, viewHeight)) do
    local count = Districts[block.type] and Districts[block.type].pedestrians
    if count and block.rect.w > SIDEWALK * 2 and block.rect.h > SIDEWALK * 2 then
      for index = 1, count do
        local key = block.c .. ":" .. block.r .. ":" .. index
        visible[key] = true
        local person = self.people[key]
        if not person then
          person = spawn(block, index)
          self.people[key] = person
        end

        person.x = person.x + person.dx * dt
        person.y = person.y + person.dy * dt
        if person.dy ~= 0 then
          if person.y >= person.max then person.y = person.max; person.dy = -math.abs(person.dy)
          elseif person.y <= person.min then person.y = person.min; person.dy = math.abs(person.dy) end
        else
          if person.x >= person.max then person.x = person.max; person.dx = -math.abs(person.dx)
          elseif person.x <= person.min then person.x = person.min; person.dx = math.abs(person.dx) end
        end
      end
    end
  end

  for key in pairs(self.people) do
    if not visible[key] then self.people[key] = nil end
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
