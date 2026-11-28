-- Base class for everything drawn inside the cab.
-- Contract (every interior component follows it, so any model can add or swap one):
--   Class.new(...)                       create
--   comp:update(dt, state)               optional, per frame
--   comp:draw(g, rect, state)            procedural placeholder drawing
--   comp:mousepressed(x, y, btn, rect, state) -> boolean (true = click consumed), optional
-- `rect` comes from layout.lua; `state` is the shared table built in interior/init.lua.
-- Real art: set opts.skin = "<name>" and drop assets/sprites/interior/<name>.png; render() then
-- uses the PNG instead of draw() automatically (see skin.lua). Only for components without moving
-- parts; things with needles/handles need their own layered art later.
local Skin = require("src.interior.skin")

local Component = {}
Component.__index = Component

-- opts: skin (png name), status ("working" | "placeholder"), debug (false = hide in F4 overlay)
function Component.extend(name, opts)
  opts = opts or {}
  local class = setmetatable({}, { __index = Component })
  class.__index = class
  class.componentName = name
  class.skin = opts.skin
  class.status = opts.status or "placeholder"
  class.debugOutline = opts.debug ~= false
  function class.new(...)
    local obj = setmetatable({}, class)
    if obj.init then obj:init(...) end
    return obj
  end
  return class
end

function Component:update(dt, state) end

function Component:mousepressed(x, y, button, rect, state) return false end

function Component:skinRotation(state) return 0 end

-- Called by the interior each frame. Uses the PNG skin when one exists, else draw().
function Component:render(g, rect, state)
  if self.skin and Skin.draw(g, self.skin, rect, self:skinRotation(state)) then return end
  self:draw(g, rect, state)
end

-- Screen-space box for the F4 debug overlay: x, y, w, h (or nil to skip).
function Component:bounds(rect)
  if rect.w and rect.h then return rect.x, rect.y, rect.w, rect.h end
  if rect.radius then
    return rect.x - rect.radius, rect.y - rect.radius, rect.radius * 2, rect.radius * 2
  end
  return nil
end

return Component
