hs.loadSpoon("EmmyLua")
local apps = require("apps")
local key = require("key")
local window = require("window")

hs.hotkey.bind(key.hyperShift, "r", hs.reload)
hs.hotkey.bind({ "cmd", "alt" }, "l", hs.caffeinate.lockScreen)

apps.bindApps(key.hyper, {
	E = "Finder",
	B = "Google Chrome",
	A = "Claude",
	D = "Discord",
	S = "Music",
	T = "Messages",
	Return = "Ghostty",
	["1"] = "1Password",
	[","] = "System Settings",
})

apps.bindApps(key.hyperShift, {
	Return = "Herdr",
})

window.gaps = { inner = 10, outer = 12 }
window.bindUnits(key.hyper, {
	M = "max",
})

window.bindCycles(key.hyper, {
	H = { "left", "leftThird", "leftTwoThirds" },
	L = { "right", "rightThird", "rightTwoThirds" },
	C = { "centerTwoThirds", "centerThird" },
})
