local M = {}

--- Seconds to wait for Spotlight to appear before switching to its clipboard view
M.delay = 0.2

local timer -- kept in a variable so it isn't garbage collected

--- Open Spotlight's clipboard view (cmd+space, then cmd+4)
function M.open()
	hs.eventtap.keyStroke({ "cmd" }, "space", 0)
	timer = hs.timer.doAfter(M.delay, function() hs.eventtap.keyStroke({ "cmd" }, "4", 0) end)
end

return M
