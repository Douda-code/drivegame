-- Real-world scale. One constant ties world pixels to metres; speeds and accelerations elsewhere are
-- written in real units (mph, m/s^2) and converted here, so retuning the feel is one number.
local Units = {}

Units.PX_PER_METER = 10        -- the ~5.6 m cab is the 56 px sprite
Units.MPS_PER_MPH = 0.44704

function Units.metersToPx(m) return m * Units.PX_PER_METER end
function Units.pxToMeters(px) return px / Units.PX_PER_METER end
function Units.mphToPx(mph) return mph * Units.MPS_PER_MPH * Units.PX_PER_METER end      -- px per second
function Units.pxToMph(pxPerSecond) return pxPerSecond / (Units.MPS_PER_MPH * Units.PX_PER_METER) end

return Units
