--[[
    VXNQR HUB - Dedicated Blox Fruits Module (125+ Features)
    PlaceIds: 2753915549 (First Sea), 4442272183 (Second Sea), 7449423635 (Third Sea)
    UniverseId: 994732206
    Built & verified against live Blox Fruits internals and saved .rbxl:
      - ReplicatedStorage.Modules.Net (Virtual XOR remotes: RegisterAttack, RegisterHit, GachaNetworkRF, RequestFruitStockForecast)
      - ReplicatedStorage.GuideModule + GuideModule.GuideData (Data.QuestData, abandonQuest)
      - ReplicatedStorage.Quests + workspace._WorldOrigin.EnemySpawns / Locations
      - ReplicatedStorage.Remotes (CommF_, CommE, Redeem, QuestUpdate)
      - CollectionService:_ChestTagged + workspace.ChestModels + workspace.SeaBeasts
]]

local LoaderCtx = ...

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")
local CollectionService = game:GetService("CollectionService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local VirtualUser = game:GetService("VirtualUser")
local VirtualInputManager = game:GetService("VirtualInputManager")

local LocalPlayer = Players.LocalPlayer
if type(getgenv) == "function" and type(getgenv().VXNQR_BF_STOP) == "function" then
    pcall(getgenv().VXNQR_BF_STOP)
end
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

-- All config & runtime state grouped cleanly (under Luau 200-local cap)
local Config = {
    -- Farm
    AutoFarmLevel = false,
    AutoFarmNearest = false,
    AutoFarmSelectedMob = false,
    SelectedMob = "Bandit",
    AutoFarmBoss = false,
    AutoFarmAllBosses = false,
    AutoHopBoss = false,
    SelectedBoss = "The Gorilla King",
    AutoFarmBones = false,
    AutoFarmCakePrince = false,
    AutoFarmEctoplasm = false,
    AutoFarmFactory = false,
    AutoFarmPirateRaid = false,
    AutoFarmElite = false,
    AutoFarmObservation = false,
    AutoChests = false,
    ChestHop = false,
    StopOnRareItem = true,
    -- Mastery & Quests
    AutoMastery = false,
    MasteryMethod = "Blox Fruit",
    MasteryHpPct = 25,
    MasteryUseZ = true,
    MasteryUseX = true,
    MasteryUseC = true,
    MasteryUseV = false,
    MasteryUseF = false,
    AutoSaberQuest = false,
    AutoBartiloQuest = false,
    AutoSecondSea = false,
    AutoThirdSea = false,
    AutoCDKQuest = false,
    AutoSoulGuitar = false,
    -- Combat & PvP
    FastAttack = true,
    FastAttackMode = "Normal",
    AttackDelay = 0.62,
    AttackRange = 65,
    BringMobs = true,
    BringRadius = 180,
    WeaponCategory = "Melee",
    AutoEquip = true,
    AutoBuso = true,
    AutoKen = false,
    AutoRaceV3 = false,
    AutoRaceV4 = false,
    NoDodgeCooldown = false,
    InfGeppo = false,
    NoStun = true,
    WalkSpeedEnabled = false,
    WalkSpeedVal = 60,
    JumpPowerEnabled = false,
    JumpPowerVal = 100,
    TargetPlayer = "",
    SpectatePlayer = false,
    AutoKillPlayer = false,
    -- Stats & Codes
    AutoStatMelee = false,
    AutoStatDefense = false,
    AutoStatSword = false,
    AutoStatGun = false,
    AutoStatFruit = false,
    StatPointsPerTick = 5,
    CustomCode = "",
    -- Sea Events
    AutoSeaBeasts = false,
    AutoTerrorShark = false,
    AutoShipRaid = false,
    AutoMirageGear = false,
    AutoKitsuneEmber = false,
    AutoSailBoat = false,
    BoatSpeedBoost = false,
    BoatSpeedVal = 250,
    MirageNotify = true,
    FullMoonNotify = true,
    -- Fruits
    AutoRandomFruit = false,
    AutoCollectFruit = false,
    AutoStoreFruit = false,
    AutoBuyFruit = false,
    AutoBuyMirageFruit = false,
    SnipeFruit = "Kitsune-Kitsune",
    FruitSpawnAlert = true,
    -- Raids
    RaidChip = "Flame",
    AutoBuyChip = false,
    AutoStartRaid = false,
    RaidKillAura = false,
    AutoNextIsland = false,
    AutoAwaken = false,
    AutoLawRaid = false,
    AutoTrialV4 = false,
    -- Visuals & World
    FruitESP = false,
    ChestESP = false,
    PlayerESP = false,
    MobESP = false,
    BossESP = false,
    IslandESP = false,
    FlowerESP = false,
    MirageESP = false,
    Fullbright = false,
    NoFog = false,
    WalkOnWater = false,
    FpsBoost = false,
    AntiAfk = true,
    -- Tuning (165 speed avoids server rubberband; 12/16 Y avoids melee while staying inside hit reach)
    TweenSpeed = 165,
    FarmYOffset = 12,
    BossYOffset = 16,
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
    TweenGoal = nil,
    MoveTarget = nil,
    ManualMoveUntil = 0,
    BringAnchor = nil,
    BringAnchorMob = nil,
    CharParts = {},
    HoverBV = nil,
    WaterPad = nil,
    CachedQuestLvl = -1,
    CachedQuest = nil,
    CachedGuideData = nil,
    NetAtk = nil,
    NetHit = nil,
    NetGacha = nil,
    Connections = {},
    EspFolder = nil,
    HadAnyEsp = false,
    LastAttack = 0,
    HitIdx = 0,
    LastSimRad = 0,
    LastLightTick = 0,
    BossAnchor = nil,
    BusyGacha = false,
    LastGacha = 0,
    LastStore = 0,
    LastRaidAct = 0,
    LastMirageAlert = 0,
    LastMoonAlert = 0,
    LastFruitAlert = 0,
    SavedFogEnd = Lighting.FogEnd,
    SavedAmbient = Lighting.Ambient,
    SavedBrightness = Lighting.Brightness,
}

if game.PlaceId == 4442272183 then
    State.Sea = 2
    State.SeaName = "Second Sea"
elseif game.PlaceId == 7449423635 then
    State.Sea = 3
    State.SeaName = "Third Sea"
end

-- Core Helpers
local H = {}

function H.GetCommF()
    local rem = ReplicatedStorage:FindFirstChild("Remotes")
    return rem and rem:FindFirstChild("CommF_") or nil
end

function H.GetCommE()
    local rem = ReplicatedStorage:FindFirstChild("Remotes")
    return rem and rem:FindFirstChild("CommE") or nil
end

function H.CommF(...)
    local cf = H.GetCommF()
    if cf and cf:IsA("RemoteFunction") then
        return pcall(cf.InvokeServer, cf, ...)
    end
    return false, "CommF_ missing"
end

function H.CommE(...)
    local ce = H.GetCommE()
    if ce and ce:IsA("RemoteEvent") then
        return pcall(ce.FireServer, ce, ...)
    end
    return false
end

function H.GetChar()
    local char = LocalPlayer.Character
    if not char then return nil, nil, nil end
    return char, char:FindFirstChild("HumanoidRootPart"), char:FindFirstChildOfClass("Humanoid")
end

function H.RebuildCharParts(char)
    table.clear(State.CharParts)
    if not char then return end
    for _, inst in ipairs(char:GetChildren()) do
        if inst:IsA("BasePart") then
            table.insert(State.CharParts, inst)
        end
    end
end

if LocalPlayer.Character then
    H.RebuildCharParts(LocalPlayer.Character)
end
table.insert(State.Connections, LocalPlayer.CharacterAdded:Connect(function(ch)
    task.wait(0.25)
    H.RebuildCharParts(ch)
    State.HoverBV = nil
    State.ActiveTween = nil
    State.TweenGoal = nil
end))

function H.GetData(name, fallback)
    local data = LocalPlayer:FindFirstChild("Data")
    local v = data and data:FindFirstChild(name)
    return (v and v:IsA("ValueBase")) and v.Value or fallback
end

function H.Fmt(n)
    n = tonumber(n) or 0
    if n >= 1e9 then return string.format("%.2fB", n / 1e9)
    elseif n >= 1e6 then return string.format("%.2fM", n / 1e6)
    elseif n >= 1e3 then return string.format("%.1fK", n / 1e3) end
    return tostring(math.floor(n))
end

function H.StopTween()
    State.MoveTarget = nil
    State.ManualMoveUntil = 0
    if State.ActiveTween then
        pcall(function() State.ActiveTween:Cancel() end)
        State.ActiveTween = nil
    end
    State.TweenGoal = nil
    H.SetHover(false)
end

function H.SetHover(enabled)
    local _, hrp = H.GetChar()
    if not hrp then return end
    if enabled then
        if not State.HoverBV or State.HoverBV.Parent ~= hrp then
            local old = hrp:FindFirstChild("VXNQR_HoverBV")
            if old then old:Destroy() end
            local bv = Instance.new("BodyVelocity")
            bv.Name = "VXNQR_HoverBV"
            bv.MaxForce = Vector3.new(1e6, 1e6, 1e6)
            bv.P = 1e4
            bv.Velocity = Vector3.zero
            bv.Parent = hrp
            State.HoverBV = bv
        else
            State.HoverBV.Velocity = Vector3.zero
        end
    else
        local old = hrp:FindFirstChild("VXNQR_HoverBV")
        if old then old:Destroy() end
        State.HoverBV = nil
    end
end

-- Smooth anti-rubberband Heartbeat mover (zero tween-restart jitter)
function H.MoveTo(targetCF, isManualTravel)
    local _, hrp = H.GetChar()
    if not hrp or typeof(targetCF) ~= "CFrame" then return false end
    State.MoveTarget = targetCF.Position
    if isManualTravel then
        local dist = (hrp.Position - targetCF.Position).Magnitude
        State.ManualMoveUntil = os.clock() + (dist / math.max(120, Config.TweenSpeed)) + 1.5
    end
    return (hrp.Position - targetCF.Position).Magnitude <= 8
end

function H.EquipCat(cat)
    local char, _, hum = H.GetChar()
    local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
    if not char or not hum or not bp then return nil end
    for _, t in ipairs(char:GetChildren()) do
        if t:IsA("Tool") and t.ToolTip == cat then return t end
    end
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") and t.ToolTip == cat then
            pcall(function() hum:EquipTool(t) end)
            return t
        end
    end
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") and t.ToolTip ~= "" then
            pcall(function() hum:EquipTool(t) end)
            return t
        end
    end
    return char:FindFirstChildOfClass("Tool")
end

function H.SendSkillKey(key)
    pcall(function()
        VirtualInputManager:SendKeyEvent(true, key, false, game)
        task.wait(0.03)
        VirtualInputManager:SendKeyEvent(false, key, false, game)
    end)
end

function H.UseMasterySkills()
    if Config.MasteryUseZ then H.SendSkillKey(Enum.KeyCode.Z) end
    if Config.MasteryUseX then H.SendSkillKey(Enum.KeyCode.X) end
    if Config.MasteryUseC then H.SendSkillKey(Enum.KeyCode.C) end
    if Config.MasteryUseV then H.SendSkillKey(Enum.KeyCode.V) end
    if Config.MasteryUseF then H.SendSkillKey(Enum.KeyCode.F) end
end

local function getNet()
    if State.NetAtk and State.NetHit then
        return State.NetAtk, State.NetHit
    end
    local ok, netMod = pcall(function()
        return require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("Net"))
    end)
    if ok and type(netMod) == "table" and type(netMod.RemoteEvent) == "function" then
        local okA, atk = pcall(netMod.RemoteEvent, netMod, "RegisterAttack", true)
        local okH, hit = pcall(netMod.RemoteEvent, netMod, "RegisterHit", true)
        if okA and okH and atk and hit then
            State.NetAtk = atk
            State.NetHit = hit
            return atk, hit
        end
    end
    return nil, nil
end

function H.FastAttack(targetName)
    local delay = Config.AttackDelay
    if Config.FastAttackMode == "Super Fast" then delay = 0.45
    elseif Config.FastAttackMode == "Normal" then delay = math.max(delay, 0.62)
    elseif Config.FastAttackMode == "Safe" then delay = math.max(delay, 0.72) end

    local now = os.clock()
    if now - State.LastAttack < delay then return end

    local char, hrp = H.GetChar()
    if not char or not hrp then return end
    local enemies = Workspace:FindFirstChild("Enemies")
    if not enemies then return end

    local maxRange = math.min(Config.AttackRange, 28)
    local targets = {}
    for _, mob in ipairs(enemies:GetChildren()) do
        if not targetName or mob.Name == targetName then
            local mHrp = mob:FindFirstChild("HumanoidRootPart")
            local mHum = mob:FindFirstChildOfClass("Humanoid")
            if mHrp and mHum and mHum.Health > 0 and (mHrp.Position - hrp.Position).Magnitude <= maxRange then
                local hitPart = mob:FindFirstChild("Head") or mHrp
                table.insert(targets, { mob, hitPart })
            end
        end
    end
    if #targets == 0 then return end
    State.LastAttack = now

    -- Rotate primary target each swing so every mob stacked underneath takes hits cleanly
    -- without triggering Blox Fruits' rapid-attack server lockout
    if #targets > 1 then
        State.HitIdx = ((State.HitIdx or 0) % #targets) + 1
        if State.HitIdx > 1 then
            targets[1], targets[State.HitIdx] = targets[State.HitIdx], targets[1]
        end
    end

    local regAtk, regHit = getNet()
    if regAtk and regHit then
        pcall(function()
            regAtk:FireServer(0.4)
            regHit:FireServer(targets[1][2], targets)
        end)
    else
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton1(Vector2.new(851, 158), Workspace.CurrentCamera.CFrame)
        end)
    end
end

-- Freeze enemies at a stationary anchor so hover camera NEVER shakes
function H.BringMobs(anchorPos, targetName)
    if not Config.BringMobs or not anchorPos then return end
    local now = os.clock()
    if now - (State.LastSimRad or 0) > 2.0 then
        State.LastSimRad = now
        pcall(function()
            if type(sethiddenproperty) == "function" then
                sethiddenproperty(LocalPlayer, "SimulationRadius", math.huge)
            end
        end)
    end
    local enemies = Workspace:FindFirstChild("Enemies")
    if not enemies then return end
    for _, mob in ipairs(enemies:GetChildren()) do
        if not targetName or mob.Name == targetName then
            local mHrp = mob:FindFirstChild("HumanoidRootPart")
            local mHum = mob:FindFirstChildOfClass("Humanoid")
            if mHrp and mHum and mHum.Health > 0 and (mHrp.Position - anchorPos).Magnitude <= Config.BringRadius then
                if (mHrp.Position - anchorPos).Magnitude > 1.8 or mHum.WalkSpeed ~= 0 then
                    pcall(function()
                        mHrp.CanCollide = false
                        mHrp.AssemblyLinearVelocity = Vector3.zero
                        mHrp.AssemblyAngularVelocity = Vector3.zero
                        mHrp.CFrame = CFrame.new(anchorPos)
                        mHum.WalkSpeed = 0
                        mHum.JumpPower = 0
                        mHum.AutoRotate = false
                    end)
                end
            end
        end
    end
end

-- Real Modern Quest Tracking via GuideModule.GuideData (verified live!)
local function getGuideDataMod()
    if State.CachedGuideData then return State.CachedGuideData end
    local gm = ReplicatedStorage:FindFirstChild("GuideModule")
    local gd = gm and gm:FindFirstChild("GuideData")
    if gd then
        local ok, mod = pcall(require, gd)
        if ok and type(mod) == "table" then
            State.CachedGuideData = mod
            return mod
        end
    end
    return nil
end

function H.GetActiveQuestData()
    local gd = getGuideDataMod()
    if gd and type(gd.Data) == "table" and gd.Data.QuestData ~= nil then
        return gd.Data.QuestData
    end
    return nil
end

function H.HasQuest()
    return H.GetActiveQuestData() ~= nil
end

function H.GetActiveQuestMob()
    local qd = H.GetActiveQuestData()
    if type(qd) == "table" and type(qd.Info) == "table" and type(qd.Info.Task) == "table" then
        local mobName = next(qd.Info.Task)
        return tostring(mobName or "")
    end
    return ""
end

function H.AbandonQuest()
    local gd = getGuideDataMod()
    if gd and type(gd.abandonQuest) == "function" then
        pcall(gd.abandonQuest)
    else
        H.CommF("AbandonQuest")
    end
end

function H.GetChests()
    local list, seen = {}, {}
    local function addInst(c)
        if not c or seen[c] or not c.Parent then return end
        if c:GetAttribute("IsDisabled") == true then return end
        seen[c] = true
        local part = c:IsA("BasePart") and c or c:FindFirstChildWhichIsA("BasePart")
        if part then
            table.insert(list, { Inst = c, Part = part, Pos = part.Position, Name = c.Name })
        end
    end
    for _, c in ipairs(CollectionService:GetTagged("_ChestTagged")) do
        addInst(c)
    end
    local cf = Workspace:FindFirstChild("ChestModels")
    if cf then
        for _, c in ipairs(cf:GetChildren()) do
            addInst(c)
        end
    end
    return list
end

function H.ServerHop(lowPlayer)
    task.spawn(function()
        local url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=%s&limit=50",
            game.PlaceId, lowPlayer and "Asc" or "Desc")
        local ok, raw = pcall(game.HttpGet, game, url)
        if not ok then return end
        local okJ, parsed = pcall(HttpService.JSONDecode, HttpService, raw)
        if not okJ or not parsed or not parsed.data then return end
        for _, srv in ipairs(parsed.data) do
            if srv.id ~= game.JobId and srv.playing < srv.maxPlayers then
                pcall(TeleportService.TeleportToPlaceInstance, TeleportService, game.PlaceId, srv.id, LocalPlayer)
                break
            end
        end
    end)
end

-- Offline fallback Quest Progression Data
local QUEST_TABLE = {
    { Min = 1,    Mob = "Bandit",              Quest = "BanditQuest1",     Idx = 1, QPos = Vector3.new(1059, 17, 1545),    MPos = Vector3.new(1145, 17, 1634) },
    { Min = 10,   Mob = "Monkey",              Quest = "JungleQuest",      Idx = 1, QPos = Vector3.new(-1680, 49, 176),    MPos = Vector3.new(-1443, 61, 11) },
    { Min = 15,   Mob = "Gorilla",             Quest = "JungleQuest",      Idx = 2, QPos = Vector3.new(-1680, 49, 176),    MPos = Vector3.new(-1248, 8, -456) },
    { Min = 30,   Mob = "Pirate",              Quest = "BuggyQuest1",      Idx = 1, QPos = Vector3.new(-1152, 17, 3863),   MPos = Vector3.new(-1103, 14, 3896) },
    { Min = 40,   Mob = "Brute",               Quest = "BuggyQuest1",      Idx = 2, QPos = Vector3.new(-1152, 17, 3863),   MPos = Vector3.new(-1140, 15, 4319) },
    { Min = 60,   Mob = "Desert Bandit",       Quest = "DesertQuest",      Idx = 1, QPos = Vector3.new(921, 5, 4203),      MPos = Vector3.new(924, 6, 4481) },
    { Min = 75,   Mob = "Desert Officer",      Quest = "DesertQuest",      Idx = 2, QPos = Vector3.new(921, 5, 4203),      MPos = Vector3.new(1608, 9, 4371) },
    { Min = 90,   Mob = "Snow Bandit",         Quest = "SnowQuest",        Idx = 1, QPos = Vector3.new(1401, 77, -1311),   MPos = Vector3.new(1354, 87, -1394) },
    { Min = 100,  Mob = "Snowman",             Quest = "SnowQuest",        Idx = 2, QPos = Vector3.new(1401, 77, -1311),   MPos = Vector3.new(1201, 144, -1550) },
    { Min = 120,  Mob = "Chief Petty Officer", Quest = "MarineQuest2",     Idx = 1, QPos = Vector3.new(-4699, 5, 4228),    MPos = Vector3.new(-4881, 22, 4273) },
    { Min = 150,  Mob = "Sky Bandit",          Quest = "SkyQuest",         Idx = 1, QPos = Vector3.new(-5406, 410, -694),  MPos = Vector3.new(-4953, 295, -2899) },
    { Min = 175,  Mob = "Dark Master",         Quest = "SkyQuest",         Idx = 2, QPos = Vector3.new(-5406, 410, -694),  MPos = Vector3.new(-5259, 391, -2229) },
    { Min = 190,  Mob = "Prisoner",            Quest = "PrisonerQuest",    Idx = 1, QPos = Vector3.new(5208, 19, 737),     MPos = Vector3.new(5098, 0, 474) },
    { Min = 210,  Mob = "Dangerous Prisoner",  Quest = "PrisonerQuest",    Idx = 2, QPos = Vector3.new(5208, 19, 737),     MPos = Vector3.new(5654, 15, 866) },
    { Min = 250,  Mob = "Toga Warrior",        Quest = "ColosseumQuest",   Idx = 1, QPos = Vector3.new(-1342, 11, -2929),  MPos = Vector3.new(-1820, 51, -2740) },
    { Min = 275,  Mob = "Gladiator",           Quest = "ColosseumQuest",   Idx = 2, QPos = Vector3.new(-1342, 11, -2929),  MPos = Vector3.new(-1292, 56, -3339) },
    { Min = 300,  Mob = "Military Soldier",    Quest = "MagmaQuest",       Idx = 1, QPos = Vector3.new(-5309, 17, 8483),   MPos = Vector3.new(-5411, 11, 8454) },
    { Min = 325,  Mob = "Military Spy",        Quest = "MagmaQuest",       Idx = 2, QPos = Vector3.new(-5309, 17, 8483),   MPos = Vector3.new(-5802, 86, 8828) },
    { Min = 375,  Mob = "Fishman Warrior",     Quest = "FishmanQuest",     Idx = 1, QPos = Vector3.new(61406, 25, 1627),   MPos = Vector3.new(60878, 18, 1543) },
    { Min = 400,  Mob = "Fishman Commando",    Quest = "FishmanQuest",     Idx = 2, QPos = Vector3.new(61406, 25, 1627),   MPos = Vector3.new(61922, 18, 1493) },
    { Min = 450,  Mob = "God's Guard",         Quest = "SkyExp1Quest",     Idx = 1, QPos = Vector3.new(-4309, 1086, -556), MPos = Vector3.new(-4710, 845, -1927) },
    { Min = 475,  Mob = "Shanda",              Quest = "SkyExp1Quest",     Idx = 2, QPos = Vector3.new(-5949, 5468, 2087), MPos = Vector3.new(-7678, 5566, -497) },
    { Min = 525,  Mob = "Royal Squad",         Quest = "SkyExp2Quest",     Idx = 1, QPos = Vector3.new(-7033, 5591, 1353), MPos = Vector3.new(-7624, 5637, -1465) },
    { Min = 550,  Mob = "Royal Soldier",       Quest = "SkyExp2Quest",     Idx = 2, QPos = Vector3.new(-7033, 5591, 1353), MPos = Vector3.new(-7836, 5645, -1790) },
    { Min = 625,  Mob = "Galley Pirate",       Quest = "FountainQuest",    Idx = 1, QPos = Vector3.new(5263, 75, 4088),    MPos = Vector3.new(5551, 78, 3930) },
    { Min = 700,  Mob = "Raider",              Quest = "Area1Quest",       Idx = 1, QPos = Vector3.new(-429, 71, 1836),    MPos = Vector3.new(-728, 52, 2345) },
    { Min = 725,  Mob = "Mercenary",           Quest = "Area1Quest",       Idx = 2, QPos = Vector3.new(-429, 71, 1836),    MPos = Vector3.new(-1004, 80, 1496) },
    { Min = 775,  Mob = "Swan Pirate",         Quest = "Area2Quest",       Idx = 1, QPos = Vector3.new(638, 73, 918),      MPos = Vector3.new(1068, 137, 1322) },
    { Min = 800,  Mob = "Factory Staff",       Quest = "Area2Quest",       Idx = 2, QPos = Vector3.new(632, 73, 918),      MPos = Vector3.new(73, 81, -27) },
    { Min = 875,  Mob = "Marine Lieutenant",   Quest = "MarineQuest3",     Idx = 1, QPos = Vector3.new(-2440, 73, -3216),  MPos = Vector3.new(-2821, 75, -3070) },
    { Min = 900,  Mob = "Marine Captain",      Quest = "MarineQuest3",     Idx = 2, QPos = Vector3.new(-2440, 73, -3216),  MPos = Vector3.new(-1861, 80, -3254) },
    { Min = 950,  Mob = "Zombie",              Quest = "ZombieQuest",      Idx = 1, QPos = Vector3.new(-5497, 47, -795),   MPos = Vector3.new(-5657, 78, -928) },
    { Min = 1000, Mob = "Snow Trooper",        Quest = "SnowMountainQuest",Idx = 1, QPos = Vector3.new(609, 401, -5372),   MPos = Vector3.new(549, 427, -5563) },
    { Min = 1100, Mob = "Lab Subordinate",     Quest = "IceSideQuest",     Idx = 1, QPos = Vector3.new(-6064, 15, -4902),  MPos = Vector3.new(-5707, 15, -4513) },
    { Min = 1175, Mob = "Magma Ninja",         Quest = "FireSideQuest",    Idx = 1, QPos = Vector3.new(-5428, 15, -5299),  MPos = Vector3.new(-5449, 76, -5808) },
    { Min = 1250, Mob = "Ship Deckhand",       Quest = "ShipQuest1",       Idx = 1, QPos = Vector3.new(1037, 125, 32911),  MPos = Vector3.new(1212, 150, 33059) },
    { Min = 1325, Mob = "Arctic Warrior",      Quest = "FrostQuest",       Idx = 1, QPos = Vector3.new(5667, 26, -6486),   MPos = Vector3.new(5966, 62, -6179) },
    { Min = 1425, Mob = "Sea Soldier",         Quest = "ForgottenQuest",   Idx = 1, QPos = Vector3.new(-3054, 240, -10142),MPos = Vector3.new(-3028, 65, -9775) },
    { Min = 1500, Mob = "Pirate Millionaire",  Quest = "PiratePortQuest",  Idx = 1, QPos = Vector3.new(-450, 107, 5950),   MPos = Vector3.new(-245, 47, 5584) },
    { Min = 1575, Mob = "Dragon Crew Warrior", Quest = "DragonCrewQuest",  Idx = 1, QPos = Vector3.new(6750, 127, -712),   MPos = Vector3.new(6709, 52, -1139) },
    { Min = 1700, Mob = "Marine Commodore",    Quest = "MarineTreeIsland", Idx = 1, QPos = Vector3.new(2180, 28, -6740),   MPos = Vector3.new(2286, 73, -7157) },
    { Min = 1775, Mob = "Forest Pirate",       Quest = "DeepForestIsland", Idx = 1, QPos = Vector3.new(-13234, 332, -7625),MPos = Vector3.new(-13274, 332, -7769) },
    { Min = 1900, Mob = "Reborn Skeleton",     Quest = "HauntedQuest1",    Idx = 1, QPos = Vector3.new(-9479, 142, 5566),  MPos = Vector3.new(-8763, 165, 6159) },
    { Min = 2075, Mob = "Peanut Scout",        Quest = "NutsIslandQuest",  Idx = 1, QPos = Vector3.new(-2104, 38, -10194), MPos = Vector3.new(-2143, 47, -10029) },
    { Min = 2200, Mob = "Cookie Crafter",      Quest = "CakeQuest1",       Idx = 1, QPos = Vector3.new(-2021, 37, -12028), MPos = Vector3.new(-2374, 37, -12125) },
    { Min = 2300, Mob = "Cocoa Warrior",       Quest = "ChocQuest1",       Idx = 1, QPos = Vector3.new(233, 29, -12201),   MPos = Vector3.new(-21, 80, -12352) },
    { Min = 2450, Mob = "Isle Outlaw",         Quest = "TikiQuest1",       Idx = 1, QPos = Vector3.new(-16547, 61, -173),  MPos = Vector3.new(-16442, 116, -264) },
}

function H.FindMobSpawnPos(mobName, fallbackPos)
    local wo = Workspace:FindFirstChild("_WorldOrigin")
    local sp = wo and wo:FindFirstChild("EnemySpawns")
    if sp then
        for _, s in ipairs(sp:GetChildren()) do
            local clean = string.match(s.Name, "^(.-)%s*%[Lv%.") or s.Name
            if clean == mobName then
                return s:IsA("BasePart") and s.Position or s:GetPivot().Position
            end
        end
    end
    return fallbackPos
end

function H.GetQuest(lvl)
    if State.CachedQuestLvl == lvl and State.CachedQuest then
        return State.CachedQuest
    end

    local resolved = nil
    local okDyn, resDyn = pcall(function()
        local gMod = require(ReplicatedStorage:FindFirstChild("GuideModule"))
        local qMod = require(ReplicatedStorage:FindFirstChild("Quests"))
        if type(gMod) ~= "table" or type(gMod.Data) ~= "table" or type(qMod) ~= "table" then return nil end
        local pick, bestReq = nil, -1
        for _, npcInfo in pairs(gMod.Data.NPCList or {}) do
            if type(npcInfo) == "table" and npcInfo.InternalQuestName and npcInfo.Position then
                local qList = qMod[npcInfo.InternalQuestName]
                if type(qList) == "table" then
                    for idx, qEntry in ipairs(qList) do
                        local req = tonumber(qEntry.LevelReq) or 0
                        if req <= lvl and type(qEntry.Task) == "table" then
                            local mobName, count = next(qEntry.Task)
                            if mobName and (count or 0) > 1 then
                                local teamOk = true
                                if req == 0 and LocalPlayer.Team then
                                    local tn = LocalPlayer.Team.Name
                                    if tn == "Pirates" and npcInfo.InternalQuestName == "MarineQuest" then teamOk = false end
                                    if tn == "Marines" and npcInfo.InternalQuestName == "BanditQuest1" then teamOk = false end
                                end
                                if teamOk and req >= bestReq then
                                    bestReq = req
                                    pick = {
                                        Min = req,
                                        Mob = mobName,
                                        Quest = npcInfo.InternalQuestName,
                                        Idx = idx,
                                        QPos = npcInfo.Position,
                                        MPos = H.FindMobSpawnPos(mobName, npcInfo.Position),
                                    }
                                end
                            end
                        end
                    end
                end
            end
        end
        return pick
    end)

    if okDyn and type(resDyn) == "table" then
        resolved = resDyn
    else
        local best = QUEST_TABLE[1]
        for _, q in ipairs(QUEST_TABLE) do
            if lvl >= q.Min then best = q end
        end
        resolved = {
            Min = best.Min,
            Mob = best.Mob,
            Quest = best.Quest,
            Idx = best.Idx,
            QPos = best.QPos,
            MPos = H.FindMobSpawnPos(best.Mob, best.MPos),
        }
    end

    State.CachedQuestLvl = lvl
    State.CachedQuest = resolved
    return resolved
end

local function buildMobDropdownList()
    local seen, arr = {}, {}
    local wo = Workspace:FindFirstChild("_WorldOrigin")
    local sp = wo and wo:FindFirstChild("EnemySpawns")
    if sp then
        for _, s in ipairs(sp:GetChildren()) do
            if not string.find(s.Name, "%[Boss%]") and not string.find(s.Name, "%[Raid Boss%]") then
                local clean = string.match(s.Name, "^(.-)%s*%[Lv%.") or s.Name
                if clean ~= "" and not seen[clean] then
                    seen[clean] = true
                    table.insert(arr, clean)
                end
            end
        end
    end
    for _, q in ipairs(QUEST_TABLE) do
        if not seen[q.Mob] then
            seen[q.Mob] = true
            table.insert(arr, q.Mob)
        end
    end
    return arr
end

local MOB_NAMES = buildMobDropdownList()

local BOSS_LIST = {
    "The Gorilla King", "Bobby", "Chef", "Yeti", "Mob Leader", "Mob Boss", "Vice Admiral", "Warden", "Chief Warden",
    "Swan", "Magma Admiral", "Magma General", "Fishman Lord", "Wysper", "Sky Warlord", "Thunder God",
    "Lightning God", "Cyborg", "Saber Expert", "Ice Admiral", "Greybeard", "The Saw",
    "Diamond", "Jeremy", "Fajita", "Don Swan", "Smoke Admiral", "Cursed Captain", "Darkbeard",
    "Order", "Awakened Ice Admiral", "Tide Keeper", "Stone", "Island Empress", "Kilo Admiral",
    "Captain Elephant", "Beautiful Pirate", "Cake Queen", "Longma", "rip_indra True Form",
    "Dough King", "Cake Prince", "Soul Reaper"
}

local function isBossModel(m, mHum)
    if not m then return false end
    if m:GetAttribute("IsBoss") == true then return true end
    local hum = mHum or m:FindFirstChildOfClass("Humanoid")
    if hum then
        if string.find(hum.DisplayName, "%[Boss%]") then return true end
        if hum.MaxHealth >= 3000 then return true end
    end
    return table.find(BOSS_LIST, m.Name) ~= nil
end

local RAID_CHIPS = {
    "Flame", "Ice", "Quake", "Light", "Dark", "Spider",
    "Magma", "Buddha", "Sand", "Phoenix", "Dough"
}

local FRUIT_LIST = {
    "Rocket-Rocket", "Spin-Spin", "Blade-Blade", "Spring-Spring", "Bomb-Bomb",
    "Smoke-Smoke", "Spike-Spike", "Flame-Flame", "Eagle-Eagle", "Ice-Ice", "Sand-Sand",
    "Dark-Dark", "Diamond-Diamond", "Light-Light", "Rubber-Rubber", "Ghost-Ghost",
    "Magma-Magma", "Quake-Quake", "Buddha-Buddha", "Love-Love", "Spider-Spider",
    "Sound-Sound", "Phoenix-Phoenix", "Portal-Portal", "Lightning-Lightning", "Pain-Pain",
    "Blizzard-Blizzard", "Gravity-Gravity", "Creation-Creation", "Gas-Gas",
    "Mammoth-Mammoth", "T-Rex-T-Rex", "Dough-Dough", "Shadow-Shadow", "Venom-Venom",
    "Control-Control", "Spirit-Spirit", "Yeti-Yeti", "Tiger-Tiger", "Kitsune-Kitsune", "Dragon-Dragon"
}

local PROMO_CODES = {
    "KITT_RESET", "Sub2CaptainMaui", "kittgaming", "Sub2Fer999", "Enyu_is_Pro",
    "Magicbus", "JCWK", "Starcodeheo", "Bluxxy", "fudd10_v2", "SUB2GAMERROBOT_EXP1",
    "Sub2NoobMaster123", "Sub2UncleKizaru", "Sub2Daigrock", "Axiore", "TantaiGaming",
    "StrawHatMaine", "Sub2OfficialNoobie", "Fudd10", "Bignews", "TheGreatAce"
}

function H.GetIslands()
    local list, seen = {}, {}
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

function H.GetPlayerNames()
    local t = {}
    for _, pl in ipairs(Players:GetPlayers()) do
        if pl ~= LocalPlayer then table.insert(t, pl.Name) end
    end
    if #t == 0 then table.insert(t, "None") end
    return t
end

function H.GetFruitAttrKey(tool)
    local orig = tool:GetAttribute("OriginalName")
    if type(orig) == "string" and orig ~= "" then return orig end
    local stem = string.match(tool.Name, "^(.+) Fruit$")
    if stem then return stem .. "-" .. stem end
    return tool.Name
end

-- Build VXNQR UI v2.6 Window
local Window = UILib.CreateWindow({
    Title = "VXNQR HUB",
    SubTitle = "Blox Fruits  |  " .. State.SeaName,
    Theme = Config.UiTheme,
    Opacity = Config.UiOpacity,
    Transparent = true,
    DeferShow = (type(LoaderCtx) == "table" and LoaderCtx.DeferShow == true),
    Icons = IconsMod,
    RepoBase = REPO_BASE,
    CustomPfp = "assets/vxnqr_pfp.png",
})

local FarmTab   = Window:Tab({ Title = "Farm",       Icon = "farm",     Category = "MAIN" })
local MastTab   = Window:Tab({ Title = "Mastery",    Icon = "sparkles", Category = "MAIN" })
local CombatTab = Window:Tab({ Title = "Combat",     Icon = "zap",      Category = "COMBAT & PVP" })
local StatTab   = Window:Tab({ Title = "Stats",      Icon = "user",     Category = "COMBAT & PVP" })
local SeaTab    = Window:Tab({ Title = "Sea Events", Icon = "compass",  Category = "WORLD" })
local FruitTab  = Window:Tab({ Title = "Fruits",     Icon = "sparkles", Category = "ITEMS & RAIDS" })
local RaidTab   = Window:Tab({ Title = "Raids",      Icon = "zap",      Category = "ITEMS & RAIDS" })
local ShopTab   = Window:Tab({ Title = "Shop & TP",  Icon = "compass",  Category = "WORLD" })
local VisualTab = Window:Tab({ Title = "Visuals",    Icon = "eye",      Category = "SYSTEM" })
local SetTab    = Window:Tab({ Title = "Settings",   Icon = "settings", Category = "SYSTEM" })

-- ========================
-- TAB 1: FARM
-- ========================
local kpi = FarmTab:Stats({
    { Key = "Level",  Label = "Level",     Value = "1",    Sub = State.SeaName, Color = "Accent" },
    { Key = "Beli",   Label = "Beli",      Value = "$0",   Sub = "Cash",        Color = "Success" },
    { Key = "Frags",  Label = "Fragments", Value = "0",    Sub = "Raid currency", Color = "Warning" },
    { Key = "Status", Label = "Status",    Value = "Idle", Sub = "Ready",       Color = "Default" },
})

local fL, fR = FarmTab:Columns(2)
local sFarmMain = fL:Section({ Title = "Level & Mob Farming" })
sFarmMain:Toggle({ Title = "Auto Farm Level", Desc = "Live GuideData quest + safe hover + fast attack", Value = false, Callback = function(v)
    Config.AutoFarmLevel = v
    State.BringAnchor = nil
    if not v then H.StopTween() end
end })
sFarmMain:Toggle({ Title = "Auto Farm Nearest Mob", Value = false, Callback = function(v)
    Config.AutoFarmNearest = v
    State.BringAnchor = nil
    if not v then H.StopTween() end
end })
sFarmMain:Toggle({ Title = "Auto Farm Selected Mob", Value = false, Callback = function(v)
    Config.AutoFarmSelectedMob = v
    State.BringAnchor = nil
    if not v then H.StopTween() end
end })
sFarmMain:Dropdown({ Title = "Select Mob", Values = MOB_NAMES, Value = Config.SelectedMob, Callback = function(v)
    Config.SelectedMob = v
    State.BringAnchor = nil
end })
sFarmMain:Segmented({ Title = "Weapon Category", Values = { "Melee", "Sword", "Blox Fruit", "Gun" }, Value = "Melee", Callback = function(v) Config.WeaponCategory = v end })
sFarmMain:Toggle({ Title = "Auto Farm Selected Boss", Value = false, Callback = function(v)
    Config.AutoFarmBoss = v
    State.BringAnchor = nil
    if not v then H.StopTween() end
end })
sFarmMain:Dropdown({ Title = "Boss Target", Values = BOSS_LIST, Value = Config.SelectedBoss, Callback = function(v) Config.SelectedBoss = v end })
sFarmMain:Toggle({ Title = "Auto Farm All Bosses", Value = false, Callback = function(v) Config.AutoFarmAllBosses = v end })
sFarmMain:Toggle({ Title = "Auto Hop Boss", Value = false, Callback = function(v) Config.AutoHopBoss = v end })

local sFarmSpec = fR:Section({ Title = "Special Farms & Chests" })
sFarmSpec:Toggle({ Title = "Auto Farm Bones (Haunted)", Value = false, Callback = function(v) Config.AutoFarmBones = v end })
sFarmSpec:Toggle({ Title = "Auto Farm Cake Prince / Dough King", Value = false, Callback = function(v) Config.AutoFarmCakePrince = v end })
sFarmSpec:Toggle({ Title = "Auto Farm Ectoplasm (Cursed Ship)", Value = false, Callback = function(v) Config.AutoFarmEctoplasm = v end })
sFarmSpec:Toggle({ Title = "Auto Farm Factory (Core)", Value = false, Callback = function(v) Config.AutoFarmFactory = v end })
sFarmSpec:Toggle({ Title = "Auto Farm Pirate Raid (Castle)", Value = false, Callback = function(v) Config.AutoFarmPirateRaid = v end })
sFarmSpec:Toggle({ Title = "Auto Farm Elite Hunter", Value = false, Callback = function(v) Config.AutoFarmElite = v end })
sFarmSpec:Toggle({ Title = "Auto Farm Observation (Ken)", Value = false, Callback = function(v) Config.AutoFarmObservation = v end })
sFarmSpec:Toggle({ Title = "Auto Collect Chests (Tween)", Value = false, Callback = function(v)
    Config.AutoChests = v
    if not v then H.StopTween() end
end })
sFarmSpec:Toggle({ Title = "Auto Chest Hop", Value = false, Callback = function(v) Config.ChestHop = v end })
sFarmSpec:Toggle({ Title = "Stop on Chalice / Fist of Darkness", Value = true, Callback = function(v) Config.StopOnRareItem = v end })

-- ========================
-- TAB 2: MASTERY & QUESTS
-- ========================
local mL, mR = MastTab:Columns(2)
local sMast = mL:Section({ Title = "Mastery Farm" })
sMast:Toggle({ Title = "Auto Farm Mastery", Desc = "Weakens with Melee, finishes with selected weapon", Value = false, Callback = function(v) Config.AutoMastery = v end })
sMast:Segmented({ Title = "Mastery Weapon", Values = { "Blox Fruit", "Gun", "Sword" }, Value = "Blox Fruit", Callback = function(v) Config.MasteryMethod = v end })
sMast:Slider({ Title = "Kill Threshold (%)", Min = 10, Max = 60, Step = 5, Value = 25, Suffix = "%", Callback = function(v) Config.MasteryHpPct = v end })
sMast:Toggle({ Title = "Use Skill Z", Value = true, Callback = function(v) Config.MasteryUseZ = v end })
sMast:Toggle({ Title = "Use Skill X", Value = true, Callback = function(v) Config.MasteryUseX = v end })
sMast:Toggle({ Title = "Use Skill C", Value = true, Callback = function(v) Config.MasteryUseC = v end })
sMast:Toggle({ Title = "Use Skill V", Value = false, Callback = function(v) Config.MasteryUseV = v end })
sMast:Toggle({ Title = "Use Skill F", Value = false, Callback = function(v) Config.MasteryUseF = v end })

local sQuest = mR:Section({ Title = "Auto Progression Quests" })
sQuest:Toggle({ Title = "Auto Saber Quest (Sea 1)", Value = false, Callback = function(v) Config.AutoSaberQuest = v end })
sQuest:Toggle({ Title = "Auto Bartilo Quest (Sea 2)", Value = false, Callback = function(v) Config.AutoBartiloQuest = v end })
sQuest:Toggle({ Title = "Auto Unlock Second Sea", Value = false, Callback = function(v) Config.AutoSecondSea = v end })
sQuest:Toggle({ Title = "Auto Unlock Third Sea", Value = false, Callback = function(v) Config.AutoThirdSea = v end })
sQuest:Toggle({ Title = "Auto CDK / Tushita Progress", Value = false, Callback = function(v) Config.AutoCDKQuest = v end })
sQuest:Toggle({ Title = "Auto Soul Guitar Quest", Value = false, Callback = function(v) Config.AutoSoulGuitar = v end })
sQuest:Button({ Title = "Abandon Active Quest", Callback = function() H.AbandonQuest() end })
sQuest:Button({ Title = "Set Spawn Point Here", Callback = function() H.CommF("SetSpawnPoint") end })

-- ========================
-- TAB 3: COMBAT & PVP
-- ========================
local cL, cR = CombatTab:Columns(2)
local sAtk = cL:Section({ Title = "Fast Attack & Magnet" })
sAtk:Toggle({ Title = "Fast Attack (Net)", Value = true, Callback = function(v) Config.FastAttack = v end })
sAtk:Segmented({ Title = "Attack Speed Mode", Values = { "Super Fast", "Normal", "Safe" }, Value = "Normal", Callback = function(v) Config.FastAttackMode = v end })
sAtk:Slider({ Title = "Attack Delay", Min = 0.04, Max = 0.30, Step = 0.01, Value = 0.09, Suffix = "s", Callback = function(v) Config.AttackDelay = v end })
sAtk:Slider({ Title = "Attack Range", Min = 25, Max = 90, Step = 5, Value = 65, Suffix = "m", Callback = function(v) Config.AttackRange = v end })
sAtk:Toggle({ Title = "Bring Mobs (Magnet)", Value = true, Callback = function(v) Config.BringMobs = v end })
sAtk:Slider({ Title = "Bring Radius", Min = 80, Max = 350, Step = 10, Value = 260, Suffix = "m", Callback = function(v) Config.BringRadius = v end })
sAtk:Toggle({ Title = "Auto Buso Haki", Value = true, Callback = function(v) Config.AutoBuso = v end })
sAtk:Toggle({ Title = "Auto Ken (Observation)", Value = false, Callback = function(v) Config.AutoKen = v end })
sAtk:Toggle({ Title = "Auto Race V3 Ability", Value = false, Callback = function(v) Config.AutoRaceV3 = v end })
sAtk:Toggle({ Title = "Auto Race V4 Awakening", Value = false, Callback = function(v) Config.AutoRaceV4 = v end })

local sPvp = cR:Section({ Title = "Movement & PvP" })
sPvp:Toggle({ Title = "WalkSpeed Override", Value = false, Callback = function(v)
    Config.WalkSpeedEnabled = v
    if not v then
        local _, _, hum = H.GetChar()
        if hum then hum.WalkSpeed = 16 end
    end
end })
sPvp:Slider({ Title = "WalkSpeed", Min = 16, Max = 200, Step = 2, Value = 60, Callback = function(v) Config.WalkSpeedVal = v end })
sPvp:Toggle({ Title = "JumpPower Override", Value = false, Callback = function(v)
    Config.JumpPowerEnabled = v
    if not v then
        local _, _, hum = H.GetChar()
        if hum then hum.JumpPower = 50 end
    end
end })
sPvp:Slider({ Title = "JumpPower", Min = 50, Max = 250, Step = 5, Value = 100, Callback = function(v) Config.JumpPowerVal = v end })
sPvp:Toggle({ Title = "Infinite Geppo (Air Jump)", Value = false, Callback = function(v) Config.InfGeppo = v end })
sPvp:Toggle({ Title = "No Dodge Cooldown", Value = false, Callback = function(v) Config.NoDodgeCooldown = v end })
sPvp:Toggle({ Title = "No Stun / Anti-Knockback", Value = true, Callback = function(v) Config.NoStun = v end })
local plDropdown = sPvp:Dropdown({ Title = "Target Player", Values = H.GetPlayerNames(), Callback = function(v) Config.TargetPlayer = v end })
sPvp:Button({ Title = "Refresh Player List", Callback = function() plDropdown:Refresh(H.GetPlayerNames()) end })
sPvp:Toggle({ Title = "Spectate Target Player", Value = false, Callback = function(v)
    Config.SpectatePlayer = v
    if not v then
        local _, _, hum = H.GetChar()
        if hum then Workspace.CurrentCamera.CameraSubject = hum end
    end
end })
sPvp:Toggle({ Title = "Auto Kill Target Player", Value = false, Callback = function(v) Config.AutoKillPlayer = v end })

-- ========================
-- TAB 4: STATS & CODES
-- ========================
local stL, stR = StatTab:Columns(2)
local sStat = stL:Section({ Title = "Auto Stat Allocation" })
sStat:Toggle({ Title = "Auto Melee", Value = false, Callback = function(v) Config.AutoStatMelee = v end })
sStat:Toggle({ Title = "Auto Defense", Value = false, Callback = function(v) Config.AutoStatDefense = v end })
sStat:Toggle({ Title = "Auto Sword", Value = false, Callback = function(v) Config.AutoStatSword = v end })
sStat:Toggle({ Title = "Auto Gun", Value = false, Callback = function(v) Config.AutoStatGun = v end })
sStat:Toggle({ Title = "Auto Blox Fruit", Value = false, Callback = function(v) Config.AutoStatFruit = v end })
sStat:Slider({ Title = "Points Per Tick", Min = 1, Max = 50, Step = 1, Value = 5, Callback = function(v) Config.StatPointsPerTick = v end })

local sCode = stR:Section({ Title = "Promo Codes & Resets" })
sCode:Button({ Title = "Redeem All 21+ Promo Codes", Callback = function()
    task.spawn(function()
        local rem = ReplicatedStorage:FindFirstChild("Remotes")
        local redeem = rem and rem:FindFirstChild("Redeem")
        local okCnt = 0
        for _, code in ipairs(PROMO_CODES) do
            if redeem and redeem:IsA("RemoteFunction") then
                local ok, r = pcall(redeem.InvokeServer, redeem, code)
                if ok and r == "SUCCESS!" then okCnt += 1 end
            else
                H.CommF("RedeemCode", code)
            end
            task.wait(0.12)
        end
        Window:Notify({ Title = "Codes", Content = "Processed " .. #PROMO_CODES .. " codes (" .. okCnt .. " active).", Duration = 3 })
    end)
end })
sCode:Input({ Title = "Custom Code", Placeholder = "Enter code...", Callback = function(v) Config.CustomCode = v end })
sCode:Button({ Title = "Redeem Custom Code", Callback = function()
    if Config.CustomCode ~= "" then
        local rem = ReplicatedStorage:FindFirstChild("Remotes")
        local redeem = rem and rem:FindFirstChild("Redeem")
        local res = "Sent"
        if redeem and redeem:IsA("RemoteFunction") then
            local ok, r = pcall(redeem.InvokeServer, redeem, Config.CustomCode)
            res = ok and tostring(r or "Done") or "Error"
        else
            H.CommF("RedeemCode", Config.CustomCode)
        end
        Window:Notify({ Title = "Code", Content = Config.CustomCode .. ": " .. res, Duration = 3 })
    end
end })
sCode:Button({ Title = "Stat Refund (Points or 2.5K Frags)", Callback = function()
    local refs = tonumber(H.GetData("StatRefunds", 0)) or 0
    if refs > 0 then H.CommF("redeemRefundPoints", "Refund Points")
    else H.CommF("BlackbeardReward", "Refund", "2") end
end })
sCode:Button({ Title = "Race Reroll (Rerolls or 3K Frags)", Callback = function()
    local rolls = tonumber(H.GetData("RaceRerolls", 0)) or 0
    if rolls > 0 then H.CommF("RerollRace")
    else H.CommF("BlackbeardReward", "Reroll", "2") end
end })

-- ========================
-- TAB 5: SEA EVENTS
-- ========================
local seL, seR = SeaTab:Columns(2)
local sSea = seL:Section({ Title = "Sea Events & Bosses" })
sSea:Toggle({ Title = "Auto Hunt Sea Beasts", Value = false, Callback = function(v) Config.AutoSeaBeasts = v end })
sSea:Toggle({ Title = "Auto Hunt Terror Shark", Value = false, Callback = function(v) Config.AutoTerrorShark = v end })
sSea:Toggle({ Title = "Auto Ship Raid / Piranhas", Value = false, Callback = function(v) Config.AutoShipRaid = v end })
sSea:Toggle({ Title = "Auto Sail Boat", Value = false, Callback = function(v) Config.AutoSailBoat = v end })
sSea:Toggle({ Title = "Boat Speed Boost", Value = false, Callback = function(v) Config.BoatSpeedBoost = v end })
sSea:Slider({ Title = "Boat Speed", Min = 100, Max = 500, Step = 10, Value = 250, Callback = function(v) Config.BoatSpeedVal = v end })

local sMirage = seR:Section({ Title = "Mirage, Kitsune & Moon" })
sMirage:Toggle({ Title = "Auto Mirage Island (Tween)", Value = false, Callback = function(v) Config.AutoMirageGear = v end })
sMirage:Toggle({ Title = "Auto Collect Azure Embers", Value = false, Callback = function(v) Config.AutoKitsuneEmber = v end })
sMirage:Toggle({ Title = "Mirage Island Spawn Alert", Value = true, Callback = function(v) Config.MirageNotify = v end })
sMirage:Toggle({ Title = "Full Moon Alert", Value = true, Callback = function(v) Config.FullMoonNotify = v end })
sMirage:Button({ Title = "Tween To Mirage Island", Callback = function()
    local locs = Workspace:FindFirstChild("_WorldOrigin") and Workspace._WorldOrigin:FindFirstChild("Locations")
    local mir = locs and locs:FindFirstChild("Mirage Island")
    if mir then
        H.MoveTo((mir:IsA("BasePart") and mir.CFrame or mir:GetPivot()) + Vector3.new(0, 60, 0), true)
    else
        Window:Notify({ Title = "Mirage", Content = "Mirage Island not spawned in this server.", Duration = 3 })
    end
end })
sMirage:Button({ Title = "Tween To Kitsune Island", Callback = function()
    local locs = Workspace:FindFirstChild("_WorldOrigin") and Workspace._WorldOrigin:FindFirstChild("Locations")
    local kit = locs and locs:FindFirstChild("Kitsune Island")
    if kit then
        H.MoveTo((kit:IsA("BasePart") and kit.CFrame or kit:GetPivot()) + Vector3.new(0, 40, 0), true)
    else
        Window:Notify({ Title = "Kitsune", Content = "Kitsune Island not spawned.", Duration = 3 })
    end
end })

-- ========================
-- TAB 6: FRUITS
-- ========================
local frL, frR = FruitTab:Columns(2)
local sFruit = frL:Section({ Title = "Devil Fruit Automation" })
local function getZiolesPosition()
    local npcs = Workspace:FindFirstChild("NPCs")
    if npcs then
        for _, n in ipairs(npcs:GetChildren()) do
            local ln = n.Name:lower()
            if ln:find("zioles") or ln:find("gacha") or ln:find("cousin") then
                local nh = n:FindFirstChild("HumanoidRootPart") or n.PrimaryPart
                if nh then return nh.Position end
            end
        end
    end
    local pid = game.PlaceId
    if pid == 4442272183 then return Vector3.new(-5452, 49, -782)
    elseif pid == 7449423635 then return Vector3.new(-5075, 315, -3150) end
    return Vector3.new(-1477, 66, 41)
end

local function rollRandomFruit()
    if State.BusyGacha then return false, "Already rolling..." end
    State.BusyGacha = true
    local okCall, r1, r2 = pcall(function()
        local _, hrp = H.GetChar()
        local zPos = getZiolesPosition()
        if hrp and zPos then
            local dist = (hrp.Position - zPos).Magnitude
            if dist > 12 then
                local waitSecs = math.max(18, (dist / math.max(120, Config.TweenSpeed)) + 10)
                State.StatusText = "Flying to Zioles..."
                H.MoveTo(CFrame.new(zPos + Vector3.new(0, 3, 4)), true)
                local deadline = os.clock() + waitSecs
                while State.Running and os.clock() < deadline and hrp.Parent and (hrp.Position - zPos).Magnitude > 12 do
                    task.wait(0.15)
                end
                task.wait(0.55)
            end
        end

        local net = require(ReplicatedStorage.Modules.Net)
        local rf = net:RemoteFunction("GachaNetworkRF")
        local okChk, chk = pcall(rf.InvokeServer, rf, { Context = "Check", BoxName = "ZiolesGacha" })
        if okChk and type(chk) == "table" and chk.RequirementsMet == false then
            return false, chk.ErrorMessage or "Requirements not met"
        end
        local okPur, res = pcall(rf.InvokeServer, rf, { Context = "Purchase", BoxName = "ZiolesGacha" })
        if okPur and type(res) == "table" then
            if res.ErrorMessage and res.ErrorMessage ~= "" then
                return false, res.ErrorMessage
            end
            return true, res.Fruit or res.Reward or "Rolled fruit!"
        elseif okPur and res then
            return true, "Rolled fruit!"
        end
        local okC, resC = H.CommF("Cousin", "Buy")
        if okC and resC ~= nil and resC ~= false then
            return true, tostring(resC)
        end
        return false, (okChk and type(chk) == "table" and chk.ErrorMessage) or "Cooldown / Insufficient Beli / Lv.50 required"
    end)
    State.BusyGacha = false
    H.StopTween()
    if not okCall then return false, tostring(r1) end
    return r1, r2
end

sFruit:Toggle({ Title = "Auto Random Fruit (Gacha)", Value = false, Callback = function(v) Config.AutoRandomFruit = v end })
sFruit:Button({ Title = "Roll Random Fruit Now", Callback = function()
    task.spawn(function()
        local _, hrp = H.GetChar()
        local zPos = getZiolesPosition()
        if hrp and zPos and (hrp.Position - zPos).Magnitude > 14 then
            Window:Notify({ Title = "Gacha", Content = "Flying to Zioles (keep hub open)...", Duration = 3 })
        end
        local ok, res = rollRandomFruit()
        Window:Notify({ Title = "Gacha", Content = tostring(res or (ok and "Rolled!" or "Failed")), Duration = 5 })
    end)
end })
sFruit:Toggle({ Title = "Auto Collect Dropped Fruits", Value = false, Callback = function(v) Config.AutoCollectFruit = v end })
sFruit:Toggle({ Title = "Auto Store Fruits", Value = false, Callback = function(v) Config.AutoStoreFruit = v end })
sFruit:Toggle({ Title = "Fruit Spawn Alert", Value = true, Callback = function(v) Config.FruitSpawnAlert = v end })

local sSniper = frR:Section({ Title = "Fruit Sniper & Dealer" })
sSniper:Dropdown({ Title = "Snipe Fruit Target", Values = FRUIT_LIST, Value = Config.SnipeFruit, Callback = function(v) Config.SnipeFruit = v end })
sSniper:Toggle({ Title = "Auto Buy Sniped Fruit", Value = false, Callback = function(v) Config.AutoBuyFruit = v end })
sSniper:Toggle({ Title = "Auto Buy Mirage Fruit", Value = false, Callback = function(v) Config.AutoBuyMirageFruit = v end })
sSniper:Button({ Title = "Buy Selected Fruit Now", Callback = function()
    local okS, stock = H.CommF("GetFruits", false)
    local inStock = false
    if okS and type(stock) == "table" then
        for _, f in ipairs(stock) do
            if type(f) == "table" and f.Name == Config.SnipeFruit and f.OnSale then
                inStock = true
                break
            end
        end
    end
    if not inStock then
        Window:Notify({ Title = "Dealer", Content = Config.SnipeFruit .. " is not in stock right now.", Duration = 3 })
        return
    end
    local ok, res = H.CommF("PurchaseRawFruit", Config.SnipeFruit, false)
    Window:Notify({ Title = "Dealer", Content = ok and tostring(res or "Attempted purchase!") or "Failed (insufficient Beli)", Duration = 3 })
end })
sSniper:Button({ Title = "Store All Inventory Fruits", Callback = function()
    local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
    local char = LocalPlayer.Character
    local stored = 0
    for _, box in ipairs({ bp, char }) do
        if box then
            for _, item in ipairs(box:GetChildren()) do
                if item:IsA("Tool") and (string.find(item.Name, "Fruit") or item:GetAttribute("OriginalName") ~= nil) then
                    local ok = H.CommF("StoreFruit", H.GetFruitAttrKey(item), item)
                    if ok then stored += 1 end
                end
            end
        end
    end
    Window:Notify({ Title = "Fruits", Content = stored > 0 and ("Stored " .. stored .. " fruit(s)!") or "No physical fruits in inventory.", Duration = 3 })
end })
sSniper:Button({ Title = "Check Live Fruit Stock", Callback = function()
    local ok, stock = H.CommF("GetFruits", false)
    if ok and type(stock) == "table" then
        local onSale = {}
        for _, f in ipairs(stock) do
            if type(f) == "table" and f.OnSale then
                table.insert(onSale, tostring(f.Name) .. " ($" .. H.Fmt(f.Price or 0) .. ")")
            end
        end
        local msg = #onSale > 0 and table.concat(onSale, ", ") or "No fruits on sale"
        Window:Notify({ Title = "Live Fruit Stock", Content = msg, Duration = 6 })
    else
        Window:Notify({ Title = "Fruit Stock", Content = "Failed to fetch live stock.", Duration = 3 })
    end
end })

-- ========================
-- TAB 7: RAIDS & V4
-- ========================
local raL, raR = RaidTab:Columns(2)
local sRaid = raL:Section({ Title = "Dungeon Raids" })
sRaid:Dropdown({ Title = "Raid Chip", Values = RAID_CHIPS, Value = "Flame", Callback = function(v) Config.RaidChip = v end })
sRaid:Toggle({ Title = "Auto Buy Raid Chip", Value = false, Callback = function(v) Config.AutoBuyChip = v end })
sRaid:Button({ Title = "Buy Raid Chip Now", Callback = function()
    if State.Sea < 2 then
        Window:Notify({ Title = "Raids", Content = "Raids unlock in Second Sea (Lv. 1100+).", Duration = 4 })
        return
    end
    local ok, res = H.CommF("RaidsNpc", "Select", Config.RaidChip)
    Window:Notify({ Title = "Raids", Content = ok and ("Chip: " .. Config.RaidChip .. " -> " .. tostring(res)) or "Need Beli/Fragments or cooldown", Duration = 4 })
end })
sRaid:Toggle({ Title = "Auto Start Raid", Value = false, Callback = function(v)
    Config.AutoStartRaid = v
    if v and State.Sea < 2 then Window:Notify({ Title = "Raids", Content = "Raids unlock in Second Sea (Lv. 1100+).", Duration = 4 }) end
end })
sRaid:Toggle({ Title = "Raid Kill Aura", Value = false, Callback = function(v) Config.RaidKillAura = v end })
sRaid:Toggle({ Title = "Auto Next Raid Island", Value = false, Callback = function(v) Config.AutoNextIsland = v end })
sRaid:Toggle({ Title = "Auto Awaken Fruit", Value = false, Callback = function(v) Config.AutoAwaken = v end })

local sV4 = raR:Section({ Title = "Race V4 & Law Raid" })
sV4:Toggle({ Title = "Auto Law Raid (Order)", Value = false, Callback = function(v) Config.AutoLawRaid = v end })
sV4:Toggle({ Title = "Auto Race V4 Trial", Value = false, Callback = function(v) Config.AutoTrialV4 = v end })
sV4:Button({ Title = "Teleport Temple of Time", Callback = function()
    if State.Sea < 3 then
        Window:Notify({ Title = "Race V4", Content = "Temple of Time is in Third Sea.", Duration = 3 })
        return
    end
    H.MoveTo(CFrame.new(28286, 14896, 102), true)
end })
sV4:Button({ Title = "Check Race V4 Gear", Callback = function()
    local ok, res = H.CommF("UpgradeRace", "Check")
    Window:Notify({ Title = "Race V4", Content = ok and tostring(res or "Checked") or "Unavailable", Duration = 3 })
end })

-- ========================
-- TAB 8: SHOP & TRAVEL
-- ========================
local shL, shR = ShopTab:Columns(2)
local sTravel = shL:Section({ Title = "Islands & Sea Travel" })
local islandList = H.GetIslands()
local selIsland = islandList[1]
sTravel:Dropdown({ Title = "Select Island", Values = islandList, Value = selIsland, Callback = function(v) selIsland = v end })
sTravel:Button({ Title = "Tween To Selected Island", Callback = function()
    local locs = Workspace:FindFirstChild("_WorldOrigin") and Workspace._WorldOrigin:FindFirstChild("Locations")
    local t = locs and locs:FindFirstChild(selIsland)
    if t then H.MoveTo((t:IsA("BasePart") and t.CFrame or t:GetPivot()) + Vector3.new(0, 14, 0), true) end
end })
sTravel:Button({ Title = "Stop Current Tween", Callback = function() H.StopTween() end })
sTravel:Button({ Title = "Travel First Sea", Callback = function() H.CommF("TravelMain") end })
sTravel:Button({ Title = "Travel Second Sea", Callback = function() H.CommF("TravelDressrosa") end })
sTravel:Button({ Title = "Travel Third Sea", Callback = function() H.CommF("TravelZou") end })
sTravel:Button({ Title = "Buy Geppo", Callback = function() H.CommF("BuyHaki", "Geppo") end })
sTravel:Button({ Title = "Buy Buso Haki", Callback = function() H.CommF("BuyHaki", "Buso") end })
sTravel:Button({ Title = "Buy Soru", Callback = function() H.CommF("BuyHaki", "Soru") end })
sTravel:Button({ Title = "Buy Ken Haki", Callback = function() H.CommF("KenTalk", "Buy") end })

local sStyles = shR:Section({ Title = "Fighting Styles & Haki Colors" })
sStyles:Button({ Title = "Buy Black Leg", Callback = function() H.CommF("BuyBlackLeg") end })
sStyles:Button({ Title = "Buy Electro", Callback = function() H.CommF("BuyElectro") end })
sStyles:Button({ Title = "Buy Fishman Karate", Callback = function() H.CommF("BuyFishmanKarate") end })
sStyles:Button({ Title = "Buy Dragon Claw", Callback = function() H.CommF("BlackbeardReward", "DragonClaw", "2") end })
sStyles:Button({ Title = "Buy Superhuman", Callback = function() H.CommF("BuySuperhuman") end })
sStyles:Button({ Title = "Buy Death Step", Callback = function() H.CommF("BuyDeathStep") end })
sStyles:Button({ Title = "Buy Sharkman Karate", Callback = function() H.CommF("BuySharkmanKarate") end })
sStyles:Button({ Title = "Buy Electric Claw", Callback = function() H.CommF("BuyElectricClaw") end })
sStyles:Button({ Title = "Buy Dragon Talon", Callback = function() H.CommF("BuyDragonTalon") end })
sStyles:Button({ Title = "Buy Godhuman", Callback = function() H.CommF("BuyGodhuman") end })
sStyles:Button({ Title = "Buy Sanguine Art", Callback = function() H.CommF("BuySanguineArt") end })

-- ========================
-- TAB 9: VISUALS
-- ========================
local vL, vR = VisualTab:Columns(2)
local sEsp = vL:Section({ Title = "World & Entity ESP" })
sEsp:Toggle({ Title = "Devil Fruit ESP", Value = false, Callback = function(v) Config.FruitESP = v end })
sEsp:Toggle({ Title = "Chest ESP", Value = false, Callback = function(v) Config.ChestESP = v end })
sEsp:Toggle({ Title = "Player ESP", Value = false, Callback = function(v) Config.PlayerESP = v end })
sEsp:Toggle({ Title = "Mob ESP", Value = false, Callback = function(v) Config.MobESP = v end })
sEsp:Toggle({ Title = "Boss ESP", Value = false, Callback = function(v) Config.BossESP = v end })
sEsp:Toggle({ Title = "Island ESP", Value = false, Callback = function(v) Config.IslandESP = v end })
sEsp:Toggle({ Title = "Flower ESP (Race V2)", Value = false, Callback = function(v) Config.FlowerESP = v end })
sEsp:Toggle({ Title = "Mirage / Kitsune ESP", Value = false, Callback = function(v) Config.MirageESP = v end })

local sWorld = vR:Section({ Title = "World & Performance" })
sWorld:Toggle({ Title = "Fullbright", Value = false, Callback = function(v)
    Config.Fullbright = v
    if not v then Lighting.Brightness = State.SavedBrightness Lighting.Ambient = State.SavedAmbient end
end })
sWorld:Toggle({ Title = "Remove Fog", Value = false, Callback = function(v)
    Config.NoFog = v
    if not v then Lighting.FogEnd = State.SavedFogEnd end
end })
sWorld:Toggle({ Title = "Walk On Water", Value = false, Callback = function(v)
    Config.WalkOnWater = v
    if not v and State.WaterPad then
        pcall(function() State.WaterPad:Destroy() end)
        State.WaterPad = nil
    end
end })
sWorld:Toggle({ Title = "FPS Boost (Low Graphics)", Value = false, Callback = function(v)
    Config.FpsBoost = v
    if v then
        for _, d in ipairs(Workspace:GetDescendants()) do
            if d:IsA("ParticleEmitter") or d:IsA("Trail") then d.Enabled = false end
        end
    end
end })
sWorld:Toggle({ Title = "Anti-AFK", Value = true, Callback = function(v) Config.AntiAfk = v end })

-- ========================
-- TAB 10: SETTINGS
-- ========================
local cfL, cfR = SetTab:Columns(2)
local sTune = cfL:Section({ Title = "Farm & Server Controls" })
sTune:Slider({ Title = "Tween Speed", Min = 100, Max = 260, Step = 5, Value = 165, Callback = function(v) Config.TweenSpeed = v end })
sTune:Slider({ Title = "Farm Hover Y Offset", Min = 10, Max = 28, Step = 1, Value = 12, Callback = function(v) Config.FarmYOffset = v end })
sTune:Segmented({ Title = "Team", Values = { "Pirates", "Marines" }, Value = "Pirates", Callback = function(v) Config.TeamChoice = v H.CommF("SetTeam", v) end })
sTune:Button({ Title = "Rejoin Current Server", Callback = function() pcall(TeleportService.TeleportToPlaceInstance, TeleportService, game.PlaceId, game.JobId, LocalPlayer) end })
sTune:Button({ Title = "Server Hop (Normal)", Callback = function() H.ServerHop(false) end })
sTune:Button({ Title = "Server Hop (Low Players)", Callback = function() H.ServerHop(true) end })

local sUi = cfR:Section({ Title = "VXNQR Interface" })
sUi:Dropdown({ Title = "Theme", Values = { "Rainbow", "Obsidian", "Graphite", "Tokyo Night", "Nord", "Catppuccin", "Dracula", "Mint", "Jester", "Gruvbox" }, Value = Config.UiTheme, Callback = function(v) Window:SetTheme(v) end })
sUi:Slider({ Title = "Glass Opacity (%)", Min = 40, Max = 100, Step = 2, Value = Config.UiOpacity, Suffix = "%", Callback = function(v) Window:SetOpacity(v) end })
sUi:Button({ Title = "Unload VXNQR HUB", Callback = function() Window:Destroy() end })

-- ========================
-- BACKGROUND LOOPS (Zero-Lag)
-- ========================

-- Smooth Heartbeat Mover + Hover Stabilizer (velocity-matched to prevent rubberbanding)
table.insert(State.Connections, RunService.Heartbeat:Connect(function(dt)
    if not State.Running then return end
    local _, hrp, hum = H.GetChar()
    if not hrp or not State.MoveTarget then return end
    local stepDt = math.min(dt, 0.05)
    local delta = State.MoveTarget - hrp.Position
    local dist = delta.Magnitude

    hrp.AssemblyAngularVelocity = Vector3.zero
    if hum then hum.Sit = false end
    H.SetHover(true)

    if dist > 3.0 then
        local spd = math.clamp(Config.TweenSpeed, 100, 220)
        local dir = delta.Unit
        local step = math.min(dist, spd * stepDt)
        hrp.AssemblyLinearVelocity = dir * spd
        if State.HoverBV and State.HoverBV.Parent == hrp then
            State.HoverBV.Velocity = dir * spd
        end
        hrp.CFrame = CFrame.new(hrp.Position + dir * step)
    elseif dist > 0.6 then
        hrp.AssemblyLinearVelocity = Vector3.zero
        if State.HoverBV and State.HoverBV.Parent == hrp then
            State.HoverBV.Velocity = Vector3.zero
        end
        hrp.CFrame = CFrame.new(State.MoveTarget)
    else
        hrp.AssemblyLinearVelocity = Vector3.zero
        if State.HoverBV and State.HoverBV.Parent == hrp then
            State.HoverBV.Velocity = Vector3.zero
        end
        if State.ManualMoveUntil > 0 and os.clock() > State.ManualMoveUntil then
            State.MoveTarget = nil
            State.ManualMoveUntil = 0
            H.SetHover(false)
        end
    end
end))

-- Infinite Geppo Air Jump
table.insert(State.Connections, UserInputService.JumpRequest:Connect(function()
    if State.Running and Config.InfGeppo then
        local _, _, hum = H.GetChar()
        if hum and hum:GetState() ~= Enum.HumanoidStateType.Jumping then
            pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end)
        end
    end
end))

table.insert(State.Connections, RunService.Stepped:Connect(function()
    if not State.Running then return end
    local char, hrp, hum = H.GetChar()
    local isMoving = (State.MoveTarget ~= nil)

    if char and isMoving then
        for _, p in ipairs(State.CharParts) do
            if p.Parent and p.CanCollide then p.CanCollide = false end
        end
        H.SetHover(true)
    elseif not isMoving then
        H.SetHover(false)
    end

    if char and (Config.NoStun or Config.NoDodgeCooldown) then
        local busy = char:FindFirstChild("Busy")
        local stun = char:FindFirstChild("Stun")
        if busy and busy:IsA("BoolValue") and busy.Value then busy.Value = false end
        if stun and stun:IsA("NumberValue") and stun.Value > 0 then stun.Value = 0 end
    end

    if hum then
        if Config.WalkSpeedEnabled then hum.WalkSpeed = Config.WalkSpeedVal end
        if Config.JumpPowerEnabled then hum.JumpPower = Config.JumpPowerVal end
        if Config.NoStun then
            pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false) end)
            pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false) end)
        end
    end

    if Config.WalkOnWater and hrp then
        if not State.WaterPad or not State.WaterPad.Parent then
            local pad = Instance.new("Part")
            pad.Name = "VXNQR_WaterPad"
            pad.Anchored = true
            pad.CanCollide = true
            pad.Transparency = 1
            pad.Size = Vector3.new(40, 2, 40)
            pad.Parent = Workspace
            State.WaterPad = pad
        end
        State.WaterPad.Position = Vector3.new(hrp.Position.X, -2, hrp.Position.Z)
    end

    if os.clock() - (State.LastLightTick or 0) > 1.5 then
        State.LastLightTick = os.clock()
        if Config.Fullbright then
            Lighting.Brightness = 2.5
            Lighting.Ambient = Color3.fromRGB(190, 190, 190)
        end
        if Config.NoFog then Lighting.FogEnd = 1e6 end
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

-- Main Farm Loop (Stationary BringAnchor -> 0 shake & 0 damage taken)
task.spawn(function()
    local function engageMob(mob, mobName, isBoss)
        local mHrp = mob:FindFirstChild("HumanoidRootPart")
        local mHum = mob:FindFirstChildOfClass("Humanoid")
        if not mHrp or not mHum then return end

        -- Keep stationary anchor per cluster so hover camera NEVER shakes
        if not State.BringAnchor or State.BringAnchorMob ~= mobName
            or (mHrp.Position - State.BringAnchor).Magnitude > 45 then
            State.BringAnchor = mHrp.Position
            State.BringAnchorMob = mobName
        end

        if isBoss then
            -- Hold steady above boss (updating only when boss moves > 6 studs) to avoid rubberband & disengage
            if not State.BossAnchor or (mHrp.Position - State.BossAnchor).Magnitude > 6 then
                State.BossAnchor = mHrp.Position
            end
            H.MoveTo(CFrame.new(State.BossAnchor + Vector3.new(0, Config.BossYOffset, 0)))
        else
            State.BossAnchor = nil
            H.BringMobs(State.BringAnchor, mobName)
            local hoverY = math.min(Config.FarmYOffset, 14)
            local lookAnchor = State.BringAnchor
            if Config.WeaponCategory == "Blox Fruit" then
                H.MoveTo(CFrame.new(lookAnchor + Vector3.new(0, hoverY, 0), lookAnchor))
                local cam = Workspace.CurrentCamera
                if cam then
                    cam.CFrame = CFrame.new(cam.CFrame.Position, lookAnchor)
                end
            else
                H.MoveTo(CFrame.new(lookAnchor + Vector3.new(0, hoverY, 0)))
            end
        end

        if Config.AutoMastery and mHum.MaxHealth > 0 and (mHum.Health / mHum.MaxHealth) * 100 <= Config.MasteryHpPct then
            H.EquipCat(Config.MasteryMethod)
            H.UseMasterySkills()
        elseif Config.AutoEquip then
            H.EquipCat(Config.WeaponCategory)
            if Config.WeaponCategory == "Blox Fruit" and (os.clock() - (State.LastFruitCast or 0) >= 0.4) then
                State.LastFruitCast = os.clock()
                H.SendSkillKey(Enum.KeyCode.Z)
                H.SendSkillKey(Enum.KeyCode.X)
                H.SendSkillKey(Enum.KeyCode.C)
                H.SendSkillKey(Enum.KeyCode.F)
            end
        end
        if Config.FastAttack then H.FastAttack(mobName) end
    end

    local function findAliveEnemy(filterFn)
        local enemies = Workspace:FindFirstChild("Enemies")
        if not enemies then return nil end
        local _, hrp = H.GetChar()
        local best, bestD = nil, math.huge
        for _, m in ipairs(enemies:GetChildren()) do
            local mHum = m:FindFirstChildOfClass("Humanoid")
            local mHrp = m:FindFirstChild("HumanoidRootPart")
            if mHrp and mHum and mHum.Health > 0 and filterFn(m) then
                local d = hrp and (mHrp.Position - hrp.Position).Magnitude or 0
                if d < bestD then bestD = d best = m end
            end
        end
        return best
    end

    while State.Running do
        task.wait(0.08)
        if State.BusyGacha then continue end
        if Config.AutoBuso and LocalPlayer.Character and not LocalPlayer.Character:FindFirstChild("HasBuso") then
            H.CommF("Buso")
        end

        if Config.AutoFarmLevel then
            local lvl = H.GetData("Level", 1)
            local q = H.GetQuest(lvl)
            if H.HasQuest() then
                local activeMob = H.GetActiveQuestMob()
                if activeMob ~= "" and activeMob ~= q.Mob then
                    H.AbandonQuest()
                    State.BringAnchor = nil
                    task.wait(0.25)
                end
            end

            if not H.HasQuest() then
                State.StatusText = "Quest: " .. q.Mob
                State.BringAnchor = nil
                local arrived = H.MoveTo(CFrame.new(q.QPos + Vector3.new(0, 6, 0)))
                local _, hrp = H.GetChar()
                if arrived or (hrp and (hrp.Position - q.QPos).Magnitude < 32) then
                    H.CommF("StartQuest", q.Quest, q.Idx)
                    task.wait(0.35)
                end
            else
                local activeMob = H.GetActiveQuestMob()
                local farmMob = (activeMob ~= "" and activeMob) or q.Mob
                local target = findAliveEnemy(function(m) return m.Name == farmMob end)
                if target then
                    State.StatusText = "Farming " .. farmMob
                    engageMob(target, farmMob)
                else
                    State.StatusText = "Waiting " .. farmMob
                    State.BringAnchor = nil
                    local waitPos = H.FindMobSpawnPos(farmMob, q.MPos)
                    H.MoveTo(CFrame.new(waitPos + Vector3.new(0, math.min(Config.FarmYOffset, 15), 0)))
                end
            end

        elseif Config.AutoFarmSelectedMob then
            local target = findAliveEnemy(function(m) return m.Name == Config.SelectedMob end)
            if target then
                State.StatusText = "Mob: " .. Config.SelectedMob
                engageMob(target, Config.SelectedMob)
            else
                State.StatusText = "Waiting " .. Config.SelectedMob
                local sp = H.FindMobSpawnPos(Config.SelectedMob, nil)
                if sp then H.MoveTo(CFrame.new(sp + Vector3.new(0, Config.FarmYOffset, 0))) end
            end

        elseif Config.AutoFarmBoss or Config.AutoFarmAllBosses then
            local boss = findAliveEnemy(function(m)
                if Config.AutoFarmBoss then
                    return m.Name == Config.SelectedBoss
                end
                return isBossModel(m)
            end)
            if boss then
                State.StatusText = "Boss: " .. boss.Name
                engageMob(boss, boss.Name, true)
            else
                if Config.AutoFarmAllBosses then
                    local wo = Workspace:FindFirstChild("_WorldOrigin")
                    local esp = wo and wo:FindFirstChild("EnemySpawns")
                    local bossSpawns = {}
                    if esp then
                        for _, sp in ipairs(esp:GetChildren()) do
                            if sp:IsA("BasePart") and string.find(sp.Name, "%[Boss%]") then
                                table.insert(bossSpawns, sp)
                            end
                        end
                    end
                    if #bossSpawns > 0 then
                        local idx = ((State.BossSpawnIdx or 0) % #bossSpawns) + 1
                        local sp = bossSpawns[idx]
                        local cleanName = sp.Name:gsub("%s*%[.-%]", "")
                        State.StatusText = "Scanning Boss: " .. cleanName
                        H.MoveTo(CFrame.new(sp.Position + Vector3.new(0, Config.BossYOffset, 0)))
                        if os.clock() - (State.LastBossScan or 0) > 2.5 then
                            State.LastBossScan = os.clock()
                            State.BossSpawnIdx = idx
                        end
                    else
                        State.StatusText = "No Boss Spawned"
                    end
                else
                    State.StatusText = "No Boss Spawned"
                end
                if Config.AutoHopBoss then H.ServerHop(false) task.wait(5) end
            end

        elseif Config.AutoFarmNearest then
            local nearest = findAliveEnemy(function() return true end)
            if nearest then
                State.StatusText = "Nearest: " .. nearest.Name
                engageMob(nearest, nearest.Name)
            end

        elseif Config.AutoChests then
            local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
            local char = LocalPlayer.Character
            local rare = false
            if Config.StopOnRareItem then
                for _, box in ipairs({ bp, char }) do
                    if box and (box:FindFirstChild("God's Chalice") or box:FindFirstChild("Fist of Darkness")) then
                        rare = true break
                    end
                end
            end
            if rare then
                Config.AutoChests = false
                State.StatusText = "Rare Item Found!"
                Window:Notify({ Title = "Chest Farm", Content = "Paused for rare drop!", Duration = 5 })
            else
                local _, hrp = H.GetChar()
                local bestChest, bestD = nil, math.huge
                if hrp then
                    for _, c in ipairs(H.GetChests()) do
                        local d = (c.Pos - hrp.Position).Magnitude
                        if d < bestD then bestD = d bestChest = c end
                    end
                end
                if bestChest then
                    State.StatusText = "Collecting Chests"
                    H.MoveTo(CFrame.new(bestChest.Pos + Vector3.new(0, 2, 0)))
                    if bestD <= 18 and type(firetouchinterest) == "function" then
                        pcall(function()
                            firetouchinterest(hrp, bestChest.Part, 0)
                            firetouchinterest(hrp, bestChest.Part, 1)
                        end)
                    end
                elseif Config.ChestHop then
                    H.ServerHop(true) task.wait(5)
                end
            end

        elseif Config.RaidKillAura or Config.AutoNextIsland then
            local anyMob = Config.RaidKillAura and findAliveEnemy(function() return true end) or nil
            if anyMob then
                State.StatusText = "Raid Combat"
                engageMob(anyMob, nil)
            elseif Config.AutoNextIsland then
                local locs = Workspace:FindFirstChild("_WorldOrigin") and Workspace._WorldOrigin:FindFirstChild("Locations")
                if locs then
                    for i = 5, 1, -1 do
                        local isl = locs:FindFirstChild("Island " .. i)
                        if isl then
                            State.StatusText = "Raid Island " .. i
                            H.MoveTo((isl:IsA("BasePart") and isl.CFrame or isl:GetPivot()) + Vector3.new(0, 18, 0))
                            break
                        end
                    end
                end
            end

        elseif Config.AutoFarmBones then
            local boneMobs = { "Reborn Skeleton", "Living Zombie", "Demonic Soul", "Posessed Mummy" }
            local target = findAliveEnemy(function(m) return table.find(boneMobs, m.Name) ~= nil end)
            if target then
                State.StatusText = "Bones: " .. target.Name
                engageMob(target, target.Name)
            else
                State.StatusText = "Haunted Castle"
                H.MoveTo(CFrame.new(-9515, 164, 5786))
            end

        elseif Config.AutoFarmCakePrince then
            local cakeMobs = { "Cake Prince", "Dough King", "Cookie Crafter", "Cake Guard", "Baking Staff", "Head Baker" }
            local target = findAliveEnemy(function(m) return table.find(cakeMobs, m.Name) ~= nil end)
            if target then
                State.StatusText = "Cake: " .. target.Name
                engageMob(target, target.Name)
            else
                State.StatusText = "Cake Land"
                H.MoveTo(CFrame.new(-2021, 37, -12028))
            end

        elseif Config.AutoFarmEctoplasm then
            local ectoMobs = { "Ship Deckhand", "Ship Engineer", "Ship Steward", "Ship Officer" }
            local target = findAliveEnemy(function(m) return table.find(ectoMobs, m.Name) ~= nil end)
            if target then
                State.StatusText = "Ectoplasm: " .. target.Name
                engageMob(target, target.Name)
            else
                State.StatusText = "Cursed Ship"
                H.MoveTo(CFrame.new(923, 126, 32852))
            end

        elseif Config.AutoFarmFactory then
            local core = findAliveEnemy(function(m) return m.Name == "Core" end)
            if core then
                State.StatusText = "Factory Core"
                engageMob(core, "Core")
            else
                State.StatusText = "Waiting Factory"
            end

        elseif Config.AutoFarmPirateRaid then
            local raider = findAliveEnemy(function(m) return m.Name == "Pirate" end)
            if raider then
                State.StatusText = "Pirate Raid"
                engageMob(raider, raider.Name)
            else
                State.StatusText = "Castle on the Sea"
                H.MoveTo(CFrame.new(-5496, 313, -2800))
            end

        elseif Config.AutoFarmElite then
            local elites = { "Deandre", "Diablo", "Urban" }
            local target = findAliveEnemy(function(m) return table.find(elites, m.Name) ~= nil end)
            if target then
                State.StatusText = "Elite: " .. target.Name
                engageMob(target, target.Name)
            else
                H.CommF("EliteHunter")
                State.StatusText = "Checking Elite"
            end

        elseif Config.AutoSeaBeasts or Config.AutoTerrorShark or Config.AutoShipRaid then
            local sbFolder = Workspace:FindFirstChild("SeaBeasts")
            local sb = sbFolder and sbFolder:FindFirstChildWhichIsA("Model")
            if Config.AutoSeaBeasts and sb and sb:FindFirstChild("HumanoidRootPart") then
                State.StatusText = "Sea Beast"
                H.MoveTo(CFrame.new(sb.HumanoidRootPart.Position + Vector3.new(0, 48, 0)))
                H.EquipCat(Config.WeaponCategory)
                H.UseMasterySkills()
                if Config.FastAttack then H.FastAttack() end
            else
                local seaMobs = { "Terrorshark", "Shark", "Piranha", "Fish Crew Member" }
                local target = findAliveEnemy(function(m) return table.find(seaMobs, m.Name) ~= nil end)
                if target then
                    State.StatusText = "Sea Event: " .. target.Name
                    engageMob(target, target.Name)
                end
            end

        elseif Config.AutoKitsuneEmber then
            local ember = Workspace:FindFirstChild("AzureEmber") or Workspace:FindFirstChild("Ember")
            if ember then
                local part = ember:IsA("BasePart") and ember or ember:FindFirstChildWhichIsA("BasePart")
                if part then
                    State.StatusText = "Azure Ember"
                    H.MoveTo(part.CFrame)
                    pcall(function()
                        require(ReplicatedStorage.Modules.Net):RemoteEvent("CollectBlueEmber"):FireServer(ember)
                    end)
                end
            end

        elseif Config.AutoFarmObservation then
            pcall(function()
                local g = require(ReplicatedStorage:FindFirstChild("Global"))
                if not (g.OM and g.OM.active) then H.CommE("Ken", true) end
            end)
            local nearest = findAliveEnemy(function() return true end)
            if nearest and nearest:FindFirstChild("HumanoidRootPart") then
                State.StatusText = "Observation Dodge"
                H.MoveTo(CFrame.new(nearest.HumanoidRootPart.Position + Vector3.new(0, 6, 4)))
            end

        elseif Config.AutoKillPlayer and Config.TargetPlayer ~= "" and Config.TargetPlayer ~= "None" then
            local targetPl = Players:FindFirstChild(Config.TargetPlayer)
            local tHrp = targetPl and targetPl.Character and targetPl.Character:FindFirstChild("HumanoidRootPart")
            if tHrp then
                State.StatusText = "Hunting " .. Config.TargetPlayer
                H.MoveTo(tHrp.CFrame * CFrame.new(0, 8, 4))
                if Config.AutoEquip then H.EquipCat(Config.WeaponCategory) end
                if Config.FastAttack then H.FastAttack() end
            end
        else
            State.StatusText = "Idle"
            State.BringAnchor = nil
            if State.ManualMoveUntil <= os.clock() then
                State.MoveTarget = nil
            end
        end

        if Config.SpectatePlayer and Config.TargetPlayer ~= "" then
            local targetPl = Players:FindFirstChild(Config.TargetPlayer)
            local tHum = targetPl and targetPl.Character and targetPl.Character:FindFirstChildOfClass("Humanoid")
            if tHum then Workspace.CurrentCamera.CameraSubject = tHum end
        end
    end
end)

-- Secondary Loop: KPIs, Stats, Fruits, Raids, Alerts
task.spawn(function()
    while State.Running do
        task.wait(0.8)
        kpi:Update({
            Level  = H.GetData("Level", 1),
            Beli   = "$" .. H.Fmt(H.GetData("Beli", 0)),
            Frags  = H.Fmt(H.GetData("Fragments", 0)),
            Status = State.StatusText,
        })

        local pts = tonumber(H.GetData("Points", 0)) or 0
        if pts > 0 then
            local amt = math.min(pts, Config.StatPointsPerTick)
            if Config.AutoStatMelee then H.CommF("AddPoint", "Melee", amt) end
            if Config.AutoStatDefense then H.CommF("AddPoint", "Defense", amt) end
            if Config.AutoStatSword then H.CommF("AddPoint", "Sword", amt) end
            if Config.AutoStatGun then H.CommF("AddPoint", "Gun", amt) end
            if Config.AutoStatFruit then H.CommF("AddPoint", "Demon Fruit", amt) end
        end

        if Config.AutoKen then
            local okG, g = pcall(require, ReplicatedStorage:FindFirstChild("Global"))
            if not (okG and g and g.OM and g.OM.active) then
                H.CommE("Ken", true)
            end
        end
        if Config.AutoRaceV3 then H.CommE("ActivateAbility") end
        if Config.AutoRaceV4 then
            local char = LocalPlayer.Character
            local re = char and char:FindFirstChild("RaceEnergy")
            local rt = char and char:FindFirstChild("RaceTransformed")
            if re and re.Value >= 1 and not (rt and rt.Value) then
                H.SendSkillKey(Enum.KeyCode.Y)
            end
        end

        if Config.AutoLawRaid then H.CommF("BlackbeardReward", "Microchip", "2") end
        if Config.AutoBartiloQuest then H.CommF("BartiloQuestProgress") end
        if Config.AutoSecondSea then H.CommF("DressrosaQuestProgress") end
        if Config.AutoThirdSea then H.CommF("ZQuestProgress", "Check") end
        if Config.AutoCDKQuest then H.CommF("CDKQuest", "SpawnBoss") end
        if Config.AutoSoulGuitar then H.CommF("GuitarPuzzleProgress", "Check") end

        if Config.BoatSpeedBoost then
            local boats = Workspace:FindFirstChild("Boats")
            if boats then
                for _, b in ipairs(boats:GetChildren()) do
                    local own = b:FindFirstChild("Owner")
                    local seat = b:FindFirstChildOfClass("VehicleSeat")
                    if own and tostring(own.Value) == LocalPlayer.Name and seat then
                        seat.MaxSpeed = Config.BoatSpeedVal
                    end
                end
            end
        end

        if Config.AutoRandomFruit and (os.clock() - State.LastGacha >= 5) then
            State.LastGacha = os.clock()
            rollRandomFruit()
        end
        if Config.AutoBuyFruit then H.CommF("PurchaseRawFruit", Config.SnipeFruit, false) end
        if Config.AutoBuyMirageFruit then H.CommF("PurchaseRawFruit", Config.SnipeFruit, true) end

        if Config.AutoCollectFruit then
            local _, hrp = H.GetChar()
            for _, obj in ipairs(Workspace:GetChildren()) do
                if (obj:IsA("Tool") or obj:IsA("Model")) and string.find(obj.Name, "Fruit") then
                    local part = obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart")
                    if part then
                        H.MoveTo(part.CFrame, true)
                        if hrp and (part.Position - hrp.Position).Magnitude <= 20 and type(firetouchinterest) == "function" then
                            pcall(function()
                                firetouchinterest(hrp, part, 0)
                                firetouchinterest(hrp, part, 1)
                            end)
                        end
                    end
                end
            end
        end

        if Config.AutoStoreFruit and (os.clock() - State.LastStore >= 2) then
            State.LastStore = os.clock()
            local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
            local char = LocalPlayer.Character
            for _, box in ipairs({ bp, char }) do
                if box then
                    for _, item in ipairs(box:GetChildren()) do
                        if item:IsA("Tool") and (string.find(item.Name, "Fruit") or item:GetAttribute("OriginalName") ~= nil) then
                            H.CommF("StoreFruit", H.GetFruitAttrKey(item), item)
                        end
                    end
                end
            end
        end

        if (Config.AutoBuyChip or Config.AutoStartRaid or Config.AutoAwaken) and State.Sea >= 2 and (os.clock() - State.LastRaidAct >= 2) then
            State.LastRaidAct = os.clock()
            if Config.AutoBuyChip then
                local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
                local char = LocalPlayer.Character
                local hasChip = false
                for _, box in ipairs({ bp, char }) do
                    if box then
                        for _, t in ipairs(box:GetChildren()) do
                            if t:IsA("Tool") and string.find(t.Name, "Microchip") then
                                hasChip = true break
                            end
                        end
                    end
                end
                if not hasChip then
                    H.CommF("RaidsNpc", "Select", Config.RaidChip)
                end
            end
            if Config.AutoStartRaid then
                H.CommF("RaidsNpc", "Start")
                local map = Workspace:FindFirstChild("Map")
                local summon = (map and map:FindFirstChild("CircleIsland") and map.CircleIsland:FindFirstChild("RaidSummon2"))
                    or (map and map:FindFirstChild("Boat Castle") and map["Boat Castle"]:FindFirstChild("RaidSummon2"))
                local cd = summon and summon:FindFirstChild("Button") and summon.Button:FindFirstChild("Main") and summon.Button.Main:FindFirstChildOfClass("ClickDetector")
                if cd and type(fireclickdetector) == "function" then
                    pcall(fireclickdetector, cd)
                end
            end
            if Config.AutoAwaken then H.CommF("Awakener", "Awaken") end
        end

        if Config.MirageNotify and (os.clock() - State.LastMirageAlert > 45) then
            local locs = Workspace:FindFirstChild("_WorldOrigin") and Workspace._WorldOrigin:FindFirstChild("Locations")
            if locs and locs:FindFirstChild("Mirage Island") then
                State.LastMirageAlert = os.clock()
                Window:Notify({ Title = "Mirage Island", Content = "Mirage Island spawned!", Duration = 6 })
            end
        end

        if Config.FullMoonNotify and (os.clock() - State.LastMoonAlert > 60) then
            local sky = Lighting:FindFirstChildOfClass("Sky")
            if sky and string.find(tostring(sky.MoonTextureId), "9709149431") then
                State.LastMoonAlert = os.clock()
                Window:Notify({ Title = "Full Moon", Content = "Full Moon is active!", Duration = 6 })
            end
        end
    end
end)

-- FPS-Style Highlight + Distance/HP ESP Loop (does zero work when all ESPs are OFF)
task.spawn(function()
    local guiParent = LocalPlayer:FindFirstChildOfClass("PlayerGui") or Workspace
    local folder = Instance.new("Folder")
    folder.Name = "VXNQR_BF_ESP"
    folder.Parent = guiParent
    State.EspFolder = folder

    -- Highlights must live in CoreGui / gethui / Workspace (Roblox does NOT render Highlights inside PlayerGui)
    local hlParent = (type(gethui) == "function" and gethui()) or game:GetService("CoreGui") or Workspace
    local hlFolder = Instance.new("Folder")
    hlFolder.Name = "VXNQR_BF_HL"
    hlFolder.Parent = hlParent

    local espCache = {}
    local espGen = 0

    local function clearEsp()
        for k, entry in pairs(espCache) do
            if entry.bb then pcall(function() entry.bb:Destroy() end) end
            if entry.hl then pcall(function() entry.hl:Destroy() end) end
            espCache[k] = nil
        end
        for _, c in ipairs(folder:GetChildren()) do c:Destroy() end
        for _, c in ipairs(hlFolder:GetChildren()) do c:Destroy() end
    end

    local function makeTag(adornee, text, col, targetModel, hlCountRef)
        local key = targetModel or adornee
        local entry = espCache[key]
        if entry and entry.bb and entry.bb.Parent then
            entry.gen = espGen
            entry.bb.Adornee = adornee
            entry.lbl.Text = text
            entry.lbl.TextColor3 = col
            if entry.hl and entry.hl.Parent then
                if hlCountRef then hlCountRef.n += 1 end
                entry.hl.FillColor = col
                entry.hl.OutlineColor = col
            elseif targetModel and hlCountRef and hlCountRef.n < 24 then
                hlCountRef.n += 1
                local hl = Instance.new("Highlight")
                hl.Adornee = targetModel
                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                hl.FillColor = col
                hl.FillTransparency = 0.72
                hl.OutlineColor = col
                hl.OutlineTransparency = 0
                hl.Parent = hlFolder
                entry.hl = hl
            end
            return
        end

        local bb = Instance.new("BillboardGui")
        bb.Adornee = adornee
        bb.Size = UDim2.fromOffset(220, 32)
        bb.StudsOffset = Vector3.new(0, 3.5, 0)
        bb.AlwaysOnTop = true
        bb.MaxDistance = 9000
        bb.Parent = folder

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.fromScale(1, 1)
        lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 13
        lbl.TextColor3 = col
        lbl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        lbl.TextStrokeTransparency = 0.1
        lbl.Text = text
        lbl.Parent = bb

        local hl = nil
        if targetModel and hlCountRef and hlCountRef.n < 24 then
            hlCountRef.n += 1
            hl = Instance.new("Highlight")
            hl.Adornee = targetModel
            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            hl.FillColor = col
            hl.FillTransparency = 0.72
            hl.OutlineColor = col
            hl.OutlineTransparency = 0
            hl.Parent = hlFolder
        end
        espCache[key] = { bb = bb, lbl = lbl, hl = hl, gen = espGen }
    end

    while State.Running do
        task.wait(1.3)
        local anyEsp = Config.FruitESP or Config.ChestESP or Config.PlayerESP
            or Config.MobESP or Config.BossESP or Config.IslandESP
            or Config.MirageESP or Config.FlowerESP

        if not anyEsp then
            if State.HadAnyEsp then
                clearEsp()
                State.HadAnyEsp = false
            end
            continue
        end
        State.HadAnyEsp = true
        local _, hrp = H.GetChar()
        if not hrp then continue end
        espGen += 1
        local hlCount = { n = 0 }

        if Config.FruitESP then
            for _, obj in ipairs(Workspace:GetChildren()) do
                if (obj:IsA("Tool") or obj:IsA("Model")) and string.find(obj.Name, "Fruit") then
                    local part = obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart")
                    if part then
                        makeTag(part, obj.Name .. " [" .. math.floor((part.Position - hrp.Position).Magnitude) .. "m]", Color3.fromRGB(255, 95, 140), obj, hlCount)
                    end
                end
            end
        end

        if Config.ChestESP then
            for _, c in ipairs(H.GetChests()) do
                local d = math.floor((c.Pos - hrp.Position).Magnitude)
                if d <= 3500 then makeTag(c.Part, c.Name .. " [" .. d .. "m]", Color3.fromRGB(250, 204, 21), c.Part, hlCount) end
            end
        end

        if Config.PlayerESP then
            for _, pl in ipairs(Players:GetPlayers()) do
                if pl ~= LocalPlayer and pl.Character and pl.Character:FindFirstChild("Head") then
                    local d = math.floor((pl.Character.Head.Position - hrp.Position).Magnitude)
                    local pHum = pl.Character:FindFirstChildOfClass("Humanoid")
                    local hpTxt = pHum and (" | " .. math.floor(pHum.Health) .. " HP") or ""
                    local plLvl = pl:FindFirstChild("Data") and pl.Data:FindFirstChild("Level") and pl.Data.Level.Value or "?"
                    makeTag(pl.Character.Head, pl.Name .. " [Lv." .. tostring(plLvl) .. " | " .. d .. "m" .. hpTxt .. "]", Color3.fromRGB(56, 189, 248), pl.Character, hlCount)
                end
            end
        end

        if Config.MobESP or Config.BossESP then
            local enemies = Workspace:FindFirstChild("Enemies")
            if enemies then
                for _, m in ipairs(enemies:GetChildren()) do
                    local mHrp = m:FindFirstChild("HumanoidRootPart")
                    local mHum = m:FindFirstChildOfClass("Humanoid")
                    if mHrp and mHum and mHum.Health > 0 then
                        local isBoss = isBossModel(m, mHum)
                        if (isBoss and Config.BossESP) or (not isBoss and Config.MobESP) then
                            local d = math.floor((mHrp.Position - hrp.Position).Magnitude)
                            if d <= 2500 then
                                local tag = m.Name .. " [" .. d .. "m | " .. math.floor(mHum.Health) .. " HP]"
                                makeTag(m:FindFirstChild("Head") or mHrp, tag, isBoss and Color3.fromRGB(248, 113, 113) or Color3.fromRGB(163, 230, 53), m, hlCount)
                            end
                        end
                    end
                end
            end
        end

        if Config.IslandESP or Config.MirageESP then
            local locs = Workspace:FindFirstChild("_WorldOrigin") and Workspace._WorldOrigin:FindFirstChild("Locations")
            if locs then
                for _, isl in ipairs(locs:GetChildren()) do
                    local isSpec = (isl.Name == "Mirage Island" or isl.Name == "Kitsune Island")
                    if (isSpec and Config.MirageESP) or Config.IslandESP then
                        local part = isl:IsA("BasePart") and isl or isl:FindFirstChildWhichIsA("BasePart")
                        if part then
                            makeTag(part, isl.Name .. " [" .. math.floor((part.Position - hrp.Position).Magnitude) .. "m]", isSpec and Color3.fromRGB(192, 132, 252) or Color3.fromRGB(74, 222, 128))
                        end
                    end
                end
            end
        end

        if Config.FlowerESP then
            for _, fn in ipairs({ "Flower1", "Flower2", "Flower3" }) do
                local fl = Workspace:FindFirstChild(fn)
                if fl then
                    local part = fl:IsA("BasePart") and fl or fl:FindFirstChildWhichIsA("BasePart")
                    if part then
                        makeTag(part, fn .. " [" .. math.floor((part.Position - hrp.Position).Magnitude) .. "m]", Color3.fromRGB(244, 114, 182))
                    end
                end
            end
        end

        for k, entry in pairs(espCache) do
            if entry.gen ~= espGen then
                if entry.bb then pcall(function() entry.bb:Destroy() end) end
                if entry.hl then pcall(function() entry.hl:Destroy() end) end
                espCache[k] = nil
            end
        end
    end
end)

State.HlFolder = (type(gethui) == "function" and gethui():FindFirstChild("VXNQR_BF_HL"))
    or (game:GetService("CoreGui"):FindFirstChild("VXNQR_BF_HL"))
    or Workspace:FindFirstChild("VXNQR_BF_HL")

Window:OnUnload(function()
    State.Running = false
    H.StopTween()
    H.SetHover(false)
    if State.WaterPad then pcall(function() State.WaterPad:Destroy() end) end
    for _, c in ipairs(State.Connections) do pcall(function() c:Disconnect() end) end
    if State.EspFolder then pcall(function() State.EspFolder:Destroy() end) end
    if State.HlFolder then pcall(function() State.HlFolder:Destroy() end) end
    Lighting.FogEnd = State.SavedFogEnd
    Lighting.Brightness = State.SavedBrightness
    Lighting.Ambient = State.SavedAmbient
end)

if type(getgenv) == "function" then
    getgenv().VXNQR_BF_STOP = function()
        pcall(function() Window:Destroy() end)
    end
end

Window:Notify({
    Title = "VXNQR HUB  |  Blox Fruits",
    Content = "Loaded " .. State.SeaName .. " (GuideData + Net ready).",
    Duration = 4,
})

return Window
