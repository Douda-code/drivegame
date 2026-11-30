-- Demo city map (NYC-inspired). EDIT THIS FILE to reshape the city. North is up.
-- Each character is one city block (cell). Roads run on the lines between cells.
--   ~ water   M Manhattan   X Bronx   K Brooklyn   Q Queens   S Staten Island
--   J New Jersey   L Long Island   p park (drivable edge roads only)   F forest (no roads of its own)
return {
  cellW = 760, cellH = 420,   -- one block incl. half the roads around it, in world px
  names = {
    manhattan = "MANHATTAN",
    bronx = "THE BRONX",
    brooklyn = "BROOKLYN",
    queens = "QUEENS",
    staten = "STATEN ISLAND",
    nj = "NEW JERSEY",
    li = "LONG ISLAND",
    park = "PARK",
    forest = "WOODS",
    water = "WATER",
  },
  rows = {
    "FFF~~FFXXXXXXFF~~~~~",
    "FFF~~FFXXXXXXFF~~~~~",
    "FFF~~XXXXXXXXFF~~~~~",
    "FFF~~~~~~~XXXXXQQFFF",
    "FFF~~MMM~~XXXXXQQFFF",
    "JJJ~~MMM~~QQQQQQQLLL",
    "JJJ~~MMM~~QQQQQQQLLL",
    "JJJ~~MMM~~QQQppQQLLL",
    "JJJ~~MMM~~QQQppQQLFF",
    "JJJ~~Mpp~~QQQppQQLFF",
    "FFJ~~Mpp~~QQQQQQQLFF",
    "FFJ~~Mpp~~QQQQQQQLFF",
    "FFJ~~Mpp~~QQQQQQQLFF",
    "FFJ~~MMM~~KKKKKKKLLL",
    "FFJ~~MMM~~KKKKKKKLLL",
    "JJJ~~MMM~~KKppKKKLLL",
    "JJJ~~MMM~~KKppKKKLLL",
    "JJJ~~MMM~~KKppKKKLLL",
    "JJJ~~MMM~~KKKKKKKLLL",
    "JJJ~~MMM~~KKKKKKKLLL",
    "JJJ~~~~~~~KKKKKKKLLL",
    "JJJ~~~~~~~~~~~~~~LLL",
    "JJJ~~~~~~~~~~~~~~LLL",
    "JJJ~~~SSSSSSS~~~~~~~",
    "JJJ~~~SSFFFSS~~~~~~~",
    "~~~~~~SSFFFSS~~~~~~~",
    "~~~~~~SSFFFSS~~~~~~~",
    "~~~~~~SSSSSSS~~~~~~~",
  },
  -- Bridges: straight road pieces over water. axis h = along a horizontal line, columns from..to;
  --          axis v = along a vertical line, rows from..to.
  bridges = {
    { name = "Queensboro Bridge", axis = "h", line = 7, from = 8, to = 9 },
    { name = "Williamsburg Bridge", axis = "h", line = 13, from = 8, to = 9 },
    { name = "Brooklyn Bridge", axis = "h", line = 17, from = 8, to = 9 },
    { name = "George Washington Br.", axis = "h", line = 6, from = 3, to = 4 },
    { name = "Lincoln Crossing", axis = "h", line = 15, from = 3, to = 4 },
    { name = "Harlem River Bridge", axis = "v", line = 6, from = 3, to = 3 },
    { name = "Willis Ave Bridge", axis = "v", line = 8, from = 3, to = 3 },
    { name = "Verrazzano Bridge", axis = "v", line = 11, from = 21, to = 22 },
    { name = "Goethals Bridge", axis = "h", line = 24, from = 3, to = 5 },
  },
  -- Named places for the HUD / GPS (first match wins). Cell rectangles, inclusive.
  areas = {
    { name = "Central Park", c0 = 6, r0 = 9, c1 = 7, r1 = 12 },
    { name = "Prospect Park", c0 = 12, r0 = 15, c1 = 13, r1 = 17 },
    { name = "Flushing Meadows", c0 = 13, r0 = 7, c1 = 14, r1 = 9 },
    { name = "Pelham Bay Park", c0 = 13, r0 = 0, c1 = 14, r1 = 2 },
    { name = "Van Cortlandt Park", c0 = 5, r0 = 0, c1 = 6, r1 = 1 },
    { name = "Staten Island Greenbelt", c0 = 8, r0 = 24, c1 = 10, r1 = 26 },
    { name = "Harlem River", c0 = 3, r0 = 3, c1 = 9, r1 = 3 },
    { name = "Hudson River", c0 = 3, r0 = 0, c1 = 4, r1 = 19 },
    { name = "East River", c0 = 8, r0 = 4, c1 = 9, r1 = 19 },
    { name = "Upper Bay", c0 = 3, r0 = 20, c1 = 9, r1 = 22 },
    { name = "Upper Bay", c0 = 10, r0 = 21, c1 = 16, r1 = 22 },
    { name = "Lower Bay", c0 = 13, r0 = 23, c1 = 19, r1 = 27 },
  },
  spawn = { line = 6, row = 14, lane = 84 },   -- Manhattan avenue, northbound outer lane
}
