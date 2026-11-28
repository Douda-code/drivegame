-- Dashboard structure, pillars, windshield frame, and rear-view mirror.
local Dashboard = {}
Dashboard.__index = Dashboard

function Dashboard.new()
  return setmetatable({}, Dashboard)
end

function Dashboard:windshieldRect(layout)
  return layout:windshield()
end

function Dashboard:draw(g, w, h, layout)
  local wx, wy, ww, wh = layout:windshield()

  g.setColor(0.07, 0.07, 0.08)
  g.rectangle("fill", 0, 0, w, wy)
  g.polygon("fill", 0, 0, wx, wy, wx, wy + wh, 0, h)
  g.polygon("fill", w, 0, wx + ww, wy, wx + ww, wy + wh, w, h)

  g.setColor(0.11, 0.11, 0.13)
  g.rectangle("fill", 0, wy + wh, w, h - (wy + wh))
  g.setColor(0.16, 0.16, 0.19)
  g.rectangle("fill", wx, wy + wh - 6, ww, 10)

  g.setColor(0.05, 0.05, 0.06)
  g.rectangle("fill", w / 2 - 70, wy + 4, 140, 34, 8)
  g.setColor(0.25, 0.3, 0.38)
  g.rectangle("fill", w / 2 - 64, wy + 8, 128, 26, 6)
end

return Dashboard
