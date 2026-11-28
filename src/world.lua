-- Procedural city grid with fake-3D buildings (parallax roofs).
local World = {}
World.__index = World

local CELL, ROAD = 240, 80
local BLOCK = CELL - ROAD
local BUILDING_PAD = 36

local function hash(ix, iy)
  local n = math.sin(ix * 127.1 + iy * 311.7) * 43758.5453
  return n - math.floor(n)
end

local function buildingRect(ix, iy)
  local blockX = ix * CELL + ROAD / 2
  local blockY = iy * CELL + ROAD / 2
  local size = BLOCK - BUILDING_PAD * 2
  return blockX + BUILDING_PAD, blockY + BUILDING_PAD, size, size
end

function World.new() return setmetatable({}, World) end

function World:collidesBox(x, y, halfWidth, halfHeight)
  local left = x - halfWidth
  local right = x + halfWidth
  local top = y - halfHeight
  local bottom = y + halfHeight
  local x0 = math.floor((left - BLOCK) / CELL) - 1
  local x1 = math.floor((right + BLOCK) / CELL) + 1
  local y0 = math.floor((top - BLOCK) / CELL) - 1
  local y1 = math.floor((bottom + BLOCK) / CELL) + 1

  for iy = y0, y1 do
    for ix = x0, x1 do
      local bx, by, bw, bh = buildingRect(ix, iy)
      if left < bx + bw and right > bx and top < by + bh and bottom > by then
        return true
      end
    end
  end

  return false
end

function World:collidesOrientedBox(x, y, angle, halfWidth, halfHeight)
  local cosA, sinA = math.cos(angle), math.sin(angle)
  local x0 = math.floor((x - halfWidth - 10) / CELL) - 1
  local x1 = math.floor((x + halfWidth + 10) / CELL) + 1
  local y0 = math.floor((y - halfHeight - 10) / CELL) - 1
  local y1 = math.floor((y + halfHeight + 10) / CELL) + 1

  for iy = y0, y1 do
    for ix = x0, x1 do
      local bx, by, bw, bh = buildingRect(ix, iy)
      local buildingX, buildingY = bx + bw / 2, by + bh / 2
      local buildingHalfX, buildingHalfY = bw / 2, bh / 2
      local dx, dy = buildingX - x, buildingY - y

      local axes = {
        { 1, 0 },
        { 0, 1 },
        { cosA, sinA },
        { -sinA, cosA },
      }

      local separated = false
      for _, axis in ipairs(axes) do
        local ax, ay = axis[1], axis[2]
        local distance = math.abs(dx * ax + dy * ay)
        local carRadius = halfWidth * math.abs(cosA * ax + sinA * ay)
          + halfHeight * math.abs(-sinA * ax + cosA * ay)
        local buildingRadius = buildingHalfX * math.abs(ax)
          + buildingHalfY * math.abs(ay)

        if distance > carRadius + buildingRadius then
          separated = true
          break
        end
      end

      if not separated then return true end
    end
  end

  return false
end

local function shade(c, f) return { c[1] * f, c[2] * f, c[3] * f } end

local function drawBuilding(b, cx, cy)
  -- roof is pushed away from camera center proportional to height
  local k = b.h / 900
  local base = { {b.x, b.y}, {b.x + b.w, b.y}, {b.x + b.w, b.y + b.d}, {b.x, b.y + b.d} }
  local roof = {}
  for i, p in ipairs(base) do
    roof[i] = { p[1] + (p[1] - cx) * k, p[2] + (p[2] - cy) * k }
  end
  for i = 1, 4 do
    local j = i % 4 + 1
    local f = (i % 2 == 0) and 0.55 or 0.7
    love.graphics.setColor(shade(b.color, f))
    love.graphics.polygon("fill", base[i][1], base[i][2], base[j][1], base[j][2],
                                   roof[j][1], roof[j][2], roof[i][1], roof[i][2])
  end
  love.graphics.setColor(b.color)
  love.graphics.polygon("fill", roof[1][1], roof[1][2], roof[2][1], roof[2][2],
                                roof[3][1], roof[3][2], roof[4][1], roof[4][2])
end

function World:draw(cam, vw, vh)
  local x0 = math.floor((cam.x - vw / 2) / CELL) - 1
  local x1 = math.floor((cam.x + vw / 2) / CELL) + 1
  local y0 = math.floor((cam.y - vh / 2) / CELL) - 1
  local y1 = math.floor((cam.y + vh / 2) / CELL) + 1

  -- asphalt
  love.graphics.setColor(0.22, 0.23, 0.25)
  love.graphics.rectangle("fill", cam.x - vw, cam.y - vh, vw * 2, vh * 2)

  local list = {}
  for iy = y0, y1 do
    for ix = x0, x1 do
      local ox, oy = ix * CELL + ROAD / 2, iy * CELL + ROAD / 2
      love.graphics.setColor(0.45, 0.45, 0.47)            -- sidewalk
      love.graphics.rectangle("fill", ox, oy, BLOCK, BLOCK)
      love.graphics.setColor(0.9, 0.8, 0.3, 0.7)          -- road dashes
      love.graphics.rectangle("fill", ox - ROAD / 2 - 2, oy + 10, 4, 30)
      love.graphics.rectangle("fill", ox + 10, oy - ROAD / 2 - 2, 30, 4)
      local r = hash(ix, iy)
      local bx, by, bw, bh = buildingRect(ix, iy)
      list[#list + 1] = {
        x = bx, y = by, w = bw, d = bh,
        h = 120 + r * 700,
        color = { 0.35 + r * 0.4, 0.38 + hash(iy, ix) * 0.3, 0.45 + hash(ix + 5, iy) * 0.3 },
      }
    end
  end
  -- far-from-camera first so near buildings overlap correctly
  table.sort(list, function(a, b)
    return (a.x - cam.x) ^ 2 + (a.y - cam.y) ^ 2 > (b.x - cam.x) ^ 2 + (b.y - cam.y) ^ 2
  end)
  -- NOTE: buildings draw above the car in this stub; real layering is a TODO (docs/ROADMAP.md)
  for _, b in ipairs(list) do drawBuilding(b, cam.x, cam.y) end
  love.graphics.setColor(1, 1, 1)
end

function World:drawCollisionRects(cam, vw, vh)
  local x0 = math.floor((cam.x - vw / 2) / CELL) - 1
  local x1 = math.floor((cam.x + vw / 2) / CELL) + 1
  local y0 = math.floor((cam.y - vh / 2) / CELL) - 1
  local y1 = math.floor((cam.y + vh / 2) / CELL) + 1

  love.graphics.setColor(1, 0.2, 0.2, 0.9)
  love.graphics.setLineWidth(2)
  for iy = y0, y1 do
    for ix = x0, x1 do
      local bx, by, bw, bh = buildingRect(ix, iy)
      love.graphics.rectangle("line", bx, by, bw, bh)
    end
  end
  love.graphics.setLineWidth(1)
  love.graphics.setColor(1, 1, 1)
end

return World
