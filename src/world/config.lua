-- Geometry and road rules. Change sizes here; everything else derives from them.
return {
  LANE = 56,        -- one traffic lane (the car is 32 px wide)
  SIDEWALK = 36,
  ALLEY = 64,

  roadClasses = {
    avenue = { lanes = 2, width = 56 * 4 },   -- 2 lanes each way
    street = { lanes = 1, width = 56 * 2 },   -- 1 lane each way
    alley  = { lanes = 1, width = 64 },
    bridge = { lanes = 2, width = 56 * 4 },
  },

  -- N-S lines in these districts are all avenues; elsewhere every Nth line is one (E-W lines: main streets).
  allAvenueDistricts = { manhattan = true, bronx = true },
  avenueEvery = { v = 3, h = 4 },
}
