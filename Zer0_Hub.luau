-- Zer0 Hub (Full Black & Red UI - Top Tabs)
-- Features extracted from attached reference script:
--   Fishing: Auto Cast, Auto Fish, Auto Reel, Auto Shake, Control Bar Changer, Progress Speed Changer
--   Teleport: Location Teleport, Teleport to Player
--   Misc: Full Brightness, Infinite Jump, Speed Changer, Noclip
--   Auto: Auto Appraise, Auto Sell

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")
local VirtualInputManager = game:GetService("VirtualInputManager")

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

local function notify(msg)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "Zer0 Hub",
            Text = tostring(msg),
            Duration = 3,
        })
    end)
end

-- ==========================================
-- STATE & CONFIGURATION
-- ==========================================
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
    ["(NEW) The Shady Bazzar"] = CFrame.new(-2769.01, -1024.54, 6196.56) * CFrame.Angles(math.rad(0), math.rad(90), math.rad(0)),
}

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
table.remove(AppraiseMutations, table.find(AppraiseMutations, "None"))
table.insert(AppraiseMutations, 1, "None")

-- ==========================================
-- FISHING CORE FUNCTIONS
-- ==========================================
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
    rfFishingRodCast = ReplicatedStorage:WaitForChild("packages"):WaitForChild("Net"):FindFirstChild("RF/FishingRod/Cast")
end)

local reelControllerModule = nil
pcall(function()
    local reelController = ReplicatedStorage:WaitForChild("client"):WaitForChild("legacyControllers"):FindFirstChild("ReelController")
    if reelController then
        local ok, mod = pcall(require, reelController)
        if ok and type(mod) == "table" then
            reelControllerModule = mod
            if not mod._OldStartReel and mod.StartReel then
                mod._OldStartReel = mod.StartReel
            end
            if mod._OldStartReel then
                mod.StartReel = function(arg)
                    local activeReel = mod._OldStartReel(arg)
                    if not activeReel then
                        return activeReel
                    end

                    task.spawn(function()
                        local n = 0
                        local n2 = math.random(1, 2)

                        while activeReel and activeReel.AddModifier do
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

                            task.wait()
                        end
                    end)

                    return activeReel
                end
            end
        end
    end
end)

-- Auto Cast Loop
task.spawn(function()
    while true do
        task.wait()
        if not FishingState.AutoFishing or not FishingState.AutoCast then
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
                    VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 0)
                    local timeout = tick() + 2.5
                    while tick() < timeout and FishingState.AutoCast and FishingState.AutoFishing do
                        local bar = getPowerBar()
                        if bar and (powerValue - 1) <= (bar.Size.Y.Scale * 100) then
                            break
                        end
                        task.wait()
                    end
                    VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 0)
                    task.wait(0.1)
                end)
            end
        end
    end
end)

-- Auto Shake Loop
task.spawn(function()
    while true do
        task.wait(0.01)
        if not FishingState.AutoFishing or not FishingState.AutoShake then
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

            if FishingState.ShakeMethod == "Fire Signal" then
                targetBtn.Visible = false
                if firesignal then
                    pcall(firesignal, targetBtn.Activated)
                elseif getconnections then
                    for _, conn in pairs(getconnections(targetBtn.Activated)) do
                        pcall(function() conn:Fire() end)
                    end
                end
                task.wait(FishingState.ShakeSpeed == "Fast" and 0.01 or 0.15)
            elseif FishingState.ShakeMethod == "Navigation" then
                targetBtn.Visible = true
                GuiService.SelectedObject = targetBtn
                if GuiService.SelectedObject == targetBtn then
                    VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Return, false, game)
                    task.wait(0.01)
                    VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Return, false, game)
                end
                GuiService.SelectedObject = nil
                task.wait(FishingState.ShakeSpeed == "Fast" and 0.05 or 0.2)
            end
        end
    end
end)

-- ==========================================
-- MISC CORE FUNCTIONS
-- ==========================================
local brightnessConn = nil
local function setFullBrightness(enabled)
    MiscState.FullBrightness = enabled
    if brightnessConn then
        brightnessConn:Disconnect()
        brightnessConn = nil
    end
    if enabled then
        brightnessConn = RunService.RenderStepped:Connect(function()
            Lighting.Brightness = 2
            Lighting.ClockTime = 14
            Lighting.FogEnd = 100000
            Lighting.GlobalShadows = false
            Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
        end)
    end
end

UserInputService.JumpRequest:Connect(function()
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

local function setSpeedEnabled(enabled)
    MiscState.SpeedEnabled = enabled
    if speedConn then
        speedConn:Disconnect()
        speedConn = nil
    end
    if enabled then
        applyWalkSpeed()
        speedConn = RunService.Heartbeat:Connect(applyWalkSpeed)
    else
        local char = localPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.WalkSpeed = 16
        end
    end
end

local noclipConn = nil
local savedCollide = {}
local function setNoclip(enabled)
    MiscState.Noclip = enabled
    if noclipConn then
        noclipConn:Disconnect()
        noclipConn = nil
    end
    if enabled then
        savedCollide = {}
        local char = localPlayer.Character
        if char then
            for _, desc in ipairs(char:GetDescendants()) do
                if desc:IsA("BasePart") then
                    savedCollide[desc] = desc.CanCollide
                end
            end
        end
        noclipConn = RunService.Heartbeat:Connect(function()
            local char2 = localPlayer.Character
            if not char2 then return end
            for _, desc in ipairs(char2:GetDescendants()) do
                if desc:IsA("BasePart") then
                    desc.CanCollide = false
                end
            end
        end)
    else
        local char = localPlayer.Character
        if char then
            for _, desc in ipairs(char:GetDescendants()) do
                if desc:IsA("BasePart") then
                    desc.CanCollide = (savedCollide[desc] ~= nil) and savedCollide[desc] or true
                end
            end
        end
        savedCollide = {}
    end
end

localPlayer.CharacterAdded:Connect(function()
    task.wait(0.4)
    if MiscState.SpeedEnabled then
        applyWalkSpeed()
    end
end)

-- ==========================================
-- AUTO CORE FUNCTIONS (AUTO SELL & AUTO APPRAISE)
-- ==========================================
local lastSellTick = 0
task.spawn(function()
    while true do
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

-- ==========================================
-- ZER0 HUB GUI (FULL BLACK & RED, TOP TABS)
-- ==========================================
local guiParent = playerGui
pcall(function()
    local cg = game:GetService("CoreGui")
    if cg and cg:FindFirstChildWhichIsA("ScreenGui") then
        guiParent = cg
    end
end)

if guiParent:FindFirstChild("Zer0HubGui") then
    guiParent.Zer0HubGui:Destroy()
end

local Theme = {
    BgMain = Color3.fromRGB(10, 10, 12),
    BgTop = Color3.fromRGB(16, 10, 12),
    BgCard = Color3.fromRGB(18, 16, 18),
    BgControl = Color3.fromRGB(26, 22, 24),
    White = Color3.fromRGB(255, 255, 255),
    Red = Color3.fromRGB(220, 28, 45),
    RedBright = Color3.fromRGB(255, 42, 60),
    RedDark = Color3.fromRGB(95, 14, 20),
    TextMuted = Color3.fromRGB(170, 160, 165),
    Border = Color3.fromRGB(145, 22, 32),
}

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "Zer0HubGui"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = guiParent

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainWindow"
mainFrame.Size = UDim2.new(0, 620, 0, 420)
mainFrame.Position = UDim2.new(0.5, -310, 0.5, -210)
mainFrame.BackgroundColor3 = Theme.BgMain
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 10)
local mainStroke = Instance.new("UIStroke", mainFrame)
mainStroke.Color = Theme.Border
mainStroke.Thickness = 1.6

-- Top Header Bar ("Zer" in White, "0" in Red, " hub" in White/Red accent)
local topBar = Instance.new("Frame")
topBar.Name = "TopBar"
topBar.Size = UDim2.new(1, 0, 0, 42)
topBar.BackgroundColor3 = Theme.BgTop
topBar.BorderSizePixel = 0
topBar.Parent = mainFrame
Instance.new("UICorner", topBar).CornerRadius = UDim.new(0, 10)

local topBarFix = Instance.new("Frame")
topBarFix.Size = UDim2.new(1, 0, 0, 10)
topBarFix.Position = UDim2.new(0, 0, 1, -10)
topBarFix.BackgroundColor3 = Theme.BgTop
topBarFix.BorderSizePixel = 0
topBarFix.Parent = topBar

local titleContainer = Instance.new("Frame")
titleContainer.Size = UDim2.new(0, 140, 1, 0)
titleContainer.Position = UDim2.new(0, 14, 0, 0)
titleContainer.BackgroundTransparency = 1
titleContainer.Parent = topBar

local titleLayout = Instance.new("UIListLayout", titleContainer)
titleLayout.FillDirection = Enum.FillDirection.Horizontal
titleLayout.VerticalAlignment = Enum.VerticalAlignment.Center
titleLayout.Padding = UDim.new(0, 0)

local function makeTitlePart(txt, col)
    local lbl = Instance.new("TextLabel")
    lbl.Text = txt
    lbl.TextColor3 = col
    lbl.Font = Enum.Font.GothamBlack
    lbl.TextSize = 18
    lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.new(0, 0, 1, 0)
    lbl.AutomaticSize = Enum.AutomaticSize.X
    lbl.Parent = titleContainer
    return lbl
end

makeTitlePart("Zer", Theme.White)
makeTitlePart("0", Theme.RedBright)
makeTitlePart(" hub", Theme.White)

-- Close / Minimize button on top right
local toggleHideBtn = Instance.new("TextButton")
toggleHideBtn.Size = UDim2.new(0, 28, 0, 24)
toggleHideBtn.Position = UDim2.new(1, -38, 0.5, -12)
toggleHideBtn.BackgroundColor3 = Theme.BgControl
toggleHideBtn.Text = "-"
toggleHideBtn.TextColor3 = Theme.RedBright
toggleHideBtn.Font = Enum.Font.GothamBold
toggleHideBtn.TextSize = 16
toggleHideBtn.BorderSizePixel = 0
toggleHideBtn.Parent = topBar
Instance.new("UICorner", toggleHideBtn).CornerRadius = UDim.new(0, 6)
local hideStroke = Instance.new("UIStroke", toggleHideBtn)
hideStroke.Color = Theme.Border
hideStroke.Thickness = 1

-- Top Navigation Tab Strip (Redz-inspired pill/underline tabs positioned on top)
local tabStrip = Instance.new("Frame")
tabStrip.Name = "TopTabStrip"
tabStrip.Size = UDim2.new(1, -24, 0, 34)
tabStrip.Position = UDim2.new(0, 12, 0, 46)
tabStrip.BackgroundColor3 = Theme.BgCard
tabStrip.BorderSizePixel = 0
tabStrip.Parent = mainFrame
Instance.new("UICorner", tabStrip).CornerRadius = UDim.new(0, 8)
local tabStripStroke = Instance.new("UIStroke", tabStrip)
tabStripStroke.Color = Theme.RedDark
tabStripStroke.Thickness = 1

local tabLayout = Instance.new("UIListLayout", tabStrip)
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
tabLayout.VerticalAlignment = Enum.VerticalAlignment.Center
tabLayout.Padding = UDim.new(0, 6)

-- Content Area
local contentHolder = Instance.new("Frame")
contentHolder.Name = "ContentHolder"
contentHolder.Size = UDim2.new(1, -24, 1, -92)
contentHolder.Position = UDim2.new(0, 12, 0, 86)
contentHolder.BackgroundTransparency = 1
contentHolder.Parent = mainFrame

local minimized = false
toggleHideBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    tabStrip.Visible = not minimized
    contentHolder.Visible = not minimized
    toggleHideBtn.Text = minimized and "+" or "-"
    mainFrame.Size = minimized and UDim2.new(0, 620, 0, 42) or UDim2.new(0, 620, 0, 420)
end)

-- ==========================================
-- UI COMPONENT BUILDERS
-- ==========================================
local tabs = {}
local activeTabName = nil

local function createTab(tabName)
    local tabBtn = Instance.new("TextButton")
    tabBtn.Name = tabName .. "Tab"
    tabBtn.Size = UDim2.new(0, 136, 0, 26)
    tabBtn.BackgroundColor3 = Theme.BgControl
    tabBtn.Text = tabName
    tabBtn.TextColor3 = Theme.TextMuted
    tabBtn.Font = Enum.Font.GothamBold
    tabBtn.TextSize = 12
    tabBtn.BorderSizePixel = 0
    tabBtn.Parent = tabStrip
    Instance.new("UICorner", tabBtn).CornerRadius = UDim.new(0, 6)
    local btnStroke = Instance.new("UIStroke", tabBtn)
    btnStroke.Color = Theme.RedDark
    btnStroke.Thickness = 1

    local page = Instance.new("ScrollingFrame")
    page.Name = tabName .. "Page"
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 4
    page.ScrollBarImageColor3 = Theme.RedBright
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.Visible = false
    page.Parent = contentHolder

    local pageLayout = Instance.new("UIListLayout", page)
    pageLayout.Padding = UDim.new(0, 8)
    pageLayout.SortOrder = Enum.SortOrder.LayoutOrder

    pageLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        page.CanvasSize = UDim2.new(0, 0, 0, pageLayout.AbsoluteContentSize.Y + 12)
    end)

    tabs[tabName] = {button = tabBtn, stroke = btnStroke, page = page}

    tabBtn.MouseButton1Click:Connect(function()
        activeTabName = tabName
        for name, info in pairs(tabs) do
            local isSelected = (name == tabName)
            info.page.Visible = isSelected
            info.button.BackgroundColor3 = isSelected and Theme.Red or Theme.BgControl
            info.button.TextColor3 = isSelected and Theme.White or Theme.TextMuted
            info.stroke.Color = isSelected and Theme.RedBright or Theme.RedDark
        end
    end)

    return page
end

local function createSection(parentPage, sectionTitle)
    local card = Instance.new("Frame")
    card.Name = sectionTitle .. "Section"
    card.Size = UDim2.new(1, -6, 0, 0)
    card.AutomaticSize = Enum.AutomaticSize.Y
    card.BackgroundColor3 = Theme.BgCard
    card.BorderSizePixel = 0
    card.Parent = parentPage
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)
    local stroke = Instance.new("UIStroke", card)
    stroke.Color = Theme.RedDark
    stroke.Thickness = 1

    local pad = Instance.new("UIPadding", card)
    pad.PaddingTop = UDim.new(0, 8)
    pad.PaddingBottom = UDim.new(0, 10)
    pad.PaddingLeft = UDim.new(0, 10)
    pad.PaddingRight = UDim.new(0, 10)

    local list = Instance.new("UIListLayout", card)
    list.Padding = UDim.new(0, 6)
    list.SortOrder = Enum.SortOrder.LayoutOrder

    local header = Instance.new("TextLabel")
    header.Text = sectionTitle
    header.TextColor3 = Theme.RedBright
    header.Font = Enum.Font.GothamBold
    header.TextSize = 13
    header.TextXAlignment = Enum.TextXAlignment.Left
    header.BackgroundTransparency = 1
    header.Size = UDim2.new(1, 0, 0, 18)
    header.Parent = card

    local divider = Instance.new("Frame")
    divider.Size = UDim2.new(1, 0, 0, 1)
    divider.BackgroundColor3 = Theme.Border
    divider.BorderSizePixel = 0
    divider.Parent = card

    return card
end

local function addToggle(parentCard, labelText, defaultVal, callback)
    local state = defaultVal or false
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 30)
    row.BackgroundColor3 = Theme.BgControl
    row.BorderSizePixel = 0
    row.Parent = parentCard
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

    local lbl = Instance.new("TextLabel")
    lbl.Text = labelText
    lbl.TextColor3 = Theme.White
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.new(1, -64, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.Parent = row

    local pill = Instance.new("TextButton")
    pill.Size = UDim2.new(0, 44, 0, 20)
    pill.Position = UDim2.new(1, -54, 0.5, -10)
    pill.BackgroundColor3 = state and Theme.RedBright or Theme.BgMain
    pill.Text = state and "ON" or "OFF"
    pill.TextColor3 = Theme.White
    pill.Font = Enum.Font.GothamBold
    pill.TextSize = 10
    pill.BorderSizePixel = 0
    pill.Parent = row
    Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)
    local pillStroke = Instance.new("UIStroke", pill)
    pillStroke.Color = state and Theme.White or Theme.Border
    pillStroke.Thickness = 1

    local function setState(newVal, fireCb)
        state = newVal
        pill.BackgroundColor3 = state and Theme.RedBright or Theme.BgMain
        pill.Text = state and "ON" or "OFF"
        pillStroke.Color = state and Theme.White or Theme.Border
        if fireCb then
            callback(state)
        end
    end

    pill.MouseButton1Click:Connect(function()
        setState(not state, true)
    end)

    if defaultVal then
        task.defer(function()
            callback(state)
        end)
    end

    return setState
end

local function addButton(parentCard, btnText, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 30)
    btn.BackgroundColor3 = Theme.RedDark
    btn.Text = btnText
    btn.TextColor3 = Theme.White
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    btn.BorderSizePixel = 0
    btn.Parent = parentCard
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    local stroke = Instance.new("UIStroke", btn)
    stroke.Color = Theme.RedBright
    stroke.Thickness = 1

    btn.MouseEnter:Connect(function()
        btn.BackgroundColor3 = Theme.Red
    end)
    btn.MouseLeave:Connect(function()
        btn.BackgroundColor3 = Theme.RedDark
    end)
    btn.MouseButton1Click:Connect(callback)
    return btn
end

local function addSlider(parentCard, labelText, minVal, maxVal, defaultVal, increment, callback)
    local step = increment or 1
    local val = math.clamp(defaultVal or minVal, minVal, maxVal)

    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, 0, 0, 44)
    container.BackgroundColor3 = Theme.BgControl
    container.BorderSizePixel = 0
    container.Parent = parentCard
    Instance.new("UICorner", container).CornerRadius = UDim.new(0, 6)

    local lbl = Instance.new("TextLabel")
    lbl.Text = labelText
    lbl.TextColor3 = Theme.White
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.new(0.7, 0, 0, 18)
    lbl.Position = UDim2.new(0, 10, 0, 4)
    lbl.Parent = container

    local valLbl = Instance.new("TextLabel")
    valLbl.Text = tostring(val)
    valLbl.TextColor3 = Theme.RedBright
    valLbl.Font = Enum.Font.GothamBold
    valLbl.TextSize = 12
    valLbl.TextXAlignment = Enum.TextXAlignment.Right
    valLbl.BackgroundTransparency = 1
    valLbl.Size = UDim2.new(0.25, 0, 0, 18)
    valLbl.Position = UDim2.new(0.73, 0, 0, 4)
    valLbl.Parent = container

    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, -20, 0, 6)
    track.Position = UDim2.new(0, 10, 0, 28)
    track.BackgroundColor3 = Theme.BgMain
    track.BorderSizePixel = 0
    track.Parent = container
    Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

    local ratio = (maxVal > minVal) and ((val - minVal) / (maxVal - minVal)) or 0
    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(ratio, 0, 1, 0)
    fill.BackgroundColor3 = Theme.RedBright
    fill.BorderSizePixel = 0
    fill.Parent = track
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local dragging = false
    local function updateFromInput(inputX)
        local rel = math.clamp((inputX - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
        local raw = minVal + rel * (maxVal - minVal)
        local snapped = math.floor((raw / step) + 0.5) * step
        val = math.clamp(tonumber(string.format("%.4f", snapped)) or minVal, minVal, maxVal)
        local newRatio = (maxVal > minVal) and ((val - minVal) / (maxVal - minVal)) or 0
        fill.Size = UDim2.new(newRatio, 0, 1, 0)
        valLbl.Text = tostring(val)
        callback(val)
    end

    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            updateFromInput(input.Position.X)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            updateFromInput(input.Position.X)
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

local function addDropdown(parentCard, labelText, optionsList, defaultVal, callback)
    local selected = defaultVal or (optionsList[1] or "")
    local open = false

    local wrapper = Instance.new("Frame")
    wrapper.Size = UDim2.new(1, 0, 0, 32)
    wrapper.BackgroundColor3 = Theme.BgControl
    wrapper.BorderSizePixel = 0
    wrapper.ClipsDescendants = true
    wrapper.Parent = parentCard
    Instance.new("UICorner", wrapper).CornerRadius = UDim.new(0, 6)

    local topBtn = Instance.new("TextButton")
    topBtn.Size = UDim2.new(1, 0, 0, 32)
    topBtn.BackgroundTransparency = 1
    topBtn.Text = ""
    topBtn.Parent = wrapper

    local lbl = Instance.new("TextLabel")
    lbl.Text = labelText .. ": " .. tostring(selected)
    lbl.TextColor3 = Theme.White
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 11
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.new(1, -34, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.Parent = topBtn

    local arrow = Instance.new("TextLabel")
    arrow.Text = "v"
    arrow.TextColor3 = Theme.RedBright
    arrow.Font = Enum.Font.GothamBold
    arrow.TextSize = 12
    arrow.BackgroundTransparency = 1
    arrow.Size = UDim2.new(0, 20, 1, 0)
    arrow.Position = UDim2.new(1, -26, 0, 0)
    arrow.Parent = topBtn

    local listFrame = Instance.new("ScrollingFrame")
    listFrame.Size = UDim2.new(1, -12, 0, 110)
    listFrame.Position = UDim2.new(0, 6, 0, 34)
    listFrame.BackgroundColor3 = Theme.BgMain
    listFrame.BorderSizePixel = 0
    listFrame.ScrollBarThickness = 3
    listFrame.ScrollBarImageColor3 = Theme.RedBright
    listFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    listFrame.Parent = wrapper
    Instance.new("UICorner", listFrame).CornerRadius = UDim.new(0, 6)

    local optLayout = Instance.new("UIListLayout", listFrame)
    optLayout.Padding = UDim.new(0, 2)
    optLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        listFrame.CanvasSize = UDim2.new(0, 0, 0, optLayout.AbsoluteContentSize.Y + 4)
    end)

    local function rebuildOptions(newOpts)
        for _, ch in ipairs(listFrame:GetChildren()) do
            if ch:IsA("TextButton") then
                ch:Destroy()
            end
        end
        for _, opt in ipairs(newOpts) do
            local optBtn = Instance.new("TextButton")
            optBtn.Size = UDim2.new(1, 0, 0, 24)
            optBtn.BackgroundColor3 = Theme.BgCard
            optBtn.Text = tostring(opt)
            optBtn.TextColor3 = (tostring(opt) == tostring(selected)) and Theme.RedBright or Theme.White
            optBtn.Font = Enum.Font.Gotham
            optBtn.TextSize = 11
            optBtn.BorderSizePixel = 0
            optBtn.Parent = listFrame

            optBtn.MouseButton1Click:Connect(function()
                selected = opt
                lbl.Text = labelText .. ": " .. tostring(selected)
                open = false
                wrapper.Size = UDim2.new(1, 0, 0, 32)
                arrow.Text = "v"
                rebuildOptions(newOpts)
                callback(selected)
            end)
        end
    end

    rebuildOptions(optionsList or {})

    topBtn.MouseButton1Click:Connect(function()
        open = not open
        wrapper.Size = open and UDim2.new(1, 0, 0, 150) or UDim2.new(1, 0, 0, 32)
        arrow.Text = open and "^" or "v"
    end)

    return {
        SetOptions = function(newOpts, newDefault)
            if newDefault ~= nil then
                selected = newDefault
                lbl.Text = labelText .. ": " .. tostring(selected)
            end
            rebuildOptions(newOpts)
        end,
        GetValue = function()
            return selected
        end,
    }
end

local function addInput(parentCard, labelText, placeholderText, callback)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 32)
    row.BackgroundColor3 = Theme.BgControl
    row.BorderSizePixel = 0
    row.Parent = parentCard
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

    local lbl = Instance.new("TextLabel")
    lbl.Text = labelText
    lbl.TextColor3 = Theme.White
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 11
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.new(0.45, 0, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.Parent = row

    local box = Instance.new("TextBox")
    box.Size = UDim2.new(0.5, -10, 0, 22)
    box.Position = UDim2.new(0.48, 0, 0.5, -11)
    box.BackgroundColor3 = Theme.BgMain
    box.Text = ""
    box.PlaceholderText = placeholderText or "Enter..."
    box.PlaceholderColor3 = Theme.TextMuted
    box.TextColor3 = Theme.RedBright
    box.Font = Enum.Font.GothamBold
    box.TextSize = 11
    box.ClearTextOnFocus = false
    box.BorderSizePixel = 0
    box.Parent = row
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 5)

    box.FocusLost:Connect(function()
        callback(box.Text)
    end)
    return box
end

-- ==========================================
-- TOP TABS: FISHING | TELEPORT | MISC | AUTO
-- ==========================================
local fishingPage = createTab("Fishing")
local teleportPage = createTab("Teleport")
local miscPage = createTab("Misc")
local autoPage = createTab("Auto")

-- 1. FISHING TAB
local fishSec = createSection(fishingPage, "Fishing Controls")
addToggle(fishSec, "Auto Fish", false, function(v)
    FishingState.AutoFishing = v
    if not v then
        pcall(function()
            VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 0)
        end)
    end
end)
addToggle(fishSec, "Auto Cast", true, function(v)
    FishingState.AutoCast = v
end)
addToggle(fishSec, "Auto Shake", true, function(v)
    FishingState.AutoShake = v
end)
addToggle(fishSec, "Auto Reel", true, function(v)
    FishingState.AutoReel = v
end)

local spooferSec = createSection(fishingPage, "Control Bar & Progress Speed")
addSlider(spooferSec, "Control Bar Size", 0.05, 1, 0.5, 0.05, function(v)
    FishingState.ControlBarSize = v
end)
addToggle(spooferSec, "Control Bar Changer", false, function(v)
    FishingState.ControlBarChangerEnabled = v
end)
addSlider(spooferSec, "Progress Speed", 100, 2000, 100, 10, function(v)
    FishingState.ProgressSpeedValue = (v / 100) + 1
end)
addToggle(spooferSec, "Progress Speed Changer", false, function(v)
    FishingState.ProgressSpeedEnabled = v
end)

-- 2. TELEPORT TAB
local locSec = createSection(teleportPage, "Teleport to Location")
local selectedLoc = LocationNames[1] or ""
addDropdown(locSec, "Select Place", LocationNames, selectedLoc, function(v)
    selectedLoc = v
end)
addButton(locSec, "Teleport to Selected Place", function()
    local char = localPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if hrp and selectedLoc ~= "" and Locations[selectedLoc] then
        hrp.Anchored = true
        hrp.CFrame = Locations[selectedLoc]
        notify("Teleported to " .. selectedLoc)
        task.delay(1, function()
            if hrp and hrp.Parent then
                hrp.Anchored = false
            end
        end)
    else
        notify("Select a valid location first.")
    end
end)

local plrSec = createSection(teleportPage, "Teleport to Player")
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
local playerDropdown = addDropdown(plrSec, "Select Player", getOtherPlayerNames(), "", function(v)
    selectedPlayerName = v
end)
addButton(plrSec, "Refresh Player List", function()
    playerDropdown.SetOptions(getOtherPlayerNames(), "")
    selectedPlayerName = ""
    notify("Player list refreshed.")
end)
addButton(plrSec, "Teleport to Player", function()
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
        notify("Teleported to " .. selectedPlayerName)
        task.delay(1, function()
            if myHrp and myHrp.Parent then
                myHrp.Anchored = false
            end
        end)
    else
        notify("Target player or character not available.")
    end
end)

-- 3. MISC TAB
local miscSec = createSection(miscPage, "Player & World Misc")
addToggle(miscSec, "Full Brightness", false, function(v)
    setFullBrightness(v)
end)
addToggle(miscSec, "Infinite Jump", false, function(v)
    MiscState.InfiniteJump = v
end)
addSlider(miscSec, "Walk Speed", 16, 200, 16, 1, function(v)
    MiscState.WalkSpeed = v
    if MiscState.SpeedEnabled then
        applyWalkSpeed()
    end
end)
addToggle(miscSec, "Speed Changer", false, function(v)
    setSpeedEnabled(v)
end)
addToggle(miscSec, "Noclip", false, function(v)
    setNoclip(v)
end)

-- 4. AUTO TAB
local sellSec = createSection(autoPage, "Auto Sell")
addInput(sellSec, "Sell Interval (s)", "60", function(txt)
    local num = tonumber(txt)
    if num and num > 0 then
        AutoState.SellInterval = num
    end
end)
addToggle(sellSec, "Auto Sell", false, function(v)
    AutoState.AutoSell = v
end)

local appraiseSec = createSection(autoPage, "Auto Appraise")
addDropdown(appraiseSec, "Appraiser Spot", {"Appraiser", "Drowned Appraiser"}, "Appraiser", function(v)
    AutoState.SelectedAppraiser = v
end)
addDropdown(appraiseSec, "Target Tier", {"None", "Shiny", "Sparkling", "Shiny Sparkling"}, "None", function(v)
    AutoState.SelectedTier = v
end)
addDropdown(appraiseSec, "Target Size", {"None", "Big", "Giant"}, "None", function(v)
    AutoState.SelectedSize = v
end)
addDropdown(appraiseSec, "Target Mutation", AppraiseMutations, "None", function(v)
    AutoState.SelectedMutations = {}
    if v and v ~= "" and v ~= "None" then
        AutoState.SelectedMutations[v:lower()] = true
    end
end)
setAppraiseToggleUI = addToggle(appraiseSec, "Auto Appraise", false, function(v)
    setAutoAppraise(v)
end)

-- Select Fishing tab by default
if tabs["Fishing"] then
    tabs["Fishing"].button.MouseButton1Click:Fire()
end

notify("Zer0 hub loaded.")
