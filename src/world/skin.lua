-- Optional PNG textures for the city. Looks for assets/sprites/world/<name>.png; a missing file just
-- means "no texture", and the renderer draws the flat-colour placeholder from theme.lua instead.
-- Add art one piece at a time; nothing else has to change.
local Skin = { dir = "assets/sprites/world/", cache = {} }

local quad, mesh

function Skin.image(name)
  local cached = Skin.cache[name]
  if cached ~= nil then return cached or nil end
  local path = Skin.dir .. name .. ".png"
  local img = false
  if love.filesystem.getInfo(path) then
    local ok, loaded = pcall(love.graphics.newImage, path)
    if ok then
      loaded:setWrap("repeat", "repeat")
      img = loaded
    end
  end
  Skin.cache[name] = img
  return img or nil
end

-- Fill a rectangle with a seamless tiling texture, aligned to world coordinates so tiles continue
-- across neighbouring rectangles. tileSize = world px per repeat. Caller sets the tint colour.
function Skin.tile(g, name, x, y, w, h, tileSize, scrollX, scrollY)
  local img = Skin.image(name)
  if not img then return false end
  local iw, ih = img:getDimensions()
  local sx, sy = tileSize / iw, tileSize / ih
  quad = quad or g.newQuad(0, 0, 1, 1, 1, 1)
  quad:setViewport((x + (scrollX or 0)) / sx, (y + (scrollY or 0)) / sy, w / sx, h / sy, iw, ih)
  g.draw(img, quad, x, y, 0, sx, sy)
  return true
end

-- A single sprite centred on (cx, cy), scaled to `size` px wide.
function Skin.sprite(g, name, cx, cy, size, rotation)
  local img = Skin.image(name)
  if not img then return false end
  local iw, ih = img:getDimensions()
  local s = size / iw
  g.draw(img, cx, cy, rotation or 0, s, s, iw / 2, ih / 2)
  return true
end

-- A textured four-point polygon (building walls and roofs). pts = {x1,y1,...,x4,y4},
-- uvs = {u1,v1,...,u4,v4} in tile repeats, colour tints the texture.
function Skin.quad(g, name, pts, uvs, r, gr, b, a)
  local img = Skin.image(name)
  if not img then return false end
  mesh = mesh or g.newMesh(4, "fan", "stream")
  mesh:setTexture(img)
  mesh:setVertices({
    { pts[1], pts[2], uvs[1], uvs[2], r, gr, b, a or 1 },
    { pts[3], pts[4], uvs[3], uvs[4], r, gr, b, a or 1 },
    { pts[5], pts[6], uvs[5], uvs[6], r, gr, b, a or 1 },
    { pts[7], pts[8], uvs[7], uvs[8], r, gr, b, a or 1 },
  })
  g.setColor(1, 1, 1, 1)
  g.draw(mesh)
  return true
end

return Skin
