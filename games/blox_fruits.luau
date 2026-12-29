--[[
    VXNQR HUB - Dedicated Blox Fruits Module
    PlaceIds: 2753915549 (First Sea), 4442272183 (Second Sea), 7449423635 (Third Sea)
    UniverseId: 994732206
    Built against verified game internals (place 2753915549 FREE Blox Fruits.rbxl):
      - ReplicatedStorage.Remotes.CommF_ / CommE
      - ReplicatedStorage.Modules.Net (RE/RegisterAttack, RE/RegisterHit)
      - workspace._WorldOrigin (Locations, EnemySpawns), workspace.Enemies, workspace.ChestModels
      - LocalPlayer.Data (Level, Beli, Fragments, DevilFruit, Points, Race)
]]

local LoaderCtx = ...

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local VirtualUser = game:GetService("VirtualUser")
local VirtualInputManager = game:GetService("VirtualInputManager")

local LocalPlayer = Players.LocalPlayer
local REPO_BASE = (type(LoaderCtx) == "table" and LoaderCtx.RepoBase)
    or "https://raw.githubusercontent.com/verseplayzxd-droid/vxnqr-hub/main"

local function loadCoreModule(relPath)
    if type(isfile) == "function" and type(readfile) == "function" then
        for _, candidate in ipairs({ "vxnqr-hub/" .. relPath, relPath }) do
            if isfile(candidate) then
                local ok, raw = pcall(readfile, candidate)
                if ok and type(raw) == "string" and #raw > 20 then
                    local fn = loadstring(raw, "=" .. relPath)
                    if type(fn) == "function" then
                        local okM, mod = pcall(fn)
                        if okM and mod then return mod end
                    end
                end
            end
        end
    end
    local url = string.gsub(REPO_BASE, "/+$", "") .. "/" .. relPath
    local okGet, src = pcall(game.HttpGet, game, url)
    if okGet and type(src) == "string" and #src > 20 then
        local fn = loadstring(src, "=" .. relPath)
        if type(fn) == "function" then
            local okM, mod = pcall(fn)
            if okM and mod then return mod end
        end
    end
    return nil
end

local UILib = (type(LoaderCtx) == "table" and LoaderCtx.UI) or loadCoreModule("core/ui.luau")
local IconsMod = (type(LoaderCtx) == "table" and LoaderCtx.Icons) or loadCoreModule("core/icons.luau")
assert(UILib and type(UILib.CreateWindow) == "function", "[VXNQR HUB] core/ui.luau unavailable")

-- State & Config grouped in tables to stay well below Luau's 200-local limit
local Config = {
    AutoFarmLevel = false,
    AutoFarmNearest = false,
    AutoFarmBoss = false,
    SelectedBoss = "The Gorilla King",
    AutoMastery = false,
    MasteryMethod = "Blox Fruit",
    MasteryHpPct = 25,
    AutoChests = false,
    StopOnRareItem = true,
    FastAttack = true,
    AttackDelay = 0.08,
    AttackRange = 55,
    BringMobs = true,
    BringRadius = 260,
    WeaponCategory = "Melee",
    AutoBuso = true,
    AutoKen = false,
    AutoRaceAbility = false,
    AutoStatMelee = false,
    AutoStatDefense = false,
    AutoStatSword = false,
    AutoStatGun = false,
    AutoStatFruit = false,
    StatPointsPerTick = 5,
    AutoRandomFruit = false,
    AutoCollectFruit = false,
    AutoStoreFruit = false,
    AutoBuyFruit = false,
    SnipeFruit = "Kitsune-Kitsune",
    RaidChip = "Flame",
    AutoBuyChip = false,
    AutoStartRaid = false,
    RaidKillAura = false,
    AutoNextIsland = false,
    AutoAwaken = false,
    AutoSeaEvents = false,
    MirageNotify = true,
    FruitESP = false,
    ChestESP = false,
    PlayerESP = false,
    IslandESP = false,
    Fullbright = false,
    NoFog = false,
    WalkOnWater = false,
    AntiAfk = true,
    TweenSpeed = 290,
    FarmYOffset = 22,
    TeamChoice = "Pirates",
    UiTheme = "Rainbow",
    UiOpacity = 68,
}

local State = {
    Running = true,
    Sea = 1,
    SeaName = "First Sea",
    StatusText = "Idle",
    ActiveTween = nil,
    Connections = {},
    EspFolder = nil,
    LastAttack = 0,
    LastMirageAlert = 0,
    SavedFogEnd = Lighting.FogEnd,
    SavedAmbient = Lighting.Ambient,
    SavedBrightness = Lighting.Brightness,
}

-- Detect Sea by PlaceId
if game.PlaceId == 4442272183 then
    State.Sea = 2
    State.SeaName = "Second Sea"
elseif game.PlaceId == 7449423635 then
    State.Sea = 3
    State.SeaName = "Third Sea"
else
    State.Sea = 1
    State.SeaName = "First Sea"
end

-- Core Game Helpers
local Helpers = {}

function Helpers.GetCommF()
    local rem = ReplicatedStorage:FindFirstChild("Remotes")
    return rem and rem:FindFirstChild("CommF_") or nil
end

function Helpers.GetCommE()
    local rem = ReplicatedStorage:FindFirstChild("Remotes")
    return rem and rem:FindFirstChild("CommE") or nil
end

function Helpers.InvokeCommF(...)
    local cf = Helpers.GetCommF()
    if cf and cf:IsA("RemoteFunction") then
        return pcall(cf.InvokeServer, cf, ...)
    end
    return false, "CommF_ missing"
end

function Helpers.FireCommE(...)
    local ce = Helpers.GetCommE()
    if ce and ce:IsA("RemoteEvent") then
        return pcall(ce.FireServer, ce, ...)
    end
    return false
end

function Helpers.GetChar()
    local char = LocalPlayer.Character
    if not char then return nil, nil, nil end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    return char, hrp, hum
end

function Helpers.GetDataValue(name, fallback)
    local data = LocalPlayer:FindFirstChild("Data")
    local valObj = data and data:FindFirstChild(name)
    if valObj then return valObj.Value end
    return fallback
end

function Helpers.FormatNum(n)
    n = tonumber(n) or 0
    if n >= 1e9 then return string.format("%.2fB", n / 1e9)
    elseif n >= 1e6 then return string.format("%.2fM", n / 1e6)
    elseif n >= 1e3 then return string.format("%.1fK", n / 1e3) end
    return tostring(math.floor(n))
end

function Helpers.StopTween()
    if State.ActiveTween then
        pcall(function() State.ActiveTween:Cancel() end)
        State.ActiveTween = nil
    end
end

function Helpers.TweenTo(targetCF)
    local _, hrp = Helpers.GetChar()
    if not hrp or typeof(targetCF) ~= "CFrame" then return end
    local dist = (hrp.Position - targetCF.Position).Magnitude
    if dist < 12 then
        hrp.CFrame = targetCF
        return
    end
    local speed = math.clamp(Config.TweenSpeed, 120, 400)
    local dur = math.max(0.06, dist / speed)
    Helpers.StopTween()
    local tw = TweenService:Create(hrp, TweenInfo.new(dur, Enum.EasingStyle.Linear), { CFrame = targetCF })
    State.ActiveTween = tw
    tw:Play()
    return tw, dur
end

function Helpers.EquipByCategory(cat)
    local char, _, hum = Helpers.GetChar()
    local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
    if not char or not hum or not bp then return nil end

    local wantTooltip = cat
    if cat == "Melee" then wantTooltip = "Melee"
    elseif cat == "Sword" then wantTooltip = "Sword"
    elseif cat == "Gun" then wantTooltip = "Gun"
    elseif cat == "Blox Fruit" then wantTooltip = "Blox Fruit" end

    for _, t in ipairs(char:GetChildren()) do
        if t:IsA("Tool") and t.ToolTip == wantTooltip then
            return t
        end
    end
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") and t.ToolTip == wantTooltip then
            pcall(function() hum:EquipTool(t) end)
            return t
        end
    end
    -- Fallback: equip first tool with a ToolTip
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") and t.ToolTip ~= "" then
            pcall(function() hum:EquipTool(t) end)
            return t
        end
    end
    return char:FindFirstChildOfClass("Tool")
end

function Helpers.EnableBuso()
    local char = LocalPlayer.Character
    if char and not char:FindFirstChild("HasBuso") then
        Helpers.InvokeCommF("Buso")
    end
end

function Helpers.FastAttackNearest()
    local now = os.clock()
    if now - State.LastAttack < Config.AttackDelay then return end
    State.LastAttack = now

    local char, hrp = Helpers.GetChar()
    if not char or not hrp then return end

    local enemiesFolder = Workspace:FindFirstChild("Enemies")
    if not enemiesFolder then return end

    local targets = {}
    for _, mob in ipairs(enemiesFolder:GetChildren()) do
        local mHrp = mob:FindFirstChild("HumanoidRootPart")
        local mHum = mob:FindFirstChildOfClass("Humanoid")
        if mHrp and mHum and mHum.Health > 0 then
            if (mHrp.Position - hrp.Position).Magnitude <= Config.AttackRange then
                table.insert(targets, { mob, mHrp })
            end
        end
    end
    if #targets == 0 then return end

    local netFolder = ReplicatedStorage:FindFirstChild("Modules") and ReplicatedStorage.Modules:FindFirstChild("Net")
    local regAtk = netFolder and netFolder:FindFirstChild("RE/RegisterAttack")
    local regHit = netFolder and netFolder:FindFirstChild("RE/RegisterHit")

    if regAtk and regHit then
        pcall(function()
            regAtk:FireServer(0)
            regHit:FireServer(targets[1][2], targets)
        end)
    else
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton1(Vector2.new(851, 158), Workspace.CurrentCamera.CFrame)
        end)
    end
end

function Helpers.BringEnemiesNear(anchorPos, targetName)
    if not Config.BringMobs then return end
    local enemiesFolder = Workspace:FindFirstChild("Enemies")
    if not enemiesFolder then return end
    for _, mob in ipairs(enemiesFolder:GetChildren()) do
        if (not targetName or mob.Name == targetName) then
            local mHrp = mob:FindFirstChild("HumanoidRootPart")
            local mHum = mob:FindFirstChildOfClass("Humanoid")
            if mHrp and mHum and mHum.Health > 0 then
                if (mHrp.Position - anchorPos).Magnitude <= Config.BringRadius then
                    pcall(function()
                        mHrp.CFrame = CFrame.new(anchorPos)
                        mHrp.CanCollide = false
                        mHrp.Size = Vector3.new(12, 12, 12)
                        mHum.WalkSpeed = 0
                        mHum.JumpPower = 0
                    end)
                end
            end
        end
    end
end

-- Quest Progression Data (Sea 1 / Sea 2 / Sea 3 core progression)
local QUEST_TABLE = {
    -- Sea 1
    { Min = 1,    Max = 9,    Mob = "Bandit",                  Quest = "BanditQuest1",     Idx = 1, QPos = Vector3.new(1059, 17, 1545),    MPos = Vector3.new(1145, 17, 1634) },
    { Min = 10,   Max = 14,   Mob = "Monkey",                  Quest = "JungleQuest",      Idx = 1, QPos = Vector3.new(-1598, 37, 153),    MPos = Vector3.new(-1443, 61, 11) },
    { Min = 15,   Max = 29,   Mob = "Gorilla",                 Quest = "JungleQuest",      Idx = 2, QPos = Vector3.new(-1598, 37, 153),    MPos = Vector3.new(-1248, 8, -456) },
    { Min = 30,   Max = 39,   Mob = "Pirate",                  Quest = "BuggyQuest1",      Idx = 1, QPos = Vector3.new(-1141, 5, 3831),    MPos = Vector3.new(-1103, 14, 3896) },
    { Min = 40,   Max = 59,   Mob = "Brute",                   Quest = "BuggyQuest1",      Idx = 2, QPos = Vector3.new(-1141, 5, 3831),    MPos = Vector3.new(-1140, 15, 4319) },
    { Min = 60,   Max = 74,   Mob = "Desert Bandit",           Quest = "DesertQuest",      Idx = 1, QPos = Vector3.new(894, 6, 4392),      MPos = Vector3.new(924, 6, 4481) },
    { Min = 75,   Max = 89,   Mob = "Desert Officer",          Quest = "DesertQuest",      Idx = 2, QPos = Vector3.new(894, 6, 4392),      MPos = Vector3.new(1608, 9, 4371) },
    { Min = 90,   Max = 99,   Mob = "Snow Bandit",             Quest = "SnowQuest",        Idx = 1, QPos = Vector3.new(1389, 88, -1298),   MPos = Vector3.new(1354, 87, -1394) },
    { Min = 100,  Max = 119,  Mob = "Snowman",                 Quest = "SnowQuest",        Idx = 2, QPos = Vector3.new(1389, 88, -1298),   MPos = Vector3.new(1201, 144, -1550) },
    { Min = 120,  Max = 149,  Mob = "Chief Petty Officer",     Quest = "MarineQuest2",     Idx = 1, QPos = Vector3.new(-5039, 27, 4324),   MPos = Vector3.new(-4881, 22, 4273) },
    { Min = 150,  Max = 174,  Mob = "Sky Bandit",              Quest = "SkyQuest",         Idx = 1, QPos = Vector3.new(-4839, 717, -2619), MPos = Vector3.new(-4953, 295, -2899) },
    { Min = 175,  Max = 189,  Mob = "Dark Master",             Quest = "SkyQuest",         Idx = 2, QPos = Vector3.new(-4839, 717, -2619), MPos = Vector3.new(-5259, 391, -2229) },
    { Min = 190,  Max = 209,  Mob = "Prisoner",                Quest = "PrisonerQuest",    Idx = 1, QPos = Vector3.new(5308, 1, 475),      MPos = Vector3.new(5098, 0, 474) },
    { Min = 210,  Max = 249,  Mob = "Dangerous Prisoner",      Quest = "PrisonerQuest",    Idx = 2, QPos = Vector3.new(5308, 1, 475),      MPos = Vector3.new(5654, 15, 866) },
    { Min = 250,  Max = 274,  Mob = "Toga Warrior",            Quest = "ColosseumQuest",   Idx = 1, QPos = Vector3.new(-1580, 7, -2986),   MPos = Vector3.new(-1820, 51, -2740) },
    { Min = 275,  Max = 299,  Mob = "Gladiator",               Quest = "ColosseumQuest",   Idx = 2, QPos = Vector3.new(-1580, 7, -2986),   MPos = Vector3.new(-1292, 56, -3339) },
    { Min = 300,  Max = 324,  Mob = "Military Soldier",        Quest = "MagmaQuest",       Idx = 1, QPos = Vector3.new(-5313, 10, 8515),   MPos = Vector3.new(-5411, 11, 8454) },
    { Min = 325,  Max = 374,  Mob = "Military Spy",            Quest = "MagmaQuest",       Idx = 2, QPos = Vector3.new(-5313, 10, 8515),   MPos = Vector3.new(-5802, 86, 8828) },
    { Min = 375,  Max = 399,  Mob = "Fishman Warrior",         Quest = "FishmanQuest",     Idx = 1, QPos = Vector3.new(61122, 18, 1569),   MPos = Vector3.new(60878, 18, 1543) },
    { Min = 400,  Max = 449,  Mob = "Fishman Commando",        Quest = "FishmanQuest",     Idx = 2, QPos = Vector3.new(61122, 18, 1569),   MPos = Vector3.new(61922, 18, 1493) },
    { Min = 450,  Max = 474,  Mob = "God's Guard",             Quest = "SkyExp1Quest",     Idx = 1, QPos = Vector3.new(-4721, 843, -1949), MPos = Vector3.new(-4710, 845, -1927) },
    { Min = 475,  Max = 524,  Mob = "Shanda",                  Quest = "SkyExp1Quest",     Idx = 2, QPos = Vector3.new(-7859, 5544, -381), MPos = Vector3.new(-7678, 5566, -497) },
    { Min = 525,  Max = 549,  Mob = "Royal Squad",             Quest = "SkyExp2Quest",     Idx = 1, QPos = Vector3.new(-7906, 5634, -1411), MPos = Vector3.new(-7624, 5637, -1465) },
    { Min = 550,  Max = 624,  Mob = "Royal Soldier",           Quest = "SkyExp2Quest",     Idx = 2, QPos = Vector3.new(-7906, 5634, -1411), MPos = Vector3.new(-7836, 5645, -1790) },
    { Min = 625,  Max = 699,  Mob = "Galley Pirate",           Quest = "FountainQuest",    Idx = 1, QPos = Vector3.new(5259, 37, 4050),    MPos = Vector3.new(5551, 78, 3930) },
    -- Sea 2
    { Min = 700,  Max = 724,  Mob = "Raider",                  Quest = "Area1Quest",       Idx = 1, QPos = Vector3.new(-429, 71, 1836),    MPos = Vector3.new(-728, 52, 2345) },
    { Min = 725,  Max = 774,  Mob = "Mercenary",               Quest = "Area1Quest",       Idx = 2, QPos = Vector3.new(-429, 71, 1836),    MPos = Vector3.new(-1004, 80, 1496) },
    { Min = 775,  Max = 799,  Mob = "Swan Pirate",             Quest = "Area2Quest",       Idx = 1, QPos = Vector3.new(638, 73, 918),      MPos = Vector3.new(1068, 137, 1322) },
    { Min = 800,  Max = 874,  Mob = "Factory Staff",           Quest = "Area2Quest",       Idx = 2, QPos = Vector3.new(632, 73, 918),      MPos = Vector3.new(73, 81, -27) },
    { Min = 875,  Max = 899,  Mob = "Marine Lieutenant",       Quest = "MarineQuest3",     Idx = 1, QPos = Vector3.new(-2440, 73, -3216),  MPos = Vector3.new(-2821, 75, -3070) },
    { Min = 900,  Max = 949,  Mob = "Marine Captain",          Quest = "MarineQuest3",     Idx = 2, QPos = Vector3.new(-2440, 73, -3216),  MPos = Vector3.new(-1861, 80, -3254) },
    { Min = 950,  Max = 999,  Mob = "Zombie",                  Quest = "ZombieQuest",      Idx = 1, QPos = Vector3.new(-5497, 47, -795),   MPos = Vector3.new(-5657, 78, -928) },
    { Min = 1000, Max = 1099, Mob = "Snow Trooper",            Quest = "SnowMountainQuest",Idx = 1, QPos = Vector3.new(609, 401, -5372),   MPos = Vector3.new(549, 427, -5563) },
    { Min = 1100, Max = 1174, Mob = "Lab Subordinate",         Quest = "IceSideQuest",     Idx = 1, QPos = Vector3.new(-6064, 15, -4902),  MPos = Vector3.new(-5707, 15, -4513) },
    { Min = 1175, Max = 1249, Mob = "Magma Ninja",             Quest = "FireSideQuest",    Idx = 1, QPos = Vector3.new(-5428, 15, -5299),  MPos = Vector3.new(-5449, 76, -5808) },
    { Min = 1250, Max = 1324, Mob = "Ship Deckhand",           Quest = "ShipQuest1",       Idx = 1, QPos = Vector3.new(1037, 125, 32911),  MPos = Vector3.new(1212, 150, 33059) },
    { Min = 1325, Max = 1424, Mob = "Arctic Warrior",          Quest = "FrostQuest",       Idx = 1, QPos = Vector3.new(5667, 26, -6486),   MPos = Vector3.new(5966, 62, -6179) },
    { Min = 1425, Max = 1499, Mob = "Sea Soldier",             Quest = "ForgottenQuest",   Idx = 1, QPos = Vector3.new(-3054, 240, -10142),MPos = Vector3.new(-3028, 65, -9775) },
    -- Sea 3
    { Min = 1500, Max = 1574, Mob = "Pirate Millionaire",      Quest = "PiratePortQuest",  Idx = 1, QPos = Vector3.new(-450, 107, 5950),   MPos = Vector3.new(-245, 47, 5584) },
    { Min = 1575, Max = 1699, Mob = "Dragon Crew Warrior",     Quest = "DragonCrewQuest",  Idx = 1, QPos = Vector3.new(6750, 127, -712),   MPos = Vector3.new(6709, 52, -1139) },
    { Min = 1700, Max = 1774, Mob = "Marine Commodore",        Quest = "MarineTreeIsland", Idx = 1, QPos = Vector3.new(2180, 28, -6740),   MPos = Vector3.new(2286, 73, -7157) },
    { Min = 1775, Max = 1899, Mob = "Forest Pirate",           Quest = "DeepForestIsland", Idx = 1, QPos = Vector3.new(-13234, 332, -7625),MPos = Vector3.new(-13274, 332, -7769) },
    { Min = 1900, Max = 2074, Mob = "Reborn Skeleton",         Quest = "HauntedQuest1",    Idx = 1, QPos = Vector3.new(-9479, 142, 5566),  MPos = Vector3.new(-8763, 165, 6159) },
    { Min = 2075, Max = 2199, Mob = "Peanut Scout",            Quest = "NutsIslandQuest",  Idx = 1, QPos = Vector3.new(-2104, 38, -10194), MPos = Vector3.new(-2143, 47, -10029) },
    { Min = 2200, Max = 2299, Mob = "Cookie Crafter",          Quest = "CakeQuest1",       Idx = 1, QPos = Vector3.new(-2021, 37, -12028), MPos = Vector3.new(-2374, 37, -12125) },
    { Min = 2300, Max = 2449, Mob = "Cocoa Warrior",           Quest = "ChocQuest1",       Idx = 1, QPos = Vector3.new(233, 29, -12201),   MPos = Vector3.new(-21, 80, -12352) },
    { Min = 2450, Max = 2600, Mob = "Isle Outlaw",             Quest = "TikiQuest1",       Idx = 1, QPos = Vector3.new(-16547, 61, -173),  MPos = Vector3.new(-16442, 116, -264) },
}

function Helpers.GetQuestForLevel(lvl)
    local best = QUEST_TABLE[1]
    for _, q in ipairs(QUEST_TABLE) do
        if lvl >= q.Min then
            best = q
        end
    end
    return best
end

function Helpers.HasActiveQuest()
    local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    local main = pg and pg:FindFirstChild("Main")
    local qGui = main and main:FindFirstChild("Quest")
    return qGui and qGui.Visible == true
end

local BOSS_LIST = {
    "The Gorilla King", "Bobby", "Yeti", "Mob Leader", "Vice Admiral", "Warden", "Chief Warden",
    "Swan", "Magma Admiral", "Fishman Lord", "Wysper", "Thunder God", "Cyborg", "Saber Expert",
    "Diamond", "Jeremy", "Fajita", "Don Swan", "Smoke Admiral", "Cursed Captain", "Darkbeard",
    "Order", "Awakened Ice Admiral", "Tide Keeper",
    "Stone", "Island Empress", "Kilo Admiral", "Captain Elephant", "Beautiful Pirate",
    "Cake Queen", "Longma", "rip_indra True Form", "Dough King", "Cake Prince", "Soul Reaper"
}

local RAID_CHIPS = {
    "Flame", "Ice", "Quake", "Light", "Dark", "Spider",
    "Rumble", "Magma", "Buddha", "Sand", "Phoenix", "Dough"
}

local FRUIT_LIST = {
    "Rocket-Rocket", "Spin-Spin", "Blade-Blade", "Spring-Spring", "Bomb-Bomb",
    "Smoke-Smoke", "Spike-Spike", "Flame-Flame", "Ice-Ice", "Sand-Sand",
    "Dark-Dark", "Diamond-Diamond", "Light-Light", "Rubber-Rubber", "Ghost-Ghost",
    "Magma-Magma", "Quake-Quake", "Buddha-Buddha", "Love-Love", "Spider-Spider",
    "Sound-Sound", "Phoenix-Phoenix", "Portal-Portal", "Rumble-Rumble", "Pain-Pain",
    "Blizzard-Blizzard", "Gravity-Gravity", "Mammoth-Mammoth", "T-Rex-T-Rex",
    "Dough-Dough", "Shadow-Shadow", "Venom-Venom", "Control-Control",
    "Spirit-Spirit", "Leopard-Leopard", "Kitsune-Kitsune", "Dragon-Dragon"
}

local PROMO_CODES = {
    "KITT_RESET", "Sub2CaptainMaui", "kittgaming", "Sub2Fer999", "Enyu_is_Pro",
    "Magicbus", "JCWK", "Starcodeheo", "Bluxxy", "fudd10_v2", "SUB2GAMERROBOT_EXP1",
    "Sub2NoobMaster123", "Sub2UncleKizaru", "Sub2Daigrock", "Axiore", "TantaiGaming",
    "StrawHatMaine", "Sub2OfficialNoobie", "Fudd10", "Bignews", "TheGreatAce"
}

function Helpers.GetIslandLocations()
    local list = {}
    local seen = {}
    local wo = Workspace:FindFirstChild("_WorldOrigin")
    local locs = wo and wo:FindFirstChild("Locations")
    if locs then
        for _, v in ipairs(locs:GetChildren()) do
            if not seen[v.Name] and (v:IsA("BasePart") or v:IsA("Model")) then
                seen[v.Name] = true
                table.insert(list, v.Name)
            end
        end
    end
    if #list == 0 then
        list = { "Starter Island", "Jungle", "Pirate Village", "Desert", "Frozen Village", "Marine Fortress", "Skylands", "Prison", "Colosseum", "Magma Village", "Fountain City" }
    end
    table.sort(list)
    return list
end

-- Build VXNQR UI v2.6 Window
local Window = UILib.CreateWindow({
    Title = "VXNQR HUB",
    SubTitle = "Blox Fruits  |  " .. State.SeaName,
    Theme = Config.UiTheme,
    Opacity = Config.UiOpacity,
    Transparent = true,
    ToggleKey = Enum.KeyCode.RightControl,
    Icons = IconsMod,
    RepoBase = REPO_BASE,
    CustomPfp = "assets/vxnqr_pfp.png",
})

-- Tabs
local FarmTab   = Window:CreateTab({ Name = "Farm",     Icon = "farm",     Category = "MAIN" })
local CombatTab = Window:CreateTab({ Name = "Combat",   Icon = "zap",      Category = "MAIN" })
local FruitTab  = Window:CreateTab({ Name = "Fruits",   Icon = "sparkles", Category = "ITEMS & RAIDS" })
local TravelTab = Window:CreateTab({ Name = "Travel",   Icon = "compass",  Category = "WORLD" })
local VisualTab = Window:CreateTab({ Name = "Visuals",  Icon = "eye",      Category = "WORLD" })
local ConfigTab = Window:CreateTab({ Name = "Settings", Icon = "settings", Category = "SYSTEM" })

-- ========================
-- TAB 1: FARM (KPI + AUTO)
-- ========================
local kpiLevel = FarmTab:AddStatCard({ Title = "Level", Value = "1", Subtext = State.SeaName, Color = "Accent" })
local kpiBeli  = FarmTab:AddStatCard({ Title = "Beli", Value = "$0", Subtext = "Cash balance", Color = "Success" })
local kpiFrags = FarmTab:AddStatCard({ Title = "Fragments", Value = "0", Subtext = "Raid currency", Color = "Warning" })
local kpiState = FarmTab:AddStatCard({ Title = "Status", Value = "Idle", Subtext = "Ready", Color = "Default" })

local FarmSec = FarmTab:CreateSection({ Name = "Auto Farm Level & Mobs", Column = "Left" })
FarmSec:AddToggle({
    Name = "Auto Farm Level",
    Description = "Accepts level quest, tweens safely, brings mobs & fast attacks",
    Default = false,
    Callback = function(v)
        Config.AutoFarmLevel = v
        if not v then Helpers.StopTween() end
    end,
})
FarmSec:AddToggle({
    Name = "Auto Farm Nearest Mob",
    Default = false,
    Callback = function(v)
        Config.AutoFarmNearest = v
        if not v then Helpers.StopTween() end
    end,
})
FarmSec:AddDropdown({
    Name = "Select Weapon",
    Values = { "Melee", "Sword", "Blox Fruit", "Gun" },
    Default = "Melee",
    Callback = function(v) Config.WeaponCategory = v end,
})
FarmSec:AddToggle({
    Name = "Auto Farm Selected Boss",
    Default = false,
    Callback = function(v)
        Config.AutoFarmBoss = v
        if not v then Helpers.StopTween() end
    end,
})
FarmSec:AddDropdown({
    Name = "Boss Target",
    Values = BOSS_LIST,
    Default = Config.SelectedBoss,
    Callback = function(v) Config.SelectedBoss = v end,
})

local MasterySec = FarmTab:CreateSection({ Name = "Mastery & Chests", Column = "Right" })
MasterySec:AddToggle({
    Name = "Auto Farm Mastery",
    Description = "Weakens mobs with Melee, finishes with Fruit/Gun/Sword",
    Default = false,
    Callback = function(v) Config.AutoMastery = v end,
})
MasterySec:AddDropdown({
    Name = "Mastery Weapon",
    Values = { "Blox Fruit", "Gun", "Sword" },
    Default = "Blox Fruit",
    Callback = function(v) Config.MasteryMethod = v end,
})
MasterySec:AddSlider({
    Name = "Kill Threshold (%)",
    Min = 10, Max = 60, Step = 5, Default = 25, Suffix = "%",
    Callback = function(v) Config.MasteryHpPct = v end,
})
MasterySec:AddToggle({
    Name = "Auto Collect Chests",
    Default = false,
    Callback = function(v)
        Config.AutoChests = v
        if not v then Helpers.StopTween() end
    end,
})
MasterySec:AddToggle({
    Name = "Stop Chest Farm on Rare Drop",
    Description = "Pauses on God's Chalice or Fist of Darkness",
    Default = true,
    Callback = function(v) Config.StopOnRareItem = v end,
})

-- ========================
-- TAB 2: COMBAT & STATS
-- ========================
local AtkSec = CombatTab:CreateSection({ Name = "Combat & Buffs", Column = "Left" })
AtkSec:AddToggle({
    Name = "Fast Attack (Net)",
    Default = true,
    Callback = function(v) Config.FastAttack = v end,
})
AtkSec:AddSlider({
    Name = "Fast Attack Delay",
    Min = 0.03, Max = 0.30, Step = 0.01, Default = 0.08, Suffix = "s",
    Callback = function(v) Config.AttackDelay = v end,
})
AtkSec:AddToggle({
    Name = "Bring Mobs (Magnet)",
    Default = true,
    Callback = function(v) Config.BringMobs = v end,
})
AtkSec:AddSlider({
    Name = "Bring Radius",
    Min = 80, Max = 350, Step = 10, Default = 260, Suffix = "m",
    Callback = function(v) Config.BringRadius = v end,
})
AtkSec:AddToggle({
    Name = "Auto Buso Haki",
    Default = true,
    Callback = function(v) Config.AutoBuso = v end,
})
AtkSec:AddToggle({
    Name = "Auto Race V3 / V4 Ability",
    Default = false,
    Callback = function(v) Config.AutoRaceAbility = v end,
})

local StatSec = CombatTab:CreateSection({ Name = "Auto Stats & Codes", Column = "Right" })
StatSec:AddToggle({ Name = "Auto Melee", Default = false, Callback = function(v) Config.AutoStatMelee = v end })
StatSec:AddToggle({ Name = "Auto Defense", Default = false, Callback = function(v) Config.AutoStatDefense = v end })
StatSec:AddToggle({ Name = "Auto Sword", Default = false, Callback = function(v) Config.AutoStatSword = v end })
StatSec:AddToggle({ Name = "Auto Gun", Default = false, Callback = function(v) Config.AutoStatGun = v end })
StatSec:AddToggle({ Name = "Auto Blox Fruit", Default = false, Callback = function(v) Config.AutoStatFruit = v end })
StatSec:AddSlider({
    Name = "Points Per Tick",
    Min = 1, Max = 25, Step = 1, Default = 5,
    Callback = function(v) Config.StatPointsPerTick = v end,
})
StatSec:AddButton({
    Name = "Redeem All Promo Codes",
    Description = "Claims 2x EXP & stat reset codes automatically",
    Callback = function()
        task.spawn(function()
            local rem = ReplicatedStorage:FindFirstChild("Remotes")
            local redeem = rem and rem:FindFirstChild("Redeem")
            local count = 0
            for _, code in ipairs(PROMO_CODES) do
                if redeem and redeem:IsA("RemoteFunction") then
                    pcall(redeem.InvokeServer, redeem, code)
                else
                    Helpers.InvokeCommF("RedeemCode", code)
                end
                count += 1
                task.wait(0.15)
            end
            Window:Notify({ Title = "Codes", Content = "Processed " .. count .. " Blox Fruits codes.", Duration = 3 })
        end)
    end,
})

-- ========================
-- TAB 3: FRUITS & RAIDS
-- ========================
local FruitSec = FruitTab:CreateSection({ Name = "Devil Fruits", Column = "Left" })
FruitSec:AddToggle({
    Name = "Auto Random Fruit (Gacha)",
    Default = false,
    Callback = function(v) Config.AutoRandomFruit = v end,
})
FruitSec:AddToggle({
    Name = "Auto Collect Dropped Fruits",
    Default = false,
    Callback = function(v) Config.AutoCollectFruit = v end,
})
FruitSec:AddToggle({
    Name = "Auto Store Fruits",
    Default = false,
    Callback = function(v) Config.AutoStoreFruit = v end,
})
FruitSec:AddDropdown({
    Name = "Fruit Sniper Target",
    Values = FRUIT_LIST,
    Default = Config.SnipeFruit,
    Callback = function(v) Config.SnipeFruit = v end,
})
FruitSec:AddToggle({
    Name = "Auto Buy Sniped Fruit",
    Default = false,
    Callback = function(v) Config.AutoBuyFruit = v end,
})
FruitSec:AddButton({
    Name = "Buy Random Fruit Now",
    Callback = function()
        local ok, res = Helpers.InvokeCommF("Cousin", "Buy")
        Window:Notify({ Title = "Fruit Gacha", Content = ok and tostring(res or "Rolled!") or "Failed to roll", Duration = 3 })
    end,
})

local RaidSec = FruitTab:CreateSection({ Name = "Raids & Awakening", Column = "Right" })
RaidSec:AddDropdown({
    Name = "Raid Chip",
    Values = RAID_CHIPS,
    Default = "Flame",
    Callback = function(v) Config.RaidChip = v end,
})
RaidSec:AddToggle({
    Name = "Auto Buy Raid Chip",
    Default = false,
    Callback = function(v) Config.AutoBuyChip = v end,
})
RaidSec:AddToggle({
    Name = "Auto Start Raid",
    Default = false,
    Callback = function(v) Config.AutoStartRaid = v end,
})
RaidSec:AddToggle({
    Name = "Raid Kill Aura",
    Default = false,
    Callback = function(v) Config.RaidKillAura = v end,
})
RaidSec:AddToggle({
    Name = "Auto Next Raid Island",
    Default = false,
    Callback = function(v) Config.AutoNextIsland = v end,
})
RaidSec:AddToggle({
    Name = "Auto Awaken Fruit",
    Default = false,
    Callback = function(v) Config.AutoAwaken = v end,
})

-- ========================
-- TAB 4: SEA & TRAVEL
-- ========================
local IslandSec = TravelTab:CreateSection({ Name = "Islands & Sea Travel", Column = "Left" })
local islandChoices = Helpers.GetIslandLocations()
local selectedIsland = islandChoices[1]
IslandSec:AddDropdown({
    Name = "Select Island",
    Values = islandChoices,
    Default = selectedIsland,
    Callback = function(v) selectedIsland = v end,
})
IslandSec:AddButton({
    Name = "Tween To Selected Island",
    Callback = function()
        local wo = Workspace:FindFirstChild("_WorldOrigin")
        local locs = wo and wo:FindFirstChild("Locations")
        local target = locs and locs:FindFirstChild(selectedIsland)
        if target then
            local cf = target:IsA("BasePart") and target.CFrame or target:GetPivot()
            Helpers.TweenTo(cf + Vector3.new(0, 12, 0))
            Window:Notify({ Title = "Travel", Content = "Tweening to " .. selectedIsland, Duration = 2.5 })
        end
    end,
})
IslandSec:AddButton({
    Name = "Stop Current Tween",
    Callback = function()
        Helpers.StopTween()
        Window:Notify({ Title = "Travel", Content = "Tween stopped", Duration = 2 })
    end,
})
IslandSec:AddButton({ Name = "Teleport First Sea", Callback = function() Helpers.InvokeCommF("TravelMain") end })
IslandSec:AddButton({ Name = "Teleport Second Sea", Callback = function() Helpers.InvokeCommF("TravelDressrosa") end })
IslandSec:AddButton({ Name = "Teleport Third Sea", Callback = function() Helpers.InvokeCommF("TravelZou") end })

local ShopSec = TravelTab:CreateSection({ Name = "Abilities & Fighting Styles", Column = "Right" })
ShopSec:AddButton({ Name = "Buy Geppo (Air Jump)", Callback = function() Helpers.InvokeCommF("BuyHaki", "Geppo") end })
ShopSec:AddButton({ Name = "Buy Buso Haki", Callback = function() Helpers.InvokeCommF("BuyHaki", "Buso") end })
ShopSec:AddButton({ Name = "Buy Soru (Flash Step)", Callback = function() Helpers.InvokeCommF("BuyHaki", "Soru") end })
ShopSec:AddButton({ Name = "Buy Ken Haki (Instinct)", Callback = function() Helpers.InvokeCommF("KenTalk", "Buy") end })
ShopSec:AddButton({ Name = "Buy Superhuman", Callback = function() Helpers.InvokeCommF("BuySuperhuman") end })
ShopSec:AddButton({ Name = "Buy Godhuman", Callback = function() Helpers.InvokeCommF("BuyGodhuman") end })

-- ========================
-- TAB 5: VISUALS & MISC
-- ========================
local EspSec = VisualTab:CreateSection({ Name = "World & Player ESP", Column = "Left" })
EspSec:AddToggle({ Name = "Devil Fruit ESP", Default = false, Callback = function(v) Config.FruitESP = v end })
EspSec:AddToggle({ Name = "Chest ESP", Default = false, Callback = function(v) Config.ChestESP = v end })
EspSec:AddToggle({ Name = "Player ESP", Default = false, Callback = function(v) Config.PlayerESP = v end })
EspSec:AddToggle({ Name = "Island ESP", Default = false, Callback = function(v) Config.IslandESP = v end })

local MiscSec = VisualTab:CreateSection({ Name = "World & Utility", Column = "Right" })
MiscSec:AddToggle({
    Name = "Fullbright",
    Default = false,
    Callback = function(v)
        Config.Fullbright = v
        if not v then
            Lighting.Brightness = State.SavedBrightness
            Lighting.Ambient = State.SavedAmbient
        end
    end,
})
MiscSec:AddToggle({
    Name = "Remove Fog",
    Default = false,
    Callback = function(v)
        Config.NoFog = v
        if not v then Lighting.FogEnd = State.SavedFogEnd end
    end,
})
MiscSec:AddToggle({
    Name = "Walk On Water",
    Default = false,
    Callback = function(v)
        Config.WalkOnWater = v
        local map = Workspace:FindFirstChild("Map")
        local wb = map and map:FindFirstChild("WaterBase-Plane")
        if wb and wb:IsA("BasePart") then
            wb.Size = v and Vector3.new(1000, 112, 1000) or Vector3.new(1000, 80, 1000)
        end
    end,
})
MiscSec:AddToggle({ Name = "Auto Sea Events", Default = false, Callback = function(v) Config.AutoSeaEvents = v end })
MiscSec:AddToggle({ Name = "Mirage / Full Moon Alert", Default = true, Callback = function(v) Config.MirageNotify = v end })
MiscSec:AddToggle({ Name = "Anti-AFK", Default = true, Callback = function(v) Config.AntiAfk = v end })

-- ========================
-- TAB 6: SETTINGS
-- ========================
local TuneSec = ConfigTab:CreateSection({ Name = "Farm & Safety Tuning", Column = "Left" })
TuneSec:AddSlider({
    Name = "Tween Speed",
    Min = 150, Max = 380, Step = 10, Default = 290,
    Callback = function(v) Config.TweenSpeed = v end,
})
TuneSec:AddSlider({
    Name = "Farm Hover Y Offset",
    Min = 10, Max = 40, Step = 2, Default = 22,
    Callback = function(v) Config.FarmYOffset = v end,
})
TuneSec:AddDropdown({
    Name = "Join Team",
    Values = { "Pirates", "Marines" },
    Default = "Pirates",
    Callback = function(v)
        Config.TeamChoice = v
        Helpers.InvokeCommF("SetTeam", v)
    end,
})

local UiSec = ConfigTab:CreateSection({ Name = "VXNQR Interface", Column = "Right" })
UiSec:AddDropdown({
    Name = "Theme",
    Values = { "Rainbow", "Obsidian", "Graphite", "Tokyo Night", "Nord", "Catppuccin", "Dracula", "Mint", "Jester", "Gruvbox" },
    Default = Config.UiTheme,
    Callback = function(v) Window:SetTheme(v) end,
})
UiSec:AddSlider({
    Name = "Glass Opacity (%)",
    Min = 40, Max = 100, Step = 2, Default = Config.UiOpacity, Suffix = "%",
    Callback = function(v) Window:SetOpacity(v) end,
})
UiSec:AddButton({
    Name = "Unload VXNQR HUB",
    Callback = function() Window:Destroy() end,
})

-- ========================
-- BACKGROUND LOOPS
-- ========================

-- Noclip & Hover Stabilizer while tweening/farming
table.insert(State.Connections, RunService.Stepped:Connect(function()
    if not State.Running then return end
    local isActive = Config.AutoFarmLevel or Config.AutoFarmNearest or Config.AutoFarmBoss
        or Config.AutoChests or Config.RaidKillAura or Config.AutoNextIsland or State.ActiveTween ~= nil
    if isActive then
        local char = LocalPlayer.Character
        if char then
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") and p.CanCollide then
                    p.CanCollide = false
                end
            end
        end
    end
    if Config.Fullbright then
        Lighting.Brightness = 2.5
        Lighting.Ambient = Color3.fromRGB(190, 190, 190)
    end
    if Config.NoFog then
        Lighting.FogEnd = 1e6
    end
end))

-- Anti-AFK
table.insert(State.Connections, LocalPlayer.Idled:Connect(function()
    if State.Running and Config.AntiAfk then
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
    end
end))

-- Main Farm Loop
task.spawn(function()
    while State.Running do
        task.wait(0.08)
        if Config.AutoBuso then Helpers.EnableBuso() end

        if Config.AutoFarmLevel then
            local lvl = Helpers.GetDataValue("Level", 1)
            local q = Helpers.GetQuestForLevel(lvl)
            if not Helpers.HasActiveQuest() then
                State.StatusText = "Getting Quest: " .. q.Mob
                Helpers.TweenTo(CFrame.new(q.QPos + Vector3.new(0, 6, 0)))
                local _, hrp = Helpers.GetChar()
                if hrp and (hrp.Position - q.QPos).Magnitude < 25 then
                    Helpers.InvokeCommF("StartQuest", q.Quest, q.Idx)
                    task.wait(0.25)
                end
            else
                local enemiesFolder = Workspace:FindFirstChild("Enemies")
                local foundMob = nil
                if enemiesFolder then
                    for _, m in ipairs(enemiesFolder:GetChildren()) do
                        local mHum = m:FindFirstChildOfClass("Humanoid")
                        local mHrp = m:FindFirstChild("HumanoidRootPart")
                        if m.Name == q.Mob and mHum and mHum.Health > 0 and mHrp then
                            foundMob = m
                            break
                        end
                    end
                end
                if foundMob then
                    local mHrp = foundMob:FindFirstChild("HumanoidRootPart")
                    local mHum = foundMob:FindFirstChildOfClass("Humanoid")
                    State.StatusText = "Farming: " .. q.Mob
                    local hoverCF = CFrame.new(mHrp.Position + Vector3.new(0, Config.FarmYOffset, 0))
                    Helpers.TweenTo(hoverCF)
                    Helpers.BringEnemiesNear(mHrp.Position, q.Mob)
                    if Config.AutoMastery and mHum.MaxHealth > 0 and (mHum.Health / mHum.MaxHealth) * 100 <= Config.MasteryHpPct then
                        Helpers.EquipByCategory(Config.MasteryMethod)
                        pcall(function()
                            for _, key in ipairs({ Enum.KeyCode.Z, Enum.KeyCode.X, Enum.KeyCode.C }) do
                                VirtualInputManager:SendKeyEvent(true, key, false, game)
                                VirtualInputManager:SendKeyEvent(false, key, false, game)
                            end
                        end)
                    else
                        Helpers.EquipByCategory(Config.WeaponCategory)
                    end
                    if Config.FastAttack then Helpers.FastAttackNearest() end
                else
                    State.StatusText = "Waiting Spawn: " .. q.Mob
                    Helpers.TweenTo(CFrame.new(q.MPos + Vector3.new(0, Config.FarmYOffset, 0)))
                end
            end

        elseif Config.AutoFarmBoss then
            local enemiesFolder = Workspace:FindFirstChild("Enemies")
            local boss = nil
            if enemiesFolder then
                for _, m in ipairs(enemiesFolder:GetChildren()) do
                    local mHum = m:FindFirstChildOfClass("Humanoid")
                    if m.Name == Config.SelectedBoss and mHum and mHum.Health > 0 and m:FindFirstChild("HumanoidRootPart") then
                        boss = m
                        break
                    end
                end
            end
            if boss then
                local bHrp = boss.HumanoidRootPart
                State.StatusText = "Boss: " .. Config.SelectedBoss
                Helpers.TweenTo(CFrame.new(bHrp.Position + Vector3.new(0, Config.FarmYOffset, 0)))
                Helpers.EquipByCategory(Config.WeaponCategory)
                if Config.FastAttack then Helpers.FastAttackNearest() end
            else
                State.StatusText = "Boss Missing: " .. Config.SelectedBoss
            end

        elseif Config.AutoFarmNearest then
            local _, hrp = Helpers.GetChar()
            local enemiesFolder = Workspace:FindFirstChild("Enemies")
            local nearest, bestDist = nil, 2500
            if hrp and enemiesFolder then
                for _, m in ipairs(enemiesFolder:GetChildren()) do
                    local mHrp = m:FindFirstChild("HumanoidRootPart")
                    local mHum = m:FindFirstChildOfClass("Humanoid")
                    if mHrp and mHum and mHum.Health > 0 then
                        local d = (mHrp.Position - hrp.Position).Magnitude
                        if d < bestDist then
                            bestDist = d
                            nearest = m
                        end
                    end
                end
            end
            if nearest then
                local mHrp = nearest.HumanoidRootPart
                State.StatusText = "Nearest: " .. nearest.Name
                Helpers.TweenTo(CFrame.new(mHrp.Position + Vector3.new(0, Config.FarmYOffset, 0)))
                Helpers.BringEnemiesNear(mHrp.Position, nearest.Name)
                Helpers.EquipByCategory(Config.WeaponCategory)
                if Config.FastAttack then Helpers.FastAttackNearest() end
            end

        elseif Config.AutoChests then
            local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
            local char = LocalPlayer.Character
            local hasRare = false
            if Config.StopOnRareItem then
                for _, box in ipairs({ bp, char }) do
                    if box and (box:FindFirstChild("God's Chalice") or box:FindFirstChild("Fist of Darkness")) then
                        hasRare = true
                        break
                    end
                end
            end
            if hasRare then
                Config.AutoChests = false
                State.StatusText = "Rare Item Found!"
                Window:Notify({ Title = "Chest Farm Paused", Content = "Rare item detected in inventory!", Duration = 5 })
            else
                local chestFolder = Workspace:FindFirstChild("ChestModels")
                local _, hrp = Helpers.GetChar()
                local bestChest, bestDist = nil, math.huge
                if chestFolder and hrp then
                    for _, c in ipairs(chestFolder:GetChildren()) do
                        if c:IsA("Model") or c:IsA("BasePart") then
                            local pos = c:IsA("BasePart") and c.Position or c:GetPivot().Position
                            local d = (pos - hrp.Position).Magnitude
                            if d < bestDist then
                                bestDist = d
                                bestChest = pos
                            end
                        end
                    end
                end
                if bestChest then
                    State.StatusText = "Collecting Chests"
                    Helpers.TweenTo(CFrame.new(bestChest + Vector3.new(0, 3, 0)))
                end
            end

        elseif Config.RaidKillAura or Config.AutoNextIsland then
            local enemiesFolder = Workspace:FindFirstChild("Enemies")
            if Config.RaidKillAura and enemiesFolder then
                local anyMob = nil
                for _, m in ipairs(enemiesFolder:GetChildren()) do
                    local mHrp = m:FindFirstChild("HumanoidRootPart")
                    local mHum = m:FindFirstChildOfClass("Humanoid")
                    if mHrp and mHum and mHum.Health > 0 then
                        anyMob = m
                        break
                    end
                end
                if anyMob then
                    State.StatusText = "Raid Combat"
                    Helpers.TweenTo(CFrame.new(anyMob.HumanoidRootPart.Position + Vector3.new(0, Config.FarmYOffset, 0)))
                    Helpers.BringEnemiesNear(anyMob.HumanoidRootPart.Position)
                    Helpers.EquipByCategory(Config.WeaponCategory)
                    if Config.FastAttack then Helpers.FastAttackNearest() end
                elseif Config.AutoNextIsland then
                    local locs = Workspace:FindFirstChild("_WorldOrigin") and Workspace._WorldOrigin:FindFirstChild("Locations")
                    if locs then
                        for i = 5, 1, -1 do
                            local isl = locs:FindFirstChild("Island " .. i)
                            if isl then
                                State.StatusText = "Raid Island " .. i
                                local cf = isl:IsA("BasePart") and isl.CFrame or isl:GetPivot()
                                Helpers.TweenTo(cf + Vector3.new(0, 45, 0))
                                break
                            end
                        end
                    end
                end
            end
        else
            State.StatusText = "Idle"
        end
    end
end)

-- Secondary Loop: Stats, Fruits, Raids, Mirage, KPI HUD
task.spawn(function()
    while State.Running do
        task.wait(0.8)

        -- Update KPI Strip
        local lvl = Helpers.GetDataValue("Level", 1)
        local beli = Helpers.GetDataValue("Beli", 0)
        local frags = Helpers.GetDataValue("Fragments", 0)
        kpiLevel:SetValue(tostring(lvl))
        kpiBeli:SetValue("$" .. Helpers.FormatNum(beli))
        kpiFrags:SetValue(Helpers.FormatNum(frags))
        kpiState:SetValue(State.StatusText)

        -- Auto Stats
        local pts = tonumber(Helpers.GetDataValue("Points", 0)) or 0
        if pts > 0 then
            local amt = math.min(pts, Config.StatPointsPerTick)
            if Config.AutoStatMelee then Helpers.InvokeCommF("AddPoint", "Melee", amt) end
            if Config.AutoStatDefense then Helpers.InvokeCommF("AddPoint", "Defense", amt) end
            if Config.AutoStatSword then Helpers.InvokeCommF("AddPoint", "Sword", amt) end
            if Config.AutoStatGun then Helpers.InvokeCommF("AddPoint", "Gun", amt) end
            if Config.AutoStatFruit then Helpers.InvokeCommF("AddPoint", "Demon Fruit", amt) end
        end

        -- Auto Race Ability
        if Config.AutoRaceAbility then
            Helpers.FireCommE("ActivateAbility")
        end

        -- Auto Random Fruit / Buy / Store / Collect
        if Config.AutoRandomFruit then
            Helpers.InvokeCommF("Cousin", "Buy")
        end
        if Config.AutoBuyFruit then
            Helpers.InvokeCommF("PurchaseRawFruit", Config.SnipeFruit, false)
        end
        if Config.AutoCollectFruit then
            local _, hrp = Helpers.GetChar()
            if hrp then
                for _, obj in ipairs(Workspace:GetChildren()) do
                    if (obj:IsA("Tool") or obj:IsA("Model")) and string.find(obj.Name, "Fruit") then
                        local handle = obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart")
                        if handle then
                            Helpers.TweenTo(handle.CFrame)
                        end
                    end
                end
            end
        end
        if Config.AutoStoreFruit then
            local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
            local char = LocalPlayer.Character
            for _, box in ipairs({ bp, char }) do
                if box then
                    for _, item in ipairs(box:GetChildren()) do
                        if item:IsA("Tool") and string.find(item.Name, "Fruit") then
                            local orig = item:GetAttribute("OriginalName") or item.Name
                            Helpers.InvokeCommF("StoreFruit", orig, item)
                        end
                    end
                end
            end
        end

        -- Auto Raids & Awaken
        if Config.AutoBuyChip then
            Helpers.InvokeCommF("RaidsNpc", "Select", Config.RaidChip)
        end
        if Config.AutoStartRaid then
            local chip = (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Microchip"))
                or (LocalPlayer:FindFirstChildOfClass("Backpack") and LocalPlayer:FindFirstChildOfClass("Backpack"):FindFirstChild("Microchip"))
            if not chip then
                Helpers.InvokeCommF("RaidsNpc", "Select", Config.RaidChip)
            end
            Helpers.InvokeCommF("RaidsNpc", "Start")
        end
        if Config.AutoAwaken then
            Helpers.InvokeCommF("Awakener", "Awaken")
        end

        -- Mirage Notify
        if Config.MirageNotify and (os.clock() - State.LastMirageAlert > 45) then
            local locs = Workspace:FindFirstChild("_WorldOrigin") and Workspace._WorldOrigin:FindFirstChild("Locations")
            if locs and locs:FindFirstChild("Mirage Island") then
                State.LastMirageAlert = os.clock()
                Window:Notify({ Title = "Mirage Island", Content = "Mirage Island has spawned!", Duration = 6 })
            end
        end
    end
end)

-- Lightweight ESP Loop
task.spawn(function()
    local guiParent = LocalPlayer:FindFirstChildOfClass("PlayerGui") or Workspace
    local folder = Instance.new("Folder")
    folder.Name = "VXNQR_BF_ESP"
    folder.Parent = guiParent
    State.EspFolder = folder

    local function clearEsp()
        for _, c in ipairs(folder:GetChildren()) do c:Destroy() end
    end

    local function makeTag(adornee, text, col)
        local bb = Instance.new("BillboardGui")
        bb.Adornee = adornee
        bb.Size = UDim2.fromOffset(180, 32)
        bb.AlwaysOnTop = true
        bb.MaxDistance = 8000
        bb.Parent = folder
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.fromScale(1, 1)
        lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 12
        lbl.TextColor3 = col
        lbl.TextStrokeTransparency = 0.25
        lbl.Text = text
        lbl.Parent = bb
    end

    while State.Running do
        task.wait(1.2)
        clearEsp()
        local _, hrp = Helpers.GetChar()
        if not hrp then continue end

        if Config.FruitESP then
            for _, obj in ipairs(Workspace:GetChildren()) do
                if (obj:IsA("Tool") or obj:IsA("Model")) and string.find(obj.Name, "Fruit") then
                    local part = obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart")
                    if part then
                        local d = math.floor((part.Position - hrp.Position).Magnitude)
                        makeTag(part, obj.Name .. " [" .. d .. "m]", Color3.fromRGB(255, 95, 140))
                    end
                end
            end
        end

        if Config.ChestESP then
            local cf = Workspace:FindFirstChild("ChestModels")
            if cf then
                for _, c in ipairs(cf:GetChildren()) do
                    local part = c:IsA("BasePart") and c or c:FindFirstChildWhichIsA("BasePart")
                    if part then
                        local d = math.floor((part.Position - hrp.Position).Magnitude)
                        if d <= 2500 then
                            makeTag(part, c.Name .. " [" .. d .. "m]", Color3.fromRGB(250, 204, 21))
                        end
                    end
                end
            end
        end

        if Config.PlayerESP then
            for _, pl in ipairs(Players:GetPlayers()) do
                if pl ~= LocalPlayer and pl.Character and pl.Character:FindFirstChild("Head") then
                    local d = math.floor((pl.Character.Head.Position - hrp.Position).Magnitude)
                    local plData = pl:FindFirstChild("Data")
                    local plLvl = plData and plData:FindFirstChild("Level") and plData.Level.Value or "?"
                    makeTag(pl.Character.Head, pl.Name .. " [Lv." .. tostring(plLvl) .. " | " .. d .. "m]", Color3.fromRGB(96, 165, 250))
                end
            end
        end

        if Config.IslandESP then
            local wo = Workspace:FindFirstChild("_WorldOrigin")
            local locs = wo and wo:FindFirstChild("Locations")
            if locs then
                for _, isl in ipairs(locs:GetChildren()) do
                    local part = isl:IsA("BasePart") and isl or isl:FindFirstChildWhichIsA("BasePart")
                    if part then
                        local d = math.floor((part.Position - hrp.Position).Magnitude)
                        makeTag(part, isl.Name .. " [" .. d .. "m]", Color3.fromRGB(74, 222, 128))
                    end
                end
            end
        end
    end
end)

Window:OnUnload(function()
    State.Running = false
    Helpers.StopTween()
    for _, c in ipairs(State.Connections) do
        pcall(function() c:Disconnect() end)
    end
    if State.EspFolder then
        pcall(function() State.EspFolder:Destroy() end)
    end
    Lighting.FogEnd = State.SavedFogEnd
    Lighting.Brightness = State.SavedBrightness
    Lighting.Ambient = State.SavedAmbient
end)

Window:Notify({
    Title = "VXNQR HUB  |  Blox Fruits",
    Content = "Loaded " .. State.SeaName .. " module successfully.",
    Duration = 4,
})
