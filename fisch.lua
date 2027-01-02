if not game:IsLoaded() then
	game.Loaded:Wait()
end
repeat
	task.wait()
until game:GetService("Players").LocalPlayer
game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")
local VirtualInputManager = nil
pcall(function()
	VirtualInputManager = game:GetService("VirtualInputManager")
end)

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

local function notify(msg)
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", {
			Title = "Zer0 hub",
			Text = tostring(msg),
			Duration = 3,
		})
	end)
end

local Session = {alive = true, connections = {}, toggles = {}, menuKey = Enum.KeyCode.RightShift}
Session.run = function(number, body)
	local ok, problem = pcall(body)
	if not ok then
		warn("Zer0 hub part " .. number .. " failed: " .. tostring(problem))
		pcall(function()
			game:GetService("StarterGui"):SetCore("SendNotification", {
				Title = "Zer0 hub part " .. number .. " failed",
				Text = string.sub(tostring(problem), -90),
				Duration = 30,
			})
		end)
	end
end

local function bind(signal, handler)
	local connection = signal:Connect(handler)
	table.insert(Session.connections, connection)
	return connection
end

do
	local fileName = "Zer0Hub_settings.json"
	local HttpService = game:GetService("HttpService")
	local pending = false
	Session.saved = {}
	pcall(function()
		if isfile and readfile and isfile(fileName) then
			local data = HttpService:JSONDecode(readfile(fileName))
			if type(data) == "table" then
				Session.saved = data
			end
		end
	end)
	Session.save = function()
		if pending then
			return
		end
		pending = true
		task.delay(0.4, function()
			pending = false
			pcall(function()
				writefile(fileName, HttpService:JSONEncode(Session.saved))
			end)
		end)
	end
end

local FishingState = {
	AutoFishing = false,
	AutoCast = true,
	AutoShake = true,
	AutoReel = true,
	ControlBarChangerEnabled = false,
	ControlBarSize = 0.5,
	ProgressSpeedEnabled = false,
	ProgressSpeedValue = 1,
	CastMode = "Instant",
	CastPower = {["Amazing!!"] = true, ["Perfect!"] = true},
	ShakeMethod = "Fire Signal",
	ShakeSpeed = "Fast",
	ReelMode = "Instant",
	ReelType = "Fill Bar",
}

local CastPowerRanges = {
	["Meh.."] = {min = 1, max = 15},
	["Fine."] = {min = 16, max = 35},
	["Good!"] = {min = 36, max = 55},
	["Great!"] = {min = 56, max = 75},
	["Amazing!!"] = {min = 76, max = 95},
	["Perfect!"] = {min = 96, max = 100},
}

local MiscState = {
	FullBrightness = false,
	InfiniteJump = false,
	SpeedEnabled = false,
	WalkSpeed = 16,
	Noclip = false,
}

local AutoState = {
	AutoSell = false,
	SellInterval = 60,
	AutoAppraise = false,
	SelectedAppraiser = "Appraiser",
	SelectedTier = "None",
	SelectedSize = "None",
	SelectedMutations = {},
}

local Locations = {
	["???"] = CFrame.new(Vector3.new(497.28, -655.42, -1770.71), Vector3.new(497.28, -655.42, -1770.71) + Vector3.new(0.416, 0, 0.909)),
	["Abyssal Zenith"] = CFrame.new(-13587.12, -11048.69, 150.76) * CFrame.Angles(math.rad(0), math.rad(84.1), math.rad(-0.0)),
	["Ancient Archives"] = CFrame.new(-3169.66, -747.26, 1707.43) * CFrame.Angles(math.rad(1.63), math.rad(-2.59), math.rad(0.07)),
	["Ancient Isle"] = CFrame.new(6009.13, 196.5, 291.15) * CFrame.Angles(math.rad(-180), math.rad(6.19), math.rad(180)),
	["Atlantean Storm"] = CFrame.new(-3655.41, 131.52, 784.57) * CFrame.Angles(math.rad(180), math.rad(-20.3), math.rad(180)),
	["Atlantis"] = CFrame.new(Vector3.new(-4260.43, -603.4, 1825.14), Vector3.new(-4260.43, -603.4, 1825.14) + Vector3.new(0.231, 0, 0.973)),
	["Birch Cay"] = CFrame.new(Vector3.new(1688.56, 147.51, -2388.44), Vector3.new(1688.56, 147.51, -2388.44) + Vector3.new(0.474, 0, -0.88)),
	["Blue Moon - First Sea"] = CFrame.new(Vector3.new(2743.25, 131.5, 2512.18), Vector3.new(2743.25, 131.5, 2512.18) + Vector3.new(0.328, 0, -0.945)),
	["Boreal Pines"] = CFrame.new(21398.31, 136.31, 3868.33) * CFrame.Angles(math.rad(180), math.rad(62.21), math.rad(-180)),
	["Brine Pool"] = CFrame.new(Vector3.new(-1787.6, -142.69, -3384.5), Vector3.new(-1787.6, -142.69, -3384.5) + Vector3.new(-0.0, 0, -1)),
	["Calm Zone"] = CFrame.new(-4324.18, -11184.44, 3673.34) * CFrame.Angles(math.rad(0), math.rad(-16.56), math.rad(0)),
	["Carrot Garden"] = CFrame.new(Vector3.new(3719.45, -1127.99, -1089.54), Vector3.new(3719.45, -1127.99, -1089.54) + Vector3.new(0.663, 0, -0.749)),
	["Castaway Cliffs"] = CFrame.new(617.36, 161.43, -1834.32) * CFrame.Angles(math.rad(-0.0), math.rad(49.97), math.rad(0)),
	["Challenger's Deep"] = CFrame.new(670.2, -3357.35, -1693.42) * CFrame.Angles(math.rad(-180), math.rad(-76.9), math.rad(-180)),
	["Collapsed Ruins"] = CFrame.new(Vector3.new(3143.34, -1101.96, 1624.77), Vector3.new(3143.34, -1101.96, 1624.77) + Vector3.new(0, 0, 1)),
	["Coral Bestion"] = CFrame.new(Vector3.new(2524.73, -1096.11, 849.94), Vector3.new(2524.73, -1096.11, 849.94) + Vector3.new(-0.131, 0, 0.991)),
	["Crimson Cavern"] = CFrame.new(-1009.28, -340.64, -4882.14) * CFrame.Angles(math.rad(-180), math.rad(-2.88), math.rad(-180)),
	["Crowned Ruins"] = CFrame.new(Vector3.new(3121.78, -1127.33, 2050.75), Vector3.new(3121.78, -1127.33, 2050.75) + Vector3.new(-0.054, 0, 0.999)),
	["Cryogenic Canal"] = CFrame.new(Vector3.new(19988.45, 913.86, 5407.79), Vector3.new(19988.45, 913.86, 5407.79) + Vector3.new(-0.225, 0, -0.974)),
	["Crystal Cove"] = CFrame.new(1373.33, -603.41, 2336.49) * CFrame.Angles(math.rad(-0.0), math.rad(-26.64), math.rad(0)),
	["Crystal Fissure"] = CFrame.new(Vector3.new(21731.42, 134.47, 4001.87), Vector3.new(21731.42, 134.47, 4001.87) + Vector3.new(0.575, 0, 0.818)),
	["Cultist Lair"] = CFrame.new(Vector3.new(4260.41, -2003, -4677.1), Vector3.new(4260.41, -2003, -4677.1) + Vector3.new(-0.115, 0, -0.993)),
	["Cultist Lair - Entrance"] = CFrame.new(Vector3.new(50.77, -288.42, 1910.56), Vector3.new(50.77, -288.42, 1910.56) + Vector3.new(0.003, 0, -1)),
	["Disolate Deep"] = CFrame.new(Vector3.new(-1493.85, -234.7, -2837.54), Vector3.new(-1493.85, -234.7, -2837.54) + Vector3.new(-0.171, 0, -0.985)),
	["Detonator's Rest"] = CFrame.new(Vector3.new(-1403.91, -843.74, -3482.22), Vector3.new(-1403.91, -843.74, -3482.22) + Vector3.new(0.206, 0, 0.979)),
	["Earmark Island"] = CFrame.new(Vector3.new(1279.13, 140.1, 542.61), Vector3.new(1279.13, 140.1, 542.61) + Vector3.new(-0.047, 0, -0.999)),
	["Ethereal Abyss"] = CFrame.new(Vector3.new(-3790.56, -566.77, 1852.19), Vector3.new(-3790.56, -566.77, 1852.19) + Vector3.new(-0.328, 0, 0.945)),
	["Ethereal Trial"] = CFrame.new(Vector3.new(-3803.22, -664.01, 1830.52), Vector3.new(-3803.22, -664.01, 1830.52) + Vector3.new(0.039, 0, 0.999)),
	["Executive Headquaters"] = CFrame.new(Vector3.new(-37.26, -246.55, 205.14), Vector3.new(-37.26, -246.55, 205.14) + Vector3.new(0.129, 0, 0.992)),
	["Forgotten Tample"] = CFrame.new(Vector3.new(-5125.93, -1759.56, -9871.6), Vector3.new(-5125.93, -1759.56, -9871.6) + Vector3.new(-0.001, 0, 1)),
	["Forsaken Shores"] = CFrame.new(-2699.87, 130.61, 1423.95) * CFrame.Angles(math.rad(-180), math.rad(-12.24), math.rad(180)),
	["Frigid Cavern"] = CFrame.new(Vector3.new(19800.15, 424.73, 5346.64), Vector3.new(19800.15, 424.73, 5346.64) + Vector3.new(-0.231, 0, -0.973)),
	["Ghost Tavern"] = CFrame.new(Vector3.new(295.04, 800, -6893.89), Vector3.new(295.04, 800, -6893.89) + Vector3.new(-0.103, 0, -0.995)),
	["Glacial Grotto"] = CFrame.new(Vector3.new(19934.08, 1211.92, 5282.95), Vector3.new(19934.08, 1211.92, 5282.95) + Vector3.new(0.601, 0, -0.799)),
	["Grand Reef"] = CFrame.new(Vector3.new(-3618.28, 140, 502.1), Vector3.new(-3618.28, 140, 502.1) + Vector3.new(-0.0, 0, -1)),
	["Haddock Rock"] = CFrame.new(Vector3.new(-527.92, 156.33, -464.76), Vector3.new(-527.92, 156.33, -464.76) + Vector3.new(-0.233, 0, -0.972)),
	["Half of Whisper"] = CFrame.new(Vector3.new(4313.69, -2234.82, -4681.31), Vector3.new(4313.69, -2234.82, -4681.31) + Vector3.new(-0.353, 0, -0.936)),
	["Harvesters Spike"] = CFrame.new(Vector3.new(-1260.49, 134.6, 1579.02), Vector3.new(-1260.49, 134.6, 1579.02) + Vector3.new(-0.391, 0, -0.92)),
	["Inner Tidefall Castle"] = CFrame.new(Vector3.new(4542.61, -1101.11, 946.08), Vector3.new(4542.61, -1101.11, 946.08) + Vector3.new(0.148, 0, 0.989)),
	["Keepers Altar"] = CFrame.new(Vector3.new(1319.22, -805.29, -105.08), Vector3.new(1319.22, -805.29, -105.08) + Vector3.new(-0.041, 0, -0.999)),
	["Kraken Pool"] = CFrame.new(Vector3.new(-4398.01, -996.26, 2051.75), Vector3.new(-4398.01, -996.26, 2051.75) + Vector3.new(-0.13, 0, -0.992)),
	["Lost Jungle"] = CFrame.new(Vector3.new(-2708.26, 150.2, -2054.09), Vector3.new(-2708.26, 150.2, -2054.09) + Vector3.new(-0.463, 0, -0.886)),
	["Liminescent Cavern"] = CFrame.new(-982.57, -334.48, -4128.87) * CFrame.Angles(math.rad(-180), math.rad(17.14), math.rad(180)),
	["Merlins Hut"] = CFrame.new(Vector3.new(-946.89, 222.42, -985.54), Vector3.new(-946.89, 222.42, -985.54) + Vector3.new(0.314, 0, -0.949)),
	["Mineshaft"] = CFrame.new(-723.16, -864.75, -118.71) * CFrame.Angles(math.rad(180), math.rad(35.7), math.rad(-180)),
	["Moosewood"] = CFrame.new(495.5, 160.8, 236.58) * CFrame.Angles(math.rad(-180), math.rad(34.91), math.rad(180)),
	["Mossjaw Rest"] = CFrame.new(Vector3.new(-4857.97, -1790.56, -10220.56), Vector3.new(-4857.97, -1790.56, -10220.56) + Vector3.new(0.017, 0, -0.999)),
	["Mushgrove"] = CFrame.new(Vector3.new(2666.55, 133.5, -758.31), Vector3.new(2666.55, 133.5, -758.31) + Vector3.new(-0.002, 0, -1)),
	["Mysterious Crack"] = CFrame.new(Vector3.new(-1108.5, -292.26, -3279.06), Vector3.new(-1108.5, -292.26, -3279.06) + Vector3.new(0.002, 0, -1)),
	["Mysterious River"] = CFrame.new(Vector3.new(-1019.86, -325.13, -3748.9), Vector3.new(-1019.86, -325.13, -3748.9) + Vector3.new(0.002, 0, -1)),
	["Northern Expedition"] = CFrame.new(-1881.33, 130.13, 3740.5) * CFrame.Angles(math.rad(-0.0), math.rad(-26.12), math.rad(-0.0)),
	["OverGrowth Caves"] = CFrame.new(20298.65, 271.44, 5515.72) * CFrame.Angles(math.rad(180), math.rad(-9.07), math.rad(-180)),
	["Passage of Oaths"] = CFrame.new(Vector3.new(4363.88, -2482.57, -4682.22), Vector3.new(4363.88, -2482.57, -4682.22) + Vector3.new(-0.009, 0, -1)),
	["Poseidon Tample"] = CFrame.new(Vector3.new(-4285.63, -683.42, 1168.26), Vector3.new(-4285.63, -683.42, 1168.26) + Vector3.new(-0.036, 0, -0.999)),
	["Poseidon Trial"] = CFrame.new(Vector3.new(-3807.24, -550.69, 1082.53), Vector3.new(-3807.24, -550.69, 1082.53) + Vector3.new(0.623, 0, -0.782)),
	["Roslit Bay"] = CFrame.new(Vector3.new(-1684.01, 156.08, 439.96), Vector3.new(-1684.01, 156.08, 439.96) + Vector3.new(-0.001, 0, -1)),
	["Roslit Volcano"] = CFrame.new(Vector3.new(-1896.77, 176.63, 302.68), Vector3.new(-1896.77, 176.63, 302.68) + Vector3.new(0.261, 0, 0.965)),
	["Roslit Hamlet"] = CFrame.new(Vector3.new(-1459.95, 133.14, 701.61), Vector3.new(-1459.95, 133.14, 701.61) + Vector3.new(-0.0, 0, -1)),
	["Roslit Pond"] = CFrame.new(Vector3.new(-1787.08, 148.07, 636.5), Vector3.new(-1787.08, 148.07, 636.5) + Vector3.new(0.202, 0, 0.979)),
	["Scoria Reach"] = CFrame.new(-5065.83, 137.99, -1358.46) * CFrame.Angles(math.rad(-0.0), math.rad(61.97), math.rad(0)),
	["Snow Burrow"] = CFrame.new(Vector3.new(2759.1, 97.95, 2602.91), Vector3.new(2759.1, 97.95, 2602.91) + Vector3.new(-0.055, 0, -0.998)),
	["Snowcap"] = CFrame.new(Vector3.new(2799.17, 143.06, 2567.33), Vector3.new(2799.17, 143.06, 2567.33) + Vector3.new(0.238, 0, 0.971)),
	["Snowcap Cave"] = CFrame.new(Vector3.new(2873.89, 144.51, 2601.3), Vector3.new(2873.89, 144.51, 2601.3) + Vector3.new(-0.374, 0, -0.927)),
	["Statue Of Sovereignty"] = CFrame.new(Vector3.new(-138.67, 146.95, -1130.52), Vector3.new(-138.67, 146.95, -1130.52) + Vector3.new(0.289, 0, 0.957)),
	["Sunken Depths"] = CFrame.new(Vector3.new(-4978.62, -694.01, 1821.56), Vector3.new(-4978.62, -694.01, 1821.56) + Vector3.new(-0.046, 0, -0.999)),
	["Sunken Reliquary"] = CFrame.new(Vector3.new(2947.59, -1102.42, 72.65), Vector3.new(2947.59, -1102.42, 72.65) + Vector3.new(0.127, 0, -0.992)),
	["Sunken Trial"] = CFrame.new(Vector3.new(-4937.98, -595.12, 1837.59), Vector3.new(-4937.98, -595.12, 1837.59) + Vector3.new(0.027, 0, -1)),
	["Sunstone Island"] = CFrame.new(Vector3.new(-1047.27, 202.84, -1111.12), Vector3.new(-1047.27, 202.84, -1111.12) + Vector3.new(-0.2, 0, 0.98)),
	["Sunstone Rift"] = CFrame.new(Vector3.new(-1032.72, -561.13, -1344.93), Vector3.new(-1032.72, -561.13, -1344.93) + Vector3.new(-0.602, 0, 0.799)),
	["Terrapin Island"] = CFrame.new(Vector3.new(-55.44, 133.12, 2029.67), Vector3.new(-55.44, 133.12, 2029.67) + Vector3.new(0.023, 0, 0.999)),
	["Terrapin Island Cave"] = CFrame.new(Vector3.new(51.42, 152.97, 2006.59), Vector3.new(51.42, 152.97, 2006.59) + Vector3.new(0.036, 0, -0.999)),
	["Thalassar's Secret"] = CFrame.new(Vector3.new(2888.87, -578.06, 1255.43), Vector3.new(2888.87, -578.06, 1255.43) + Vector3.new(0.097, 0, -0.995)),
	["The Arch"] = CFrame.new(Vector3.new(1005.17, 132.93, -1241.42), Vector3.new(1005.17, 132.93, -1241.42) + Vector3.new(-0.122, 0, -0.993)),
	["The Bunker"] = CFrame.new(Vector3.new(1846.38, -327.14, -2384.53), Vector3.new(1846.38, -327.14, -2384.53) + Vector3.new(0.22, 0, -0.975)),
	["The Depths"] = CFrame.new(Vector3.new(952.22, -711.66, 1230.06), Vector3.new(952.22, -711.66, 1230.06) + Vector3.new(0.13, 0, -0.992)),
	["The Depths - Maze"] = CFrame.new(Vector3.new(1162.42, -729.79, 1311.02), Vector3.new(1162.42, -729.79, 1311.02) + Vector3.new(-0.313, 0, -0.95)),
	["The Keeper's Secret"] = CFrame.new(Vector3.new(2234.31, -802.77, 1035.99), Vector3.new(2234.31, -802.77, 1035.99) + Vector3.new(-0.016, 0, -1)),
	["The Sanctum"] = CFrame.new(4379.89, -2710.07, -4677.15) * CFrame.Angles(math.rad(-180), math.rad(-84.96), math.rad(-180)),
	["The Void"] = CFrame.new(Vector3.new(-32099.49, 10010.04, -23302.99), Vector3.new(-32099.49, 10010.04, -23302.99) + Vector3.new(0.639, 0, -0.769)),
	["Tidefall"] = CFrame.new(Vector3.new(3906.72, -1092.81, 912.64), Vector3.new(3906.72, -1092.81, 912.64) + Vector3.new(0.24, 0, 0.971)),
	["Treasure Island"] = CFrame.new(Vector3.new(8293, 192.13, -17212.79), Vector3.new(8293, 192.13, -17212.79) + Vector3.new(-0.595, 0, -0.804)),
	["Trident"] = CFrame.new(Vector3.new(-1481.28, -223.51, -2221.96), Vector3.new(-1481.28, -223.51, -2221.96) + Vector3.new(0.176, 0, -0.984)),
	["Trident Entrance"] = CFrame.new(Vector3.new(-1476.97, -224.07, -2313.51), Vector3.new(-1476.97, -224.07, -2313.51) + Vector3.new(0.143, 0, -0.99)),
	["Underground Music Venue"] = CFrame.new(Vector3.new(2051.02, -643.5, 2472.21), Vector3.new(2051.02, -643.5, 2472.21) + Vector3.new(0.038, 0, 0.999)),
	["Underwater Cave"] = CFrame.new(Vector3.new(3204.82, -399.22, 976.88), Vector3.new(3204.82, -399.22, 976.88) + Vector3.new(0.706, 0, 0.708)),
	["Underwater Opening"] = CFrame.new(Vector3.new(3219.6, 132.91, 847.59), Vector3.new(3219.6, 132.91, 847.59) + Vector3.new(-0.291, 0, -0.957)),
	["Upper Snowcap"] = CFrame.new(Vector3.new(2822.26, 283.83, 2544.17), Vector3.new(2822.26, 283.83, 2544.17) + Vector3.new(0.56, 0, -0.829)),
	["Veil of the Forsaken"] = CFrame.new(Vector3.new(-2357.54, -11177.86, 7106.8), Vector3.new(-2357.54, -11177.86, 7106.8) + Vector3.new(-0.345, 0, -0.939)),
	["Vertigo"] = CFrame.new(Vector3.new(-72.79, -506.79, 1538.82), Vector3.new(-72.79, -506.79, 1538.82) + Vector3.new(0.05, 0, 1)),
	["Vertigo Dip"] = CFrame.new(Vector3.new(-20.53, -702.61, 1232.18), Vector3.new(-20.53, -702.61, 1232.18) + Vector3.new(0.081, 0, 0.997)),
	["Zeus Trial"] = CFrame.new(Vector3.new(-4296.86, -665.89, 2426.31), Vector3.new(-4296.86, -665.89, 2426.31) + Vector3.new(-0.005, 0, -1)),
	["Zeus's Rod Room"] = CFrame.new(Vector3.new(-4307.33, -606.6, 2723.37), Vector3.new(-4307.33, -606.6, 2723.37) + Vector3.new(0.297, 0, 0.955)),
	["Volcanic Vents"] = CFrame.new(-3419.89, -2273.48, 3768.51) * CFrame.Angles(math.rad(-0.0), math.rad(-1.64), math.rad(-0.0)),
	["Above The Clouds"] = CFrame.new(1499.65, 2594.74, -1751.13) * CFrame.Angles(math.rad(-0.0), math.rad(-10.37), math.rad(0)),
	["Toxic Grove"] = CFrame.new(-2756.08, -317.17, -2251.43) * CFrame.Angles(math.rad(0), math.rad(-13.54), math.rad(0)),
	["Living Garden"] = CFrame.new(-2475.57, -317.67, -2873.54) * CFrame.Angles(math.rad(0), math.rad(-64.99), math.rad(0)),
	["Nectar Den"] = CFrame.new(-2026.41, -302.04, -3239.62) * CFrame.Angles(math.rad(-0.0), math.rad(-7.82), math.rad(0)),
	["Everturn Forest"] = CFrame.new(2519.81, 166.07, -2591.29) * CFrame.Angles(math.rad(-180), math.rad(64.62), math.rad(180)),
	["Bellona's Frenzy of War"] = CFrame.new(-8794.94, -2361.67, 851.17) * CFrame.Angles(math.rad(180), math.rad(-0.53), math.rad(-180)),
	["Apollo's Song of Light"] = CFrame.new(-8831.62, -2904.73, 661.08) * CFrame.Angles(math.rad(0), math.rad(-4.45), math.rad(-0.0)),
	["Poseidon's Storm of Floods"] = CFrame.new(-8736.11, -3184.83, 746.87) * CFrame.Angles(math.rad(-0.0), math.rad(44.38), math.rad(0)),
	["Zeus's Thunder of Chaos"] = CFrame.new(-8815.1, -3534.33, 623.62) * CFrame.Angles(math.rad(180), math.rad(12.13), math.rad(-180)),
	["Hades' Underworld of Indefinite"] = CFrame.new(-8868.21, -4243.17, 514.04) * CFrame.Angles(math.rad(0), math.rad(83), math.rad(-0.0)),
	["Aether"] = CFrame.new(-95.52, -654.75, 977.04) * CFrame.Angles(math.rad(-0.0), math.rad(-9.95), math.rad(-0.0)),
	["Hawaii"] = CFrame.new(-1341.58, 130.32, -39929.91) * CFrame.Angles(math.rad(-180), math.rad(-88.99), math.rad(-180)),
	["The Shady Bazaar"] = CFrame.new(-2769.01, -1024.54, 6196.56) * CFrame.Angles(math.rad(0), math.rad(90), math.rad(0)),
}

Locations["Cursed Isle"] = CFrame.new(1860, 140, 1210)
Locations["Drylands"] = CFrame.new(-6200, 185, -1500)
Locations["Aquarium"] = CFrame.new(3699, 4255, 2999)

for _, place in ipairs({
	{"Abaia's Chamber", -26520, 3133, -4823},
	{"Abyssal Zenith - Astral Cavern", -13800, -11230, 165},
	{"Ancient Isle Pond", 5833, 125, 401},
	{"Ashbrook Town", -4781, 138, -1378},
	{"Blue Moon Pool", 2600, 150, 2400},
	{"Boreal Hollow", 21385, 249, 3816},
	{"Boreal Pines - Astral Cavern", 21875, 110, 4255},
	{"Cryogenic Canal (Cave)", 20128, 666, 5388},
	{"Cryogenic Canal - Astral Cavern", 20095, 520, 5415},
	{"Desolate Pocket", -1625, -205, -2785},
	{"Dr. It Fish's Lair", -945, -245, -2175},
	{"Drylands Sand", -6200, 180, -1500},
	{"Dunehaven", -6200, 180, -1500},
	{"Enchanted Crevice", 20, 160, -1040},
	{"Everturn Forest - Astral Cavern", 2510, 125, -2587},
	{"Frozen Furnace", 19713, 144, 5311},
	{"Gloomy Crevice", -194, 130, -4669},
	{"Kraken Lair", -4316, -890, 1831},
	{"Lower Deep", -194, 130, -4669},
	{"Mariana's Veil", -1500, 125, 530},
	{"Mermaid Cove", -3530, 130, 550},
	{"Monty's Lab", -194, 130, -4669},
	{"Moosewood Village", 350, 135, 250},
	{"Mushgrove Swamp", 2425, 130, -670},
	{"Nate's Cave", -935, 130, -1105},
	{"Northern Summit", 19500, 133, 5300},
	{"Obsidian Pocket", 135, -6550, 18},
	{"Obsidian Trench", -1629, -12355, 83},
	{"Olm Cave", -200, 130, 1925},
	{"Olympian Fissure", -4265, -1117, 1825},
	{"Outer Deep", -194, 130, -4669},
	{"Scoria Mines", -4781, 138, -1378},
	{"Scoria Volcano", -4781, 138, -1378},
	{"Shark Sanctuary", -4026, -1890, -731},
	{"Skycrest", 2900, 1620, 900},
	{"Snowcap Island - Astral Cavern", 2674, 145, 2578},
	{"Sovereignty Mines", 20, 160, -1040},
	{"Sunstone Cave", -935, 130, -1105},
	{"Terrapin Hideaway", -200, 130, 1925},
	{"The Chasm", -935, 130, -1105},
	{"The Claypans", -6200, 180, -1500},
	{"The Deep", -194, 130, -4669},
	{"The Laboratory (Oil Rig)", -1785, 130, -485},
	{"The Sunken Reservoir", -6200, 180, -1500},
	{"Tidefall Castle", 3223, 130, 850},
	{"Trade Plaza", 535, 82, 775},
	{"Trident Vault", -1763, -400, -2162},
	{"Tridents Temple", -1485, -225, -2195},
	{"Upper Sunstone", -935, 130, -1105},
	{"Verdant Pocket", -2680, 154, -2078},
	{"Vertigo Caves", -110, -515, 1040},
	{"Vertigos Dip", -110, -515, 1040},
	{"Wrath of Olympus", -4265, -1117, 1825},
}) do
	if not Locations[place[1]] then
		Locations[place[1]] = CFrame.new(place[2], place[3] + 5, place[4])
	end
end

Locations["Oscar's Locker"] = CFrame.new(493, 135, 4117)

Locations["Sunstone Island"] = CFrame.lookAt(Vector3.new(-937.01, 131.08, -1107.20), Vector3.new(-937.16, 131.08, -1106.72))
Locations["Everturn Forest"] = CFrame.lookAt(Vector3.new(2531.89, 134.34, -2561.04), Vector3.new(2531.81, 134.34, -2560.54))

local function mergeGamePlaces()
	local function simplify(name)
		return (name:lower():gsub("[^%w]", ""))
	end
	pcall(function()
		for _, spot in ipairs(workspace.world.spawns.TpSpots:GetChildren()) do
			if spot:IsA("BasePart") then
				local known = false
				for name, place in pairs(Locations) do
					if simplify(name) == simplify(spot.Name) or (place.Position - spot.Position).Magnitude < 150 then
						known = true
						break
					end
				end
				if not known then
					local title = spot.Name:gsub("_", " "):gsub("^%l", string.upper)
					Locations[title] = spot.CFrame + Vector3.new(0, 5, 0)
				end
			end
		end
	end)
end
mergeGamePlaces()

Locations["Ocean"] = Locations["Moosewood"]
Locations["Deep Ocean"] = Locations["Moosewood"]

local function findOpenWater(deep)
	local character = Players.LocalPlayer.Character
	local hrp = character and character:FindFirstChild("HumanoidRootPart")
	if not hrp then
		return nil
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = {character}
	params.IgnoreWater = false
	local solid = RaycastParams.new()
	solid.FilterType = Enum.RaycastFilterType.Exclude
	solid.FilterDescendantsInstances = {character}
	solid.IgnoreWater = true

	for radius = deep and 500 or 80, 1500, 70 do
		for angle = 0, 330, 30 do
			local x = hrp.Position.X + math.cos(math.rad(angle)) * radius
			local z = hrp.Position.Z + math.sin(math.rad(angle)) * radius
			local hit = workspace:Raycast(Vector3.new(x, 600, z), Vector3.new(0, -900, 0), params)
			if hit and hit.Material == Enum.Material.Water then
				if not deep or not workspace:Raycast(hit.Position, Vector3.new(0, -120, 0), solid) then
					return CFrame.new(hit.Position + Vector3.new(0, 4, 0))
				end
			end
		end
	end
	return nil
end

local LocationNames = {}
for name in pairs(Locations) do
	table.insert(LocationNames, name)
end
table.sort(LocationNames)

local AppraiserCFrames = {
	Appraiser = CFrame.new(447.7, 150.55, 206.82) * CFrame.Angles(0, math.rad(-87.13), 0),
	["Drowned Appraiser"] = CFrame.new(3169.98, -1099.82, 774.97) * CFrame.Angles(math.rad(0.04), math.rad(0.64), math.rad(-0.1)),
}

local AppraiserPromptGetters = {
	Appraiser = function()
		local npc = workspace:FindFirstChild("world") and workspace.world:FindFirstChild("npcs") and workspace.world.npcs:FindFirstChild("Appraiser")
		return npc and npc:FindFirstChildOfClass("ProximityPrompt")
	end,
	["Drowned Appraiser"] = function()
		local npc = workspace:FindFirstChild("world") and workspace.world:FindFirstChild("npcs") and workspace.world.npcs:FindFirstChild("DrownedAppraiser")
		return npc and npc:FindFirstChildOfClass("ProximityPrompt")
	end,
}

local AppraiserDialogIds = {
	Appraiser = 6,
	["Drowned Appraiser"] = 6,
}

local AppraiseMutations = {
	"None", "Sweet", "Mourned", "Fallen", "Coral", "Spooky", "Frightful", "Vined",
	"Poisoned", "Shrouded", "Spirit", "Beachy", "Popsicle", "Summer", "Mythical",
	"Greedy", "Abyssal", "Fossilized", "Lunar", "Midas", "Glossy", "Silver",
	"Mosaic", "Hexed", "Electric", "Crimson", "Festive", "Jolly", "Scorched",
	"Darkened", "Translucent", "Frozen", "Negative", "Albino", "Amber", "Giant",
	"Fabulous", "Unlucky", "Jackpot", "Tryhard", "Decayed", "Honey", "Floral",
}
table.sort(AppraiseMutations)
local noneIdx = table.find(AppraiseMutations, "None")
if noneIdx then
	table.remove(AppraiseMutations, noneIdx)
end
table.insert(AppraiseMutations, 1, "None")

local function getEquippedRod()
	local character = localPlayer.Character
	if not character then return nil end
	for _, child in ipairs(character:GetChildren()) do
		if child:IsA("Tool") and child:FindFirstChild("events") and child.events:FindFirstChild("castAsync") then
			return child
		end
	end
	return nil
end

local function equipRod()
	local character = localPlayer.Character
	local backpack = localPlayer:FindFirstChildOfClass("Backpack")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid or not backpack or humanoid.Health <= 0 or getEquippedRod() then
		return
	end
	local rod = nil
	for _, tool in ipairs(backpack:GetChildren()) do
		if tool:IsA("Tool") then
			if tool:FindFirstChild("events") then
				rod = tool
				break
			elseif not rod and string.find(tool.Name, "Rod$") then
				rod = tool
			end
		end
	end
	if rod then
		pcall(function()
			humanoid:EquipTool(rod)
		end)
	end
end

local function getPowerBar()
	local character = localPlayer.Character
	if not character then return nil end
	local hrp = character:FindFirstChild("HumanoidRootPart")
	local power = hrp and hrp:FindFirstChild("power")
	return power and power:FindFirstChild("bar", true)
end

local function firePromptFast(prompt)
	if prompt then
		prompt.HoldDuration = 0
		prompt:InputHoldBegin()
		task.wait(0.1)
		prompt:InputHoldEnd()
	end
end

local rfFishingRodCast = nil
pcall(function()
	rfFishingRodCast = ReplicatedStorage:WaitForChild("packages", 10):WaitForChild("Net", 10):FindFirstChild("RF/FishingRod/Cast")
end)

local NotifySettings = {Normal = true, Fish = true}
local lastHooked = nil
local onFishHooked = nil
local reelControllerModule = nil
local hookCalls = 0

local function findFish(value, depth)
	if type(value) ~= "table" or depth > 3 then
		return nil
	end
	local fish = rawget(value, "fish") or rawget(value, "Fish")
	if type(fish) == "table" and type(fish.Name) == "string" then
		return fish
	elseif type(fish) == "string" then
		return {Name = fish, Mutation = rawget(value, "mutation") or rawget(value, "Mutation"), Shiny = rawget(value, "shiny") or rawget(value, "Shiny"), Sparkling = rawget(value, "sparkling") or rawget(value, "Sparkling")}
	end
	for _, child in pairs(value) do
		local found = findFish(child, depth + 1)
		if found then
			return found
		end
	end
	return nil
end

local function reportFish(...)
	hookCalls += 1
	for i = 1, select("#", ...) do
		local ok, fish = pcall(findFish, (select(i, ...)), 1)
		if ok and fish then
			Session.lastCatch = os.clock()
			lastHooked = {name = fish.Name, mutation = fish.Mutation, shiny = fish.Shiny, sparkling = fish.Sparkling, weight = fish.Weight}
			Session.pending = {fish = lastHooked, time = os.clock()}
			if onFishHooked then
				task.spawn(onFishHooked, lastHooked)
			end
			return true
		end
	end
	return false
end
pcall(function()
	local reelController = ReplicatedStorage:WaitForChild("client", 10):WaitForChild("legacyControllers", 10):WaitForChild("ReelController", 10)
	if reelController then
		local ok, mod = pcall(require, reelController)
		if ok and type(mod) == "table" then
			reelControllerModule = mod
			if not mod._OldStartReel and mod.StartReel then
				mod._OldStartReel = mod.StartReel
			end
			if not mod._OldNew and type(mod.new) == "function" then
				mod._OldNew = mod.new
			end
			if mod._OldNew then
				mod.new = function(...)
					local found = reportFish(...)
					local results = table.pack(mod._OldNew(...))
					if not found then
						reportFish(results[1])
					end
					return table.unpack(results, 1, results.n)
				end
			end
			if mod._OldStartReel then
				mod.StartReel = function(...)
					local found = reportFish(...)
					local activeReel = mod._OldStartReel(...)
					if not found then
						reportFish(activeReel)
					end
					if not activeReel then
						return activeReel
					end

					task.spawn(function()
						local n = 0
						local n2 = math.random(1, 2)
						local frozenAt = nil

						while Session.alive and activeReel and activeReel.AddModifier do
							if FishingState.AutoFishing and FishingState.AutoReel then
								if FishingState.ReelMode == "Instant" then
									activeReel:AddModifier("progress", "force", 100)
								end

								if FishingState.ReelType == "Fill Bar" then
									activeReel:AddModifier("barSize", "force", 1)
								elseif FishingState.ReelType == "Follow Bar" then
									local targetPos = activeReel.fishPosition or 0.5
									activeReel:AddModifier("minBarPosition", "force", -1)
									activeReel:AddModifier("maxBarPosition", "force", 2)
									activeReel:AddModifier("barPosition", "force", targetPos)
								elseif FishingState.ReelType == "Anti Perfect Catch" then
									local targetPos = activeReel.fishPosition or 0.5
									activeReel:AddModifier("minBarPosition", "force", -1)
									activeReel:AddModifier("maxBarPosition", "force", 2)
									if n < n2 then
										local offsetPos = targetPos > 0.5 and 0.05 or 0.95
										activeReel:AddModifier("barPosition", "force", offsetPos)
										local prog = activeReel.progress or 0
										if prog < 5 then
											n = n + 1
											n2 = math.random(1, 2)
										end
									else
										activeReel:AddModifier("barPosition", "force", targetPos)
									end
								end
							end

							if FishingState.ControlBarChangerEnabled then
								activeReel:AddModifier("barSize", "force", FishingState.ControlBarSize)
							end

							if FishingState.ProgressSpeedEnabled then
								activeReel:AddModifier("progressefficiency", "force", FishingState.ProgressSpeedValue)
							end

							if FishingState.FreezeFish then
								frozenAt = frozenAt or activeReel.fishPosition
								if frozenAt then
									activeReel:AddModifier("minFishPosition", "force", frozenAt)
									activeReel:AddModifier("maxFishPosition", "force", frozenAt)
								end
							elseif frozenAt then
								frozenAt = nil
								activeReel:AddModifier("minFishPosition", "force", 0.03)
								activeReel:AddModifier("maxFishPosition", "force", 0.97)
							end

							task.wait()
						end
					end)

					return activeReel
				end
			end
		end
	end
end)

task.spawn(function()
	while Session.alive do
		task.wait()
		if not FishingState.AutoFishing or not FishingState.AutoCast then
			task.wait(0.2)
			continue
		end
		local shakeui = playerGui:FindFirstChild("shakeui")
		if shakeui and shakeui.Enabled then
			continue
		end
		local rod = getEquippedRod()
		if rod and rod:FindFirstChild("events") and rod.events:FindFirstChild("castAsync") then
			local char = rod:FindFirstChild("char")
			if char and #char:GetChildren() ~= 0 then
				continue
			end

			local candidates = {}
			for powerName in pairs(FishingState.CastPower) do
				if CastPowerRanges[powerName] then
					table.insert(candidates, CastPowerRanges[powerName])
				end
			end
			if #candidates == 0 then
				table.insert(candidates, CastPowerRanges["Perfect!"])
			end

			local chosen = candidates[math.random(1, #candidates)]
			local powerValue = math.random(chosen.min, chosen.max)

			if FishingState.CastMode == "Instant" and rfFishingRodCast then
				pcall(function()
					rfFishingRodCast:InvokeServer(powerValue, powerValue >= 96)
				end)
				task.wait(0.1)
			else
				pcall(function()
					if not pcall(function() VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 0) end) and mouse1press then
						pcall(mouse1press)
					end
					local timeout = tick() + 2.5
					while tick() < timeout and FishingState.AutoCast and FishingState.AutoFishing do
						local bar = getPowerBar()
						if bar and (powerValue - 1) <= (bar.Size.Y.Scale * 100) then
							break
						end
						task.wait()
					end
					if not pcall(function() VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 0) end) and mouse1release then
						pcall(mouse1release)
					end
					task.wait(0.1)
				end)
			end
		end
	end
end)

task.spawn(function()
	while Session.alive do
		task.wait(0.01)
		if not FishingState.AutoFishing or not FishingState.AutoShake then
			task.wait(0.2)
			continue
		end
		local shakeui = playerGui:FindFirstChild("shakeui")
		if shakeui and shakeui.Enabled then
			local safezone = shakeui:FindFirstChild("safezone")
			if not safezone then continue end

			local targetBtn = nil
			for _, child in ipairs(safezone:GetChildren()) do
				if child:IsA("GuiButton") or child:IsA("ImageButton") or child:IsA("TextButton") then
					targetBtn = child
					break
				end
			end
			if not targetBtn then continue end

			local method = FishingState.ShakeMethod
			if method == "Fire Signal" and not (firesignal or getconnections) then
				method = "Navigation"
			end

			if method == "Fire Signal" then
				targetBtn.Visible = false
				if firesignal then
					pcall(firesignal, targetBtn.Activated)
				elseif getconnections then
					for _, conn in pairs(getconnections(targetBtn.Activated)) do
						pcall(function() conn:Fire() end)
					end
				end
				task.wait(FishingState.ShakeSpeed == "Fast" and 0.01 or 0.15)
			elseif method == "Navigation" then
				targetBtn.Visible = true
				GuiService.SelectedObject = targetBtn
				if GuiService.SelectedObject == targetBtn then
					if not pcall(function() VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Return, false, game) end) and keypress then
						pcall(keypress, 0x0D)
					end
					task.wait(0.01)
					if not pcall(function() VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Return, false, game) end) and keyrelease then
						pcall(keyrelease, 0x0D)
					end
				end
				GuiService.SelectedObject = nil
				task.wait(FishingState.ShakeSpeed == "Fast" and 0.05 or 0.2)
			end
		end
	end
end)

local brightnessConn = nil
local lightingBefore = nil
local function setFullBrightness(enabled)
	if enabled and not lightingBefore then
		lightingBefore = {
			Brightness = Lighting.Brightness,
			ClockTime = Lighting.ClockTime,
			FogEnd = Lighting.FogEnd,
			GlobalShadows = Lighting.GlobalShadows,
			OutdoorAmbient = Lighting.OutdoorAmbient,
		}
	end
	MiscState.FullBrightness = enabled
	if brightnessConn then
		brightnessConn:Disconnect()
		brightnessConn = nil
	end
	if enabled then
		brightnessConn = bind(RunService.RenderStepped, function()
			Lighting.Brightness = 2
			Lighting.ClockTime = 14
			Lighting.FogEnd = 100000
			Lighting.GlobalShadows = false
			Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
		end)
	elseif lightingBefore then
		for property, value in pairs(lightingBefore) do
			Lighting[property] = value
		end
		lightingBefore = nil
	end
end

bind(UserInputService.JumpRequest, function()
	if MiscState.InfiniteJump then
		local char = localPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
		end
	end
end)

local speedConn = nil
local function applyWalkSpeed()
	if not MiscState.SpeedEnabled then return end
	local char = localPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum and hum.WalkSpeed ~= MiscState.WalkSpeed then
		hum.WalkSpeed = MiscState.WalkSpeed
	end
end

local speedBefore = nil
local function setSpeedEnabled(enabled)
	local wasEnabled = MiscState.SpeedEnabled
	MiscState.SpeedEnabled = enabled
	if enabled and not wasEnabled then
		local current = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
		speedBefore = current and current.WalkSpeed
	end
	if speedConn then
		speedConn:Disconnect()
		speedConn = nil
	end
	if enabled then
		applyWalkSpeed()
		speedConn = bind(RunService.Heartbeat, applyWalkSpeed)
	else
		local char = localPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then
			if wasEnabled then
				hum.WalkSpeed = speedBefore or 16
			end
		end
	end
end

local noclipConn = nil
local noclipParts = {}
local function setNoclip(enabled)
	MiscState.Noclip = enabled
	if noclipConn then
		noclipConn:Disconnect()
		noclipConn = nil
	end
	if enabled then
		noclipConn = bind(RunService.Stepped, function()
			local character = localPlayer.Character
			if not character then
				return
			end
			for _, part in ipairs(character:GetDescendants()) do
				if part:IsA("BasePart") and part.CanCollide then
					noclipParts[part] = true
					part.CanCollide = false
				end
			end
		end)
	else
		for part in pairs(noclipParts) do
			if part.Parent then
				part.CanCollide = true
			end
		end
		table.clear(noclipParts)
	end
end

bind(localPlayer.CharacterAdded, function()
	task.wait(0.4)
	if MiscState.SpeedEnabled then
		applyWalkSpeed()
	end
end)

local lastSellTick = 0
task.spawn(function()
	while Session.alive do
		if AutoState.AutoSell then
			local interval = AutoState.SellInterval or 60
			if (tick() - lastSellTick) >= interval then
				pcall(function()
					local events = ReplicatedStorage:FindFirstChild("events")
					if events then
						if events:FindFirstChild("ShadySellAll") then
							events.ShadySellAll:InvokeServer(true)
							task.wait(0.6)
						end
						if events:FindFirstChild("SellAll") then
							events.SellAll:InvokeServer(true)
						end
					end
				end)
				lastSellTick = tick()
			end
		end
		task.wait(1)
	end
end)

local function checkAppraiseMatch(character)
	local fishinfo = character and character:FindFirstChild("fishinfo")
	local subvalues = fishinfo and fishinfo:FindFirstChild("Info") and fishinfo.Info:FindFirstChild("Subvalues")
	if not subvalues then
		return false, ""
	end
	local text = subvalues.ContentText:lower()
	if text == "" then
		return false, ""
	end

	if AutoState.SelectedTier ~= "None" then
		for token in AutoState.SelectedTier:lower():gmatch("%S+") do
			if not text:find(token, 1, true) then
				return false, text
			end
		end
	end

	if AutoState.SelectedSize ~= "None" and not text:find(AutoState.SelectedSize:lower(), 1, true) then
		return false, text
	end

	local hasMutationFilter = next(AutoState.SelectedMutations) ~= nil
	if hasMutationFilter then
		for mut in pairs(AutoState.SelectedMutations) do
			if not text:find(mut, 1, true) then
				return false, text
			end
		end
	end

	if AutoState.SelectedTier == "None" and AutoState.SelectedSize == "None" and not hasMutationFilter then
		return false, text
	end

	return true, subvalues.ContentText
end

local appraiseThread = nil
local setAppraiseToggleUI = nil

local function setAutoAppraise(enabled)
	AutoState.AutoAppraise = enabled
	if appraiseThread then
		task.cancel(appraiseThread)
		appraiseThread = nil
	end
	if not enabled then
		return
	end

	appraiseThread = task.spawn(function()
		local char = localPlayer.Character or localPlayer.CharacterAdded:Wait()
		local hrp = char:WaitForChild("HumanoidRootPart")
		local rfDialogInteract = ReplicatedStorage:WaitForChild("packages"):WaitForChild("Net"):FindFirstChild("RF/DialogInteract")

		local origCFrame = hrp.CFrame
		local targetCF = AppraiserCFrames[AutoState.SelectedAppraiser]
		if targetCF then
			hrp.CFrame = targetCF
			task.wait(0.8)
			local promptGetter = AppraiserPromptGetters[AutoState.SelectedAppraiser]
			local prompt = promptGetter and promptGetter()
			if prompt then
				firePromptFast(prompt)
				task.wait(0.8)
			end
			hrp.CFrame = origCFrame
			task.wait(0.2)
		end

		while AutoState.AutoAppraise do
			local currentChar = localPlayer.Character
			if not currentChar then
				task.wait(0.5)
				continue
			end
			local matched, infoText = checkAppraiseMatch(currentChar)
			if matched then
				AutoState.AutoAppraise = false
				if setAppraiseToggleUI then
					setAppraiseToggleUI(false)
				end
				notify("Appraise target matched: " .. infoText)
				break
			end

			if rfDialogInteract then
				local dialogId = AppraiserDialogIds[AutoState.SelectedAppraiser] or 6
				pcall(function()
					rfDialogInteract:InvokeServer(dialogId, 1)
					task.wait(0.1)
					rfDialogInteract:InvokeServer(1, 1)
					task.wait(0.1)
					rfDialogInteract:InvokeServer(3, 1)
				end)
			end
			task.wait(0.35)
		end
		appraiseThread = nil
	end)
end

local guiParent = playerGui
pcall(function()
	if gethui then
		guiParent = gethui()
		return
	end
	local cg = game:GetService("CoreGui")
	if cg then
		guiParent = cg
	end
end)

if guiParent:FindFirstChild("Zer0HubGui") then
	guiParent.Zer0HubGui:Destroy()
end

local UI = {
	Black = Color3.fromRGB(0, 0, 0),
	Surface = Color3.fromRGB(11, 11, 13),
	Raised = Color3.fromRGB(18, 18, 21),
	Hover = Color3.fromRGB(27, 27, 31),
	Active = Color3.fromRGB(36, 36, 42),
	Line = Color3.fromRGB(30, 30, 35),
	LineBright = Color3.fromRGB(58, 58, 66),
	White = Color3.fromRGB(246, 246, 248),
	TextSoft = Color3.fromRGB(160, 160, 168),
	TextDim = Color3.fromRGB(112, 112, 120),
	OnBg = Color3.fromRGB(238, 238, 242),
	OnText = Color3.fromRGB(8, 8, 10),
	DangerHover = Color3.fromRGB(150, 32, 38),
}

local function tween(obj, props, duration, style, dir)
	local info = TweenInfo.new(
		duration or 0.18,
		style or Enum.EasingStyle.Quint,
		dir or Enum.EasingDirection.Out
	)
	local t = TweenService:Create(obj, info, props)
	t:Play()
	return t
end

local rootScale = Instance.new("UIScale")

local function makeDraggable(dragHandle, targetFrame, shouldBlock)
	local dragging = false
	local dragInput = nil
	local dragStart = Vector2.zero
	local startPos = UDim2.new()
	local moved = false

	local function beginDrag(input)
		if shouldBlock and shouldBlock() then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			moved = false
			dragStart = input.Position
			startPos = targetFrame.Position
			dragInput = input

			local connEnded
			connEnded = input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
					local area = targetFrame.Parent
					local low = area.AbsolutePosition
					local high = low + area.AbsoluteSize - targetFrame.AbsoluteSize
					local at = targetFrame.AbsolutePosition
					local fixX = math.clamp(at.X, low.X, math.max(low.X, high.X)) - at.X
					local fixY = math.clamp(at.Y, low.Y, math.max(low.Y, high.Y)) - at.Y
					if moved and (fixX ~= 0 or fixY ~= 0) then
						local pos = targetFrame.Position
						tween(targetFrame, {Position = pos + UDim2.fromOffset(fixX / rootScale.Scale, fixY / rootScale.Scale)}, 0.2)
					end
					if connEnded then
						connEnded:Disconnect()
					end
				end
			end)
		end
	end

	dragHandle.InputBegan:Connect(beginDrag)

	dragHandle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	bind(UserInputService.InputChanged, function(input)
		if dragging and (input == dragInput or (dragInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)) then
			local delta = input.Position - dragStart
			if delta.Magnitude > 3 then
				moved = true
			end
			targetFrame.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X / rootScale.Scale,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y / rootScale.Scale
			)
		end
	end)

	return function()
		return moved
	end
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "Zer0HubGui"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.IgnoreGuiInset = true
if not pcall(function() screenGui.Parent = guiParent end) then
	screenGui.Parent = playerGui
end

local root = Instance.new("Frame")
root.Name = "Root"
root.AnchorPoint = Vector2.new(0.5, 0.5)
root.Position = UDim2.fromScale(0.5, 0.5)
root.BackgroundTransparency = 1
root.Parent = screenGui
rootScale.Parent = root

local userScale = 1
local function fitToScreen()
	local size = screenGui.AbsoluteSize
	if size.X < 1 or size.Y < 1 then
		return
	end
	local scale = math.clamp(math.min(size.X / 620, size.Y / 430), 0.5, 1.3)
	scale *= userScale
	rootScale.Scale = scale
	root.Size = UDim2.fromScale(1 / scale, 1 / scale)
end
fitToScreen()
screenGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitToScreen)

local toastList = Instance.new("Frame")
toastList.AnchorPoint = Vector2.new(1, 0)
toastList.Position = UDim2.new(1, -12, 0, 64)
toastList.Size = UDim2.new(0, 240, 1, -70)
toastList.BackgroundTransparency = 1
toastList.ZIndex = 100
toastList.Parent = root

local toastLayout = Instance.new("UIListLayout")
toastLayout.Padding = UDim.new(0, 8)
toastLayout.SortOrder = Enum.SortOrder.LayoutOrder
toastLayout.Parent = toastList

local toastCount = 0

notify = function(message)
	if not NotifySettings.Normal or not toastList.Parent then
		return
	end
	toastCount += 1

	local function make(class, props, parent)
		local obj = Instance.new(class)
		for k, v in pairs(props) do obj[k] = v end
		obj.Parent = parent
		return obj
	end

	local slot = make("Frame", {LayoutOrder = toastCount, Size = UDim2.new(1, 0, 0, 54), BackgroundTransparency = 1, ZIndex = 100}, toastList)
	local card = make("Frame", {Size = UDim2.new(1, 0, 1, 0), Position = UDim2.new(1.2, 0, 0, 0), BackgroundColor3 = UI.Surface, BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 101}, slot)
	make("UICorner", {CornerRadius = UDim.new(0, 12)}, card)
	make("UIStroke", {Color = UI.LineBright}, card)
	local badge = make("TextLabel", {Text = "i", Font = Enum.Font.GothamBlack, TextSize = 14, TextColor3 = UI.Black, BackgroundColor3 = UI.White, BorderSizePixel = 0, Size = UDim2.new(0, 24, 0, 24), Position = UDim2.new(0, 12, 0.5, -13), ZIndex = 102}, card)
	make("UICorner", {CornerRadius = UDim.new(1, 0)}, badge)
	make("TextLabel", {Text = "Zer0 hub", Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = UI.White, TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1, Position = UDim2.new(0, 46, 0, 8), Size = UDim2.new(1, -54, 0, 14), ZIndex = 102}, card)
	make("TextLabel", {Text = tostring(message), Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = UI.TextSoft, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, BackgroundTransparency = 1, Position = UDim2.new(0, 46, 0, 25), Size = UDim2.new(1, -54, 0, 16), ZIndex = 102}, card)
	local timer = make("Frame", {Size = UDim2.new(1, -24, 0, 2), Position = UDim2.new(0, 12, 1, -5), BackgroundColor3 = UI.White, BorderSizePixel = 0, ZIndex = 102}, card)

	local open = {}
	for _, child in ipairs(toastList:GetChildren()) do
		if child:IsA("Frame") then table.insert(open, child) end
	end
	table.sort(open, function(x, y) return x.LayoutOrder < y.LayoutOrder end)
	for i = 1, #open - 4 do
		open[i]:Destroy()
	end

	tween(card, {Position = UDim2.new(0, 0, 0, 0)}, 0.35, Enum.EasingStyle.Back)
	tween(timer, {Size = UDim2.new(0, 0, 0, 2)}, 3, Enum.EasingStyle.Linear)
	task.delay(3, function()
		if not slot.Parent then return end
		tween(card, {Position = UDim2.new(1.2, 0, 0, 0)}, 0.25).Completed:Connect(function()
			slot:Destroy()
		end)
	end)
end

local SIDEBAR_WIDTH = 132
local NORMAL_SIZE = UDim2.new(0, 440, 0, 290)
local NORMAL_POS = UDim2.new(0.5, -220, 0.5, -145)
local MAX_SIZE = UDim2.new(0, 580, 0, 400)
local MAX_POS = UDim2.new(0.5, -290, 0.5, -200)
local CIRCLE_SIZE = UDim2.new(0, 38, 0, 38)
local LEFT_MIDDLE_POS = UDim2.new(0, 14, 0.5, -19)

local isMaximized = false
local isMinimizedCircle = false
local confirmOpen = false
local preCirclePos = NORMAL_POS
local preCircleSize = NORMAL_SIZE

local mainWindow = Instance.new("Frame")
mainWindow.Name = "MainWindow"
mainWindow.Size = NORMAL_SIZE
mainWindow.Position = NORMAL_POS
mainWindow.BackgroundColor3 = UI.Black
mainWindow.BorderSizePixel = 0
mainWindow.ClipsDescendants = true
mainWindow.Parent = root

local windowCorner = Instance.new("UICorner")
windowCorner.CornerRadius = UDim.new(0, 18)
windowCorner.Parent = mainWindow

local windowStroke = Instance.new("UIStroke")
windowStroke.Color = UI.Line
windowStroke.Thickness = 1
windowStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
windowStroke.Parent = mainWindow

local topBar = Instance.new("Frame")
topBar.Name = "TopBar"
topBar.Size = UDim2.new(1, 0, 0, 46)
topBar.Position = UDim2.new(0, 0, 0, 0)
topBar.BackgroundColor3 = UI.Black
topBar.BorderSizePixel = 0
topBar.BackgroundTransparency = 1
topBar.ZIndex = 10
topBar.Parent = mainWindow

local topDivider = Instance.new("Frame")
topDivider.Size = UDim2.new(1, 0, 0, 1)
topDivider.Position = UDim2.new(0, 0, 1, -1)
topDivider.BackgroundColor3 = UI.Line
topDivider.BorderSizePixel = 0
topDivider.ZIndex = 11
topDivider.Parent = topBar

local titleStack = Instance.new("Frame")
titleStack.Name = "TitleStack"
titleStack.Size = UDim2.new(0, 180, 1, -4)
titleStack.Position = UDim2.new(0, 14, 0, 2)
titleStack.BackgroundTransparency = 1
titleStack.ZIndex = 11
titleStack.Parent = topBar

local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "Title"
titleLabel.Text = "Zer0 hub"
titleLabel.TextColor3 = Color3.new(1, 1, 1)
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 14
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.TextYAlignment = Enum.TextYAlignment.Center
titleLabel.BackgroundTransparency = 1
titleLabel.Size = UDim2.new(1, 0, 0, 18)
titleLabel.Position = UDim2.new(0, 0, 0, 3)
titleLabel.ZIndex = 12
titleLabel.Parent = titleStack

local authorLabel = Instance.new("TextLabel")
authorLabel.Name = "Author"
authorLabel.Text = "made by NotThatAnik"
authorLabel.TextColor3 = UI.TextDim
authorLabel.Font = Enum.Font.GothamMedium
authorLabel.TextSize = 9
authorLabel.TextXAlignment = Enum.TextXAlignment.Left
authorLabel.TextYAlignment = Enum.TextYAlignment.Center
authorLabel.BackgroundTransparency = 1
authorLabel.Size = UDim2.new(1, 0, 0, 13)
authorLabel.Position = UDim2.new(0, 0, 0, 22)
authorLabel.ZIndex = 12
authorLabel.Parent = titleStack

local controlsGroup = Instance.new("Frame")
controlsGroup.Name = "WindowControls"
controlsGroup.Size = UDim2.new(0, 84, 0, 24)
controlsGroup.Position = UDim2.new(1, -96, 0.5, -12)
controlsGroup.BackgroundTransparency = 1
controlsGroup.ZIndex = 12
controlsGroup.Parent = topBar

local controlsLayout = Instance.new("UIListLayout")
controlsLayout.FillDirection = Enum.FillDirection.Horizontal
controlsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
controlsLayout.VerticalAlignment = Enum.VerticalAlignment.Center
controlsLayout.Padding = UDim.new(0, 6)
controlsLayout.Parent = controlsGroup

local function createWinBtn(symbol, isClose)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0, 24, 0, 24)
	btn.BackgroundColor3 = UI.Surface
	btn.Text = symbol
	btn.TextColor3 = UI.TextSoft
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 12
	btn.BorderSizePixel = 0
	btn.AutoButtonColor = false
	btn.ZIndex = 13
	btn.Parent = controlsGroup

	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 7)
	local stroke = Instance.new("UIStroke", btn)
	stroke.Color = UI.Line
	stroke.Thickness = 1

	btn.MouseEnter:Connect(function()
		tween(btn, {
			BackgroundColor3 = isClose and UI.DangerHover or UI.Hover,
			TextColor3 = UI.White,
		}, 0.12)
		tween(stroke, {Color = UI.LineBright}, 0.12)
	end)

	btn.MouseLeave:Connect(function()
		tween(btn, {
			BackgroundColor3 = UI.Surface,
			TextColor3 = UI.TextSoft,
		}, 0.12)
		tween(stroke, {Color = UI.Line}, 0.12)
	end)

	return btn
end

local minBtn = createWinBtn("-", false)
local maxBtn = createWinBtn("+", false)
local closeBtn = createWinBtn("x", true)

local bodyFrame = Instance.new("Frame")
bodyFrame.Name = "Body"
bodyFrame.Size = UDim2.new(1, 0, 1, -46)
bodyFrame.Position = UDim2.new(0, 0, 0, 46)
bodyFrame.BackgroundColor3 = UI.Black
bodyFrame.BorderSizePixel = 0
bodyFrame.BackgroundTransparency = 1
bodyFrame.ZIndex = 2
bodyFrame.Parent = mainWindow

local leftSidebar = Instance.new("Frame")
leftSidebar.Name = "LeftSidebar"
leftSidebar.Size = UDim2.new(0, SIDEBAR_WIDTH, 1, 0)
leftSidebar.Position = UDim2.new(0, 0, 0, 0)
leftSidebar.BackgroundColor3 = UI.Black
leftSidebar.BorderSizePixel = 0
leftSidebar.BackgroundTransparency = 1
leftSidebar.ZIndex = 3
leftSidebar.Parent = bodyFrame

local sidebarDivider = Instance.new("Frame")
sidebarDivider.Size = UDim2.new(0, 1, 1, 0)
sidebarDivider.Position = UDim2.new(1, -1, 0, 0)
sidebarDivider.BackgroundColor3 = UI.Line
sidebarDivider.BorderSizePixel = 0
sidebarDivider.ZIndex = 4
sidebarDivider.Parent = leftSidebar

local tabListHolder = Instance.new("ScrollingFrame")
tabListHolder.Name = "TabList"
tabListHolder.BorderSizePixel = 0
tabListHolder.ScrollBarThickness = 2
tabListHolder.ScrollingDirection = Enum.ScrollingDirection.Y
tabListHolder.CanvasSize = UDim2.new(0, 0, 0, 0)
tabListHolder.AutomaticCanvasSize = Enum.AutomaticSize.Y
tabListHolder.Size = UDim2.new(1, -12, 1, -52)
tabListHolder.Position = UDim2.new(0, 6, 0, 8)
tabListHolder.BackgroundTransparency = 1
tabListHolder.ZIndex = 4
tabListHolder.Parent = leftSidebar

local tabListLayout = Instance.new("UIListLayout")
tabListLayout.Padding = UDim.new(0, 6)
tabListLayout.SortOrder = Enum.SortOrder.LayoutOrder
tabListLayout.Parent = tabListHolder

local rightContent = Instance.new("Frame")
rightContent.Name = "RightContent"
rightContent.Size = UDim2.new(1, -SIDEBAR_WIDTH, 1, 0)
rightContent.Position = UDim2.new(0, SIDEBAR_WIDTH, 0, 0)
rightContent.BackgroundColor3 = UI.Black
rightContent.BorderSizePixel = 0
rightContent.BackgroundTransparency = 1
rightContent.ClipsDescendants = false
rightContent.ZIndex = 3
rightContent.Parent = bodyFrame

local confirmBackdrop = Instance.new("Frame")
confirmBackdrop.Name = "CloseConfirmBackdrop"
confirmBackdrop.Size = UDim2.new(1, 0, 1, 0)
confirmBackdrop.Position = UDim2.new(0, 0, 0, 0)
confirmBackdrop.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
confirmBackdrop.BackgroundTransparency = 1
confirmBackdrop.BorderSizePixel = 0
confirmBackdrop.Visible = false
confirmBackdrop.ZIndex = 30
confirmBackdrop.Parent = mainWindow
Instance.new("UICorner", confirmBackdrop).CornerRadius = UDim.new(0, 18)

local confirmCard = Instance.new("Frame")
confirmCard.Name = "ConfirmCard"
confirmCard.Size = UDim2.new(0, 250, 0, 128)
confirmCard.Position = UDim2.new(0.5, -125, 0.5, -64)
confirmCard.BackgroundColor3 = UI.Surface
confirmCard.BorderSizePixel = 0
confirmCard.ZIndex = 31
confirmCard.Parent = confirmBackdrop
Instance.new("UICorner", confirmCard).CornerRadius = UDim.new(0, 12)
local confirmStroke = Instance.new("UIStroke", confirmCard)
confirmStroke.Color = UI.LineBright
confirmStroke.Thickness = 1

local confirmTitle = Instance.new("TextLabel")
confirmTitle.Text = "Close Zer0 hub?"
confirmTitle.TextColor3 = UI.White
confirmTitle.Font = Enum.Font.GothamBold
confirmTitle.TextSize = 13
confirmTitle.TextXAlignment = Enum.TextXAlignment.Center
confirmTitle.BackgroundTransparency = 1
confirmTitle.Size = UDim2.new(1, -20, 0, 22)
confirmTitle.Position = UDim2.new(0, 10, 0, 16)
confirmTitle.ZIndex = 32
confirmTitle.Parent = confirmCard

local confirmDesc = Instance.new("TextLabel")
confirmDesc.Text = "Are you sure you want to close the menu?"
confirmDesc.TextColor3 = UI.TextSoft
confirmDesc.Font = Enum.Font.Gotham
confirmDesc.TextSize = 11
confirmDesc.TextWrapped = true
confirmDesc.TextXAlignment = Enum.TextXAlignment.Center
confirmDesc.BackgroundTransparency = 1
confirmDesc.Size = UDim2.new(1, -24, 0, 32)
confirmDesc.Position = UDim2.new(0, 12, 0, 40)
confirmDesc.ZIndex = 32
confirmDesc.Parent = confirmCard

local cancelCloseBtn = Instance.new("TextButton")
cancelCloseBtn.Name = "CancelBtn"
cancelCloseBtn.Text = "Cancel"
cancelCloseBtn.TextColor3 = UI.White
cancelCloseBtn.Font = Enum.Font.GothamMedium
cancelCloseBtn.TextSize = 11
cancelCloseBtn.BackgroundColor3 = UI.Raised
cancelCloseBtn.Size = UDim2.new(0, 104, 0, 30)
cancelCloseBtn.Position = UDim2.new(0, 16, 1, -42)
cancelCloseBtn.BorderSizePixel = 0
cancelCloseBtn.AutoButtonColor = false
cancelCloseBtn.ZIndex = 32
cancelCloseBtn.Parent = confirmCard
Instance.new("UICorner", cancelCloseBtn).CornerRadius = UDim.new(0, 8)
local cancelStroke = Instance.new("UIStroke", cancelCloseBtn)
cancelStroke.Color = UI.Line
cancelStroke.Thickness = 1

local confirmCloseBtn = Instance.new("TextButton")
confirmCloseBtn.Name = "ConfirmCloseBtn"
confirmCloseBtn.Text = "Close"
confirmCloseBtn.TextColor3 = UI.Black
confirmCloseBtn.Font = Enum.Font.GothamMedium
confirmCloseBtn.TextSize = 11
confirmCloseBtn.BackgroundColor3 = UI.White
confirmCloseBtn.Size = UDim2.new(0, 104, 0, 30)
confirmCloseBtn.Position = UDim2.new(1, -120, 1, -42)
confirmCloseBtn.BorderSizePixel = 0
confirmCloseBtn.AutoButtonColor = false
confirmCloseBtn.ZIndex = 32
confirmCloseBtn.Parent = confirmCard
Instance.new("UICorner", confirmCloseBtn).CornerRadius = UDim.new(0, 8)

cancelCloseBtn.MouseEnter:Connect(function()
	tween(cancelCloseBtn, {BackgroundColor3 = UI.Hover}, 0.12)
	tween(cancelStroke, {Color = UI.LineBright}, 0.12)
end)
cancelCloseBtn.MouseLeave:Connect(function()
	tween(cancelCloseBtn, {BackgroundColor3 = UI.Raised}, 0.12)
	tween(cancelStroke, {Color = UI.Line}, 0.12)
end)

local function setConfirmPopup(show)
	confirmOpen = show
	if show then
		confirmBackdrop.Visible = true
		confirmCard.Size = UDim2.new(0, 210, 0, 108)
		confirmCard.Position = UDim2.new(0.5, -105, 0.5, -54)
		tween(confirmBackdrop, {BackgroundTransparency = 0.55}, 0.16)
		tween(confirmCard, {
			Size = UDim2.new(0, 250, 0, 128),
			Position = UDim2.new(0.5, -125, 0.5, -64),
		}, 0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	else
		local hideT = tween(confirmBackdrop, {BackgroundTransparency = 1}, 0.14)
		tween(confirmCard, {
			Size = UDim2.new(0, 210, 0, 108),
			Position = UDim2.new(0.5, -105, 0.5, -54),
		}, 0.14)
		hideT.Completed:Connect(function()
			if not confirmOpen then
				confirmBackdrop.Visible = false
			end
		end)
	end
end

cancelCloseBtn.MouseButton1Click:Connect(function()
	setConfirmPopup(false)
end)

confirmCloseBtn.MouseButton1Click:Connect(function()
	confirmOpen = false
	local outTween = tween(mainWindow, {
		Size = UDim2.new(0, mainWindow.AbsoluteSize.X * 0.92 / rootScale.Scale, 0, mainWindow.AbsoluteSize.Y * 0.92 / rootScale.Scale),
	}, 0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
	outTween.Completed:Connect(function()
		screenGui:Destroy()
	end)
end)

local circleBtn = Instance.new("TextButton")
circleBtn.Name = "MinimizedCircle"
circleBtn.Size = CIRCLE_SIZE
circleBtn.Position = LEFT_MIDDLE_POS
circleBtn.BackgroundColor3 = UI.Black
circleBtn.Text = "Z"
circleBtn.TextColor3 = UI.White
circleBtn.Font = Enum.Font.GothamBlack
circleBtn.TextSize = 17
circleBtn.BorderSizePixel = 0
circleBtn.AutoButtonColor = false
circleBtn.Visible = false
circleBtn.ZIndex = 40
circleBtn.Parent = root

Instance.new("UICorner", circleBtn).CornerRadius = UDim.new(1, 0)
local circleStroke = Instance.new("UIStroke", circleBtn)
circleStroke.Color = UI.LineBright
circleStroke.Thickness = 1

makeDraggable(topBar, mainWindow, function()
	return isMinimizedCircle or isMaximized or confirmOpen
end)

local circleWasDragged = makeDraggable(circleBtn, circleBtn, function()
	return not isMinimizedCircle
end)

local circlePos = LEFT_MIDDLE_POS
local closePicker = function() end

local function minimizeToCircle()
	if isMinimizedCircle then return end
	if confirmOpen then
		setConfirmPopup(false)
	end
	closePicker()
	isMinimizedCircle = true
	windowStroke.Enabled = false
	topBar.Visible = false
	bodyFrame.Visible = false
	confirmBackdrop.Visible = false
	preCirclePos = mainWindow.Position
	preCircleSize = isMaximized and NORMAL_SIZE or mainWindow.Size

	circleBtn.Position = circlePos
	circleBtn.Size = UDim2.new(0, 8, 0, 8)
	circleBtn.TextTransparency = 1

	local shrinkTween = tween(mainWindow, {
		Size = UDim2.new(0, 38, 0, 38),
		Position = circlePos,
	}, 0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.In)

	tween(windowCorner, {CornerRadius = UDim.new(1, 0)}, 0.18)

	shrinkTween.Completed:Connect(function()
		if not isMinimizedCircle then return end
		mainWindow.Visible = false
		circleBtn.Visible = true
		tween(circleBtn, {
			Size = CIRCLE_SIZE,
			TextTransparency = 0,
		}, 0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	end)
end

local function restoreFromCircle()
	if not isMinimizedCircle then return end
	isMinimizedCircle = false
	circlePos = circleBtn.Position

	local openPos = isMaximized and MAX_POS or preCirclePos
	local openSize = isMaximized and MAX_SIZE or preCircleSize

	circleBtn.Visible = false
	mainWindow.Size = UDim2.new(0, 38, 0, 38)
	mainWindow.Position = circlePos
	windowCorner.CornerRadius = UDim.new(1, 0)
	mainWindow.Visible = true

	tween(windowCorner, {CornerRadius = UDim.new(0, 18)}, 0.22)
	local growTween = tween(mainWindow, {
		Size = openSize,
		Position = openPos,
	}, 0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	growTween.Completed:Connect(function()
		if isMinimizedCircle then return end
		windowStroke.Enabled = true
		topBar.Visible = true
		bodyFrame.Visible = true
	end)
end

minBtn.MouseButton1Click:Connect(minimizeToCircle)

circleBtn.MouseButton1Click:Connect(function()
	if circleWasDragged() then return end
	restoreFromCircle()
end)

maxBtn.MouseButton1Click:Connect(function()
	if isMinimizedCircle or confirmOpen then return end
	isMaximized = not isMaximized
	maxBtn.Text = isMaximized and "=" or "+"
	if isMaximized then
		preCirclePos = mainWindow.Position
		preCircleSize = mainWindow.Size
		tween(mainWindow, {
			Size = MAX_SIZE,
			Position = MAX_POS,
		}, 0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	else
		tween(mainWindow, {
			Size = NORMAL_SIZE,
			Position = NORMAL_POS,
		}, 0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	end
end)

closeBtn.MouseButton1Click:Connect(function()
	if isMinimizedCircle then return end
	closePicker()
	setConfirmPopup(not confirmOpen)
end)

local tabs = {}
local activeTabName = nil

local function addTabIcon(tabBtn, tabLabel, tabName)
	local holder = Instance.new("Frame")
	holder.Name = "Icon"
	holder.Size = UDim2.new(0, 16, 0, 16)
	holder.Position = UDim2.new(0, 13, 0.5, -8)
	holder.BackgroundTransparency = 1
	holder.ZIndex = 5
	holder.Parent = tabBtn

	local solids, outlines = {}, {}

	local function shape(x, y, w, h, rotation, round, hollow)
		local f = Instance.new("Frame")
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.new(0, x, 0, y)
		f.Size = UDim2.new(0, w, 0, h)
		f.Rotation = rotation or 0
		f.BorderSizePixel = 0
		f.BackgroundTransparency = hollow and 1 or 0
		f.BackgroundColor3 = tabLabel.TextColor3
		f.ZIndex = 5
		f.Parent = holder
		if round then
			Instance.new("UICorner", f).CornerRadius = UDim.new(1, 0)
		end
		if hollow then
			local stroke = Instance.new("UIStroke", f)
			stroke.Thickness = 1.5
			stroke.Color = tabLabel.TextColor3
			table.insert(outlines, stroke)
		else
			table.insert(solids, f)
		end
	end

	if tabName == "Fishing" then
		shape(6.5, 8, 11, 8, 0, true, true)
		shape(14, 8, 5, 5, 45)
		shape(4, 7, 2, 2, 0, true)
	elseif tabName == "Auto" then
		shape(8, 8, 11, 11, 0, true, true)
		shape(13.5, 6, 5, 5, 45)
		shape(8, 8, 3, 3, 0, true)
	elseif tabName == "Teleport" then
		shape(8, 6, 9, 9, 0, true, true)
		shape(8, 6, 3, 3, 0, true)
		shape(8, 14, 4, 4, 45)
	elseif tabName == "Shop" then
		shape(8, 10, 12, 9, 0, false, true)
		shape(8, 5, 6, 6, 0, true, true)
	elseif tabName == "Farm" then
		shape(8, 11, 2, 9, 0, true)
		shape(5, 6, 7, 4, 35, true)
		shape(11, 4, 7, 4, -35, true)
	elseif tabName == "Settings" then
		shape(8, 8, 9, 9, 0, true, true)
		shape(8, 1.5, 3, 3)
		shape(8, 14.5, 3, 3)
		shape(1.5, 8, 3, 3)
		shape(14.5, 8, 3, 3)
		shape(3.5, 3.5, 3, 3, 45)
		shape(12.5, 3.5, 3, 3, 45)
		shape(3.5, 12.5, 3, 3, 45)
		shape(12.5, 12.5, 3, 3, 45)
	else
		for i, knobX in ipairs({11, 5, 9}) do
			local y = 3 + (i - 1) * 5
			shape(8, y, 14, 2, 0, true)
			shape(knobX, y, 4, 4, 0, true)
		end
	end

	tabLabel:GetPropertyChangedSignal("TextColor3"):Connect(function()
		for _, f in ipairs(solids) do
			f.BackgroundColor3 = tabLabel.TextColor3
		end
		for _, stroke in ipairs(outlines) do
			stroke.Color = tabLabel.TextColor3
		end
	end)
end

local function createTab(tabName, orderIndex)
	local tabBtn = Instance.new("TextButton")
	tabBtn.Name = tabName .. "Tab"
	tabBtn.LayoutOrder = orderIndex
	tabBtn.Size = UDim2.new(1, 0, 0, 34)
	tabBtn.BackgroundColor3 = UI.Black
	tabBtn.Text = ""
	tabBtn.BorderSizePixel = 0
	tabBtn.AutoButtonColor = false
	tabBtn.ZIndex = 4
	tabBtn.Parent = tabListHolder

	Instance.new("UICorner", tabBtn).CornerRadius = UDim.new(0, 8)

	local indicator = Instance.new("Frame")
	indicator.Name = "Indicator"
	indicator.Size = UDim2.new(0, 2, 0, 14)
	indicator.Position = UDim2.new(0, 4, 0.5, -7)
	indicator.BackgroundColor3 = UI.White
	indicator.BackgroundTransparency = 1
	indicator.BorderSizePixel = 0
	indicator.ZIndex = 5
	indicator.Parent = tabBtn
	Instance.new("UICorner", indicator).CornerRadius = UDim.new(1, 0)

	local tabLabel = Instance.new("TextLabel")
	tabLabel.Text = tabName
	tabLabel.TextColor3 = UI.TextSoft
	tabLabel.Font = Enum.Font.GothamMedium
	tabLabel.TextSize = 12
	tabLabel.TextXAlignment = Enum.TextXAlignment.Left
	tabLabel.BackgroundTransparency = 1
	tabLabel.Size = UDim2.new(1, -40, 1, 0)
	tabLabel.Position = UDim2.new(0, 36, 0, 0)
	tabLabel.ZIndex = 5
	tabLabel.Parent = tabBtn
	addTabIcon(tabBtn, tabLabel, tabName)

	local page = Instance.new("ScrollingFrame")
	page.Name = tabName .. "Page"
	page.Size = UDim2.new(1, 0, 1, 0)
	page.Position = UDim2.new(0, 0, 0, 0)
	page.BackgroundColor3 = UI.Black
	page.BorderSizePixel = 0
	page.BackgroundTransparency = 1
	page.ScrollBarThickness = 3
	page.ScrollBarImageColor3 = UI.LineBright
	page.CanvasSize = UDim2.new(0, 0, 0, 260)
	page.AutomaticCanvasSize = Enum.AutomaticSize.Y
	page.Visible = false
	page.ZIndex = 4
	page.Parent = rightContent
	page.AutomaticCanvasSize = Enum.AutomaticSize.Y

	local pagePad = Instance.new("UIPadding")
	pagePad.PaddingTop = UDim.new(0, 10)
	pagePad.PaddingBottom = UDim.new(0, 14)
	pagePad.PaddingLeft = UDim.new(0, 10)
	pagePad.PaddingRight = UDim.new(0, 10)
	pagePad.Parent = page

	local pageLayout = Instance.new("UIListLayout")
	pageLayout.Padding = UDim.new(0, 14)
	pageLayout.SortOrder = Enum.SortOrder.LayoutOrder
	pageLayout.Parent = page

	pageLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		page.CanvasSize = UDim2.new(0, 0, 0, pageLayout.AbsoluteContentSize.Y / rootScale.Scale + 28)
	end)

	tabs[tabName] = {
		button = tabBtn,
		label = tabLabel,
		indicator = indicator,
		page = page,
	}

	tabBtn.MouseEnter:Connect(function()
		if activeTabName ~= tabName then
			tween(tabBtn, {BackgroundColor3 = UI.Surface}, 0.12)
			tween(tabLabel, {TextColor3 = UI.White}, 0.12)
		end
	end)

	tabBtn.MouseLeave:Connect(function()
		if activeTabName ~= tabName then
			tween(tabBtn, {BackgroundColor3 = UI.Black}, 0.12)
			tween(tabLabel, {TextColor3 = UI.TextSoft}, 0.12)
		end
	end)

	local function selectTab()
		if activeTabName == tabName then return end
		activeTabName = tabName

		for name, info in pairs(tabs) do
			local selected = (name == tabName)
			info.page.Visible = selected
			if selected then
				info.page.CanvasPosition = Vector2.zero
				info.page.Position = UDim2.new(0, 0, 0, 24)
				tween(info.page, {Position = UDim2.new(0, 0, 0, 0)}, 0.3)
				tween(info.button, {BackgroundColor3 = UI.Raised}, 0.15)
				tween(info.label, {TextColor3 = UI.White}, 0.15)
				tween(info.indicator, {BackgroundTransparency = 0}, 0.15)
			else
				tween(info.button, {BackgroundColor3 = UI.Black}, 0.15)
				tween(info.label, {TextColor3 = UI.TextSoft}, 0.15)
				tween(info.indicator, {BackgroundTransparency = 1}, 0.15)
			end
		end
	end

	tabs[tabName].select = selectTab
	tabBtn.MouseButton1Click:Connect(selectTab)

	return page
end

local function createCollapsibleSection(parentPage, sectionTitle, orderIndex, startOpen)
	local expanded = startOpen == true

	local card = Instance.new("Frame")
	card.Name = sectionTitle .. "Section"
	card.LayoutOrder = orderIndex or 1
	card.Size = UDim2.new(1, 0, 0, 34)
	card.BackgroundColor3 = UI.Surface
	card.BorderSizePixel = 0
	card.ClipsDescendants = true
	card.ZIndex = 5
	card.Parent = parentPage

	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 9)
	local cardStroke = Instance.new("UIStroke", card)
	cardStroke.Color = UI.Line
	cardStroke.Thickness = 1

	local headerBtn = Instance.new("TextButton")
	headerBtn.Name = "Header"
	headerBtn.Size = UDim2.new(1, 0, 0, 34)
	headerBtn.Position = UDim2.new(0, 0, 0, 0)
	headerBtn.BackgroundTransparency = 1
	headerBtn.Text = ""
	headerBtn.AutoButtonColor = false
	headerBtn.ZIndex = 6
	headerBtn.Parent = card

	local leftArrow = Instance.new("TextLabel")
	leftArrow.Name = "LeftArrow"
	leftArrow.Text = ">"
	leftArrow.TextColor3 = UI.TextSoft
	leftArrow.Font = Enum.Font.GothamBold
	leftArrow.TextSize = 12
	leftArrow.TextXAlignment = Enum.TextXAlignment.Center
	leftArrow.BackgroundTransparency = 1
	leftArrow.Size = UDim2.new(0, 16, 1, 0)
	leftArrow.Position = UDim2.new(0, 10, 0, 0)
	leftArrow.ZIndex = 6
	leftArrow.Parent = headerBtn

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Text = sectionTitle
	titleLbl.TextColor3 = UI.TextSoft
	titleLbl.Font = Enum.Font.GothamMedium
	titleLbl.TextSize = 12
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.BackgroundTransparency = 1
	titleLbl.Size = UDim2.new(1, -36, 1, 0)
	titleLbl.Position = UDim2.new(0, 28, 0, 0)
	titleLbl.ZIndex = 6
	titleLbl.Parent = headerBtn

	local bodyContainer = Instance.new("Frame")
	bodyContainer.Name = "Body"
	bodyContainer.Size = UDim2.new(1, -16, 0, 0)
	bodyContainer.Position = UDim2.new(0, 8, 0, 38)
	bodyContainer.BackgroundTransparency = 1
	bodyContainer.ZIndex = 6
	bodyContainer.Parent = card

	local bodyLayout = Instance.new("UIListLayout")
	bodyLayout.Padding = UDim.new(0, 6)
	bodyLayout.SortOrder = Enum.SortOrder.LayoutOrder
	bodyLayout.Parent = bodyContainer

	local function getTargetCardHeight()
		if not expanded then
			return 34
		end
		local height, count = 0, 0
		for _, child in ipairs(bodyContainer:GetChildren()) do
			if child:IsA("GuiObject") and child.Visible then
				height += child.Size.Y.Offset
				count += 1
			end
		end
		return 38 + height + math.max(count - 1, 0) * bodyLayout.Padding.Offset + 10
	end

	local function syncHeight(instant)
		local targetH = getTargetCardHeight()
		if instant then
			card.Size = UDim2.new(1, 0, 0, targetH)
		else
			tween(card, {Size = UDim2.new(1, 0, 0, targetH)}, 0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		end
	end

	bodyContainer.ChildAdded:Connect(function()
		task.defer(function()
			if expanded then
				syncHeight(true)
			end
		end)
	end)
	bodyLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		if expanded then
			syncHeight(false)
		end
	end)

	headerBtn.MouseEnter:Connect(function()
		tween(titleLbl, {TextColor3 = UI.White}, 0.12)
		tween(leftArrow, {TextColor3 = UI.White}, 0.12)
	end)

	headerBtn.MouseLeave:Connect(function()
		tween(titleLbl, {TextColor3 = expanded and UI.White or UI.TextSoft}, 0.12)
		tween(leftArrow, {TextColor3 = expanded and UI.White or UI.TextSoft}, 0.12)
	end)

	headerBtn.MouseButton1Click:Connect(function()
		expanded = not expanded
		leftArrow.Text = expanded and "v" or ">"
		tween(titleLbl, {TextColor3 = expanded and UI.White or UI.TextSoft}, 0.15)
		tween(leftArrow, {TextColor3 = expanded and UI.White or UI.TextSoft}, 0.15)
		syncHeight(false)
	end)

	if expanded then
		leftArrow.Text = "v"
		titleLbl.TextColor3 = UI.White
		leftArrow.TextColor3 = UI.White
		task.defer(syncHeight, true)
	end
	syncHeight(true)

	return {
		container = bodyContainer,
		refresh = function()
			if expanded then
				syncHeight(false)
			end
		end,
	}
end

local function addToggle(sectionObj, labelText, defaultVal, orderIdx, callback)
	local state = defaultVal or false
	local row = Instance.new("TextButton")
	row.Text = ""
	row.AutoButtonColor = false
	row.LayoutOrder = orderIdx or 1
	row.Size = UDim2.new(1, 0, 0, 32)
	row.BackgroundColor3 = UI.Raised
	row.BorderSizePixel = 0
	row.ZIndex = 7
	row.Parent = sectionObj.container
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

	local lbl = Instance.new("TextLabel")
	lbl.Text = labelText
	lbl.TextColor3 = UI.White
	lbl.Font = Enum.Font.GothamMedium
	lbl.TextSize = 12
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.BackgroundTransparency = 1
	lbl.Size = UDim2.new(1, -68, 1, 0)
	lbl.Position = UDim2.new(0, 10, 0, 0)
	lbl.ZIndex = 8
	lbl.Parent = row

	local track = Instance.new("Frame")
	track.Size = UDim2.new(0, 42, 0, 20)
	track.Position = UDim2.new(1, -52, 0.5, -10)
	track.BackgroundColor3 = state and UI.OnBg or UI.Black
	track.BorderSizePixel = 0
	track.ZIndex = 8
	track.Parent = row
	Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)
	local trackStroke = Instance.new("UIStroke", track)
	trackStroke.Color = state and UI.OnBg or UI.LineBright
	trackStroke.Thickness = 1

	local knob = Instance.new("Frame")
	knob.Size = UDim2.new(0, 14, 0, 14)
	knob.Position = state and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
	knob.BackgroundColor3 = state and UI.OnText or UI.TextSoft
	knob.BorderSizePixel = 0
	knob.ZIndex = 9
	knob.Parent = track
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

	local function setState(newVal, fireCb)
		state = newVal
		tween(track, {BackgroundColor3 = state and UI.OnBg or UI.Black}, 0.15)
		tween(trackStroke, {Color = state and UI.OnBg or UI.LineBright}, 0.15)
		tween(knob, {
			Position = state and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7),
			BackgroundColor3 = state and UI.OnText or UI.TextSoft,
		}, 0.15)
		if fireCb then
			callback(state)
		end
	end

	row.MouseButton1Click:Connect(function()
		setState(not state, true)
	end)
	Session.toggles[labelText] = function()
		setState(not state, true)
	end

	if defaultVal then
		task.defer(function()
			callback(state)
		end)
	end

	return setState
end

local function addButton(sectionObj, btnText, orderIdx, callback)
	local btn = Instance.new("TextButton")
	btn.LayoutOrder = orderIdx or 1
	btn.Size = UDim2.new(1, 0, 0, 32)
	btn.BackgroundColor3 = UI.Raised
	btn.Text = btnText
	btn.TextColor3 = UI.White
	btn.Font = Enum.Font.GothamMedium
	btn.TextSize = 12
	btn.BorderSizePixel = 0
	btn.AutoButtonColor = false
	btn.ZIndex = 7
	btn.Parent = sectionObj.container
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
	local stroke = Instance.new("UIStroke", btn)
	stroke.Color = UI.Line
	stroke.Thickness = 1

	btn.MouseEnter:Connect(function()
		tween(btn, {BackgroundColor3 = UI.Hover}, 0.12)
		tween(stroke, {Color = UI.LineBright}, 0.12)
	end)
	btn.MouseLeave:Connect(function()
		tween(btn, {BackgroundColor3 = UI.Raised}, 0.12)
		tween(stroke, {Color = UI.Line}, 0.12)
	end)
	btn.ClipsDescendants = true
	btn.MouseButton1Click:Connect(function()
		local ripple = Instance.new("Frame")
		ripple.AnchorPoint = Vector2.new(0.5, 0.5)
		ripple.Position = UDim2.new(0.5, 0, 0.5, 0)
		ripple.Size = UDim2.new(0, 0, 0, 0)
		ripple.BackgroundColor3 = UI.White
		ripple.BackgroundTransparency = 0.75
		ripple.ZIndex = 8
		ripple.Parent = btn
		Instance.new("UICorner", ripple).CornerRadius = UDim.new(1, 0)
		tween(ripple, {Size = UDim2.new(0, 320, 0, 320), BackgroundTransparency = 1}, 0.45).Completed:Connect(function()
			ripple:Destroy()
		end)
		tween(btn, {BackgroundColor3 = UI.Active}, 0.08)
		task.delay(0.08, function()
			if btn and btn.Parent then
				tween(btn, {BackgroundColor3 = UI.Hover}, 0.12)
			end
		end)
		callback()
	end)
	return btn
end

local function addSlider(sectionObj, labelText, minVal, maxVal, defaultVal, increment, orderIdx, callback)
	local step = increment or 1
	local val = math.clamp(defaultVal or minVal, minVal, maxVal)

	local function make(class, props, parent)
		local obj = Instance.new(class)
		for k, v in pairs(props) do obj[k] = v end
		obj.Parent = parent
		return obj
	end
	local function round(obj, r)
		make("UICorner", {CornerRadius = r or UDim.new(1, 0)}, obj)
	end

	local container = make("Frame", {LayoutOrder = orderIdx or 1, Size = UDim2.new(1, 0, 0, 52), BackgroundColor3 = UI.Raised, BorderSizePixel = 0, ZIndex = 7}, sectionObj.container)
	round(container, UDim.new(0, 10))
	make("TextLabel", {Text = labelText, TextColor3 = UI.White, Font = Enum.Font.GothamMedium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1, Size = UDim2.new(0.7, 0, 0, 18), Position = UDim2.new(0, 10, 0, 5), ZIndex = 8}, container)
	local valLbl = make("TextLabel", {Text = tostring(val), TextColor3 = UI.White, Font = Enum.Font.GothamBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Right, BackgroundTransparency = 1, Size = UDim2.new(0.25, 0, 0, 18), Position = UDim2.new(0.75, -10, 0, 5), ZIndex = 8}, container)

	local hit = make("TextButton", {Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.new(1, -28, 0, 24), Position = UDim2.new(0, 14, 0, 25), ZIndex = 10}, container)
	local track = make("Frame", {Size = UDim2.new(1, 0, 0, 6), Position = UDim2.new(0, 0, 0.5, -3), BackgroundColor3 = UI.Black, BorderSizePixel = 0, ZIndex = 8}, hit)
	round(track)
	local ratio = (maxVal > minVal) and ((val - minVal) / (maxVal - minVal)) or 0
	local fill = make("Frame", {Size = UDim2.new(ratio, 0, 1, 0), BackgroundColor3 = UI.White, BorderSizePixel = 0, ZIndex = 9}, track)
	round(fill)
	local knob = make("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(0, 14, 0, 14), Position = UDim2.new(ratio, 0, 0.5, 0), BackgroundColor3 = UI.White, BorderSizePixel = 0, ZIndex = 10}, track)
	round(knob)

	local activeInput = nil
	local page = nil
	local function update(x)
		local rel = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		local snapped = math.floor((minVal + rel * (maxVal - minVal)) / step + 0.5) * step
		val = math.clamp(tonumber(string.format("%.4f", snapped)) or minVal, minVal, maxVal)
		local r = (maxVal > minVal) and ((val - minVal) / (maxVal - minVal)) or 0
		tween(fill, {Size = UDim2.new(r, 0, 1, 0)}, 0.08)
		tween(knob, {Position = UDim2.new(r, 0, 0.5, 0)}, 0.08)
		valLbl.Text = tostring(val)
		callback(val)
	end

	hit.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			activeInput = input
			page = container:FindFirstAncestorWhichIsA("ScrollingFrame")
			if page then page.ScrollingEnabled = false end
			tween(knob, {Size = UDim2.new(0, 20, 0, 20)}, 0.12)
			update(input.Position.X)
		end
	end)
	bind(UserInputService.InputChanged, function(input)
		if activeInput and (input == activeInput or (activeInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)) then
			update(input.Position.X)
		end
	end)
	bind(UserInputService.InputEnded, function(input)
		if activeInput and (input == activeInput or input.UserInputType == Enum.UserInputType.MouseButton1) then
			activeInput = nil
			if page then page.ScrollingEnabled = true end
			tween(knob, {Size = UDim2.new(0, 14, 0, 14)}, 0.12)
		end
	end)
end

local function addDropdown(sectionObj, labelText, optionsList, defaultVal, orderIdx, callback)
	local selected = defaultVal or (optionsList[1] or "")
	local multi = type(selected) == "table"
	local options = optionsList or {}

	local function make(class, props, parent)
		local obj = Instance.new(class)
		for k, v in pairs(props) do obj[k] = v end
		obj.Parent = parent
		return obj
	end
	local function round(obj, r)
		make("UICorner", {CornerRadius = UDim.new(0, r)}, obj)
	end
	local function isChosen(opt)
		if multi then
			return selected[opt] == true
		end
		return tostring(opt) == tostring(selected)
	end
	local function display()
		if multi then
			local names = {}
			for _, opt in ipairs(options) do
				if selected[opt] then table.insert(names, opt) end
			end
			return (#names == 0) and "None" or table.concat(names, ", ")
		end
		return (tostring(selected) == "") and "None" or tostring(selected)
	end

	local row = make("TextButton", {LayoutOrder = orderIdx or 1, Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = UI.Raised, Text = "", AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 7}, sectionObj.container)
	round(row, 10)
	make("TextLabel", {Text = labelText, TextColor3 = UI.White, Font = Enum.Font.GothamMedium, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1, Size = UDim2.new(0.45, -10, 1, 0), Position = UDim2.new(0, 10, 0, 0), ZIndex = 8}, row)
	local pill = make("TextLabel", {Text = display() .. "  >", TextColor3 = UI.White, Font = Enum.Font.GothamMedium, TextSize = 11, TextTruncate = Enum.TextTruncate.AtEnd, BackgroundColor3 = UI.Active, BorderSizePixel = 0, Size = UDim2.new(0.55, -10, 0, 26), Position = UDim2.new(0.45, 4, 0.5, -13), ZIndex = 8}, row)
	round(pill, 8)

	local function openPicker()
		closePicker()
		local overlay = make("TextButton", {Text = "", AutoButtonColor = false, Active = true, Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = UI.Black, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 20}, mainWindow)
		round(overlay, 18)
		closePicker = function()
			overlay:Destroy()
			closePicker = function() end
		end

		local panel = make("TextButton", {Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(1, -90, 1, -36), BackgroundColor3 = UI.Surface, BorderSizePixel = 0, ZIndex = 21}, overlay)
		round(panel, 16)
		make("UIStroke", {Color = UI.LineBright, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, panel)
		local scale = make("UIScale", {Scale = 0.82}, panel)

		make("TextLabel", {Text = labelText, TextColor3 = UI.White, Font = Enum.Font.GothamBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1, Size = UDim2.new(1, -60, 0, 24), Position = UDim2.new(0, 14, 0, 8), ZIndex = 22}, panel)
		local xBtn = make("TextButton", {Text = "X", TextColor3 = UI.Black, Font = Enum.Font.GothamBlack, TextSize = 14, AutoButtonColor = false, BackgroundColor3 = UI.White, BorderSizePixel = 0, Size = UDim2.new(0, 28, 0, 28), Position = UDim2.new(1, -38, 0, 7), ZIndex = 30}, panel)
		round(xBtn, 8)
		local search = make("TextBox", {Text = "", PlaceholderText = "Search...", PlaceholderColor3 = UI.TextDim, TextColor3 = UI.White, Font = Enum.Font.GothamMedium, TextSize = 12, ClearTextOnFocus = false, BackgroundColor3 = UI.Black, BorderSizePixel = 0, Size = UDim2.new(1, -20, 0, 30), Position = UDim2.new(0, 10, 0, 40), ZIndex = 22}, panel)
		round(search, 9)
		local list = make("ScrollingFrame", {BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(1, -20, 1, -84), Position = UDim2.new(0, 10, 0, 76), ScrollBarThickness = 3, ScrollBarImageColor3 = UI.LineBright, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 22}, panel)
		make("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, list)
		local empty = make("TextLabel", {Text = "No results", TextColor3 = UI.TextDim, Font = Enum.Font.Gotham, TextSize = 12, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 30), Position = UDim2.new(0, 0, 0, 90), Visible = false, ZIndex = 23}, panel)

		local fill
		function fill()
			for _, ch in ipairs(list:GetChildren()) do
				if ch:IsA("TextButton") then ch:Destroy() end
			end
			local query = search.Text:lower()
			local count = 0
			for i, opt in ipairs(options) do
				if tostring(opt):lower():find(query, 1, true) then
					count += 1
					local isSel = isChosen(opt)
					local item = make("TextButton", {LayoutOrder = i, Text = tostring(opt), TextColor3 = isSel and UI.Black or UI.White, BackgroundColor3 = isSel and UI.White or UI.Raised, Font = Enum.Font.GothamMedium, TextSize = 12, AutoButtonColor = false, BorderSizePixel = 0, Size = UDim2.new(1, -6, 0, 30), ZIndex = 23}, list)
					round(item, 8)
					item.BackgroundTransparency = 1
					item.TextTransparency = 1
					task.delay(math.min(count, 10) * 0.025, function()
						if item.Parent then
							tween(item, {BackgroundTransparency = 0, TextTransparency = 0}, 0.2)
						end
					end)
					item.MouseButton1Click:Connect(function()
						if multi then
							selected[opt] = (not selected[opt]) or nil
							pill.Text = display() .. "  >"
							fill()
						else
							selected = opt
							pill.Text = display() .. "  >"
							closePicker()
						end
						callback(selected)
					end)
				end
			end
			empty.Visible = count == 0
		end

		search:GetPropertyChangedSignal("Text"):Connect(fill)
		xBtn.MouseButton1Click:Connect(function() closePicker() end)
		overlay.MouseButton1Click:Connect(function() closePicker() end)
		fill()
		tween(overlay, {BackgroundTransparency = 0.35}, 0.18)
		tween(scale, {Scale = 1}, 0.25, Enum.EasingStyle.Back)
	end

	row.MouseButton1Click:Connect(openPicker)

	return {
		SetOptions = function(newOpts, newDefault)
			options = newOpts
			if newDefault ~= nil then
				selected = newDefault
				pill.Text = display() .. "  >"
			end
		end,
		GetValue = function()
			return selected
		end,
	}
end

local function addInput(sectionObj, labelText, placeholderText, orderIdx, callback)
	local row = Instance.new("Frame")
	row.LayoutOrder = orderIdx or 1
	row.Size = UDim2.new(1, 0, 0, 32)
	row.BackgroundColor3 = UI.Raised
	row.BorderSizePixel = 0
	row.ZIndex = 7
	row.Parent = sectionObj.container
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

	local lbl = Instance.new("TextLabel")
	lbl.Text = labelText
	lbl.TextColor3 = UI.White
	lbl.Font = Enum.Font.GothamMedium
	lbl.TextSize = 11
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.BackgroundTransparency = 1
	lbl.Size = UDim2.new(0.45, 0, 1, 0)
	lbl.Position = UDim2.new(0, 10, 0, 0)
	lbl.ZIndex = 8
	lbl.Parent = row

	local box = Instance.new("TextBox")
	box.Size = UDim2.new(0.5, -10, 0, 22)
	box.Position = UDim2.new(0.48, 0, 0.5, -11)
	box.BackgroundColor3 = UI.Black
	box.Text = ""
	box.PlaceholderText = placeholderText or "Enter..."
	box.PlaceholderColor3 = UI.TextDim
	box.TextColor3 = UI.White
	box.Font = Enum.Font.GothamMedium
	box.TextSize = 11
	box.ClearTextOnFocus = false
	box.BorderSizePixel = 0
	box.ZIndex = 8
	box.Parent = row
	Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)
	local boxStroke = Instance.new("UIStroke", box)
	boxStroke.Color = UI.Line
	boxStroke.Thickness = 1

	box.Focused:Connect(function()
		tween(boxStroke, {Color = UI.LineBright}, 0.12)
	end)
	box.FocusLost:Connect(function()
		tween(boxStroke, {Color = UI.Line}, 0.12)
		callback(box.Text)
	end)
	return box
end

local fishingPage = createTab("Fishing", 1)
local autoPage = createTab("Auto", 2)
local teleportPage = createTab("Teleport", 4)
local miscPage = createTab("Misc", 3)
local settingsPage = createTab("Settings", 7)
local farmPage = createTab("Farm", 5)
local shopPage = createTab("Shop", 6)

local fishSec = createCollapsibleSection(fishingPage, "Auto Fishing", 1, true)
addToggle(fishSec, "Auto Fish", false, 1, function(v)
	FishingState.AutoFishing = v
	if v and not FishingState.AutoEquip and not getEquippedRod() then
		notify("Equip a rod to start fishing")
	end
	if not v then
		pcall(function()
			if not pcall(function() VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 0) end) and mouse1release then
				pcall(mouse1release)
			end
		end)
	end
end)
addToggle(fishSec, "Auto Cast", true, 2, function(v)
	FishingState.AutoCast = v
end)
addToggle(fishSec, "Auto Shake", true, 3, function(v)
	FishingState.AutoShake = v
end)
addToggle(fishSec, "Auto Reel", true, 4, function(v)
	FishingState.AutoReel = v
end)

local settingsSec = createCollapsibleSection(fishingPage, "Settings", 2, true)
addDropdown(settingsSec, "Cast Mode", {"Instant", "Legit"}, FishingState.CastMode, 1, function(v)
	FishingState.CastMode = v
end)
addDropdown(settingsSec, "Cast Power", {"Meh..", "Fine.", "Good!", "Great!", "Amazing!!", "Perfect!"}, table.clone(FishingState.CastPower), 2, function(v)
	FishingState.CastPower = table.clone(v)
end)

addDropdown(settingsSec, "Shake Method", {"Fire Signal", "Navigation"}, FishingState.ShakeMethod, 3, function(v)
	FishingState.ShakeMethod = v
end)
addDropdown(settingsSec, "Shake Speed", {"Fast", "Slow"}, FishingState.ShakeSpeed, 4, function(v)
	FishingState.ShakeSpeed = v
end)

addDropdown(settingsSec, "Reel Mode", {"Instant", "Legit"}, FishingState.ReelMode, 5, function(v)
	FishingState.ReelMode = v
end)
addDropdown(settingsSec, "Reel Type", {"Fill Bar", "Follow Bar", "Anti Perfect Catch"}, FishingState.ReelType, 6, function(v)
	FishingState.ReelType = v
end)

addSlider(settingsSec, "Control Bar Size", 0.05, 1, 0.5, 0.05, 7, function(v)
	FishingState.ControlBarSize = v
end)
addToggle(settingsSec, "Control Bar Changer", false, 8, function(v)
	FishingState.ControlBarChangerEnabled = v
end)
addSlider(settingsSec, "Progress Speed", 100, 2000, 100, 10, 9, function(v)
	FishingState.ProgressSpeedValue = (v / 100) + 1
end)
addToggle(settingsSec, "Freeze Fish", false, 12, function(v)
	FishingState.FreezeFish = v
end)
addToggle(settingsSec, "Auto Equip Rod", false, 11, function(v)
	FishingState.AutoEquip = v
end)
task.spawn(function()
	while screenGui.Parent do
		if FishingState.AutoFishing and FishingState.AutoEquip then
			equipRod()
		end
		task.wait(0.1)
	end
end)
addToggle(settingsSec, "Progress Speed Changer", false, 10, function(v)
	FishingState.ProgressSpeedEnabled = v
end)

local sellSec = createCollapsibleSection(autoPage, "Auto Sell", 2)
addSlider(sellSec, "Sell Interval (s)", 1, 600, 60, 1, 1, function(v)
	AutoState.SellInterval = v
end)
addToggle(sellSec, "Auto Sell", false, 2, function(v)
	AutoState.AutoSell = v
end)

local appraiseSec = createCollapsibleSection(autoPage, "Auto Appraise", 1, true)
addDropdown(appraiseSec, "Appraiser Spot", {"Appraiser", "Drowned Appraiser"}, "Appraiser", 1, function(v)
	AutoState.SelectedAppraiser = v
end)
addDropdown(appraiseSec, "Target Tier", {"None", "Shiny", "Sparkling", "Shiny Sparkling"}, "None", 2, function(v)
	AutoState.SelectedTier = v
end)
addDropdown(appraiseSec, "Target Size", {"None", "Big", "Giant"}, "None", 3, function(v)
	AutoState.SelectedSize = v
end)
addDropdown(appraiseSec, "Target Mutation", AppraiseMutations, "None", 4, function(v)
	AutoState.SelectedMutations = {}
	if v and v ~= "" and v ~= "None" then
		AutoState.SelectedMutations[v:lower()] = true
	end
end)
setAppraiseToggleUI = addToggle(appraiseSec, "Auto Appraise", false, 5, function(v)
	setAutoAppraise(v)
end)

local locSec = createCollapsibleSection(teleportPage, "Teleport to Location", 1, true)
local selectedLoc = LocationNames[1] or ""
local placeDropdown = addDropdown(locSec, "Select Place", LocationNames, selectedLoc, 1, function(v)
	selectedLoc = v
end)
addButton(locSec, "Teleport to Selected Place", 2, function()
	if selectedLoc == "Ocean" or selectedLoc == "Deep Ocean" then
		local water = findOpenWater(selectedLoc == "Deep Ocean")
		if not water then
			notify("No open water found nearby")
			return
		end
		Locations[selectedLoc] = water
	end
	local char = localPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if hrp and selectedLoc ~= "" and Locations[selectedLoc] then
		hrp.Anchored = true
		hrp.CFrame = Locations[selectedLoc]
		notify("Teleported to \"" .. selectedLoc .. "\"")
		task.delay(1, function()
			if hrp and hrp.Parent then
				hrp.Anchored = false
			end
		end)
	else
		notify("Select a valid location first.")
	end
end)

local plrSec = createCollapsibleSection(teleportPage, "Teleport to Player", 2)
local function getOtherPlayerNames()
	local list = {}
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= localPlayer then
			table.insert(list, plr.Name)
		end
	end
	table.sort(list)
	return list
end

local selectedPlayerName = ""
local playerDropdown = addDropdown(plrSec, "Select Player", getOtherPlayerNames(), "", 1, function(v)
	selectedPlayerName = v
end)
addButton(plrSec, "Refresh Player List", 2, function()
	playerDropdown.SetOptions(getOtherPlayerNames(), "")
	selectedPlayerName = ""
end)
addButton(plrSec, "Teleport to Player", 3, function()
	if selectedPlayerName == "" then
		notify("Select a player first.")
		return
	end
	local targetPlr = Players:FindFirstChild(selectedPlayerName)
	local targetHrp = targetPlr and targetPlr.Character and targetPlr.Character:FindFirstChild("HumanoidRootPart")
	local myHrp = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
	if targetHrp and myHrp then
		myHrp.Anchored = true
		myHrp.CFrame = targetHrp.CFrame * CFrame.new(0, 0, 3)
		notify("Teleported to \"" .. selectedPlayerName .. "\"")
		task.delay(1, function()
			if myHrp and myHrp.Parent then
				myHrp.Anchored = false
			end
		end)
	else
		notify("Target player or character not available.")
	end
end)

local miscList = {container = miscPage}
addToggle(miscList, "Full Brightness", false, 1, function(v)
	setFullBrightness(v)
end)
addToggle(miscList, "Infinite Jump", false, 2, function(v)
	MiscState.InfiniteJump = v
end)
addSlider(miscList, "Walk Speed", 16, 200, 16, 1, 3, function(v)
	MiscState.WalkSpeed = v
	if MiscState.SpeedEnabled then
		applyWalkSpeed()
	end
end)
addToggle(miscList, "Speed Changer", false, 4, function(v)
	setSpeedEnabled(v)
end)
addToggle(miscList, "Noclip", false, 5, function(v)
	setNoclip(v)
end)

;Session.run(1, function()
	local antiAfk = false
	local idleConn = bind(localPlayer.Idled, function()
		if not antiAfk then return end
		pcall(function()
			local virtualUser = game:GetService("VirtualUser")
			virtualUser:CaptureController()
			virtualUser:ClickButton2(Vector2.new())
		end)
	end)
	screenGui.Destroying:Connect(function()
		idleConn:Disconnect()
	end)
	addToggle(miscList, "Anti AFK", false, 6, function(v)
		antiAfk = v
	end)
end)

if tabs["Fishing"] then
	tabs["Fishing"].select()
end

;Session.run(2, function()
	local openScale = Instance.new("UIScale")
	openScale.Scale = 0.7
	openScale.Parent = mainWindow
	tween(openScale, {Scale = 1}, 0.4, Enum.EasingStyle.Back).Completed:Connect(function()
		openScale:Destroy()
	end)

	for _, stroke in ipairs({windowStroke, circleStroke}) do
		stroke.Color = Color3.new(1, 1, 1)
		stroke.Thickness = 1.5
		local gradient = Instance.new("UIGradient")
		gradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, UI.LineBright),
			ColorSequenceKeypoint.new(0.5, UI.White),
			ColorSequenceKeypoint.new(1, UI.LineBright),
		})
		gradient.Parent = stroke
		TweenService:Create(gradient, TweenInfo.new(3, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), {Rotation = 360}):Play()
	end
end)

;Session.run(3, function()

	local field = Instance.new("Frame")
	field.Size = UDim2.new(1, 0, 1, 0)
	field.BackgroundTransparency = 1
	field.ClipsDescendants = true
	field.ZIndex = 1
	field.Name = "Particles"
	field.Parent = bodyFrame
	local random = Random.new()
	for _ = 1, UserInputService.TouchEnabled and 8 or 16 do
		local dot = Instance.new("Frame")
		local size = random:NextInteger(2, 3)
		local x = random:NextNumber()
		dot.Size = UDim2.new(0, size, 0, size)
		dot.Position = UDim2.new(x, 0, 1.05, 0)
		dot.BackgroundColor3 = UI.White
		dot.BackgroundTransparency = random:NextNumber(0.6, 0.85)
		dot.BorderSizePixel = 0
		dot.Parent = field
		Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
		TweenService:Create(dot, TweenInfo.new(random:NextNumber(6, 12), Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1, false, random:NextNumber(0, 6)), {
			Position = UDim2.new(x + random:NextNumber(-0.1, 0.1), 0, -0.05, 0),
		}):Play()
	end

	local stats = Instance.new("TextLabel")
	stats.Size = UDim2.new(1, -16, 0, 30)
	stats.Position = UDim2.new(0, 8, 1, -38)
	stats.BackgroundColor3 = UI.Raised
	stats.TextColor3 = UI.TextSoft
	stats.Font = Enum.Font.GothamMedium
	stats.TextSize = 10
	stats.Text = "FPS --  |  -- ms"
	stats.ZIndex = 6
	stats.Name = "Stats"
	stats.Parent = leftSidebar
	Instance.new("UICorner", stats).CornerRadius = UDim.new(0, 9)
	local frames, elapsed = 0, 0
	local function getPing()
		local ok, value = pcall(function()
			return game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()
		end)
		if not ok then
			ok, value = pcall(function()
				return localPlayer:GetNetworkPing() * 1000
			end)
		end
		return ok and tostring(math.floor(value + 0.5)) or "--"
	end
	local statsConn = bind(RunService.RenderStepped, function(dt)
		frames += 1
		elapsed += dt
		if elapsed >= 0.5 then
			stats.Text = string.format("FPS %d  |  %s ms", math.floor(frames / elapsed + 0.5), getPing())
			frames, elapsed = 0, 0
		end
	end)
	screenGui.Destroying:Connect(function()
		statsConn:Disconnect()
	end)

	local function addPress(btn)
		if not btn:IsA("TextButton") or btn.BackgroundTransparency >= 1 or btn.Size.Y.Scale > 0 then
			return
		end
		local scale = Instance.new("UIScale")
		scale.Parent = btn
		btn.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				tween(scale, {Scale = 0.93}, 0.08)
			end
		end)
		btn.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				tween(scale, {Scale = 1}, 0.25, Enum.EasingStyle.Back)
			end
		end)
	end
	for _, obj in ipairs(mainWindow:GetDescendants()) do
		addPress(obj)
	end
	mainWindow.DescendantAdded:Connect(addPress)
end)

if not reelControllerModule then
	notify("Reel hook unavailable on this executor")
end
screenGui.Destroying:Connect(function()
	FishingState.AutoFishing = false
	AutoState.AutoSell = false
	pcall(setAutoAppraise, false)
	pcall(setFullBrightness, false)
	if MiscState.SpeedEnabled then
		pcall(setSpeedEnabled, false)
	end
	if MiscState.Noclip then
		pcall(setNoclip, false)
	end
	MiscState.InfiniteJump = false
end)

;Session.run(4, function()
	local grip = Instance.new("TextButton")
	grip.Name = "ResizeGrip"
	grip.Text = ""
	grip.AutoButtonColor = false
	grip.AnchorPoint = Vector2.new(1, 1)
	grip.Position = UDim2.new(1, 0, 1, 0)
	grip.Size = UDim2.new(0, 28, 0, 28)
	grip.BackgroundTransparency = 1
	grip.ZIndex = 15
	grip.Parent = bodyFrame
	for _, offset in ipairs({{8, 8}, {13, 8}, {18, 8}, {8, 13}, {13, 13}, {8, 18}}) do
		local dot = Instance.new("Frame")
		dot.AnchorPoint = Vector2.new(1, 1)
		dot.Position = UDim2.new(1, -offset[1] + 2, 1, -offset[2] + 2)
		dot.Size = UDim2.new(0, 3, 0, 3)
		dot.BackgroundColor3 = UI.TextSoft
		dot.BorderSizePixel = 0
		dot.ZIndex = 15
		dot.Parent = grip
	end

	local activeInput, startPoint, startSize = nil, nil, nil
	grip.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			activeInput = input
			startPoint = input.Position
			startSize = mainWindow.Size
			isMaximized = false
		end
	end)
	local moveConn = bind(UserInputService.InputChanged, function(input)
		if activeInput and (input == activeInput or (activeInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)) then
			local delta = (input.Position - startPoint) / rootScale.Scale
			local screen = screenGui.AbsoluteSize / rootScale.Scale
			local width = math.clamp(startSize.X.Offset + delta.X, 400, math.max(400, screen.X - 10))
			local height = math.clamp(startSize.Y.Offset + delta.Y, 260, math.max(260, screen.Y - 10))
			mainWindow.Size = UDim2.fromOffset(width, height)
		end
	end)
	local endConn = bind(UserInputService.InputEnded, function(input)
		if activeInput and (input == activeInput or input.UserInputType == Enum.UserInputType.MouseButton1) then
			activeInput = nil
			NORMAL_SIZE = mainWindow.Size
			NORMAL_POS = mainWindow.Position
		end
	end)
	screenGui.Destroying:Connect(function()
		moveConn:Disconnect()
		endConn:Disconnect()
	end)
end)

;Session.run(5, function()
	local saved = {}
	local boosting = false
	local run = 0
	local addedConn = nil
	local qualityBefore = nil
	local capBefore = nil

	local function change(obj, property, value)
		pcall(function()
			local original = obj[property]
			if original == value then
				return
			end
			saved[obj] = saved[obj] or {}
			if saved[obj][property] == nil then
				saved[obj][property] = original
			end
			obj[property] = value
		end)
	end

	local function strip(obj)
		if obj:IsA("BasePart") then
			change(obj, "Material", Enum.Material.SmoothPlastic)
			change(obj, "Reflectance", 0)
			change(obj, "CastShadow", false)
		elseif obj:IsA("Decal") then
			local model = obj:FindFirstAncestorWhichIsA("Model")
			if not (model and Players:GetPlayerFromCharacter(model)) then
				change(obj, "Transparency", 1)
			end
		elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") or obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Sparkles") or obj:IsA("PostEffect") or obj:IsA("Light") or obj:IsA("Clouds") then
			change(obj, "Enabled", false)
		elseif obj:IsA("SurfaceAppearance") or obj:IsA("Atmosphere") then
			change(obj, "Parent", nil)
		elseif obj:IsA("SpecialMesh") then
			change(obj, "TextureId", "")
		end
		if obj:IsA("MeshPart") then
			change(obj, "TextureID", "")
		end
		if obj:IsA("Sky") then
			change(obj, "Parent", nil)
		end
	end

	local function setBoost(enabled)
		if enabled == boosting then
			return
		end
		boosting = enabled
		run += 1
		local current = run
		if addedConn then
			addedConn:Disconnect()
			addedConn = nil
		end

		pcall(function()
			local rendering = settings().Rendering
			if enabled then
				qualityBefore = rendering.QualityLevel
				rendering.QualityLevel = Enum.QualityLevel.Level01
			elseif qualityBefore then
				rendering.QualityLevel = qualityBefore
			end
		end)
		pcall(function()
			sethiddenproperty(workspace.Terrain, "Decoration", not enabled)
		end)
		pcall(function()
			if enabled then
				capBefore = getfpscap and getfpscap() or 60
				setfpscap(999)
			else
				setfpscap(capBefore or 60)
			end
		end)

		if enabled then
			change(Lighting, "GlobalShadows", false)
			change(Lighting, "EnvironmentDiffuseScale", 0)
			change(Lighting, "EnvironmentSpecularScale", 0)
			change(Lighting, "ShadowSoftness", 0)
			local terrain = workspace:FindFirstChildOfClass("Terrain")
			if terrain then
				change(terrain, "WaterWaveSize", 0)
				change(terrain, "WaterReflectance", 0)
			end
			addedConn = workspace.DescendantAdded:Connect(function(obj)
				task.defer(function()
					if current == run then
						strip(obj)
					end
				end)
			end)
			task.spawn(function()
				for _, source in ipairs({workspace, Lighting}) do
					for i, obj in ipairs(source:GetDescendants()) do
						if current ~= run then
							return
						end
						strip(obj)
						if i % 500 == 0 then
							task.wait()
						end
					end
				end
			end)
		else
			task.spawn(function()
				local count = 0
				for obj, properties in pairs(saved) do
					if current ~= run then
						return
					end
					for property, value in pairs(properties) do
						pcall(function()
							obj[property] = value
						end)
					end
					saved[obj] = nil
					count += 1
					if count % 500 == 0 then
						task.wait()
					end
				end
			end)
		end
	end

	addToggle(miscList, "FPS Booster", false, 7, setBoost)
	screenGui.Destroying:Connect(function()
		setBoost(false)
	end)
end)

;Session.run(6, function()
	local function make(class, props, parent)
		local obj = Instance.new(class)
		for k, v in pairs(props) do obj[k] = v end
		obj.Parent = parent
		return obj
	end

	local island = {}
	local enabled, expanded, isMoney = true, false, false
	local owner = nil
	local active = false
	local version, stamp, started = 0, 0, 0
	local caught, known = 0, true
	local unit = " C$"
	local white, green = Color3.new(1, 1, 1), Color3.fromRGB(48, 209, 88)

	local frame = make("TextButton", {Name = "Island", Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 6), Size = UDim2.new(0, 36, 0, 36), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ClipsDescendants = true, Visible = false, ZIndex = 90}, root)
	local corner = make("UICorner", {CornerRadius = UDim.new(0, 18)}, frame)
	make("UIStroke", {Color = Color3.fromRGB(45, 45, 48), Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, frame)
	local saved = Session.saved.islandPos
	if type(saved) == "table" then
		frame.Position = UDim2.new(0.5, saved[1], 0, saved[2])
	end

	local function text(position, size, font, textSize, color, align)
		return make("TextLabel", {Position = position, Size = size, BackgroundTransparency = 1, Font = font, TextSize = textSize, TextColor3 = color, TextXAlignment = align or Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "", ZIndex = 91}, frame)
	end

	local dot = make("Frame", {Position = UDim2.new(0, 15, 0, 14), Size = UDim2.new(0, 8, 0, 8), BackgroundColor3 = green, BorderSizePixel = 0, ZIndex = 91}, frame)
	make("UICorner", {CornerRadius = UDim.new(1, 0)}, dot)
	TweenService:Create(dot, TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {BackgroundTransparency = 0.6}):Play()

	local title = text(UDim2.new(0, 31, 0, 0), UDim2.new(1, -131, 0, 36), Enum.Font.GothamBold, 12, white)
	local side = text(UDim2.new(1, -96, 0, 0), UDim2.new(0, 60, 0, 36), Enum.Font.GothamBold, 11, UI.TextSoft, Enum.TextXAlignment.Right)

	for i = 0, 3 do
		local bar = make("Frame", {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(1, -29 + i * 5, 0, 18), Size = UDim2.new(0, 3, 0, 4), BackgroundColor3 = green, BorderSizePixel = 0, ZIndex = 91}, frame)
		make("UICorner", {CornerRadius = UDim.new(1, 0)}, bar)
		TweenService:Create(bar, TweenInfo.new(0.35 + i * 0.09, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {Size = UDim2.new(0, 3, 0, 14 - (i % 2) * 4)}):Play()
	end

	local amountCaption = text(UDim2.new(0, 16, 0, 42), UDim2.new(0.6, -16, 0, 14), Enum.Font.GothamMedium, 10, UI.TextDim)
	local amount = text(UDim2.new(0, 16, 0, 56), UDim2.new(0.68, -16, 0, 30), Enum.Font.GothamBold, 19, green)
	local countCaption = text(UDim2.new(1, -96, 0, 42), UDim2.new(0, 80, 0, 14), Enum.Font.GothamMedium, 10, UI.TextDim, Enum.TextXAlignment.Right)
	local count = text(UDim2.new(1, -96, 0, 56), UDim2.new(0, 80, 0, 30), Enum.Font.GothamBold, 19, white, Enum.TextXAlignment.Right)
	local divider = make("Frame", {Position = UDim2.new(0, 16, 0, 94), Size = UDim2.new(1, -32, 0, 1), BackgroundColor3 = Color3.fromRGB(45, 45, 48), BorderSizePixel = 0, ZIndex = 91}, frame)
	local detail = text(UDim2.new(0, 16, 0, 98), UDim2.new(1, -32, 0, 28), Enum.Font.GothamMedium, 11, UI.TextSoft)
	detail.TextWrapped = true
	amountCaption.Text = "ESTIMATED EARNING"
	countCaption.Text = "FISH"

	local counter = make("NumberValue", {Value = 0}, frame)

	local function short(number)
		for _, unit in ipairs({{1e9, "B"}, {1e6, "M"}, {1e3, "K"}}) do
			if number >= unit[1] * 0.9995 then
				local value = string.format("%.2f", number / unit[1]):gsub("0+$", ""):gsub("%.$", "")
				return value .. unit[2]
			end
		end
		return tostring(math.floor(number + 0.5))
	end

	local function clockText()
		local seconds = math.floor(os.clock() - started)
		return string.format("%02d:%02d", math.floor(seconds / 60), seconds % 60)
	end

	local function draw()
		amount.Text = known and (short(counter.Value) .. unit) or "N/A"
		count.Text = tostring(caught)
		side.Text = clockText()
		side.TextColor3 = UI.TextSoft
	end
	counter.Changed:Connect(draw)

	local function shape()
		local height = expanded and (isMoney and 92 or 84) or 36
		tween(frame, {Size = UDim2.new(0, expanded and 300 or 220, 0, height)}, 0.38, Enum.EasingStyle.Back)
		tween(corner, {CornerRadius = UDim.new(0, expanded and 26 or 18)}, 0.25)
		for _, object in ipairs({amountCaption, amount, countCaption, count}) do
			object.Visible = expanded and isMoney
		end
		divider.Visible = false
		detail.Visible = expanded and not isMoney
		detail.Position = UDim2.new(0, 16, 0, isMoney and 98 or 42)
		detail.Size = UDim2.new(1, -32, 0, isMoney and 28 or 34)
		if expanded then
			for _, object in ipairs({amountCaption, amount, countCaption, count, detail}) do
				object.TextTransparency = 1
				tween(object, {TextTransparency = 0}, 0.45)
			end
		end
		draw()
	end

	local function expand(seconds)
		stamp += 1
		local current = stamp
		expanded = true
		shape()
		task.delay(seconds, function()
			if current == stamp and expanded then
				expanded = false
				shape()
			end
		end)
	end

	local function open()
		if not (enabled and owner) then
			return
		end
		version += 1
		frame.Visible = true
		expand(6)
	end

	local function close()
		version += 1
		stamp += 1
		local current = version
		expanded = false
		tween(frame, {Size = UDim2.new(0, 36, 0, 36)}, 0.25)
		task.delay(0.26, function()
			if current == version then
				frame.Visible = false
			end
		end)
	end

	local dragInput, dragStart, startPos, moved = nil, nil, nil, false
	frame.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragInput, dragStart, startPos, moved = input, input.Position, frame.Position, false
		end
	end)
	bind(UserInputService.InputChanged, function(input)
		if dragInput and (input == dragInput or (dragInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)) then
			local delta = input.Position - dragStart
			if delta.Magnitude > 6 then
				moved = true
			end
			if moved then
				local scale = rootScale.Scale
				local screen = screenGui.AbsoluteSize / scale
				local x = math.clamp(startPos.X.Offset + delta.X / scale, -screen.X / 2 + 60, screen.X / 2 - 60)
				local y = math.clamp(startPos.Y.Offset + delta.Y / scale, 0, screen.Y - 50)
				frame.Position = UDim2.new(0.5, x, 0, y)
			end
		end
	end)
	bind(UserInputService.InputEnded, function(input)
		if not dragInput or not (input == dragInput or input.UserInputType == Enum.UserInputType.MouseButton1) then
			return
		end
		dragInput = nil
		if moved then
			Session.saved.islandPos = {frame.Position.X.Offset, frame.Position.Y.Offset}
			Session.save()
		elseif expanded then
			stamp += 1
			expanded = false
			shape()
		else
			expand(8)
		end
	end)

	task.spawn(function()
		while Session.alive do
			if owner and active then
				draw()
			end
			task.wait(1)
		end
	end)

	island.begin = function(name, heading, caption, suffix)
		amountCaption.Text = caption or "ESTIMATED EARNING"
		unit = suffix or " C$"
		owner = name
		active = true
		isMoney = name == "money"
		started = os.clock()
		caught, known = 0, true
		counter.Value = 0
		title.Text = heading
		detail.Text = "Starting..."
		open()
	end
	island.earning = function(name, total, fishCount, isKnown)
		if owner ~= name then
			return
		end
		caught, known = fishCount, isKnown
		tween(counter, {Value = total}, 0.6)
		draw()
	end
	island.title = function(name, heading)
		if owner == name then
			title.Text = heading
		end
	end
	island.status = function(name, message)
		if owner == name then
			detail.Text = message
		end
	end
	island.finish = function(name)
		if owner ~= name then
			return
		end
		active = false
		local current = version
		task.delay(2.5, function()
			if owner == name and current == version then
				owner = nil
				close()
			end
		end)
	end
	island.setEnabled = function(value)
		enabled = value
		if value then
			open()
		else
			close()
		end
	end
	Session.island = island
end)

;Session.run(7, function()
	local duration = 5
	local fishCount = 0
	local shownAt = nil
	local fishLibrary = nil

	local function make(class, props, parent)
		local obj = Instance.new(class)
		for k, v in pairs(props) do obj[k] = v end
		obj.Parent = parent
		return obj
	end
	local function round(obj, radius)
		make("UICorner", {CornerRadius = UDim.new(0, radius)}, obj)
	end

	local oldCard = playerGui:FindFirstChild("Zer0FishCard")
	if oldCard then
		oldCard:Destroy()
	end
	local fishGui = make("ScreenGui", {Name = "Zer0FishCard", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 10000, ZIndexBehavior = Enum.ZIndexBehavior.Sibling}, playerGui)
	local fishList = make("Frame", {Name = "FishCards", Position = UDim2.new(0, 12, 0.28, 0), Size = UDim2.new(0, 230, 0, 80), BackgroundTransparency = 1, ZIndex = 100}, fishGui)
	local fishScale = make("UIScale", {Scale = 1}, fishList)
	local function fitCard()
		local size = fishGui.AbsoluteSize
		if size.X > 0 and size.Y > 0 then
			fishScale.Scale = math.clamp(math.min(size.X / 800, size.Y / 450), 0.75, 1.3)
		end
	end
	fitCard()
	fishGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitCard)
	screenGui.Destroying:Connect(function()
		fishGui:Destroy()
	end)
	make("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, fishList)

	local function getRarity(name)
		if fishLibrary == nil then
			local ok, result = pcall(function()
				return require(ReplicatedStorage.shared.modules.library.fish)
			end)
			fishLibrary = (ok and type(result) == "table") and result or false
		end
		local entry = fishLibrary and fishLibrary[name]
		return entry and entry.Rarity or nil
	end

	local function showFish(info)
		if not NotifySettings.Fish or not fishList.Parent then
			return
		end
		fishCount += 1

		local rarity = getRarity(info.name)
		local mutation = info.mutation
		if mutation == nil or mutation == "" then
			mutation = "None"
		end
		local slot = make("Frame", {LayoutOrder = fishCount, Size = UDim2.new(1, 0, 0, 74), BackgroundTransparency = 1, ZIndex = 100}, fishList)
		local card = make("Frame", {Size = UDim2.new(1, 0, 1, 0), Position = UDim2.new(-1.3, 0, 0, 0), BackgroundColor3 = UI.Black, BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 101}, slot)
		round(card, 16)
		make("UIStroke", {Color = UI.White, Thickness = 2}, card)

		local function line(value, y, size, font, color)
			make("TextLabel", {Text = value, TextColor3 = color, Font = font, TextSize = size, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, BackgroundTransparency = 1, Position = UDim2.new(0, 16, 0, y), Size = UDim2.new(1, -28, 0, 16), ZIndex = 102}, card)
		end
		local traits = {}
		if info.shiny then table.insert(traits, "Shiny") end
		if info.sparkling then table.insert(traits, "Sparkling") end
		if mutation ~= "None" then table.insert(traits, tostring(mutation)) end

		line(tostring(rarity or "Unknown"), 9, 11, Enum.Font.GothamMedium, UI.White)
		line(tostring(info.name), 27, 15, Enum.Font.GothamBold, UI.White)
		line("Mutation: " .. (#traits > 0 and table.concat(traits, ", ") or "None"), 49, 11, Enum.Font.GothamMedium, UI.TextSoft)

		local cards = {}
		for _, child in ipairs(fishList:GetChildren()) do
			if child:IsA("Frame") then table.insert(cards, child) end
		end
		table.sort(cards, function(x, y) return x.LayoutOrder < y.LayoutOrder end)
		for i = 1, #cards - 1 do
			cards[i]:Destroy()
		end

		tween(card, {Position = UDim2.new(0, 0, 0, 0)}, 0.45, Enum.EasingStyle.Back)
		task.delay(duration, function()
			if not slot.Parent then return end
			tween(card, {Position = UDim2.new(-1.3, 0, 0, 0)}, 0.3).Completed:Connect(function()
				slot:Destroy()
			end)
		end)
	end

	local lastName, lastShown = nil, 0
	onFishHooked = function(info)
		if info.name == lastName and os.clock() - lastShown < 3 then
			return
		end
		lastName, lastShown = info.name, os.clock()
		showFish(info)
	end

	local explained = false
	local reelConn = bind(playerGui.ChildAdded, function(child)
		if child.Name ~= "reel" or explained then
			return
		end
		task.wait(1)
		if not NotifySettings.Fish or os.clock() - lastShown < 5 then
			return
		end
		explained = true
		if not reelControllerModule then
			notify("Fish card error 1: reel module blocked")
		elseif hookCalls == 0 then
			notify("Fish card error 2: reel hook not called")
		else
			notify("Fish card error 3: no fish data")
		end
	end)
	screenGui.Destroying:Connect(function()
		reelConn:Disconnect()
	end)

	local function setVisible(parent, name, visible)
		local obj = parent:FindFirstChild(name)
		if obj then
			obj.Visible = visible
		end
	end

	local function load(key, fallback)
		local value = Session.saved[key]
		if type(value) ~= type(fallback) then
			return fallback
		end
		return value
	end
	local function setting(key, value, apply)
		apply(value)
		return function(newValue)
			Session.saved[key] = newValue
			apply(newValue)
			Session.save()
		end
	end

	local notifySec = createCollapsibleSection(settingsPage, "Notifications", 1, true)
	local normal = load("normal", true)
	addToggle(notifySec, "Normal Notifications", normal, 1, setting("normal", normal, function(v)
		NotifySettings.Normal = v
	end))
	local fish = load("fish", true)
	addToggle(notifySec, "Fish Notifications", fish, 2, setting("fish", fish, function(v)
		NotifySettings.Fish = v
	end))
	local cardTime = load("cardTime", 5)
	addSlider(notifySec, "Fish Card Time (s)", 3, 10, cardTime, 1, 3, setting("cardTime", cardTime, function(v)
		duration = v
	end))

	local lookSec = createCollapsibleSection(settingsPage, "Interface", 2)
	local menuScale = load("scale", "100%")
	addDropdown(lookSec, "Menu Scale", {"80%", "90%", "100%", "110%", "120%"}, menuScale, 1, setting("scale", menuScale, function(v)
		userScale = (tonumber((v:gsub("%%", ""))) or 100) / 100
		fitToScreen()
	end))
	local particles = load("particles", true)
	addToggle(lookSec, "Background Particles", particles, 2, setting("particles", particles, function(v)
		setVisible(bodyFrame, "Particles", v)
	end))
	local stats = load("stats", true)
	addToggle(lookSec, "FPS and Ping", stats, 3, setting("stats", stats, function(v)
		setVisible(leftSidebar, "Stats", v)
	end))

	local showIsland = load("island", true)
	addToggle(lookSec, "Dynamic Island", showIsland, 4, setting("island", showIsland, function(v)
		Session.island.setEnabled(v)
	end))

	local menuSec = createCollapsibleSection(settingsPage, "Menu", 3)
	addButton(menuSec, "Reset Size and Position", 1, function()
		NORMAL_SIZE = UDim2.new(0, 440, 0, 290)
		NORMAL_POS = UDim2.new(0.5, -220, 0.5, -145)
		isMaximized = false
		tween(mainWindow, {Size = NORMAL_SIZE, Position = NORMAL_POS}, 0.25)
	end)

	screenGui.Destroying:Connect(function()
		onFishHooked = nil
		FishingState.ControlBarChangerEnabled = false
		FishingState.ProgressSpeedEnabled = false
		FishingState.FreezeFish = false
	end)
end)

;Session.run(8, function()
	local fileName = "Zer0Hub_position_" .. tostring(game.PlaceId) .. ".json"
	local HttpService = game:GetService("HttpService")
	local spots = {}
	local selected = ""

	pcall(function()
		if isfile and readfile and isfile(fileName) then
			local data = HttpService:JSONDecode(readfile(fileName))
			if type(data[1]) == "number" then
				spots["Position 1"] = data
			else
				spots = data
			end
		end
	end)

	local function getRoot()
		local character = localPlayer.Character
		return character and character:FindFirstChild("HumanoidRootPart")
	end

	local function names()
		local list = {}
		for name in pairs(spots) do
			table.insert(list, name)
		end
		table.sort(list)
		return list
	end

	local function store()
		return (pcall(function()
			writefile(fileName, HttpService:JSONEncode(spots))
		end))
	end

	Session.getSpot = function(wanted)
		for name, values in pairs(spots) do
			if string.lower(name) == string.lower(wanted) then
				return CFrame.new(table.unpack(values))
			end
		end
		return nil
	end

	local positionSec = createCollapsibleSection(teleportPage, "Saved Positions", 3, true)

	local nameBox = Instance.new("TextBox")
	nameBox.LayoutOrder = 1
	nameBox.Size = UDim2.new(1, 0, 0, 34)
	nameBox.BackgroundColor3 = UI.Raised
	nameBox.BorderSizePixel = 0
	nameBox.Text = ""
	nameBox.PlaceholderText = "Type a name for this spot"
	nameBox.PlaceholderColor3 = UI.TextDim
	nameBox.TextColor3 = UI.White
	nameBox.Font = Enum.Font.GothamMedium
	nameBox.TextSize = 12
	nameBox.ClearTextOnFocus = false
	nameBox.ZIndex = 8
	nameBox.Parent = positionSec.container
	Instance.new("UICorner", nameBox).CornerRadius = UDim.new(0, 8)

	local picker = nil

	addButton(positionSec, "Save Current Position", 2, function()
		local hrp = getRoot()
		if not hrp then
			notify("Character not ready")
			return
		end
		local name = (nameBox.Text:gsub("^%s+", ""):gsub("%s+$", ""))
		if name == "" then
			local number = 1
			while spots["Position " .. number] do
				number += 1
			end
			name = "Position " .. number
		end
		spots[name] = {hrp.CFrame:GetComponents()}
		selected = name
		picker.SetOptions(names(), selected)
		nameBox.Text = ""
		notify(store() and ("Saved \"" .. name .. "\"") or ("Saved \"" .. name .. "\" until you rejoin"))
	end)

	picker = addDropdown(positionSec, "Saved Spot", names(), "", 3, function(v)
		selected = v
	end)

	addButton(positionSec, "Teleport to Selected Spot", 4, function()
		local hrp = getRoot()
		if not spots[selected] then
			notify("Select a saved spot first")
			return
		end
		if not hrp then
			notify("Character not ready")
			return
		end
		hrp.Anchored = true
		hrp.CFrame = CFrame.new(table.unpack(spots[selected]))
		notify("Teleported to \"" .. selected .. "\"")
		task.delay(1.5, function()
			if hrp.Parent then
				hrp.Anchored = false
			end
		end)
	end)

	addButton(positionSec, "Delete Selected Spot", 5, function()
		if not spots[selected] then
			notify("Select a saved spot first")
			return
		end
		notify("Deleted \"" .. selected .. "\"")
		spots[selected] = nil
		selected = ""
		picker.SetOptions(names(), selected)
		store()
	end)
end)

;Session.run(9, function()
	local section = createCollapsibleSection(farmPage, "Heaven's Rod", 1, true)
	local HttpService = game:GetService("HttpService")
	local fileName = "Zer0Hub_heaven.json"
	local done = {}
	local run = 0
	local skip = false
	local skippedAny = false
	local STUCK_LIMIT = 30 * 60
	local totemBoughtRun = nil
	local pickaxeBoughtRun = nil
	local status = nil
	local setToggle = nil

	pcall(function()
		if isfile and readfile and isfile(fileName) then
			done = HttpService:JSONDecode(readfile(fileName))
		end
	end)

	local function mark(key)
		done[key] = true
		if skip then
			skip = false
			return
		end
		pcall(function()
			writefile(fileName, HttpService:JSONEncode(done))
		end)
	end

	local function say(message)
		if status then
			status.Text = message
		end
		Session.island.status("heaven", message)
	end

	local function findTool(...)
		for _, place in ipairs({localPlayer:FindFirstChildOfClass("Backpack"), localPlayer.Character}) do
			for _, tool in ipairs(place and place:GetChildren() or {}) do
				if tool:IsA("Tool") then
					local name = string.lower(tool.Name)
					local all = true
					for _, word in ipairs({...}) do
						if not string.find(name, word, 1, true) then
							all = false
							break
						end
					end
					if all then
						return tool
					end
				end
			end
		end
		return nil
	end

	local function equip(tool)
		local humanoid = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
		if humanoid and tool then
			pcall(function()
				humanoid:EquipTool(tool)
			end)
			task.wait(0.5)
		end
	end

	local function goTo(position)
		local hrp = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
		if not hrp then
			return false
		end
		hrp.Anchored = true
		hrp.CFrame = CFrame.new(position + Vector3.new(0, 3, 0))
		task.wait(2.5)
		if hrp.Parent then
			hrp.Anchored = false
		end
		return true
	end

	local function interact(position, radius)
		local best, bestDistance = nil, radius or 30
		for _, object in ipairs(workspace:GetDescendants()) do
			if object:IsA("ProximityPrompt") or object:IsA("ClickDetector") then
				local holder = object.Parent
				local at = nil
				if holder:IsA("BasePart") then
					at = holder.Position
				elseif holder:IsA("Attachment") then
					at = holder.WorldPosition
				elseif holder:IsA("Model") then
					at = holder:GetPivot().Position
				end
				if at and (at - position).Magnitude < bestDistance then
					best, bestDistance = object, (at - position).Magnitude
				end
			end
		end
		if not best then
			return false
		end
		local ok = pcall(function()
			if best:IsA("ProximityPrompt") then
				firePromptFast(best)
			else
				fireclickdetector(best)
			end
		end)
		task.wait(1)
		return ok
	end

	local function isShown(object)
		while object and object ~= playerGui do
			if object:IsA("GuiObject") and not object.Visible then
				return false
			end
			if object:IsA("ScreenGui") and not object.Enabled then
				return false
			end
			object = object.Parent
		end
		return true
	end

	local function labelOf(button)
		local text = button:IsA("TextButton") and button.ContentText or ""
		for _, child in ipairs(button:GetDescendants()) do
			if child:IsA("TextLabel") then
				text ..= " " .. child.ContentText
			end
		end
		return string.lower(text)
	end

	local function visibleButtons()
		local list = {}
		for _, object in ipairs(playerGui:GetDescendants()) do
			if object:IsA("GuiButton") and not object:IsDescendantOf(screenGui) and isShown(object) then
				list[object] = labelOf(object)
			end
		end
		return list
	end

	local function press(button)
		if firesignal then
			pcall(firesignal, button.MouseButton1Click)
		elseif getconnections then
			pcall(function()
				for _, connection in ipairs(getconnections(button.MouseButton1Click)) do
					connection:Fire()
				end
			end)
		elseif VirtualInputManager then
			pcall(function()
				local inset = game:GetService("GuiService"):GetGuiInset()
				local center = button.AbsolutePosition + button.AbsoluteSize / 2 + inset
				VirtualInputManager:SendMouseButtonEvent(center.X, center.Y, 0, true, game, 0)
				task.wait()
				VirtualInputManager:SendMouseButtonEvent(center.X, center.Y, 0, false, game, 0)
			end)
		end
	end

	local function talk(position, words)
		local before = visibleButtons()
		if not interact(position) then
			return
		end
		for _ = 1, 5 do
			task.wait(0.8)
			local choice, rank = nil, math.huge
			for button, text in pairs(visibleButtons()) do
				local blocked = string.find(text, "robux", 1, true) or string.find(text, "never", 1, true) or string.find(text, "cancel", 1, true) or string.find(text, "%f[%a]no%f[%A]")
				if before[button] ~= text and not blocked then
					for index, word in ipairs(words) do
						if index < rank and string.find(text, word) then
							choice, rank = button, index
						end
					end
				end
			end
			if not choice then
				return
			end
			press(choice)
		end
	end

	local function waitFor(token, message, check)
		skip = false
		say(message .. "...")
		notify(message)
		local deadline = os.clock() + STUCK_LIMIT
		while Session.alive and token == run and not skip do
			if os.clock() >= deadline then
				skip = true
				skippedAny = true
				notify("Stuck for 30 minutes. Skipping for now")
				break
			end
			local ok, found = pcall(check)
			if ok and found then
				return true
			end
			task.wait(3)
		end
		return skip and token == run
	end

	local buttons = {
		{"Moosewood", Vector3.new(400, 135, 265)},
		{"Ancient Isle", Vector3.new(5506, 147, -315)},
		{"Snowcap", Vector3.new(2930, 281, 2594)},
		{"Roslit Bay", Vector3.new(-1715, 149, 737)},
		{"Forsaken Shores", Vector3.new(-2566, 181, 1353)},
	}
	local hikerSpot = Vector3.new(19920, 1140, 5350)

	local function crystal(token, key, colour, position, hint, attempt)
		if done[key] or findTool(colour, "crystal") then
			mark(key)
			return true
		end
		say("Getting the " .. colour .. " crystal...")
		goTo(position)
		local function try()
			if findTool(colour, "crystal") then
				return true
			end
			local hrp = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
			if hrp and (hrp.Position - position).Magnitude > 40 then
				goTo(position)
			end
			attempt()
			return findTool(colour, "crystal") ~= nil
		end
		if try() or waitFor(token, hint, try) then
			mark(key)
			return true
		end
		return false
	end

	local function farm(token)
		local function active()
			return Session.alive and token == run
		end
		if findTool("heaven", "rod") then
			say("You already own the Heaven's Rod")
			return true
		end

		for _, button in ipairs(buttons) do
			if not active() then
				return false
			end
			local key = "button " .. button[1]
			if not done[key] then
				say("Pressing the " .. button[1] .. " button...")
				local pressed = false
				for _ = 1, 3 do
					goTo(button[2])
					if interact(button[2]) then
						pressed = true
						break
					end
				end
				if pressed or waitFor(token, "Retrying the " .. button[1] .. " button", function()
					goTo(button[2])
					return interact(button[2], 45)
				end) then
					mark(key)
				end
			end
		end

		if not active() or not crystal(token, "blue", "blue", Vector3.new(20125, 211, 5449), "Blue crystal: a Pickaxe is needed", function()
			local tool = findTool("pickaxe")
			if not tool and pickaxeBoughtRun ~= token then
				pickaxeBoughtRun = token
				notify("Buying a Pickaxe")
				pcall(function()
					ReplicatedStorage.events.purchase:FireServer("Pickaxe", "Item", nil, 1)
				end)
				task.wait(3)
				tool = findTool("pickaxe")
			end
			if tool then
				equip(tool)
				for _ = 1, 8 do
					tool:Activate()
					task.wait(0.6)
				end
			end
			interact(Vector3.new(20125, 211, 5449))
		end) then
			return false
		end

		if not active() or not crystal(token, "green", "green", Vector3.new(19873, 448, 5556), "Getting the Green crystal from the shadowy figure", function()
			talk(Vector3.new(19873, 448, 5556), {"crystal", "yes", "sure", "okay", "accept", "continue"})
		end) then
			return false
		end

		if not active() or not crystal(token, "yellow", "yellow", Vector3.new(19498, 335, 5553), "Yellow crystal: waiting for an avalanche", function()
			if not interact(Vector3.new(19498, 335, 5553)) then
				local totem = findTool("avalanche", "totem")
				if not totem and not done.totemUsed and totemBoughtRun ~= token then
					totemBoughtRun = token
					say("Buying an Avalanche Totem...")
					notify("Buying an Avalanche Totem")
					pcall(function()
						ReplicatedStorage.events.purchase:FireServer("Avalanche Totem", "Item", nil, 1)
					end)
					task.wait(3)
					totem = findTool("avalanche", "totem")
					if not totem then
						notify("Totem not received. Check your C$")
					end
				end
				if totem and not done.totemUsed then
					done.totemUsed = true
					equip(totem)
					totem:Activate()
					task.wait(8)
				end
			end
		end) then
			return false
		end
		done.totemUsed = nil

		if not active() or not crystal(token, "red", "red", hikerSpot, "Buying the Red crystal for 250,000 C$", function()
			talk(hikerSpot, {"250", "pay", "buy", "crystal", "yes", "sure"})
		end) then
			return false
		end

		if skippedAny then
			say("Going back to the skipped steps")
			return "again"
		end

		if not done.placed then
			say("Placing crystals at the altar...")
			goTo(hikerSpot)
			for _, colour in ipairs({"blue", "green", "yellow", "red"}) do
				if not active() then
					return false
				end
				equip(findTool(colour, "crystal"))
				interact(hikerSpot, 60)
			end
			task.wait(2)
			local left = findTool("energy", "crystal")
			if left and not waitFor(token, "Placing the remaining crystals", function()
				goTo(hikerSpot)
				for _, colour in ipairs({"blue", "green", "yellow", "red"}) do
					local tool = findTool(colour, "crystal")
					if tool then
						equip(tool)
						talk(hikerSpot, {"place", "insert", "yes"})
						interact(hikerSpot, 60)
					end
				end
				return findTool("energy", "crystal") == nil
			end) then
				return false
			end
			mark("placed")
		end

		if not active() then
			return false
		end
		say("Buying the Heaven's Rod...")
		notify("Buying the Heaven's Rod")
		goTo(Vector3.new(19986, 906, 5453))
		pcall(function()
			ReplicatedStorage.events.purchase:FireServer("Heaven's Rod", "Rod", nil, 1)
		end)
		task.wait(3)
		local rod = findTool("heaven", "rod")
		if rod then
			equip(rod)
			say("Heaven's Rod is yours")
			return true
		end
		say("Purchase not confirmed. Check your level, C$ and rods, or buy it at the vault")
		return false
	end

	Session.stopHeaven = function()
		run += 1
		say("Stopped")
		Session.island.finish("heaven")
		setToggle(false)
	end
	setToggle = addToggle(section, "Auto Heaven's Rod", false, 1, function(enabled)
		run += 1
		if not enabled then
			say("Stopped")
			Session.island.finish("heaven")
			return
		end
		local token = run
		if Session.stopMoney then
			Session.stopMoney()
		end
		if Session.stopAngler then
			Session.stopAngler()
		end
		Session.island.begin("heaven", "Heaven's Rod")
		task.spawn(function()
			local ok, result
			repeat
				skippedAny = false
				ok, result = pcall(farm, token)
				task.wait(1)
			until not ok or result ~= "again" or token ~= run or not Session.alive
			if not ok then
				warn(result)
				say("Stopped by an error. Check /console")
			end
			if token == run then
				Session.island.finish("heaven")
				setToggle(false)
				run += 1
			end
		end)
	end)

end)

;Session.run(10, function()
	local section = createCollapsibleSection(farmPage, "Other Farming", 2, true)
	local moneyRods = {"Halibut Harpoon", "Black Fairy", "Olympian Godbreaker", "Remembrance", "Oppressor"}
	local xpRods = {"Pinion's Aria", "Great Rod of Oscar", "Wisdom Rod", "Celestial Rod", "No-Life Rod"}
	local mode = "money"
	local startLevel = nil
	local xpToggle = nil

	local function readLevel()
		local ok, value = pcall(function()
			return tonumber((playerGui.hud.safezone.lvl.Text:gsub("[^%d]", "")))
		end)
		return ok and value or nil
	end
	local run = 0
	local before = nil
	local status = nil
	local setToggle = nil

	local function say(message)
		if status then
			status.Text = message
		end
		Session.island.status("money", message)
	end

	local tracker = nil

	local function inventory()
		local ok, data = pcall(function()
			local controller = require(ReplicatedStorage.client.legacyControllers.DataController)
			return controller.InventoryReplicator:Index({"Inventory"})
		end)
		return (ok and type(data) == "table") and data or nil
	end

	local warned = false

	local function gameValue(item)
		local previous = nil
		if setthreadidentity and getthreadidentity then
			previous = getthreadidentity()
			pcall(setthreadidentity, 2)
		end
		local ok, value = pcall(function()
			local fishing = require(ReplicatedStorage.shared.modules.fishing)
			return fishing:SellFish(localPlayer, item, true)
		end)
		if previous then
			pcall(setthreadidentity, previous)
		end
		if ok and tonumber(value) then
			return tonumber(value)
		end
		return nil, ok and "no price returned" or tostring(value)
	end

	local function amountOf(item)
		local sub = type(item) == "table" and item.sub
		return tonumber(sub and (sub.Stack or sub.Amount)) or 1
	end

	local function isFish(item)
		if type(item) ~= "table" or not item.name then
			return false
		end
		local ok, library = pcall(function()
			return require(ReplicatedStorage.shared.modules.library.fish)
		end)
		if ok and type(library) == "table" then
			return library[item.name] ~= nil
		end
		return true
	end

	local function readCoins()
		local ok, value = pcall(function()
			return tonumber((playerGui.hud.safezone.coins.Text:gsub("[^%d]", "")))
		end)
		return ok and value or nil
	end

	-- when run catches are sold, the real payout replaces the estimate
	local function settleSales(items)
		local now = os.clock()
		local coins = readCoins()
		if coins then
			if tracker.coins and coins > tracker.coins then
				tracker.income += coins - tracker.coins
				tracker.incomeAt = now
			end
			tracker.coins = coins
		end

		for key in pairs(tracker.before) do
			if not items[key] then
				tracker.before[key] = nil
				tracker.oldSoldAt = now
			end
		end

		local gone, estimate = {}, 0
		for key, entry in pairs(tracker.gained) do
			if not entry.sold then
				if items[key] then
					entry.goneAt = nil
				else
					entry.goneAt = entry.goneAt or now
					if now - entry.goneAt < 6 and entry.value then
						table.insert(gone, entry)
						estimate += entry.value
					end
				end
			end
		end

		if tracker.income > 0 and estimate > 0 and now - tracker.incomeAt >= 1.5 then
			local onlyRunFish = not tracker.oldSoldAt or now - tracker.oldSoldAt > 8
			local ratio = tracker.income / estimate
			if onlyRunFish and ratio >= 0.5 and ratio <= 3 then
				tracker.realised += tracker.income
				Session.saved.priceRatio = ratio
				Session.save()
			else
				tracker.realised += estimate * (tonumber(Session.saved.priceRatio) or 1)
			end
			for _, entry in ipairs(gone) do
				entry.sold = true
			end
			tracker.income = 0
		elseif tracker.income > 0 and now - tracker.incomeAt > 6 then
			tracker.income = 0
		end
	end

	local function startTracking()
		tracker = {before = {}, gained = {}, hooked = 0, ready = false, coins = readCoins(), income = 0, incomeAt = 0, realised = 0}
		Session.pending = nil
		local items = inventory()
		if items then
			tracker.ready = true
			for key, item in pairs(items) do
				tracker.before[key] = amountOf(item)
			end
		end
	end

	local function report()
		if not tracker then
			return
		end
		if mode == "xp" then
			local level = readLevel()
			local known = level ~= nil and startLevel ~= nil
			Session.island.earning("money", known and (level - startLevel) or 0, tracker.hooked, known)
			return
		end
		local items = tracker.ready and inventory()
		if items then
			for key, item in pairs(items) do
				local added = amountOf(item) - (tracker.before[key] or 0)
				local entry = tracker.gained[key]
				if added > 0 and (not entry or entry.added ~= added or not entry.value or os.clock() - entry.time >= 10) then
					local value, problem = gameValue(item)
					if value and amountOf(item) > 1 then
						value = value * added / amountOf(item)
					end
					tracker.gained[key] = {added = added, value = value or (entry and entry.value), fish = isFish(item), time = os.clock()}
					if not value and not warned and isFish(item) then
						warned = true
						notify("Price error: " .. string.sub(problem or "unknown", -60))
					end
				end
			end
		end
		if items then
			settleSales(items)
		end
		local ratio = tonumber(Session.saved.priceRatio) or 1
		local total, count, priced = tracker.realised, 0, 0
		for _, entry in pairs(tracker.gained) do
			if entry.fish then
				count += entry.added
			end
			if entry.value then
				priced += 1
				if not entry.sold then
					total += entry.value * ratio
				end
			end
		end
		local known = tracker.ready and (priced > 0 or (count == 0 and tracker.hooked == 0))
		Session.island.earning("money", total, math.max(count, tracker.hooked), known)
	end

	task.spawn(function()
		pcall(function()
			local controller = require(ReplicatedStorage.client.legacyControllers.DataController)
			controller.InventoryReplicator:Observe({"Inventory"}, function()
				if Session.alive and before then
					task.defer(report)
				end
			end)
		end)
	end)
	task.spawn(function()
		while Session.alive do
			if before then
				pcall(report)
			end
			task.wait(0.5)
		end
	end)

	bind(playerGui.ChildRemoved, function(child)
		if tracker and before and child.Name == "reel" and Session.pending then
			Session.pending = nil
			tracker.hooked += 1
		end
	end)

	local function ownedRods()
		local owned = {}
		pcall(function()
			for _, child in ipairs(playerGui.hud.safezone.equipment.rods.scroll.safezone:GetChildren()) do
				if child:FindFirstChild("stats") then
					table.insert(owned, child.Name)
				end
			end
		end)
		return owned
	end

	local function holding(name)
		local character = localPlayer.Character
		local tool = character and character:FindFirstChildOfClass("Tool")
		return tool ~= nil and tool.Name == name
	end

	local rejected = {}
	local failures = 0

	local function tryRod(name)
		if holding(name) then
			return true
		end
		local character = localPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not humanoid then
			return false
		end
		pcall(function()
			humanoid:UnequipTools()
			ReplicatedStorage.packages.Net["RF/Rod/Equip"]:InvokeServer(name)
		end)
		for _ = 1, 18 do
			task.wait(0.05)
			local backpack = localPlayer:FindFirstChildOfClass("Backpack")
			local tool = backpack and backpack:FindFirstChild(name)
			if tool and tool:IsA("Tool") then
				pcall(function()
					humanoid:EquipTool(tool)
				end)
				task.wait(0.05)
			end
			if holding(name) then
				task.wait(0.25)
				return holding(name)
			end
		end
		return false
	end

	local function pickRod()
		local owned = ownedRods()
		for _, wanted in ipairs(mode == "xp" and xpRods or moneyRods) do
			local target = nil
			for _, name in ipairs(owned) do
				if string.find(string.lower(name), string.lower(wanted), 1, true) then
					target = name
					break
				end
			end
			if #owned == 0 then
				target = wanted
			end
			if target and not rejected[target] then
				if tryRod(target) then
					failures = 0
					return target
				end
				rejected[target] = true
			end
		end
		equipRod()
		return nil
	end

	local function equipBest(name)
		if name then
			if not holding(name) then
				failures = tryRod(name) and 0 or failures + 1
				if failures >= 3 then
					failures = 0
					rejected[name] = true
					return false
				end
			end
		elseif not getEquippedRod() then
			equipRod()
		end
		return true
	end

	local function wearingMask()
		local character = localPlayer.Character
		if not character then
			return false
		end
		for _, child in ipairs(character:GetDescendants()) do
			if not child:IsA("Tool") and string.find(string.lower(child.Name), "gas ?mask") then
				return true
			end
		end
		return false
	end

	local function equipMask()
		if wearingMask() then
			return true
		end
		for _, place in ipairs({localPlayer:FindFirstChildOfClass("Backpack"), localPlayer.Character}) do
			for _, tool in ipairs(place and place:GetChildren() or {}) do
				if tool:IsA("Tool") and string.find(string.lower(tool.Name), "gas ?mask") then
					local humanoid = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
					if humanoid then
						pcall(function()
							humanoid:EquipTool(tool)
							task.wait(0.4)
							tool:Activate()
							task.wait(0.8)
						end)
						return true
					end
				end
			end
		end
		local pressed = false
		pcall(function()
			for _, object in ipairs(playerGui.hud.safezone.equipment:GetDescendants()) do
				if object:IsA("GuiObject") and string.find(string.lower(object.Name), "gas ?mask") then
					for _, button in ipairs(object:GetDescendants()) do
						if button:IsA("TextButton") and string.lower(button.Text) == "equip" then
							if firesignal then
								firesignal(button.MouseButton1Click)
								pressed = true
							elseif getconnections then
								for _, connection in ipairs(getconnections(button.MouseButton1Click)) do
									connection:Fire()
									pressed = true
								end
							end
							return
						end
					end
				end
			end
		end)
		return pressed
	end

	local function stop()
		run += 1
		if before then
			FishingState.AutoFishing = before.fishing
			FishingState.AutoCast = before.cast
			FishingState.AutoShake = before.shake
			FishingState.AutoReel = before.reel
			AutoState.AutoSell = before.sell
			before = nil
			say("Stopped")
			Session.island.finish("money")
		end
	end

	local function farm(token)
		local spot = Locations["Living Garden"]
		local place = "the Living Garden"
		if mode == "xp" then
			local high = (startLevel or 0) >= 250
			spot = Locations[high and "Everturn Forest" or "Sunstone Island"]
			place = high and "Everturn Forest" or "Sunstone Island"
			spot = Session.getSpot and Session.getSpot(place) or Locations[place]
		end
		local rod = nil
		local picked = false
		if mode == "money" and not equipMask() then
			notify("Gas Mask not equipped. Put it on yourself")
		end
		local since = os.clock()
		while Session.alive and token == run do
			local hrp = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
			if hrp then
				local quiet = os.clock() - math.max(since, Session.lastCatch or 0)
				if rod and picked and Session.lastCatch and quiet >= 5 * 60 and not rejected[rod] then
					rejected[rod] = true
					picked = false
					since = os.clock()
				end
				local stuck = os.clock() - math.max(since, Session.lastCatch or 0) >= 30 * 60
				if stuck then
					since = os.clock()
					notify("No fish for 30 minutes. Restarting the farm")
					local humanoid = localPlayer.Character:FindFirstChildOfClass("Humanoid")
					if humanoid then
						humanoid:UnequipTools()
					end
					picked = false
				end
				if stuck or (hrp.Position - spot.Position).Magnitude > 25 then
					FishingState.AutoFishing = false
					say("Going to " .. place .. "...")
					hrp.Anchored = true
					hrp.CFrame = spot
					task.wait(3)
					if hrp.Parent then
						hrp.Anchored = false
					end
				elseif token == run then
					if not playerGui:FindFirstChild("reel") then
						if not picked then
							picked = true
							rod = pickRod()
							notify(rod and ("Using " .. rod) or ("No " .. (mode == "xp" and "XP" or "money") .. " rod found. Using your rod"))
						end
						if equipBest(rod) == false then
							picked = false
						end
					end
					if token == run then
						FishingState.AutoFishing = true
					end
				end
			end
			task.wait(0.2)
		end
	end

	local function halt()
		stop()
		setToggle(false)
		xpToggle(false)
	end
	Session.stopMoney = function()
		if before then
			halt()
		end
	end

	local function start(selected, enabled)
		if not enabled then
			if mode == selected then
				stop()
			end
			return
		end
		if before and mode ~= selected then
			stop()
			if selected == "xp" then
				setToggle(false)
			else
				xpToggle(false)
			end
		end
		mode = selected
		if Session.stopHeaven then
			Session.stopHeaven()
		end
		if Session.stopAngler then
			Session.stopAngler()
		end
		before = before or {
			fishing = FishingState.AutoFishing,
			cast = FishingState.AutoCast,
			shake = FishingState.AutoShake,
			reel = FishingState.AutoReel,
			sell = AutoState.AutoSell,
		}
		FishingState.AutoCast = true
		FishingState.AutoShake = true
		FishingState.AutoReel = true
		AutoState.AutoSell = false
		run += 1
		startLevel = readLevel()
		table.clear(rejected)
		failures = 0
		startTracking()
		if mode == "xp" then
			Session.island.begin("money", "XP Farm", "LEVELS GAINED", "")
		else
			Session.island.begin("money", "Money Farm")
		end
		report()
		task.spawn(farm, run)
	end

	setToggle = addToggle(section, "Auto Money Farm", false, 1, function(enabled)
		start("money", enabled)
	end)
	xpToggle = addToggle(section, "Auto XP Farm", false, 2, function(enabled)
		start("xp", enabled)
	end)

end)

;Session.run(11, function()
	local rodList = {
		"Decayed Rod", "Plaguereaver", "Bloomspire", "Verdant Oath", "Toxinburst Rod", "Gardenkeeper Rod",
		"Sweet-Stinger", "Apollo's Sunshot", "Bellona's Waraxe", "Olympian Godbreaker", "Poseidon's Lance",
		"Zeus's Thundermaul",
	}
	pcall(function()
		for _, child in ipairs(ReplicatedStorage.shared.modules.RodSkins:GetChildren()) do
			if string.find(child.Name, "Rod") and not table.find(rodList, child.Name) then
				table.insert(rodList, child.Name)
			end
		end
	end)
	table.sort(rodList)
	local itemList = {
		"1000-Year-Old Wood", "Abyssal Tonic", "Advanced Diving Gear", "Advanced Glider", "Advanced Oxygen Tank",
		"All Season Potion", "Alpaca Plushie", "Amulet", "Ancient Thread", "Angler's Glove",
		"Astronomical Fretboard", "Atomic Nuke", "Aurora Totem", "Avalanche Totem", "Back Fins", "Bag Of Presents",
		"Ban Hammer", "Barbed Spearhead", "Basic Diving Gear", "Basic Oxygen Tank", "Bat Glider", "Beach Ball",
		"Beginner Oxygen Tank", "Blazed Handle", "Blizzard Totem", "Bloop Whistle", "Blue Frightful Skull",
		"Blue Moon Totem", "Boombox", "Bunch Of Balloons", "Bunker Key", "Cake", "Candle Of Compassion",
		"Candy Bucket", "Celestial Waders", "Cepo's Fragment", "Chocolate Milk", "Christmas Music Box",
		"Clearcast Totem", "Cliff Keystone", "Colossal Dragon Hunt Totem", "Conception Conch", "Consumable XP",
		"Coral Crab Cage", "Cosmetic Egg", "Crab Cage", "Crossbow Arrow", "Crossbow Base", "Crossbow Bow",
		"Cryogenic Crystal", "Cuddly Cat", "Cupid's Core", "Cupid's Handle", "Cupid's Promise", "Cupid's Wings",
		"Cursed Egg", "Cursed Nuke", "Cursed Storm Totem", "Dance Potion", "Dead Man's Tentacle",
		"Dead Man's Treasure", "Dead Man's Wood", "Developer Boots", "Dreamer's Amulet", "Drill",
		"Dripstone Collapse Totem", "Dusky Thread", "Eclipse Totem", "Eldran's Amulet Fragment", "Elf Hat",
		"Elite Glider", "Elite Token", "Essence of Starfrost", "Essence of Winter", "Eternal Fuel",
		"Ethereal Glass", "Everfrost Key", "Evil Sigil", "Faberge Egg", "Fillionaire", "Firework", "Fish Radar",
		"Flippers", "Fossil Keystone", "Frightful Mirror", "Frightful Pool Totem", "Frost Moon Totem",
		"Frostbreaker", "Gas Mask", "GPS", "Ghost Elixir", "Glider", "GlimmerSuit Boots", "Glimmerfin Suit Lvl 1",
		"Glimmerfin Suit Lvl 2", "Glimmerfin Suit Lvl 3", "Glitched Potion", "Glyph Rune", "Golden Crab Cage",
		"Golden Egg Trophy Bobber", "Gravity Coil", "Green Frightful Skull", "Halloween Roped",
		"Halloween Sparkler", "Handwritten Note", "Hang Glider", "Haunted Candle", "Heart Of Zeus",
		"Heartbreak Cake", "Holiday Ham", "Hot Chocolate", "Hourglass Hull", "Hourglass Lantern", "Hyperbike",
		"Ice Cream", "Ice Crystal", "Intermediate Oxygen Tank", "Jack's Treads", "Jingle Wings",
		"Kareth's Amulet Fragment", "Keepers Torch", "Kraken Egg", "Kraken Egg Premium", "Kraken Hunt Totem",
		"Lava Crystal", "Lightblox Jar", "Lightning Keystone", "Lobster Roll", "Love Nuke", "Lucid Reel",
		"Luck Potion", "Lunar Lander", "Lunar Thread", "Lure Speed Potion", "Maelira's Amulet Fragment",
		"Magic Conch", "Magic Mirror", "Magic Thread", "Magnifying Glass", "Megalodon Egg",
		"Megalodon Egg Premium", "Megalodon Hunt Totem", "Megalodon Mask", "Mermaid's Favor", "Metal Panels",
		"Meteor Shard", "Meteor Totem", "Moneybag", "Moonwalk Dance Potion", "Mossy Core", "Mr. Bones",
		"Murky Thread", "Mushroom Keystone", "Mutation Totem", "Mystic Mirror", "Mythical Essence",
		"New Years Firework", "New Years Firework Rocket", "Nuke", "Orange Frightful Skull", "Orca Egg",
		"Orca Egg Premium", "Penny's Love Letter", "Physpax Gun", "Pickaxe", "Pink Blossom", "Pizza", "Pogo Stick",
		"Poisonous Spearhead", "Portable Photobooth", "Poseidon Wrath Totem", "Purple Frightful Skull",
		"Race the Sunset", "Radio (Legacy)", "Rainbow Totem", "Red Blossom", "Red Frightful Skull",
		"Regeneration Coil", "Regular Token", "Reinforced Crab Cage", "Relic Crab Cage", "Requiem Core",
		"Requis Essence", "Ribbon", "Ro-torcycle", "Rokko's Fragment", "Sand Of Time", "Scoria Armor",
		"Scylla Hunt Totem", "Scylla Mask", "Sea 1 Conch", "Sea Traveler Note", "Semi-Speed Coil",
		"Shard of Embers", "Shard of Nebulas", "Shard of Roots", "Shard of Tides", "Shard of Time",
		"Shark Whistle", "Shiny Totem", "Shop Key", "Shrimp Slinger", "Side Fins", "Silver Egg Trophy Bobber",
		"Skin Crate", "Skipper Seal", "Skull Keystone", "Slateskin Potion", "Smokescreen Totem",
		"Snowflake Keystone", "Snowshoes", "Snowy Gravity Coil", "Someone's Present", "Sparkling Totem",
		"Spike Rune", "Sporey's Soup", "Starfall Totem", "Stocking", "Strong Steampunk Glove", "Submarine Top",
		"Sun Keystone", "Sundial Totem", "Sunstone Present", "Super Flippers", "Sweet Picnic Glider",
		"Sythra's Amulet Fragment", "Sythra's Wick", "TNT", "Tasty Turkey Leg", "Teddy Bear", "Tempest Totem",
		"Temple Eye", "Thalass Essence", "The Accessory With Every P", "The Cut Gem", "The Rough Geode",
		"Tide Essence", "Tidebreaker", "Tidemourner Head", "Tilli's Fragment", "Timeless Threading", "Toxic Core",
		"Toxic Rune", "Translator", "Traveler's Whistle", "Treasure Map", "Turtle Keystone", "Twilight Pegs",
		"Ugly Sweater", "Varn's Amulet Fragment", "Velocity Coil", "Vimble's Fragment", "Vine Line", "Vine Rune",
		"Voided Glove", "Volcano Keystone", "Water Bubble", "Water Rune", "Weather Matrix", "Whale Egg",
		"Whale Egg Premium", "Whirlpool Flush", "White Blossom", "Windows", "Windset Totem", "Winter Boots",
		"Winter Cloak", "Winter Gloves", "Wisp", "Witches Brew", "Witches Ingredient", "Wixie's Fragment",
		"Wrapping Paper", "Zeus Storm Totem", "Toxinburst Handle", "Toxinburst Line", "Toxinburst Shaft",
		"Bellona Sword", "Bloodied Aegis Shard", "Cracked Aegis Shard", "Legionnaire's Aegis Shard",
		"Shattered Aegis Shard", "Sunken Aegis Shard", "Royal Helmet",
	}
	local totemList = {
		"Aurora Totem", "Avalanche Totem", "Blizzard Totem", "Bloom Totem", "Blue Moon Totem", "Clearcast Totem",
		"Colossal Dragon Hunt Totem", "Cursed Storm Totem", "Dripstone Collapse Totem", "Eclipse Totem",
		"Frightful Pool Totem", "Frost Moon Totem", "Kraken Hunt Totem", "Megalodon Hunt Totem", "Meteor Totem",
		"Mutation Totem", "Poseidon Wrath Totem", "Rainbow Totem", "Scylla Hunt Totem", "Shiny Totem",
		"Smokescreen Totem", "Sparkling Totem", "Starfall Totem", "Sundial Totem", "Tempest Totem",
		"Windset Totem", "Zeus Storm Totem",
	}
	local baitList = {
		"Common Crate", "Tropical Bait Crate", "Carbon Crate", "Bait Crate", "Quality Bait Crate",
		"Coral Geode", "Volcanic Geode", "Obsidian-Bone", "Golden Shrimp Bait", "Whale Bait",
		"Festival Bait Crate",
	}
	local realBait = {["Obsidian-Bone"] = true, ["Golden Shrimp Bait"] = true, ["Whale Bait"] = true}

	local function textRow(section, placeholder, order, callback)
		local box = Instance.new("TextBox")
		box.LayoutOrder = order
		box.Size = UDim2.new(1, 0, 0, 34)
		box.BackgroundColor3 = UI.Raised
		box.BorderSizePixel = 0
		box.Text = ""
		box.PlaceholderText = placeholder
		box.PlaceholderColor3 = UI.TextDim
		box.TextColor3 = UI.White
		box.Font = Enum.Font.GothamMedium
		box.TextSize = 12
		box.ClearTextOnFocus = false
		box.ZIndex = 8
		box.Parent = section.container
		Instance.new("UICorner", box).CornerRadius = UDim.new(0, 8)
		box:GetPropertyChangedSignal("Text"):Connect(function()
			callback(box.Text)
		end)
		return box
	end

	local function amountOf(text)
		return math.clamp(math.floor(tonumber(text) or 1), 1, 100000)
	end

	local function buy(name, category, amount, chunk)
		if name == "" then
			notify("Select something first")
			return
		end
		task.spawn(function()
			local ok = pcall(function()
				local left = amount
				while left > 0 and Session.alive do
					local now = math.min(left, chunk)
					ReplicatedStorage.events.purchase:FireServer(name, category, nil, now)
					left -= now
					task.wait(0.1)
				end
			end)
			notify(ok and ("Purchase sent: " .. amount .. "x " .. name) or "Purchase failed")
		end)
	end

	local rodSec = createCollapsibleSection(shopPage, "Rod Shop", 1, true)
	local rod = ""
	addDropdown(rodSec, "Select Rod", rodList, "", 1, function(v)
		rod = v
	end)
	addButton(rodSec, "Buy Selected Rod", 2, function()
		buy(rod, "Rod", 1, 1)
	end)

	local baitSec = createCollapsibleSection(shopPage, "Bait Shop", 2)
	local bait, baitAmount = "", 1
	addDropdown(baitSec, "Select Bait", baitList, "", 1, function(v)
		bait = v
	end)
	textRow(baitSec, "Amount (default 1)", 2, function(text)
		baitAmount = amountOf(text)
	end)
	addButton(baitSec, "Buy Selected Bait", 3, function()
		buy(bait, realBait[bait] and "Bait" or "Fish", baitAmount, 1000)
	end)

	local itemSec = createCollapsibleSection(shopPage, "Item Shop", 3)
	local item, custom, itemAmount = "", "", 1
	addDropdown(itemSec, "Select Item", itemList, "", 1, function(v)
		item = v
	end)
	textRow(itemSec, "Custom item name (optional)", 2, function(text)
		custom = text
	end)
	textRow(itemSec, "Amount (default 1)", 3, function(text)
		itemAmount = amountOf(text)
	end)
	addButton(itemSec, "Buy Selected Item", 4, function()
		buy(custom ~= "" and custom or item, "Item", itemAmount, 50)
	end)

	local totemSec = createCollapsibleSection(shopPage, "Totem Shop", 4)
	local totem, totemAmount = "", 1
	addDropdown(totemSec, "Select Totem", totemList, "", 1, function(v)
		totem = v
	end)
	textRow(totemSec, "Amount (default 1)", 2, function(text)
		totemAmount = amountOf(text)
	end)
	addButton(totemSec, "Buy Selected Totem", 3, function()
		buy(totem, "Item", totemAmount, 50)
	end)

	local boosts = {
		["Luck Boost"] = {dialog = 9, key = "LuckMerlin"},
		["XP Boost"] = {dialog = 7, key = "XpMultiplyMerlin"},
		["Lure Boost"] = {dialog = 10, key = "LureMerlin"},
		["Twisted Relic"] = {dialog = 11},
	}
	local chosen = {}
	local busy = false
	local autoBuy = false
	local stack = false
	local loopId = 0

	local function boostHours(key)
		local hours = 0
		pcall(function()
			for _, child in ipairs(playerGui.hud.safezone.statuses:GetChildren()) do
				if string.find(child.Name, key, 1, true) then
					local h, m, sec = string.match(child.timer.Text, "(%d+):(%d+):(%d+)")
					if h then
						hours = tonumber(h) + tonumber(m) / 60 + tonumber(sec) / 3600
					end
				end
			end
		end)
		return hours
	end

	local function visitMerlin(action)
		if busy then
			return
		end
		local character = localPlayer.Character
		local hrp = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not hrp or not humanoid then
			notify("Character not ready")
			return
		end
		busy = true
		local fishing = FishingState.AutoFishing
		FishingState.AutoFishing = false
		local back = hrp.CFrame
		local stage = "teleport"
		local ok, problem = pcall(function()
			local spot = CFrame.new(-954.5, 222.19, -986.11)
			humanoid:UnequipTools()
			task.wait(0.5)
			pcall(function()
				localPlayer:RequestStreamAroundAsync(spot.Position, 5)
			end)
			hrp.Anchored = true
			hrp.CFrame = spot
			task.wait(1.5)

			stage = "finding Merlin"
			local merlin = nil
			for _ = 1, 40 do
				local world = workspace:FindFirstChild("world")
				local npcs = world and world:FindFirstChild("npcs")
				merlin = (npcs and npcs:FindFirstChild("Merlin")) or workspace:FindFirstChild("Merlin", true)
				if merlin then
					break
				end
				task.wait(0.25)
			end
			assert(merlin, "Merlin did not load")

			stage = "talking to Merlin"
			local prompt = merlin:FindFirstChildWhichIsA("ProximityPrompt", true)
			assert(prompt, "no prompt on Merlin")
			local part = prompt.Parent
			if part:IsA("BasePart") then
				hrp.CFrame = part.CFrame * CFrame.new(0, 0, -4)
				task.wait(0.4)
			end
			hrp.Anchored = false
			task.wait(0.2)
			if fireproximityprompt then
				prompt.HoldDuration = 0
				fireproximityprompt(prompt)
			else
				firePromptFast(prompt)
			end
			task.wait(0.8)

			stage = "buying"
			action(ReplicatedStorage.packages.Net["RF/DialogInteract"])
		end)
		if hrp.Parent then
			hrp.Anchored = true
			hrp.CFrame = back
			task.wait(1)
			hrp.Anchored = false
		end
		equipRod()
		if Session.alive then
			FishingState.AutoFishing = fishing
		end
		busy = false
		if not ok then
			warn("Merlin failed while " .. stage .. ": " .. tostring(problem))
			notify("Merlin failed: " .. stage)
		end
	end

	local function buyBoosts()
		if next(chosen) == nil then
			notify("Select Merlin items first")
			return
		end
		visitMerlin(function(remote)
			for name in pairs(chosen) do
				local boost = boosts[name]
				local times = 1
				if stack and boost.key then
					times = math.max(0, math.ceil((8 - boostHours(boost.key)) / 0.5))
				end
				for _ = 1, times do
					remote:InvokeServer(boost.dialog, 1)
					task.wait(0.2)
				end
			end
			notify("Merlin purchase sent")
		end)
	end

	local function needsBoost()
		for name in pairs(chosen) do
			local key = boosts[name].key
			if key and boostHours(key) <= (stack and 7.5 or 0) then
				return true
			end
		end
		return false
	end

	local merlinSec = createCollapsibleSection(shopPage, "Merlin", 5)
	local packs = {["1x"] = 1, ["2x"] = 2, ["5x"] = 3, ["10x"] = 4, ["25x"] = 5, ["50x"] = 6}
	local pack, relicAmount = 1, 1
	addDropdown(merlinSec, "Purchase Option", {"1x", "2x", "5x", "10x", "25x", "50x"}, "1x", 1, function(v)
		pack = packs[v] or 1
	end)
	textRow(merlinSec, "Relic purchase amount (default 1)", 2, function(text)
		relicAmount = math.min(amountOf(text), 200)
	end)
	addButton(merlinSec, "Buy Relic", 3, function()
		task.spawn(visitMerlin, function(remote)
			for _ = 1, relicAmount do
				if not Session.alive then
					break
				end
				remote:InvokeServer(3, pack)
				task.wait(0.15)
			end
			notify("Relic purchase sent")
		end)
	end)
	addDropdown(merlinSec, "Merlin Items", {"Luck Boost", "XP Boost", "Lure Boost", "Twisted Relic"}, {}, 4, function(v)
		chosen = table.clone(v)
	end)
	addToggle(merlinSec, "Auto Purchase Merlin", false, 5, function(v)
		autoBuy = v
		loopId += 1
		if not v then
			return
		end
		local mine = loopId
		task.spawn(function()
			buyBoosts()
			while Session.alive and autoBuy and mine == loopId do
				task.wait(10)
				if autoBuy and mine == loopId and needsBoost() then
					buyBoosts()
					task.wait(20)
				end
			end
		end)
	end)
	addToggle(merlinSec, "Stack Boost (up to 8h)", false, 6, function(v)
		stack = v
	end)

	local function windowButton(section, label, frameName, order)
		addButton(section, label, order, function()
			local ok = pcall(function()
				local frame = playerGui.hud.safezone[frameName]
				frame.Visible = not frame.Visible
			end)
			if not ok then
				notify("That shop window was not found")
			end
		end)
	end
	local windowSec = createCollapsibleSection(shopPage, "Shop Windows", 6)
	windowButton(windowSec, "Open / Close Boat Shop", "shipwright", 1)
	windowButton(windowSec, "Open / Close Black Market", "BlackMarket", 2)
	windowButton(windowSec, "Open / Close Daily Shop", "DailyShop", 3)
end)

;Session.run(12, function()
	local places = {
		["Moosewood Village"] = {
			npc = "Moosewood Angler",
			talk = CFrame.new(480.9, 150.53, 297.84) * CFrame.Angles(math.rad(-180), math.rad(6.76), math.rad(180)),
			fish = CFrame.new(552.99, 152.77, 312.96) * CFrame.Angles(math.rad(-3.53), math.rad(67.66), math.rad(4.47)),
		},
		["Roslit Hamlet"] = {
			npc = "Roslit Angler",
			talk = CFrame.new(-1508.89, 138.34, 690.73) * CFrame.Angles(math.rad(0), math.rad(52.16), math.rad(0)),
			fish = CFrame.new(-1513.76, 139.45, 789.97) * CFrame.Angles(math.rad(180), math.rad(-14.57), math.rad(180)),
		},
		["Sunstone Island"] = {
			npc = "Sunstone Angler",
			talk = CFrame.new(-888.62, 133.81, -1113.74) * CFrame.Angles(math.rad(0), math.rad(-1.68), math.rad(0)),
			fish = CFrame.new(-839.29, 133.17, -1180.25) * CFrame.Angles(math.rad(0), math.rad(-57.53), math.rad(0)),
		},
		["Terrapin Island"] = {
			npc = "Terrapin Angler",
			talk = CFrame.new(-152.03, 144.14, 1954.19) * CFrame.Angles(math.rad(0), math.rad(9.48), math.rad(0)),
			fish = CFrame.new(-201.69, 131.45, 1886.81) * CFrame.Angles(math.rad(0), math.rad(-3.26), math.rad(0)),
		},
		["The Depths"] = {
			npc = "The Depths Angler",
			talk = CFrame.new(978.78, -702.87, 1233.94) * CFrame.Angles(math.rad(-0.0), math.rad(-59.84), math.rad(-0.0)),
			fish = CFrame.new(869.58, -737.92, 1243.95) * CFrame.Angles(math.rad(180), math.rad(86.16), math.rad(-180)),
		},
		["Ancient Isle"] = {
			npc = "Ancient Isle Angler",
			talk = CFrame.new(5734.25, 176.99, -48.81) * CFrame.Angles(math.rad(0), math.rad(-45.14), math.rad(0)),
			fish = CFrame.new(6004.94, 240.49, 553.8) * CFrame.Angles(math.rad(-180), math.rad(50.52), math.rad(180)),
		},
		["Forsaken Shores"] = {
			npc = "Forsaken Shores Angler",
			talk = CFrame.new(-2699.14, 164.75, 1797.4) * CFrame.Angles(math.rad(-180), math.rad(84.19), math.rad(180)),
			fish = CFrame.new(-2697.19, 139.65, 1852.08) * CFrame.Angles(math.rad(0), math.rad(-87.56), math.rad(0)),
		},
		["Crimson Cavern"] = {
			npc = "Crimson Cavern Angler",
			talk = CFrame.new(-1068.99, -360.98, -4813.3) * CFrame.Angles(math.rad(0), math.rad(77.28), math.rad(0)),
			fish = CFrame.new(-1109.38, -364.76, -4836.36) * CFrame.Angles(math.rad(0), math.rad(-58.35), math.rad(0)),
		},
		["Luminescent Cavern"] = {
			npc = "Luminescent Cavern Angler",
			talk = CFrame.new(-1042.94, -336.85, -4081.59) * CFrame.Angles(math.rad(180), math.rad(40.76), math.rad(180)),
			fish = CFrame.new(-1028.78, -337.57, -4096.74) * CFrame.Angles(math.rad(0), math.rad(-66.91), math.rad(0)),
		},
		["Scoria Reach"] = {
			npc = "ScoriaReachAngler",
			talk = CFrame.new(-5137.95, 153.8, -1331.79) * CFrame.Angles(math.rad(-180), math.rad(-49.17), math.rad(-180)),
			fish = CFrame.new(-5431.78, 185.61, -1582.82) * CFrame.Angles(math.rad(0), math.rad(79.88), math.rad(0)),
		},
	}
	local order = {"Moosewood Village", "Roslit Hamlet", "Sunstone Island", "Terrapin Island", "The Depths", "Ancient Isle", "Forsaken Shores", "Crimson Cavern", "Luminescent Cavern", "Scoria Reach"}
	local keywords = {
		Moosewood = "Moosewood Village", Roslit = "Roslit Hamlet", Sunstone = "Sunstone Island",
		Terrapin = "Terrapin Island", ["The Depths"] = "The Depths", ["Ancient Isle"] = "Ancient Isle",
		["Forsaken Shores"] = "Forsaken Shores", ["Crimson Cavern"] = "Crimson Cavern",
		["Luminescent Cavern"] = "Luminescent Cavern", ["Scoria Reach"] = "Scoria Reach",
	}
	local selected = "Moosewood Village"
	local run, completed = 0, 0
	local before = nil
	local setToggle = nil

	local function say(message)
		Session.island.status("angler", message)
	end

	local function trackerText()
		local heading, line = "", ""
		pcall(function()
			local main = playerGui.hud.deviceinset.quests.template.main
			heading = main.subtitle.Text or ""
			line = (string.gsub(main.Line1.Text or "", "<[^>]->", ""))
		end)
		return heading, line
	end

	local function readQuest()
		local heading, line = trackerText()
		if heading == "" or line == "" then
			return nil
		end
		for word, area in pairs(keywords) do
			if string.find(heading, word, 1, true) then
				return {heading = heading, line = line, area = area}
			end
		end
		return nil
	end

	local function character()
		local model = localPlayer.Character
		return model, model and model:FindFirstChildOfClass("Humanoid"), model and model:FindFirstChild("HumanoidRootPart")
	end

	local function questFish(quest)
		local wanted = string.lower(quest.line)
		local partial = nil
		for _, place in ipairs({localPlayer:FindFirstChildOfClass("Backpack"), localPlayer.Character}) do
			for _, tool in ipairs(place and place:GetChildren() or {}) do
				if tool:IsA("Tool") then
					local name = string.lower(tool.Name)
					if name == wanted then
						return tool
					end
					if not string.find(name, "rod$") and string.find(wanted, name, 1, true) and (not partial or #tool.Name > #partial.Name) then
						partial = tool
					end
				end
			end
		end
		return partial
	end

	local function goTo(target)
		local _, _, hrp = character()
		if not hrp then
			return false
		end
		hrp.CFrame = target
		task.wait(0.7)
		return true
	end

	local function unequip()
		local _, humanoid = character()
		if humanoid then
			humanoid:UnequipTools()
		end
	end

	local function findPrompt(name)
		for _ = 1, 30 do
			local world = workspace:FindFirstChild("world")
			local npcs = world and world:FindFirstChild("npcs")
			local npc = (npcs and npcs:FindFirstChild(name)) or workspace:FindFirstChild(name)
			local prompt = npc and npc:FindFirstChildWhichIsA("ProximityPrompt", true)
			if prompt then
				return prompt
			end
			task.wait(0.2)
		end
		return nil
	end

	local function holdPrompt(prompt)
		prompt.HoldDuration = 0
		prompt:InputHoldBegin()
		task.wait(0.1)
		prompt:InputHoldEnd()
	end

	local function clickOption()
		local option = nil
		for _ = 1, 20 do
			local options = playerGui:FindFirstChild("options")
			local safezone = options and options:FindFirstChild("safezone")
			option = safezone and safezone:FindFirstChild("1option")
			if option then
				break
			end
			task.wait(0.1)
		end
		if not option then
			return false
		end
		local button = option:FindFirstChildWhichIsA("TextButton", true) or option:FindFirstChildWhichIsA("ImageButton", true) or option
		if firesignal then
			pcall(function()
				firesignal(button.MouseButton1Click)
			end)
			pcall(function()
				firesignal(button.Activated)
			end)
		else
			pcall(function()
				local guiService = game:GetService("GuiService")
				guiService.SelectedObject = button
				task.wait(0.1)
				VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Return, false, game)
				task.wait(0.05)
				VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Return, false, game)
				task.wait(0.1)
				guiService.SelectedObject = nil
			end)
		end
		task.wait(0.3)
		return true
	end

	local function visit(place)
		unequip()
		task.wait(0.3)
		say("Going to " .. place.npc .. "...")
		goTo(place.talk)
		local prompt = findPrompt(place.npc)
		if not prompt then
			say(place.npc .. " not found. Retrying")
			task.wait(2)
			return nil
		end
		return prompt
	end

	local target = nil
	local caughtTarget = false
	local castThread = nil

	local function heldRod()
		local model = localPlayer.Character
		for _, child in ipairs(model and model:GetChildren() or {}) do
			if child:IsA("Tool") and child:FindFirstChild("events") and child.events:FindFirstChild("castAsync") then
				return child
			end
		end
		return nil
	end

	local function stopCasting()
		if castThread then
			pcall(task.cancel, castThread)
			castThread = nil
		end
	end

	local function cancelFishing()
		FishingState.AutoFishing = false
		stopCasting()
		local rod = heldRod()
		pcall(function()
			local reel = playerGui:FindFirstChild("reel")
			if reel then
				reel:Destroy()
			end
			local hud = playerGui:FindFirstChild("hud")
			if hud then
				hud.Enabled = true
			end
		end)
		if rod and rod.events:FindFirstChild("reset") then
			pcall(function()
				rod.events.reset:FireServer()
			end)
		end
		unequip()
	end


	local function fishIn(line)
		local ok, library = pcall(function()
			return require(ReplicatedStorage.shared.modules.library.fish)
		end)
		if not ok or type(library) ~= "table" then
			return line
		end
		local lower, best = string.lower(line), nil
		for name in pairs(library) do
			if type(name) == "string" and string.find(lower, string.lower(name), 1, true) and (not best or #name > #best) then
				best = name
			end
		end
		return best
	end

	-- also matches mutated copies such as "Shiny Red Snapper"
	local function sameFish(text, wanted)
		local original = text
		text, wanted = string.lower(text), string.lower(wanted)
		if text == wanted then
			return true
		end
		local ok, otherFish = pcall(function()
			return require(ReplicatedStorage.shared.modules.library.fish)[original] ~= nil
		end)
		return not (ok and otherFish) and string.sub(text, -(#wanted + 1)) == " " .. wanted
	end

	local function inventoryCount(name)
		local total = 0
		pcall(function()
			local controller = require(ReplicatedStorage.client.legacyControllers.DataController)
			for _, item in pairs(controller.InventoryReplicator:Index({"Inventory"})) do
				if type(item) == "table" then
					local itemName = item.name or item.id
					if type(itemName) == "string" and sameFish(itemName, name) then
						total += tonumber(item.sub and item.sub.Stack) or 1
					end
				end
			end
		end)
		if total == 0 then
			pcall(function()
				for _, entry in ipairs(ReplicatedStorage.playerstats[localPlayer.Name].Inventory:GetChildren()) do
					local stored = entry:IsA("StringValue") and entry.Value or entry.Name
					if sameFish(stored, name) then
						total += 1
					end
				end
			end)
		end
		return total
	end

	local function progressDone(line)
		local have, need = string.match(line, "(%d+)%s*/%s*(%d+)")
		return have ~= nil and tonumber(need) > 0 and tonumber(have) >= tonumber(need)
	end

	local function waitText()
		local found = nil
		pcall(function()
			for _, object in ipairs(playerGui.options:GetDescendants()) do
				if object:IsA("TextLabel") or object:IsA("TextButton") then
					local text = string.lower(object.Text)
					local minutes, seconds = string.match(text, "(%d+):(%d%d)")
					local spoken = string.match(text, "(%d+)%s*min")
					if minutes then
						found = tonumber(minutes) * 60 + tonumber(seconds)
					elseif spoken then
						found = tonumber(spoken) * 60
					end
				end
			end
		end)
		return found
	end

	bind(playerGui.ChildRemoved, function(child)
		local pending = Session.pending
		if before and target and child.Name == "reel" and pending and pending.fish then
			if string.lower(pending.fish.name) == string.lower(target) then
				caughtTarget = true
			end
		end
	end)

	local need = {shiny = false, sparkling = false, mutation = nil}

	-- what the quest line asks for besides the fish itself
	local function readNeed(line)
		local lower = " " .. string.lower(line) .. " "
		need.shiny = string.find(lower, " shiny ", 1, true) ~= nil
		need.sparkling = string.find(lower, " sparkling ", 1, true) ~= nil
		need.mutation = nil
		pcall(function()
			for name in pairs(require(ReplicatedStorage.shared.modules.library.mutations)) do
				if type(name) == "string" and string.find(lower, " " .. string.lower(name) .. " ", 1, true) then
					need.mutation = name
				end
			end
		end)
	end

	-- inventory copies that fit the quest, plainest first so rare ones are kept
	local function ownedCopies(name)
		local copies = {}
		pcall(function()
			local controller = require(ReplicatedStorage.client.legacyControllers.DataController)
			for key, item in pairs(controller.InventoryReplicator:Index({"Inventory"})) do
				local itemName = type(item) == "table" and (item.name or item.id)
				if type(itemName) == "string" and sameFish(itemName, name) then
					local sub = item.sub or {}
					local fits = not sub.Favourited and not sub.Favorited
						and (not need.shiny or sub.Shiny) and (not need.sparkling or sub.Sparkling)
						and (not need.mutation or sub.Mutation == need.mutation)
					if fits then
						local rank = (sub.Mutation and 4 or 0) + (sub.Shiny and 2 or 0) + (sub.Sparkling and 1 or 0)
						table.insert(copies, {key = tostring(key), rank = rank, weight = tonumber(sub.Weight) or 0})
					end
				end
			end
		end)
		table.sort(copies, function(x, y)
			if x.rank == y.rank then
				return x.weight < y.weight
			end
			return x.rank < y.rank
		end)
		return copies
	end

	local function linkName(tool)
		local link = tool:FindFirstChild("link")
		if link and link:IsA("ObjectValue") and link.Value then
			return link.Value.Name
		elseif link and link:IsA("StringValue") then
			return link.Value
		end
		return nil
	end

	local function fishTool(name)
		local tools = {}
		for _, place in ipairs({localPlayer.Character, localPlayer:FindFirstChildOfClass("Backpack")}) do
			for _, tool in ipairs(place and place:GetChildren() or {}) do
				if tool:IsA("Tool") and not string.find(string.lower(tool.Name), "rod$") then
					table.insert(tools, tool)
				end
			end
		end
		for _, copy in ipairs(ownedCopies(name)) do
			for _, tool in ipairs(tools) do
				if linkName(tool) == copy.key then
					return tool
				end
			end
		end
		local best, bestRank = nil, math.huge
		for _, tool in ipairs(tools) do
			local linked = linkName(tool)
			if sameFish(tool.Name, name) or (linked and sameFish(linked, name)) then
				local lower = string.lower(tool.Name)
				local fits = (not need.shiny or string.find(lower, "shiny", 1, true))
					and (not need.sparkling or string.find(lower, "sparkling", 1, true))
					and (not need.mutation or string.find(lower, string.lower(need.mutation), 1, true))
				local rank = #lower
				if (fits or lower == string.lower(name)) and rank < bestRank then
					best, bestRank = tool, rank
				end
			end
		end
		if best then
			return best
		end
		local wanted = string.lower(name)
		local ok, library = pcall(function()
			return require(ReplicatedStorage.shared.modules.library.fish)
		end)
		for _, tool in ipairs(tools) do
			if string.find(string.lower(tool.Name), wanted, 1, true) and not (ok and library[tool.Name]) then
				return tool
			end
		end
		return nil
	end

	-- try any equip call the game has for bag items
	local function remoteEquip(name)
		local copy = ownedCopies(name)[1]
		if not copy then
			return nil
		end
		pcall(function()
			for _, remote in ipairs(ReplicatedStorage.packages.Net:GetChildren()) do
				local lower = string.lower(remote.Name)
				local aboutItems = string.find(lower, "backpack", 1, true) or string.find(lower, "inventory", 1, true)
					or string.find(lower, "item", 1, true) or string.find(lower, "hotbar", 1, true) or string.find(lower, "fish", 1, true)
				if aboutItems and string.find(lower, "equip", 1, true) and not string.find(lower, "unequip", 1, true)
					and not string.find(lower, "rod", 1, true) and not fishTool(name) then
					task.spawn(pcall, function()
						if remote:IsA("RemoteFunction") then
							remote:InvokeServer(copy.key)
						elseif remote:IsA("RemoteEvent") then
							remote:FireServer(copy.key)
						end
					end)
					task.wait(1)
				end
			end
		end)
		return fishTool(name)
	end

	local reported = false
	local function report(name)
		if reported then
			return
		end
		reported = true
		local lines = {"Zer0 angler: could not hold " .. name}
		for _, tool in ipairs(localPlayer.Backpack:GetChildren()) do
			table.insert(lines, "tool: " .. tool.Name .. " | link: " .. tostring(linkName(tool)))
		end
		for _, remote in ipairs(ReplicatedStorage.packages.Net:GetChildren()) do
			if string.find(string.lower(remote.Name), "equip", 1, true) then
				table.insert(lines, "remote: " .. remote.Name)
			end
		end
		local text = table.concat(lines, "\n")
		warn(text)
		if setclipboard then
			pcall(setclipboard, text)
			notify("Equip details copied to clipboard")
		end
	end

	local function pressButton(button)
		if firesignal then
			pcall(firesignal, button.MouseButton1Click)
			pcall(firesignal, button.Activated)
		elseif getconnections then
			pcall(function()
				for _, connection in ipairs(getconnections(button.MouseButton1Click)) do
					connection:Fire()
				end
				for _, connection in ipairs(getconnections(button.Activated)) do
					connection:Fire()
				end
			end)
		elseif VirtualInputManager then
			pcall(function()
				local inset = game:GetService("GuiService"):GetGuiInset()
				local center = button.AbsolutePosition + button.AbsoluteSize / 2 + inset
				VirtualInputManager:SendMouseButtonEvent(center.X, center.Y, 0, true, game, 0)
				task.wait(0.05)
				VirtualInputManager:SendMouseButtonEvent(center.X, center.Y, 0, false, game, 0)
			end)
		end
	end

	-- open the bag, filter it by name and tap the fish
	local function tapInBag(name)
		local window, search, oldText = nil, nil, nil
		pcall(function()
			window = playerGui.hud.safezone.backpack
		end)
		local wasVisible = window and window.Visible
		if window then
			window.Visible = true
			task.wait(0.4)
			search = window:FindFirstChildWhichIsA("TextBox", true)
			if search then
				oldText = search.Text
				search.Text = name
				task.wait(0.6)
			end
		end
		local tried = 0
		for _, object in ipairs(playerGui:GetDescendants()) do
			if (object:IsA("TextLabel") or object:IsA("TextButton")) and sameFish(object.ContentText, name) then
				local button, inBag = nil, false
				local parent = object
				while parent and parent ~= playerGui do
					if not button and parent:IsA("GuiButton") then
						button = parent
					end
					local lower = string.lower(parent.Name)
					if string.find(lower, "backpack", 1, true) or string.find(lower, "inventory", 1, true) then
						inBag = true
					end
					parent = parent.Parent
				end
				if button and inBag then
					pressButton(button)
					task.wait(0.8)
					tried += 1
					if fishTool(name) or tried >= 3 then
						break
					end
				end
			end
		end
		if search then
			search.Text = oldText
		end
		if window then
			window.Visible = wasVisible
		end
		return fishTool(name)
	end

	local function holdFish(name)
		local _, humanoid = character()
		if not humanoid then
			return nil
		end
		localPlayer:WaitForChild("Backpack", 5)
		local tool = fishTool(name)
		if not tool and #ownedCopies(name) > 0 then
			tool = remoteEquip(name) or tapInBag(name)
		end
		if not tool then
			if #ownedCopies(name) > 0 then
				pcall(report, name)
			end
			return nil
		end
		for _ = 1, 3 do
			if tool.Parent == localPlayer.Character then
				return tool
			end
			pcall(function()
				humanoid:UnequipTools()
				humanoid:EquipTool(tool)
			end)
			task.wait(0.5)
		end
		return tool.Parent == localPlayer.Character and tool or nil
	end

	local dock = Vector3.new(358.6, 133.6, 236.1)
	local dockSpot = CFrame.lookAt(dock, dock + Vector3.new(-1, 0, 0))
	local fishSpots = {}
	for _, name in ipairs({"snook", "pike", "red snapper", "eel", "whisker bill", "anchovy", "flounder", "yellowfin tuna"}) do
		fishSpots[name] = dockSpot
	end

	local function library(module)
		local ok, result = pcall(function()
			return require(ReplicatedStorage.shared.modules.library[module])
		end)
		return (ok and type(result) == "table") and result or {}
	end

	local function ownedBaits()
		local owned = {}
		pcall(function()
			for _, child in ipairs(playerGui.hud.safezone.equipment.bait.scroll.safezone:GetChildren()) do
				if child:IsA("GuiObject") then
					owned[child.Name] = true
				end
			end
		end)
		local baits = library("bait")
		pcall(function()
			for _, entry in ipairs(ReplicatedStorage.playerstats[localPlayer.Name].Inventory:GetChildren()) do
				local name = entry:IsA("StringValue") and entry.Value or entry.Name
				if baits[name] then
					owned[name] = true
				end
			end
		end)
		pcall(function()
			local controller = require(ReplicatedStorage.client.legacyControllers.DataController)
			for _, item in pairs(controller.InventoryReplicator:Index({"Inventory"})) do
				if type(item) == "table" and item.name and baits[item.name] then
					owned[item.name] = true
				end
			end
		end)
		return owned
	end

	-- the fish's favourite bait if owned, otherwise the owned bait with the most luck
	local function equipBait(fishName)
		local owned = ownedBaits()
		local entry = library("fish")[fishName] or {}
		local choice = nil
		for _, key in ipairs({"FavouriteBait", "FavoriteBait", "PreferredBait", "Bait"}) do
			local wanted = entry[key]
			if type(wanted) == "string" and owned[wanted] then
				choice = wanted
				break
			end
		end
		if not choice then
			local baits, best = library("bait"), -math.huge
			for name in pairs(owned) do
				local data = baits[name]
				if type(data) == "table" then
					local score = (tonumber(data.Luck) or 0) + (tonumber(data.PreferredLuck) or 0) + (tonumber(data.UniversalLuck) or 0) + (tonumber(data.Resilience) or 0)
					if score > best then
						choice, best = name, score
					end
				end
			end
		end
		if choice then
			pcall(function()
				ReplicatedStorage.packages.Net["RE/Bait/Equip"]:FireServer(choice)
			end)
		end
		return choice
	end

	local function spotFor(name, place)
		local saved = Session.getSpot and (Session.getSpot(name) or (fishSpots[string.lower(name)] and Session.getSpot("Moosewood Saltwater")))
		if saved then
			return saved, false
		end
		local spot = fishSpots[string.lower(name)]
		if spot then
			return spot, false
		end
		return place.fish, false
	end

	-- walk to the edge of the ground on the most open side and face it
	local function faceWater()
		local model, _, hrp = character()
		if not hrp then
			return
		end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		local ignored = {}
		for _, player in ipairs(Players:GetPlayers()) do
			if player.Character then
				table.insert(ignored, player.Character)
			end
		end
		params.FilterDescendantsInstances = ignored
		params.IgnoreWater = false

		local origin = hrp.Position
		local function ground(position)
			return workspace:Raycast(position + Vector3.new(0, 12, 0), Vector3.new(0, -60, 0), params)
		end
		local below = ground(origin)
		local floor = below and below.Position.Y or (origin.Y - 3)

		local function isOpen(hit)
			return not hit or hit.Material == Enum.Material.Water
				or string.find(string.lower(hit.Instance.Name), "water", 1, true) ~= nil
				or hit.Position.Y < floor - 4
		end

		local best, bestScore, bestEdge = nil, 0, nil
		for turn = 0, 23 do
			local angle = turn * math.pi / 12
			local direction = Vector3.new(math.cos(angle), 0, math.sin(angle))
			local edge = nil
			for distance = 3, 30, 3 do
				if isOpen(ground(origin + direction * distance)) then
					edge = distance
					break
				end
			end
			if edge then
				local open = 0
				for extra = 0, 36, 4 do
					if isOpen(ground(origin + direction * (edge + extra))) then
						open += 1
					end
				end
				local score = open * 10 - edge
				if score > bestScore then
					best, bestScore, bestEdge = direction, score, edge
				end
			end
		end

		if best then
			local stand = origin + best * math.max(bestEdge - 4, 0)
			local under = ground(stand)
			if under and not isOpen(under) then
				stand = Vector3.new(stand.X, under.Position.Y + 3, stand.Z)
			else
				stand = origin
			end
			hrp.CFrame = CFrame.lookAt(stand, stand + best)
			return stand
		end
		return nil
	end

	local function work(token)
		local function active()
			return Session.alive and token == run
		end
		local lastHook = Session.lastCatch
		local quietSince = os.clock()
		local standing, standingFor = nil, nil
		local baitFor, baitName = nil, nil
		local askedFor = nil
		local refusals = 0
		target = nil

		local function countdown(seconds)
			local ends = os.clock() + seconds
			while active() and os.clock() < ends do
				local left = math.ceil(ends - os.clock())
				say(string.format("Angler cooldown %d:%02d", math.floor(left / 60), left % 60))
				task.wait(0.25)
			end
		end

		local function showCount()
			Session.island.title("angler", "Angler Quest  |  " .. completed .. " done")
		end

		local function finished()
			completed += 1
			showCount()
			notify("Angler quests completed: " .. completed)
			Session.anglerReady = os.clock() + 120
		end

		-- 1. no quest running: visit, wait out any cooldown, take the quest
		local function takeQuest()
			local place = places[selected]
			cancelFishing()
			if Session.anglerReady and os.clock() < Session.anglerReady then
				countdown(Session.anglerReady - os.clock())
				if not active() then
					return
				end
			end
			local prompt = visit(place)
			if not prompt or not active() then
				return
			end
			say("Asking " .. place.npc .. " for a quest...")
			holdPrompt(prompt)
			task.wait(1)
			local cooldown = waitText()
			if cooldown then
				countdown(math.clamp(cooldown, 5, 3600))
				return
			end
			if not readQuest() then
				clickOption()
				task.wait(1.5)
			end
			if readQuest() then
				refusals = 0
				return
			end
			cooldown = waitText()
			if cooldown then
				countdown(math.clamp(cooldown, 5, 3600))
			else
				local heading, line = trackerText()
				say("No quest read. Tracker: " .. heading .. " | " .. line)
				task.wait(6)
				countdown(15)
			end
		end

		-- 2. hand the held fish to the angler
		local function submit(place, quest, tool)
			cancelFishing()
			local held = holdFish(target)
			if not held then
				say("Could not hold " .. tool.Name .. ". Retrying")
				task.wait(2)
				return
			end
			say("Giving " .. held.Name .. " to " .. place.npc .. "...")
			goTo(place.talk)
			local prompt = findPrompt(place.npc)
			if not prompt or not active() then
				return
			end
			if held.Parent ~= localPlayer.Character then
				holdFish(held.Name)
			end
			holdPrompt(prompt)
			task.wait(1)
			for _ = 1, 3 do
				if not clickOption() then
					break
				end
				task.wait(1)
			end
			task.wait(1.5)
			local now = readQuest()
			if not held.Parent or not now or now.line ~= quest.line then
				refusals = 0
				askedFor = nil
				finished()
				unequip()
				takeQuest()
				return
			end
			refusals += 1
			say("Angler did not take it (" .. refusals .. ")")
			task.wait(3)
			if refusals >= 3 then
				refusals = 0
				unequip()
				countdown(60)
			end
		end

		local function cycle()
			showCount()
			local quest = readQuest()
			if not quest then
				takeQuest()
				return
			end

			local place = places[quest.area] or places[selected]
			target = fishIn(quest.line) or quest.line

			-- 3. already owned: equip and submit, never fish for it again
			readNeed(quest.line)
			local tool = fishTool(target)
			if not tool and #ownedCopies(target) > 0 then
				cancelFishing()
				say(target .. " is in your bag. Taking it out...")
				tool = holdFish(target)
				if not tool then
					say("Trying to hand it in from the bag...")
					local prompt = visit(place)
					if prompt then
						holdPrompt(prompt)
						for _ = 1, 4 do
							task.wait(1)
							if not clickOption() then
								break
							end
						end
						task.wait(1.5)
					end
					local now = readQuest()
					if prompt and (not now or now.line ~= quest.line) then
						finished()
						return
					end
					if askedFor ~= target then
						askedFor = target
						notify("Put " .. target .. " in your hotbar to continue")
					end
					for left = 20, 1, -1 do
						if not active() or fishTool(target) then
							break
						end
						say("Put " .. target .. " in your hotbar (" .. left .. ")")
						task.wait(1)
					end
					return
				end
			end
			if tool then
				submit(place, quest, tool)
				return
			end

			-- 4. not owned: catch it
			local _, _, hrp = character()
			local spot, turnToWater = spotFor(target, place)
			local here = standingFor == target and standing or spot.Position
			if hrp and (hrp.Position - here).Magnitude > 25 or standingFor ~= target then
				cancelFishing()
				say("Going to fish for " .. target .. "...")
				goTo(spot)
				quietSince = os.clock()
				task.wait(0.8)
				standing = turnToWater and faceWater() or spot.Position
				standingFor = target
			end
			if hookCalls > 0 and os.clock() - quietSince > 180 then
				quietSince = os.clock()
				standingFor = nil
				notify("No bites for 3 minutes. Restarting the spot")
				return
			end
			if Session.lastCatch ~= lastHook then
				quietSince = os.clock()
				lastHook = Session.lastCatch
			end
			if active() then
				if baitFor ~= target then
					baitFor = target
					baitName = equipBait(target)
					task.wait(0.3)
				end
				if not heldRod() then
					equipRod()
				end
				FishingState.AutoCast = true
				FishingState.AutoShake = true
				FishingState.AutoReel = true
				FishingState.AutoFishing = true
				say("Fishing for " .. target .. (baitName and (" with " .. baitName) or ""))
			end
		end

		while active() do
			local ok, problem = pcall(cycle)
			if not ok then
				warn("Angler: " .. tostring(problem))
				say("Error: " .. string.sub(tostring(problem), -60))
				task.wait(3)
			end
			task.wait(0.4)
		end
	end

	local function stop()
		run += 1
		if before then
			if castThread then
				pcall(task.cancel, castThread)
				castThread = nil
			end
			FishingState.AutoFishing = before.fishing
			FishingState.AutoCast = before.cast
			FishingState.AutoShake = before.shake
			FishingState.AutoReel = before.reel
			AutoState.AutoSell = before.sell
			before = nil
			Session.island.finish("angler")
		end
	end
	Session.stopAngler = function()
		if before then
			stop()
			setToggle(false)
		end
	end

	local section = createCollapsibleSection(autoPage, "Auto Angler", 0, true)
	addDropdown(section, "Select Angler", order, selected, 1, function(v)
		selected = v
	end)
	setToggle = addToggle(section, "Auto Angler Quest", false, 2, function(enabled)
		if not enabled then
			stop()
			return
		end
		if Session.stopMoney then
			Session.stopMoney()
		end
		if Session.stopHeaven then
			Session.stopHeaven()
		end
		before = before or {
			fishing = FishingState.AutoFishing,
			cast = FishingState.AutoCast,
			shake = FishingState.AutoShake,
			reel = FishingState.AutoReel,
			sell = AutoState.AutoSell,
		}
		FishingState.AutoCast = true
		FishingState.AutoShake = true
		FishingState.AutoReel = true
		AutoState.AutoSell = false
		run += 1
		Session.island.begin("angler", "Angler Quest")
		task.spawn(work, run)
	end)
end)

;Session.run(13, function()
	local huntNames = {
		"Dreadfin Hunt",
		"Baby Bloop Fish",
		"Bloop Fish",
		"Whales Pool",
		"Orcas Pool",
		"The Kraken Pool",
		"Ancient Depth Serpent",
		"Animal Pool",
		"Plesiosaur Hunt",
		"Goldwraith Hunt",
		"Reef Titan Hunt",
		"Sunken Reliquary",
		"Omnithal Hunt",
		"Animal Pool - Second Sea",
		"Octophant Pool Without Elephant",
		"Sea Leviathan Pool",
		"Isonade",
		"Forsaken Veil - Scylla",
		"Blue Moon - Second Sea",
		"Blue Moon - First Sea",
		"Great White Shark",
		"LEGO",
		"LEGO - Studolodon",
		"Mosslurker",
		"Narwhal",
		"Whale Shark",
		"Birthday Megalodon",
		"Colossal Blue Dragon",
		"Colossal Ancient Dragon",
		"Colossal Ethereal Dragon",
		"Megalodon Ancient",
		"Megalodon Default",
		"Megalodon Phantom",
		"Skeletal Leviathan Hunt",
		"Pliosaur Hunt",
		"Toxic Boil",
		"Flower Guardian Hunt",
		"Rotbloom Hunt",
		"Sovereign Beam",
		"Megamouth Hunt",
		"Humpback Whale Pool"
	}
	local known = {}
	for _, name in ipairs(huntNames) do
		known[string.lower(name)] = true
	end
	local marks = {}
	local enabled = false
	local round = 0

	local function clearAll()
		for zone, mark in pairs(marks) do
			mark:Destroy()
			marks[zone] = nil
		end
	end

	local function isHunt(name)
		local lower = string.lower(name)
		return known[lower] or string.find(lower, "hunt", 1, true) ~= nil
	end

	local function addMark(zone)
		local board = Instance.new("BillboardGui")
		board.Name = "Zer0HuntMark"
		board.Adornee = zone
		board.AlwaysOnTop = true
		board.Size = UDim2.fromOffset(170, 38)
		board.ResetOnSpawn = false
		board.Parent = playerGui
		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, 0, 1, 0)
		label.BackgroundTransparency = 1
		label.TextColor3 = Color3.new(1, 1, 1)
		label.TextStrokeTransparency = 0.4
		label.Font = Enum.Font.GothamBold
		label.TextSize = 13
		label.Parent = board
		marks[zone] = board
		return board
	end

	local function refresh()
		local zones = workspace:FindFirstChild("zones")
		local fishing = zones and zones:FindFirstChild("fishing")
		local present = {}
		local _, root = localPlayer.Character, localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
		for _, zone in ipairs(fishing and fishing:GetChildren() or {}) do
			if isHunt(zone.Name) and (zone:IsA("BasePart") or zone:IsA("Model")) then
				present[zone] = true
				local board = marks[zone]
				if not board then
					board = addMark(zone)
					notify("Hunt found: " .. zone.Name)
				end
				local position = zone:IsA("BasePart") and zone.Position or zone:GetPivot().Position
				local away = root and math.floor((position - root.Position).Magnitude) or 0
				board.TextLabel.Text = zone.Name .. "\n" .. away .. " studs"
			end
		end
		for zone, mark in pairs(marks) do
			if not present[zone] then
				mark:Destroy()
				marks[zone] = nil
			end
		end
	end

	addToggle(miscList, "Mark All Hunts", false, 0, function(value)
		enabled = value
		round += 1
		if not value then
			clearAll()
			return
		end
		local mine = round
		task.spawn(function()
			while Session.alive and enabled and mine == round do
				pcall(refresh)
				task.wait(1)
			end
		end)
	end)
	screenGui.Destroying:Connect(function()
		enabled = false
		clearAll()
	end)
end)

;Session.run(15, function()
	local enabled = false
	local disabled = {}
	local round = 0

	local function restore()
		for connection in pairs(disabled) do
			pcall(function()
				connection:Enable()
			end)
		end
		table.clear(disabled)
	end

	local function block(remote)
		for _, connection in pairs(getconnections(remote.OnClientEvent)) do
			if connection.Enabled ~= false and not disabled[connection] then
				connection:Disable()
				disabled[connection] = true
			end
		end
	end

	addToggle(miscList, "Auto Nuke", false, 8, function(value)
		enabled = value
		round += 1
		if not value then
			restore()
			return
		end
		local remote = nil
		pcall(function()
			remote = ReplicatedStorage.packages.Net["RE/Nuke"]
		end)
		if not remote or not getconnections or not pcall(block, remote) then
			notify("Auto Nuke is not supported on this executor")
			return
		end
		local mine = round
		task.spawn(function()
			while Session.alive and enabled and mine == round do
				task.wait(2)
				if enabled and mine == round then
					pcall(block, remote)
				end
			end
		end)
	end)

	screenGui.Destroying:Connect(function()
		enabled = false
		restore()
	end)
end)

;Session.run(14, function()
	local bindSec = createCollapsibleSection(settingsPage, "Keybinds", 4, true)
	local rows = {}
	local listening = nil
	local order = 1

	local function make(class, props, parent)
		local obj = Instance.new(class)
		for k, v in pairs(props) do obj[k] = v end
		obj.Parent = parent
		return obj
	end

	local rows_loading = true
	local function saveBinds()
		if rows_loading then
			return
		end
		local binds = {}
		for name, entry in pairs(rows) do
			if not entry.menu then
				binds[name] = entry.key and entry.key.Name or ""
			end
		end
		Session.saved.binds = binds
		Session.saved.menuKey = Session.menuKey.Name
		Session.save()
	end

	local function toKey(name)
		local ok, key = pcall(function()
			return Enum.KeyCode[name]
		end)
		return ok and key or nil
	end

	local function addRow(name, key, removable)
		order += 1
		local row = make("Frame", {LayoutOrder = order, Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = UI.Raised, BorderSizePixel = 0, ZIndex = 7}, bindSec.container)
		make("UICorner", {CornerRadius = UDim.new(0, 8)}, row)
		make("TextLabel", {Text = name, TextColor3 = UI.White, Font = Enum.Font.GothamMedium, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, BackgroundTransparency = 1, Position = UDim2.new(0, 10, 0, 0), Size = UDim2.new(1, -140, 1, 0), ZIndex = 8}, row)
		local keyBtn = make("TextButton", {Text = key and key.Name or "Set key", TextColor3 = UI.White, Font = Enum.Font.GothamBold, TextSize = 10, AutoButtonColor = false, BackgroundColor3 = UI.Active, BorderSizePixel = 0, Position = UDim2.new(1, removable and -124 or -94, 0.5, -12), Size = UDim2.new(0, 86, 0, 24), ZIndex = 8}, row)
		make("UICorner", {CornerRadius = UDim.new(0, 7)}, keyBtn)

		local entry = {name = name, key = key, button = keyBtn, menu = not removable}
		rows[name] = entry
		keyBtn.MouseButton1Click:Connect(function()
			if not UserInputService.KeyboardEnabled then
				notify("Connect a keyboard to set keys")
				return
			end
			if listening then
				listening.button.Text = listening.key and listening.key.Name or "Set key"
			end
			listening = entry
			keyBtn.Text = "Press a key"
		end)

		if removable then
			local remove = make("TextButton", {Text = "X", TextColor3 = UI.Black, Font = Enum.Font.GothamBlack, TextSize = 11, AutoButtonColor = false, BackgroundColor3 = UI.White, BorderSizePixel = 0, Position = UDim2.new(1, -32, 0.5, -12), Size = UDim2.new(0, 24, 0, 24), ZIndex = 8}, row)
			make("UICorner", {CornerRadius = UDim.new(0, 7)}, remove)
			remove.MouseButton1Click:Connect(function()
				if listening == entry then
					listening = nil
				end
				rows[name] = nil
				row:Destroy()
				saveBinds()
			end)
		end
	end

	local functionNames = {}
	for name in pairs(Session.toggles) do
		table.insert(functionNames, name)
	end
	table.sort(functionNames)

	local picker
	picker = addDropdown(bindSec, "Add Keybind", functionNames, "", 1, function(name)
		if rows[name] then
			notify("That keybind already exists")
		else
			addRow(name, nil, true)
			saveBinds()
		end
		picker.SetOptions(functionNames, "")
	end)
	Session.menuKey = toKey(Session.saved.menuKey) or Session.menuKey
	addRow("Open / Close Menu", Session.menuKey, false)
	if type(Session.saved.binds) == "table" then
		for name, keyName in pairs(Session.saved.binds) do
			if Session.toggles[name] then
				addRow(name, toKey(keyName), true)
			end
		end
	end
	rows_loading = false

	bind(UserInputService.InputBegan, function(input)
		if input.UserInputType ~= Enum.UserInputType.Keyboard then
			return
		end
		local key = input.KeyCode
		if listening then
			if key ~= Enum.KeyCode.Escape then
				listening.key = key
				if listening.menu then
					Session.menuKey = key
				end
			end
			listening.button.Text = listening.key and listening.key.Name or "Set key"
			listening = nil
			saveBinds()
			return
		end
		if UserInputService:GetFocusedTextBox() then
			return
		end
		if key == Session.menuKey then
			if isMinimizedCircle then
				restoreFromCircle()
			else
				minimizeToCircle()
			end
			return
		end
		for name, entry in pairs(rows) do
			if not entry.menu and entry.key == key and Session.toggles[name] then
				Session.toggles[name]()
			end
		end
	end)
end)

screenGui.Destroying:Connect(function()
	Session.alive = false
	for _, connection in ipairs(Session.connections) do
		connection:Disconnect()
	end
	table.clear(Session.connections)
	for _, state in ipairs({FishingState, AutoState, MiscState}) do
		for name, value in pairs(state) do
			if value == true and name ~= "SpeedEnabled" and name ~= "Noclip" and name ~= "FullBrightness" then
				state[name] = false
			end
		end
	end
	pcall(setAutoAppraise, false)
	pcall(setFullBrightness, false)
	if MiscState.SpeedEnabled then
		pcall(setSpeedEnabled, false)
	end
	if MiscState.Noclip then
		pcall(setNoclip, false)
	end
	pcall(function()
		if reelControllerModule then
			if reelControllerModule._OldStartReel then
				reelControllerModule.StartReel = reelControllerModule._OldStartReel
			end
			if reelControllerModule._OldNew then
				reelControllerModule.new = reelControllerModule._OldNew
			end
		end
	end)
	pcall(function()
		game:GetService("GuiService").SelectedObject = nil
	end)
end)

notify(UserInputService.KeyboardEnabled and ("Loaded. " .. Session.menuKey.Name .. " hides the menu.") or "Loaded successfully.")
