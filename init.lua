hs.loadSpoon("EmmyLua")
local apps = require("apps")
local clipboard = require("clipboard")
local key = require("key")
local window = require("window")

hs.hotkey.bind(key.hyperShift, "r", hs.reload)
hs.hotkey.bind({ "cmd", "alt" }, "l", hs.caffeinate.lockScreen)
hs.hotkey.bind(key.hyper, "c", clipboard.open)
hs.hotkey.bind(key.hyperShift, "d", function()
	hs.osascript.applescript(
		'tell application "System Events" to tell dock preferences to set autohide to not autohide'
	)
end)

apps.bindApps(key.hyper, {
	E = "Finder",
	B = "Google Chrome",
	A = "Claude",
	D = "Discord",
	S = "Music",
	T = "Messages",
	Return = "Rex",
	["1"] = "1Password",
	[","] = "System Settings",
})

apps.bindApps(key.hyperShift, {
	Return = "Ghostty",
})

window.gaps = { inner = 10, outer = { top = 6, right = 12, bottom = 12, left = 12 } }
window.bindUnits(key.hyper, {
	M = "max",
})

window.bindCycles(key.hyper, {
	H = { "left", "leftThird", "leftTwoThirds" },
	L = { "right", "rightThird", "rightTwoThirds" },
})

window.bindCycles(key.hyperShift, {
	M = { "centerTwoThirds", "centerThird" },
})
