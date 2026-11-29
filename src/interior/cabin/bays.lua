-- Bezels for the four dash bays (switches / driver / center stack / taxi side).
-- Drawn right after the dashboard so every component sits inside a framed bay.
local Component = require("src.interior.component")
local Kit = require("src.interior.draw_kit")

local Bays = Component.extend("bays", { status = "placeholder", debug = false })

function Bays:draw(g, screen, state)
  local bays = state.layout.bays
  Kit.bay(g, bays.switches)
  Kit.bay(g, bays.driver)
  Kit.bay(g, bays.center)
  Kit.bay(g, bays.taxi)
  -- hazard accent on the lower lip of the two outer bays
  for _, key in ipairs({ "switches", "taxi" }) do
    local b = bays[key]
    local lip = math.max(4, state.layout.h * 0.005)
    Kit.hazard(g, b.x + b.w * 0.12, b.y + b.h - lip * 2.1, b.w * 0.76, lip)
  end
  g.setColor(1, 1, 1)
end

return Bays
