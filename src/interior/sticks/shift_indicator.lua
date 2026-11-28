-- P/N/R selector plate. Thin component wrapper around StickShift:drawIndicator so the plate
-- is placed and debugged like every other component.
local Component = require("src.interior.component")

local ShiftIndicator = Component.extend("shift_indicator", { status = "working" })

function ShiftIndicator:init(shifter)
  self.shifter = shifter
end

function ShiftIndicator:draw(g, rect, state)
  self.shifter:drawIndicator(g, rect.x, rect.y, rect.size)
end

function ShiftIndicator:bounds(rect)
  local size = rect.size
  return rect.x, rect.y, size * 0.9 + size + size * 1.55 * (#self.shifter.gears - 1), size * 2.55
end

return ShiftIndicator
