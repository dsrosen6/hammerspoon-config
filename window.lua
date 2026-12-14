---@alias WindowUnit "left"|"right"|"top"|"bottom"|"max"|"leftThird"|"centerThird"|"rightThird"|"leftTwoThirds"|"centerTwoThirds"|"rightTwoThirds"

---@class Window
local M = {}

hs.window.animationDuration = 0

---@type table<WindowUnit, hs.geometry>
M.units = {
	left = hs.geometry.rect(0, 0, 0.5, 1),
	right = hs.geometry.rect(0.5, 0, 0.5, 1),
	top = hs.geometry.rect(0, 0, 1, 0.5),
	bottom = hs.geometry.rect(0, 0.5, 1, 0.5),
	max = hs.geometry.rect(0, 0, 1, 1),
	leftThird = hs.geometry.rect(0, 0, 1 / 3, 1),
	centerThird = hs.geometry.rect(1 / 3, 0, 1 / 3, 1),
	rightThird = hs.geometry.rect(2 / 3, 0, 1 / 3, 1),
	leftTwoThirds = hs.geometry.rect(0, 0, 2 / 3, 1),
	centerTwoThirds = hs.geometry.rect(1 / 6, 0, 2 / 3, 1),
	rightTwoThirds = hs.geometry.rect(1 / 3, 0, 2 / 3, 1),
}

---@class WindowGapSides
---@field top? number
---@field right? number
---@field bottom? number
---@field left? number

---@class WindowGaps
---@field inner number Pixels between adjacent windows
---@field outer number|WindowGapSides Pixels between windows and the screen edges; a number for all sides, or per side (missing sides are 0)

---@type WindowGaps
M.gaps = { inner = 8, outer = 8 }

---@return hs.window|nil
local function focused() return hs.window.focusedWindow() end

--- Turn a unit rect into an absolute frame on `screen`, applying M.gaps
---@param screen hs.screen
---@param unit hs.geometry
---@return hs.geometry
local function gappedFrame(screen, unit)
	local s = screen:frame() -- excludes menu bar and Dock
	local o = M.gaps.outer
	if type(o) == "number" then
		o = { top = o, right = o, bottom = o, left = o }
	end
	local top, right, bottom, left = o.top or 0, o.right or 0, o.bottom or 0, o.left or 0
	local half = M.gaps.inner / 2
	local w, h = s.w - left - right, s.h - top - bottom
	local f = hs.geometry.rect(s.x + left + unit.x * w, s.y + top + unit.y * h, unit.w * w, unit.h * h)

	-- split the inner gap across edges that face another tile, not the screen edge
	local eps = 0.001
	if unit.x > eps then
		f.x = f.x + half
		f.w = f.w - half
	end
	if unit.x + unit.w < 1 - eps then
		f.w = f.w - half
	end
	if unit.y > eps then
		f.y = f.y + half
		f.h = f.h - half
	end
	if unit.y + unit.h < 1 - eps then
		f.h = f.h - half
	end
	return f
end

--- Move the focused window to a unit rect of its current screen, with gaps
---@param unit WindowUnit Name of a rect in M.units
function M.moveTo(unit)
	local win = focused()
	if not win then
		return
	end
	win:setFrame(gappedFrame(win:screen(), M.units[unit]))
end

-- Last cycle press; the cycle restarts if the window, cycle, or frame no longer matches
local lastCycle = { winId = nil, units = nil, step = 0, frame = nil }

--- Move the focused window to the next unit in `units`, starting over at the first
--- if the window was moved or another window or cycle was used since the last press
---@param units WindowUnit[] Unit names in cycle order
function M.cycle(units)
	local win = focused()
	if not win then
		return
	end
	local continuing = lastCycle.winId == win:id() and lastCycle.units == units and lastCycle.frame == win:frame()
	local step = continuing and lastCycle.step % #units + 1 or 1
	M.moveTo(units[step])
	-- store the actual frame, since some apps don't resize exactly as asked
	lastCycle = { winId = win:id(), units = units, step = step, frame = win:frame() }
end

--- Center the focused window inside the gapped screen area, shrinking it only if it doesn't fit
function M.center()
	local win = focused()
	if not win then
		return
	end
	local area = gappedFrame(win:screen(), M.units.max)
	local f = win:frame()
	f.w = math.min(f.w, area.w)
	f.h = math.min(f.h, area.h)
	f.x = area.x + (area.w - f.w) / 2
	f.y = area.y + (area.h - f.h) / 2
	win:setFrame(f)
end

--- Send the focused window to the next display, keeping its relative size
function M.toNextScreen()
	local win = focused()
	if not win then
		return
	end
	win:moveToScreen(win:screen():next())
end

--- Bind each key in `binds` to move the focused window to its unit, using `mods`
---@param mods Modifier[] Modifier keys, e.g. {"cmd", "ctrl", "alt"} for hyper
---@param binds table<string, WindowUnit> Key -> unit name, e.g. { Left = "left" }
function M.bindUnits(mods, binds)
	for key, unit in pairs(binds) do
		hs.hotkey.bind(mods, key, function() M.moveTo(unit) end)
	end
end

--- Bind each key in `binds` to cycle the focused window through its units, using `mods`
---@param mods Modifier[] Modifier keys, e.g. {"cmd", "ctrl", "alt"} for hyper
---@param binds table<string, WindowUnit[]> Key -> unit names, e.g. { H = { "left", "leftThird", "leftTwoThirds" } }
function M.bindCycles(mods, binds)
	for key, units in pairs(binds) do
		hs.hotkey.bind(mods, key, function() M.cycle(units) end)
	end
end

return M
