-- Optional PNG skins. Looks for assets/sprites/interior/<name>.png; missing file = no skin,
-- so the procedural placeholder keeps drawing. Add art one component at a time.
local Skin = { dir = "assets/sprites/interior/", cache = {} }

function Skin.image(name)
  local cached = Skin.cache[name]
  if cached ~= nil then return cached or nil end
  local path = Skin.dir .. name .. ".png"
  local img = false
  if love.filesystem.getInfo(path) then
    local ok, loaded = pcall(love.graphics.newImage, path)
    if ok then img = loaded end
  end
  Skin.cache[name] = img
  return img or nil
end

-- Draws the PNG stretched over rect (x,y,w,h) or a circle rect (x,y,radius). Returns true if drawn.
function Skin.draw(g, name, rect, rotation)
  local img = Skin.image(name)
  if not img then return false end
  local x, y, w, h
  if rect.w and rect.h then
    x, y, w, h = rect.x, rect.y, rect.w, rect.h
  elseif rect.radius then
    x, y, w, h = rect.x - rect.radius, rect.y - rect.radius, rect.radius * 2, rect.radius * 2
  else
    return false
  end
  local iw, ih = img:getDimensions()
  g.setColor(1, 1, 1)
  g.draw(img, x + w / 2, y + h / 2, rotation or 0, w / iw, h / ih, iw / 2, ih / 2)
  return true
end

return Skin
