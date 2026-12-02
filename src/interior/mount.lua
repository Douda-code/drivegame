-- Wall bracket shared by the GPS and the rear-view mirror: a short arm leaving the unit and a
-- screwed plate on the pillar. Drawn in the unit's own frame: the arm leaves the point (cx, y) upward
-- (-y); rotate the graphics state to point it anywhere else.
local Kit = require("src.interior.draw_kit")

local Mount = {}

function Mount.draw(g, cx, y, arm, armWidth, plateWidth, plateThickness)
  g.setColor(0, 0, 0, 0.4)
  g.rectangle("fill", cx - armWidth / 2 + 2, y - arm + 3, armWidth, arm + 2)
  g.setColor(0.05, 0.05, 0.055)
  g.rectangle("fill", cx - armWidth / 2, y - arm, armWidth, arm + 3, 2, 2)
  g.setColor(0.30, 0.32, 0.34, 0.8)
  g.line(cx - armWidth / 3, y - arm, cx - armWidth / 3, y)
  g.setColor(0, 0, 0, 0.45)
  g.rectangle("fill", cx - plateWidth / 2 + 2, y - arm - plateThickness + 3, plateWidth, plateThickness, 2, 2)
  g.setColor(0.24, 0.25, 0.26)
  g.rectangle("fill", cx - plateWidth / 2, y - arm - plateThickness, plateWidth, plateThickness, 2, 2)
  Kit.screw(g, cx - plateWidth * 0.34, y - arm - plateThickness / 2, plateThickness * 0.27)
  Kit.screw(g, cx + plateWidth * 0.34, y - arm - plateThickness / 2, plateThickness * 0.27)
end

return Mount
