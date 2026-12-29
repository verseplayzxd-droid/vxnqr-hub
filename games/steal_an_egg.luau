--[[
    VXNQR HUB - Dedicated Steal An Egg Module
    Built directly from live game internals (PlaceId: 107778070777162, GameId: 10563114921).
    Uses Maclib UI adapter (core/ui.luau), bespoke 128x128 vector icons, and verified client modules/remotes:
      - EggState (ReadFieldEggs, ReadOwnedEggs, CarryFieldEgg, PlantEgg, BeginHatch, FinishHatch, SetLocked)
      - PlotState (ResolvePlot, CenterPoint, PetArea, RespawnPointCFrame)
      - BaseUpgrade / Treadmills / Haul / Codex / AwayEarnings / PetWheel / OnboardingQuestline
]]

local LoaderCtx = ...

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local PathfindingService = game:GetService("PathfindingService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local MarketplaceService = game:GetService("MarketplaceService")
local VirtualUser = game:GetService("VirtualUser")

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

-- Safe game module requires (verified against ReplicatedStorage)
local function safeRequire(inst)
    if not inst then return nil end
    local ok, mod = pcall(require, inst)
    return if ok then mod else nil
end

local ClientFolder = ReplicatedStorage:FindFirstChild("Client")
local SharedFolder = ReplicatedStorage:FindFirstChild("Shared")
local DataFolder = ReplicatedStorage:FindFirstChild("Data")
local NetFolder = ReplicatedStorage:FindFirstChild("Packages") and ReplicatedStorage.Packages:FindFirstChild("Networking")

local EggState = safeRequire(ClientFolder and ClientFolder:FindFirstChild("EggState"))
local PlotState = safeRequire(ClientFolder and ClientFolder:FindFirstChild("PlotState"))
local SaveMod = safeRequire(SharedFolder and SharedFolder:FindFirstChild("Save"))
local RarityMod = safeRequire(DataFolder and DataFolder:FindFirstChild("Rarity"))
local AssetsMod = safeRequire(DataFolder and DataFolder:FindFirstChild("Assets"))
local BasesMod = safeRequire(DataFolder and DataFolder:FindFirstChild("Bases"))
local TreadmillsMod = safeRequire(DataFolder and DataFolder:FindFirstChild("Treadmills"))
local MutCatalog = safeRequire(SharedFolder and SharedFolder:FindFirstChild("Modules") and SharedFolder.Modules:FindFirstChild("Mutations") and SharedFolder.Modules.Mutations:FindFirstChild("Catalog"))

local function getRemote(name)
    return NetFolder and NetFolder:FindFirstChild(name) or nil
end

local function invokeRemote(name, ...)
    local rf = getRemote(name)
    if rf and rf:IsA("RemoteFunction") then
        return pcall(rf.InvokeServer, rf, ...)
    end
    return false, "Missing remote " .. tostring(name)
end

local function fireRemote(name, ...)
    local re = getRemote(name)
    if re and re:IsA("RemoteEvent") then
        return pcall(re.FireServer, re, ...)
    end
    return false, "Missing remote " .. tostring(name)
end

local ExperienceName = (type(LoaderCtx) == "table" and LoaderCtx.Route and LoaderCtx.Route.ExperienceName) or "Steal An Egg"
if ExperienceName == "Steal An Egg" then
    local okInfo, info = pcall(function()
        if type(MarketplaceService.GetProductInfoAsync) == "function" then
            return MarketplaceService:GetProductInfoAsync(game.PlaceId)
        end
        return MarketplaceService:GetProductInfo(game.PlaceId)
    end)
    if okInfo and type(info) == "table" and type(info.Name) == "string" and info.Name ~= "" then
        ExperienceName = info.Name
    end
end

local RARITY_ORDER = {
    Common = 1, Uncommon = 2, Rare = 3, SuperRare = 4, Epic = 5, Legendary = 6,
    Mythic = 7, Cosmic = 8, BrainrotGod = 9, Secret = 10, Divine = 11,
    Eternal = 12, Titan = 13, Transcendent = 14, Prismatic = 15,
    Rainbow = 16, LightDark = 17, Limited = 18,
}
local RARITY_LIST = {
    "Secret", "Divine", "Eternal", "Titan", "Transcendent", "Prismatic",
    "Rainbow", "LightDark", "Limited", "Cosmic", "BrainrotGod", "Mythic",
    "Legendary", "Epic", "SuperRare", "Rare", "Uncommon", "Common",
}
local RARITY_COLORS = {
    Common = Color3.fromRGB(180, 188, 200),
    Uncommon = Color3.fromRGB(74, 222, 128),
    Rare = Color3.fromRGB(59, 130, 246),
    SuperRare = Color3.fromRGB(96, 165, 250),
    Epic = Color3.fromRGB(168, 85, 247),
    Legendary = Color3.fromRGB(250, 204, 21),
    Mythic = Color3.fromRGB(244, 63, 94),
    Cosmic = Color3.fromRGB(56, 189, 248),
    BrainrotGod = Color3.fromRGB(251, 146, 60),
    Secret = Color3.fromRGB(236, 72, 153),
    Divine = Color3.fromRGB(253, 224, 71),
    Eternal = Color3.fromRGB(45, 212, 191),
    Titan = Color3.fromRGB(248, 113, 113),
    Transcendent = Color3.fromRGB(192, 132, 252),
    Prismatic = Color3.fromRGB(244, 114, 182),
    Rainbow = Color3.fromRGB(255, 160, 122),
    LightDark = Color3.fromRGB(129, 140, 248),
    Limited = Color3.fromRGB(251, 191, 36),
}

local MUTATION_LIST = {}
if type(MutCatalog) == "table" then
    for k, v in pairs(MutCatalog) do
        if type(k) == "string" then
            table.insert(MUTATION_LIST, k)
        elseif type(v) == "table" and (v.Name or v._id or v.Id) then
            table.insert(MUTATION_LIST, tostring(v.Name or v._id or v.Id))
        end
    end
    table.sort(MUTATION_LIST)
end
if #MUTATION_LIST == 0 then
    MUTATION_LIST = {
        "Alien", "Arctic", "Aurora", "Boss", "CandyCrystal", "Copper", "DarkMatter",
        "Enchanted", "Frostbite", "Golden", "GreatBloom", "Jolly", "Maple",
        "Monstrous", "Musical", "Nitro", "Rainbow", "Sakura", "Scrambled",
        "Silver", "Spectral", "Thunderous", "Wanted",
    }
end

local AREA_LIST = {
    "All areas", "Forest", "CherryBlossom", "Cosmic", "LightDark",
    "ButterflyBloom", "Christmas Village", "Snow", "Volcano", "Alien",
}

local State = {
    -- Steal
    AutoSteal = false,
    StealPriority = "Highest rarity",
    TravelMode = "Walk (Safe)",
    TweenSpeed = 90,
    StealCooldown = 1.0,
    SafeGuardCheck = true,
    AutoReturnOnCarry = true,
    TargetRarities = { "Secret", "Divine", "Eternal", "Titan", "Transcendent", "Prismatic", "Cosmic", "BrainrotGod", "Mythic", "Legendary" },
    TargetMutations = {},
    RequireMutation = false,
    AreaFilter = "All areas",

    -- Base & Hatch
    AutoPlaceEggs = false,
    AutoHatch = false,
    AutoEquipBest = false,
    AutoAwayEarnings = false,
    AutoUpgradeBase = false,
    AutoSellAll = false,

    -- Train & Rewards
    AutoAfkTreadmill = false,
    AutoUpgradeTreadmill = false,
    WalkSpeedEnabled = false,
    WalkSpeed = 65,
    InfiniteJump = false,
    Noclip = false,
    AutoCodex = false,
    AutoQuests = false,
    AutoWheel = false,

    -- Visuals & Utility
    EggEsp = false,
    GuardEsp = false,
    PlayerEsp = false,
    BypassBarriers = false,
    CustomFovEnabled = false,
    CustomFov = 85,
    Fullbright = false,
    AntiAfk = true,

    -- UI
    UiTheme = "Rainbow",
    UiTransparent = true,
    UiOpacity = 68,
    ToggleKey = "RightControl",
}

local Session = {
    Unloaded = false,
    StolenCount = 0,
    HatchedCount = 0,
    PlacedCount = 0,
    LastStealAt = 0,
    IsStealing = false,
}

local Connections = {}
local UnloadHooks = {}
local BarrierRestore = {}
local SavedLighting = {
    Brightness = Lighting.Brightness,
    ClockTime = Lighting.ClockTime,
    FogEnd = Lighting.FogEnd,
    GlobalShadows = Lighting.GlobalShadows,
    Ambient = Lighting.Ambient,
    OutdoorAmbient = Lighting.OutdoorAmbient,
}
local DefaultFov = (Workspace.CurrentCamera and Workspace.CurrentCamera.FieldOfView) or 70

local function onUnload(fn)
    table.insert(UnloadHooks, fn)
end

local function addConn(sig, fn)
    local c = sig:Connect(fn)
    table.insert(Connections, c)
    return c
end

local function formatNumber(n)
    local num = tonumber(n) or 0
    if num >= 1e12 then return string.format("%.2fT", num / 1e12)
    elseif num >= 1e9 then return string.format("%.2fB", num / 1e9)
    elseif num >= 1e6 then return string.format("%.2fM", num / 1e6)
    elseif num >= 1e3 then return string.format("%.1fK", num / 1e3)
    else return tostring(math.floor(num)) end
end

local function toStringSet(list)
    local set = {}
    for _, v in ipairs(list or {}) do
        set[tostring(v)] = true
    end
    return set
end

local function toStringArray(arrOrMap)
    local out = {}
    if type(arrOrMap) ~= "table" then return out end
    for k, v in pairs(arrOrMap) do
        if type(k) == "number" and type(v) == "string" then
            table.insert(out, v)
        elseif type(k) == "string" and v == true then
            table.insert(out, k)
        end
    end
    table.sort(out)
    return out
end

local function getCharParts()
    local char = LocalPlayer.Character
    if not char then return nil, nil, nil end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    return char, hrp, hum
end

local function resolveAssetMeta(assetCategory)
    if type(AssetsMod) ~= "table" or not assetCategory then
        return "Common", tostring(assetCategory or "Unknown")
    end
    local dir = AssetsMod.Directory or AssetsMod.ASSETS or AssetsMod.Assets or AssetsMod
    local entry = type(dir) == "table" and dir[assetCategory] or nil
    if type(entry) ~= "table" then
        return "Common", tostring(assetCategory)
    end
    local rName = "Common"
    if type(entry.Rarity) == "string" then
        rName = entry.Rarity
    elseif type(entry.Rarity) == "table" then
        rName = tostring(entry.Rarity.Name or entry.Rarity._id or entry.Rarity.Id or "Common")
    end
    local dName = tostring(entry.Name or entry.DisplayName or assetCategory)
    return rName, dName
end

local function extractMutationsList(mutField)
    local list = {}
    if type(mutField) ~= "table" then return list end
    for k, v in pairs(mutField) do
        if type(k) == "number" and type(v) == "string" then
            table.insert(list, v)
        elseif type(k) == "string" and v == true then
            table.insert(list, k)
        elseif type(v) == "table" and (v.Name or v.Id) then
            table.insert(list, tostring(v.Name or v.Id))
        end
    end
    return list
end

local function getPlot()
    if PlotState and type(PlotState.ResolvePlot) == "function" then
        local ok, p = pcall(PlotState.ResolvePlot)
        if ok and type(p) == "table" then return p end
    end
    local plots = Workspace:FindFirstChild("Plots")
    if plots then
        for _, m in ipairs(plots:GetChildren()) do
            if m:GetAttribute("OwnerUserId") == LocalPlayer.UserId then
                local tu = m:FindFirstChild("ToUpdate")
                return {
                    PlotFolder = m,
                    CenterPoint = m:FindFirstChild("CenterPoint"),
                    PetArea = tu and tu:FindFirstChild("PetArea"),
                }
            end
        end
    end
    return nil
end

local function getDeliveryCFrame()
    local world = Workspace:FindFirstChild("World")
    local dh = world and world:FindFirstChild("DeliveryHitbox")
    if dh and dh:IsA("BasePart") then
        return dh.CFrame + Vector3.new(0, 4, 0)
    end
    local plot = getPlot()
    if plot then
        if plot.RespawnPointCFrame then return plot.RespawnPointCFrame end
        if plot.CenterPoint and plot.CenterPoint:IsA("BasePart") then
            return plot.CenterPoint.CFrame + Vector3.new(0, 4, 0)
        end
    end
    return nil
end

local function travelTo(targetCFrame)
    local _, hrp, hum = getCharParts()
    if not hrp or not hum or not targetCFrame then return false end
    if hum.Sit then hum.Sit = false end

    local targetPos = targetCFrame.Position
    if (hrp.Position - targetPos).Magnitude <= 6 then
        return true
    end

    if State.TravelMode == "Walk (Safe)" then
        local path = PathfindingService:CreatePath({ AgentRadius = 2.5, AgentHeight = 5, AgentCanJump = true })
        local okP = pcall(function() path:ComputeAsync(hrp.Position, targetPos) end)
        local waypoints = (okP and path.Status == Enum.PathStatus.Success) and path:GetWaypoints() or nil
        if waypoints and #waypoints > 1 then
            for i = 2, #waypoints do
                if Session.Unloaded or (not State.AutoSteal and not State.AutoReturnOnCarry) then
                    break
                end
                local wp = waypoints[i]
                if wp.Action == Enum.PathWaypointAction.Jump then
                    hum.Jump = true
                end
                hum:MoveTo(wp.Position)
                local t0 = os.clock()
                while (hrp.Position - wp.Position).Magnitude > 5 and (os.clock() - t0) < 2.2 do
                    if Session.Unloaded then return false end
                    task.wait(0.08)
                end
            end
        else
            hum:MoveTo(targetPos)
            local t0 = os.clock()
            while (hrp.Position - targetPos).Magnitude > 7 and (os.clock() - t0) < 6 do
                if Session.Unloaded then return false end
                task.wait(0.1)
            end
        end
        return (hrp.Position - targetPos).Magnitude <= 14
    end

    -- Tween mode (only when user explicitly selects Tween)
    local dist = (hrp.Position - targetPos).Magnitude
    local speed = math.clamp(tonumber(State.TweenSpeed) or 90, 35, 160)
    local dur = math.clamp(dist / speed, 0.2, 14)
    local tw = TweenService:Create(hrp, TweenInfo.new(dur, Enum.EasingStyle.Linear), { CFrame = targetCFrame })
    local zeroConn = RunService.Heartbeat:Connect(function()
        if hrp and hrp.Parent then
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
        end
    end)
    tw:Play()
    tw.Completed:Wait()
    zeroConn:Disconnect()
    return true
end

local function isPositionSafeFromGuards(pos)
    if not State.SafeGuardCheck then return true end
    local guards = Workspace:FindFirstChild("_Guards")
    if not guards then return true end
    for _, g in ipairs(guards:GetDescendants()) do
        if g:IsA("Model") and g:GetAttribute("Sleeping") ~= true then
            local root = g:FindFirstChild("HumanoidRootPart") or g:FindFirstChild("Head") or g.PrimaryPart
            if root and root:IsA("BasePart") then
                if (root.Position - pos).Magnitude < 28 then
                    return false
                end
            end
        end
    end
    return true
end

local function collectFieldEggCandidates(applyFilters)
    local results = {}
    if not EggState or type(EggState.ReadFieldEggs) ~= "function" then
        return results
    end
    local ok, raw = pcall(EggState.ReadFieldEggs)
    if not ok or type(raw) ~= "table" then return results end

    local _, hrp = getCharParts()
    local myPos = hrp and hrp.Position or Vector3.zero
    local raritySet = toStringSet(State.TargetRarities)
    local mutSet = toStringSet(State.TargetMutations)
    local hasRarityFilter = next(raritySet) ~= nil
    local hasMutFilter = next(mutSet) ~= nil

    local function inspectBucket(tbl)
        for uidKey, rec in pairs(tbl) do
            if type(rec) == "table" and (rec.Uid or rec.AssetCategory) then
                local cf = rec.BottomCFrame or rec.BoundsCFrame
                if typeof(cf) == "CFrame" then
                    local uid = tostring(rec.Uid or uidKey)
                    local cat = tostring(rec.AssetCategory or "Egg")
                    local area = tostring(rec.AreaId or "Unknown")
                    local rarity, dispName = resolveAssetMeta(cat)
                    local muts = extractMutationsList(rec.Mutations)
                    local dist = (cf.Position - myPos).Magnitude

                    local pass = true
                    if applyFilters then
                        if State.AreaFilter ~= "All areas" and area ~= State.AreaFilter then
                            pass = false
                        end
                        if pass and hasRarityFilter and not raritySet[rarity] then
                            pass = false
                        end
                        if pass and State.RequireMutation and #muts == 0 then
                            pass = false
                        end
                        if pass and hasMutFilter then
                            local matchedMut = false
                            for _, m in ipairs(muts) do
                                if mutSet[m] then matchedMut = true break end
                            end
                            if not matchedMut then pass = false end
                        end
                        if pass and not isPositionSafeFromGuards(cf.Position) then
                            pass = false
                        end
                    end

                    if pass then
                        table.insert(results, {
                            Uid = uid,
                            NestId = rec.NestId,
                            AreaId = area,
                            AssetCategory = cat,
                            Name = dispName,
                            Rarity = rarity,
                            RarityRank = RARITY_ORDER[rarity] or 0,
                            Mutations = muts,
                            CFrame = cf,
                            Distance = dist,
                            State = tostring(rec.State or "Slot"),
                        })
                    end
                end
            end
        end
    end

    if type(raw.Records) == "table" then
        inspectBucket(raw.Records)
    elseif type(raw.Eggs) == "table" then
        inspectBucket(raw.Eggs)
    else
        for _, sub in pairs(raw) do
            if type(sub) == "table" then
                inspectBucket(sub)
            end
        end
    end

    table.sort(results, function(a, b)
        if State.StealPriority == "Closest" then
            return a.Distance < b.Distance
        elseif State.StealPriority == "Has mutation" then
            if (#a.Mutations > 0) ~= (#b.Mutations > 0) then
                return #a.Mutations > #b.Mutations
            end
            return a.RarityRank > b.RarityRank
        end
        if a.RarityRank ~= b.RarityRank then
            return a.RarityRank > b.RarityRank
        end
        return a.Distance < b.Distance
    end)

    return results
end

-- Create Maclib Window
local Window = UILib.CreateWindow({
    Title = "VXNQR HUB",
    SubTitle = ExperienceName,
    Icon = "vxnqr",
    Theme = State.UiTheme,
    Transparent = State.UiTransparent,
    Opacity = State.UiOpacity,
    DeferShow = (type(LoaderCtx) == "table" and LoaderCtx.DeferShow == true),
    CustomPfp = "assets/vxnqr_pfp.png",
    RepoBase = REPO_BASE,
    Icons = IconsMod,
    Fluent = type(LoaderCtx) == "table" and LoaderCtx.Fluent or nil,
})

local function notify(title, msg, dur)
    if not Session.Unloaded then
        Window:Notify({ Title = title, Content = msg, Duration = dur or 3.2 })
    end
end

local UI = {}

-- TAB 1: STEAL
do
    local tab = Window:Tab({ Title = "Steal", Icon = "crosshair", Category = "Automation" })
    UI.KpiSteal = tab:Stats({
        { Key = "Carry", Label = "Carry", Value = "Idle", Sub = "Ready" },
        { Key = "Best", Label = "Best target", Value = "Scanning", Sub = "Field" },
        { Key = "Count", Label = "Field eggs", Value = "0", Sub = "0 matching" },
        { Key = "Stolen", Label = "Stolen", Value = "0", Sub = "Session", Color = "Accent" },
    })

    local colL, colR = tab:Columns(2)
    local secAuto = colL:Section({ Title = "Auto Steal", Opened = true })
    UI.AutoSteal = secAuto:Toggle({ Title = "Auto steal eggs", Value = State.AutoSteal, Callback = function(v) State.AutoSteal = v end })
    UI.StealPriority = secAuto:Dropdown({
        Title = "Target priority",
        Values = { "Highest rarity", "Closest", "Has mutation" },
        Value = State.StealPriority,
        Callback = function(v) State.StealPriority = v or "Highest rarity" end,
    })
    UI.TravelMode = secAuto:Segmented({
        Title = "Travel mode",
        Values = { "Walk (Safe)", "Tween (Risky)" },
        Value = State.TravelMode,
        Callback = function(v) State.TravelMode = v or "Walk (Safe)" end,
    })
    UI.TweenSpeed = secAuto:Slider({
        Title = "Tween speed",
        Step = 10,
        Value = { Min = 40, Max = 300, Default = State.TweenSpeed },
        Callback = function(v) State.TweenSpeed = v end,
    })
    UI.StealCooldown = secAuto:Slider({
        Title = "Steal cooldown (s)",
        Step = 0.05,
        Value = { Min = 0.25, Max = 3.0, Default = State.StealCooldown },
        Callback = function(v) State.StealCooldown = v end,
    })
    UI.SafeGuardCheck = secAuto:Toggle({ Title = "Avoid awake guards", Value = State.SafeGuardCheck, Callback = function(v) State.SafeGuardCheck = v end })
    UI.AutoReturnOnCarry = secAuto:Toggle({ Title = "Auto deliver on carry", Value = State.AutoReturnOnCarry, Callback = function(v) State.AutoReturnOnCarry = v end })
    secAuto:Button({
        Title = "Steal best field egg now",
        Callback = function()
            local list = collectFieldEggCandidates(true)
            if #list == 0 then
                list = collectFieldEggCandidates(false)
            end
            local target = list[1]
            if not target then
                notify("No eggs", "No field eggs available right now.", 2.5)
                return
            end
            travelTo(target.CFrame + Vector3.new(0, 3, 0))
            task.wait(0.08)
            local ok, msg = EggState.CarryFieldEgg(target.Uid, target.NestId)
            if ok then
                Session.StolenCount += 1
                local deliv = getDeliveryCFrame()
                if deliv then
                    task.wait(0.08)
                    travelTo(deliv)
                end
                notify("Stole egg", target.Name .. " (" .. target.Rarity .. ")", 2.5)
            else
                notify("Steal failed", tostring(msg or "Could not grab egg"), 2.5)
            end
        end,
    })

    local secFilt = colR:Section({ Title = "Target Filters", Opened = true })
    UI.TargetRarities = secFilt:Dropdown({
        Title = "Target rarities",
        Values = RARITY_LIST,
        Value = State.TargetRarities,
        Multi = true,
        Callback = function(vals) State.TargetRarities = toStringArray(vals) end,
    })
    UI.TargetMutations = secFilt:Dropdown({
        Title = "Target mutations",
        Values = MUTATION_LIST,
        Value = State.TargetMutations,
        Multi = true,
        Callback = function(vals) State.TargetMutations = toStringArray(vals) end,
    })
    UI.RequireMutation = secFilt:Toggle({ Title = "Require any mutation", Value = State.RequireMutation, Callback = function(v) State.RequireMutation = v end })
    UI.AreaFilter = secFilt:Dropdown({
        Title = "Area filter",
        Values = AREA_LIST,
        Value = State.AreaFilter,
        Callback = function(v) State.AreaFilter = v or "All areas" end,
    })
    UI.ParaRadar = secFilt:Paragraph({ Title = "Target Radar", Desc = "Scanning field eggs..." })
end

-- TAB 2: BASE & HATCH
do
    local tab = Window:Tab({ Title = "Base", Icon = "farm", Category = "Automation" })
    UI.KpiBase = tab:Stats({
        { Key = "Mps", Label = "Money/s", Value = "$0/s", Sub = "Income", Color = "Success" },
        { Key = "Tier", Label = "Base level", Value = "0", Sub = "Plot" },
        { Key = "Inv", Label = "Egg satchel", Value = "0", Sub = "Queued" },
        { Key = "Hatched", Label = "Hatched", Value = "0", Sub = "Session", Color = "Accent" },
    })

    local colL, colR = tab:Columns(2)
    local secHatch = colL:Section({ Title = "Place & Hatch", Opened = true })
    UI.AutoPlaceEggs = secHatch:Toggle({ Title = "Auto place eggs on plot", Value = State.AutoPlaceEggs, Callback = function(v) State.AutoPlaceEggs = v end })
    UI.AutoHatch = secHatch:Toggle({ Title = "Auto hatch ready eggs", Value = State.AutoHatch, Callback = function(v) State.AutoHatch = v end })
    UI.AutoEquipBest = secHatch:Toggle({ Title = "Auto equip best pets", Value = State.AutoEquipBest, Callback = function(v) State.AutoEquipBest = v end })
    UI.AutoAwayEarnings = secHatch:Toggle({ Title = "Auto collect away earnings", Value = State.AutoAwayEarnings, Callback = function(v) State.AutoAwayEarnings = v end })
    secHatch:Button({
        Title = "Equip best pets now",
        Callback = function()
            invokeRemote("RF/Haul/WearBest")
            notify("Equipped best", "Requested best pet loadout.", 2.2)
        end,
    })

    local secUp = colR:Section({ Title = "Base Upgrades & Sell", Opened = true })
    UI.AutoUpgradeBase = secUp:Toggle({ Title = "Auto upgrade base", Value = State.AutoUpgradeBase, Callback = function(v) State.AutoUpgradeBase = v end })
    UI.AutoSellAll = secUp:Toggle({ Title = "Auto sell full satchel", Value = State.AutoSellAll, Callback = function(v) State.AutoSellAll = v end })
    secUp:Button({
        Title = "Upgrade base now",
        Callback = function()
            fireRemote("RE/Homestead/AskBaseTierRaise")
            notify("Base upgrade", "Sent base tier upgrade request.", 2.2)
        end,
    })
    secUp:Button({
        Title = "Sell satchel pets now",
        Callback = function()
            Window:Dialog({
                Title = "Sell satchel",
                Content = "Sell all unequipped pets in your satchel for cash?",
                ConfirmText = "Sell",
                CancelText = "Cancel",
                OnConfirm = function()
                    invokeRemote("RF/Haul/OfferFullSatchelSale")
                    fireRemote("RE/PetSatchel/SellEveryPet")
                    notify("Sold", "Satchel sell requested.", 2.5)
                end,
            })
        end,
    })
    secUp:Button({
        Title = "Lock high-rarity placed eggs",
        Callback = function()
            if not EggState or type(EggState.ReadOwnedEggs) ~= "function" then return end
            local owned = EggState.ReadOwnedEggs()
            local locked = 0
            for _, bucket in pairs(owned or {}) do
                if type(bucket) == "table" and bucket.OwnerUserId == LocalPlayer.UserId then
                    for uid, rec in pairs(bucket.Records or {}) do
                        local r = resolveAssetMeta(rec.AssetCategory)
                        if (RARITY_ORDER[r] or 0) >= RARITY_ORDER.Mythic then
                            pcall(EggState.SetLocked, tostring(rec.Uid or uid), true)
                            locked += 1
                        end
                    end
                end
            end
            notify("Locked eggs", "Locked " .. locked .. " Mythic+ placed eggs.", 2.5)
        end,
    })
end

-- TAB 3: TRAIN & REWARDS
do
    local tab = Window:Tab({ Title = "Train", Icon = "zap", Category = "Automation" })
    local colL, colR = tab:Columns(2)

    local secTrain = colL:Section({ Title = "Treadmill & Movement", Opened = true })
    UI.AutoAfkTreadmill = secTrain:Toggle({ Title = "Auto AFK treadmill", Value = State.AutoAfkTreadmill, Callback = function(v) State.AutoAfkTreadmill = v end })
    UI.AutoUpgradeTreadmill = secTrain:Toggle({ Title = "Auto upgrade treadmill", Value = State.AutoUpgradeTreadmill, Callback = function(v) State.AutoUpgradeTreadmill = v end })
    UI.WalkSpeedEnabled = secTrain:Toggle({ Title = "Custom WalkSpeed", Value = State.WalkSpeedEnabled, Callback = function(v) State.WalkSpeedEnabled = v end })
    UI.WalkSpeed = secTrain:Slider({
        Title = "WalkSpeed",
        Step = 2,
        Value = { Min = 16, Max = 260, Default = State.WalkSpeed },
        Callback = function(v) State.WalkSpeed = v end,
    })
    UI.InfiniteJump = secTrain:Toggle({ Title = "Infinite jump", Value = State.InfiniteJump, Callback = function(v) State.InfiniteJump = v end })
    UI.Noclip = secTrain:Toggle({ Title = "Noclip", Value = State.Noclip, Callback = function(v) State.Noclip = v end })

    local secRew = colR:Section({ Title = "Rewards & Quests", Opened = true })
    UI.AutoCodex = secRew:Toggle({ Title = "Auto claim Codex index", Value = State.AutoCodex, Callback = function(v) State.AutoCodex = v end })
    UI.AutoQuests = secRew:Toggle({ Title = "Auto claim quests", Value = State.AutoQuests, Callback = function(v) State.AutoQuests = v end })
    UI.AutoWheel = secRew:Toggle({ Title = "Auto spin Pet Wheel", Value = State.AutoWheel, Callback = function(v) State.AutoWheel = v end })
    secRew:Button({
        Title = "Claim Codex + Group Perk now",
        Callback = function()
            invokeRemote("RF/Codex/AskRedeemAll")
            invokeRemote("RF/GroupPerk/RedeemPerk")
            invokeRemote("RF/AwayEarnings/AskCollect")
            notify("Claimed", "Requested Codex, Group Perk, and Away Earnings.", 2.5)
        end,
    })
end

-- TAB 4: VISUALS & WORLD
do
    local tab = Window:Tab({ Title = "Visuals", Icon = "eye", Category = "World & Event" })
    local colL, colR = tab:Columns(2)

    local secEsp = colL:Section({ Title = "ESP & Vision", Opened = true })
    UI.EggEsp = secEsp:Toggle({ Title = "Field Egg ESP", Value = State.EggEsp, Callback = function(v) State.EggEsp = v end })
    UI.GuardEsp = secEsp:Toggle({ Title = "Guard Alert ESP", Value = State.GuardEsp, Callback = function(v) State.GuardEsp = v end })
    UI.PlayerEsp = secEsp:Toggle({ Title = "Player ESP", Value = State.PlayerEsp, Callback = function(v) State.PlayerEsp = v end })
    UI.BypassBarriers = secEsp:Toggle({ Title = "Disable area barrier collision", Value = State.BypassBarriers, Callback = function(v) State.BypassBarriers = v end })
    UI.CustomFovEnabled = secEsp:Toggle({ Title = "Custom FOV", Value = State.CustomFovEnabled, Callback = function(v) State.CustomFovEnabled = v end })
    UI.CustomFov = secEsp:Slider({
        Title = "Field of view",
        Step = 1,
        Value = { Min = 50, Max = 120, Default = State.CustomFov },
        Callback = function(v) State.CustomFov = v end,
    })
    UI.Fullbright = secEsp:Toggle({ Title = "Fullbright", Value = State.Fullbright, Callback = function(v) State.Fullbright = v end })

    local secTp = colR:Section({ Title = "Teleports", Opened = true })
    secTp:Button({
        Title = "Teleport to my base",
        Callback = function()
            local plot = getPlot()
            if plot and (plot.RespawnPointCFrame or plot.CenterPoint) then
                local cf = plot.RespawnPointCFrame or (plot.CenterPoint.CFrame + Vector3.new(0, 4, 0))
                travelTo(cf)
            end
        end,
    })
    secTp:Button({
        Title = "Teleport to delivery zone",
        Callback = function()
            local cf = getDeliveryCFrame()
            if cf then travelTo(cf) end
        end,
    })
    secTp:Button({
        Title = "Teleport to Spawn",
        Callback = function()
            local sp = Workspace:FindFirstChild("SpawnLocation")
            if sp and sp:IsA("BasePart") then
                travelTo(sp.CFrame + Vector3.new(0, 4, 0))
            end
        end,
    })
end

-- TAB 5: SETTINGS
do
    local tab = Window:Tab({ Title = "Settings", Icon = "settings", Category = "System" })
    local colL, colR = tab:Columns(2)

    local secUi = colL:Section({ Title = "Appearance", Opened = true })
    UI.UiTheme = secUi:Dropdown({
        Title = "Theme",
        Values = { "Rainbow", "Obsidian", "Graphite", "Tokyo Night", "Nord", "Catppuccin", "Dracula", "Mint", "Jester", "Gruvbox" },
        Value = State.UiTheme,
        Callback = function(v) State.UiTheme = v Window:SetTheme(v) end,
    })
    UI.UiTransparent = secUi:Toggle({
        Title = "Acrylic glass",
        Value = State.UiTransparent,
        Callback = function(v) State.UiTransparent = v Window:ToggleTransparency(v) end,
    })
    UI.UiOpacity = secUi:Slider({
        Title = "Surface opacity (%)",
        Step = 2,
        Value = { Min = 50, Max = 100, Default = State.UiOpacity },
        Callback = function(v) State.UiOpacity = v Window:SetOpacity(v) end,
    })
    UI.ToggleKey = secUi:Keybind({
        Title = "Menu toggle key",
        Value = State.ToggleKey,
        Callback = function(k)
            State.ToggleKey = k
            local kc = Enum.KeyCode[tostring(k)]
            if kc then Window:SetToggleKey(kc) end
        end,
    })
    UI.AntiAfk = secUi:Toggle({ Title = "Anti-AFK", Value = State.AntiAfk, Callback = function(v) State.AntiAfk = v end })

    local secCfg = colR:Section({ Title = "Config & Session", Opened = true })
    local CFG_FILE = "StealAnEggHub/config_v1.json"
    secCfg:Button({
        Title = "Save config",
        Callback = function()
            if type(writefile) == "function" then
                pcall(makefolder, "StealAnEggHub")
                pcall(writefile, CFG_FILE, HttpService:JSONEncode(State))
                notify("Saved", "Saved Steal An Egg config.", 2.2)
            end
        end,
    })
    secCfg:Button({
        Title = "Unload hub",
        Callback = function()
            Window:Dialog({
                Title = "Unload VXNQR HUB",
                Content = "Stop all automation loops and close the hub?",
                ConfirmText = "Unload",
                CancelText = "Cancel",
                Danger = true,
                OnConfirm = function()
                    Window:Destroy()
                end,
            })
        end,
    })
end

-- ============================================================================
-- BACKGROUND ENGINES
-- ============================================================================

-- Infinite Jump & Noclip & WalkSpeed & Anti-AFK
addConn(UserInputService.JumpRequest, function()
    if State.InfiniteJump and not Session.Unloaded then
        local _, _, hum = getCharParts()
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

addConn(LocalPlayer.Idled, function()
    if State.AntiAfk and not Session.Unloaded then
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
    end
end)

addConn(RunService.Stepped, function()
    if Session.Unloaded then return end
    local char, _, hum = getCharParts()
    if hum and State.WalkSpeedEnabled then
        hum.WalkSpeed = State.WalkSpeed
    end
    if char and State.Noclip then
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = false end
        end
    end
    local cam = Workspace.CurrentCamera
    if cam and State.CustomFovEnabled then
        cam.FieldOfView = State.CustomFov
    end
end)

-- Auto Steal Loop
task.spawn(function()
    while not Session.Unloaded do
        if State.AutoSteal and not Session.IsStealing and EggState then
            Session.IsStealing = true
            local okCarry, carry = pcall(EggState.ReadCarryState)
            if okCarry and type(carry) == "table" and carry.IsCarrying then
                if State.AutoReturnOnCarry then
                    local deliv = getDeliveryCFrame()
                    if deliv then travelTo(deliv) end
                end
            else
                local list = collectFieldEggCandidates(true)
                local target = list[1]
                if target and (os.clock() - Session.LastStealAt) >= State.StealCooldown then
                    Session.LastStealAt = os.clock()
                    travelTo(target.CFrame + Vector3.new(0, 3, 0))
                    task.wait(0.06)
                    local okGrab = pcall(EggState.CarryFieldEgg, target.Uid, target.NestId)
                    if okGrab then
                        Session.StolenCount += 1
                        local deliv = getDeliveryCFrame()
                        if deliv then
                            task.wait(0.06)
                            travelTo(deliv)
                        end
                    end
                end
            end
            Session.IsStealing = false
        elseif State.AutoReturnOnCarry and EggState then
            local okCarry, carry = pcall(EggState.ReadCarryState)
            if okCarry and type(carry) == "table" and carry.IsCarrying then
                local deliv = getDeliveryCFrame()
                if deliv then travelTo(deliv) end
            end
        end
        task.wait(0.25)
    end
end)

-- Base, Hatch, Treadmill & Rewards Loop
task.spawn(function()
    local nextPlaceIdx = 0
    while not Session.Unloaded do
        local save = SaveMod and pcall(SaveMod.Await) and select(2, pcall(SaveMod.Await)) or nil

        if State.AutoHatch and EggState and type(EggState.ReadOwnedEggs) == "function" then
            local okO, owned = pcall(EggState.ReadOwnedEggs)
            if okO and type(owned) == "table" then
                for _, bucket in pairs(owned) do
                    if type(bucket) == "table" and bucket.OwnerUserId == LocalPlayer.UserId then
                        for uid, rec in pairs(bucket.Records or {}) do
                            local realUid = tostring(rec.Uid or uid)
                            if EggState.IsReadyToHatch and EggState.IsReadyToHatch(realUid) then
                                local okB = pcall(EggState.BeginHatch, realUid)
                                if okB then
                                    task.wait(0.15)
                                    pcall(EggState.FinishHatch, realUid)
                                    Session.HatchedCount += 1
                                end
                            end
                        end
                    end
                end
            end
        end

        if State.AutoPlaceEggs and EggState and type(save) == "table" and type(save.EggInventory) == "table" then
            local plot = getPlot()
            if plot and plot.CenterPoint and plot.PetArea then
                for uid, _ in pairs(save.EggInventory) do
                    nextPlaceIdx += 1
                    local ox = ((nextPlaceIdx % 5) - 2) * 5
                    local oz = (math.floor(nextPlaceIdx / 5) % 4 - 1.5) * 5
                    local localCF = CFrame.new(ox, 1.5, oz)
                    local okP = pcall(EggState.PlantEgg, tostring(uid), localCF, 0)
                    if okP then
                        Session.PlacedCount += 1
                        task.wait(0.2)
                    end
                    break
                end
            end
        end

        if State.AutoEquipBest then
            invokeRemote("RF/Haul/WearBest")
        end
        if State.AutoAwayEarnings then
            invokeRemote("RF/AwayEarnings/AskCollect")
        end
        if State.AutoUpgradeBase and type(save) == "table" and BasesMod and BasesMod.BASES then
            local nextLv = (tonumber(save.BaseUpgradeLevel) or 0) + 1
            if BasesMod.BASES[nextLv] and BasesMod.GetCost then
                local okC, cost = pcall(BasesMod.GetCost, LocalPlayer, nextLv)
                if okC and tonumber(cost) and (tonumber(save.Money) or 0) >= cost then
                    fireRemote("RE/Homestead/AskBaseTierRaise")
                end
            end
        end
        if State.AutoSellAll then
            invokeRemote("RF/Haul/OfferFullSatchelSale")
        end
        if State.AutoAfkTreadmill then
            invokeRemote("RF/Treadmill/AskWearStill")
        end
        if State.AutoUpgradeTreadmill and type(save) == "table" and TreadmillsMod and TreadmillsMod.GetByUpgradeLevel then
            local nextLv = (tonumber(save.TreadmillUpgradeLevel) or 0) + 1
            local okT, cfg = pcall(TreadmillsMod.GetByUpgradeLevel, nextLv)
            if okT and type(cfg) == "table" and (tonumber(save.Money) or 0) >= (tonumber(cfg.Price) or math.huge) then
                invokeRemote("RF/Treadmill/AskTierRaise", cfg._id)
            end
        end
        if State.AutoCodex then
            invokeRemote("RF/Codex/AskRedeemAll")
        end
        if State.AutoQuests then
            invokeRemote("RF/OnboardingQuestline/AskClaim")
        end
        if State.AutoWheel then
            invokeRemote("RF/PetWheel/Spin")
        end

        task.wait(1.25)
    end
end)

-- Live Telemetry, Radar, Barriers, Lighting & ESP Loop
local function getSafeUiRoot()
    if type(gethui) == "function" then
        local ok, h = pcall(gethui)
        if ok and typeof(h) == "Instance" then return h end
    end
    return game:GetService("CoreGui")
end

local espFolder = Instance.new("Folder")
espFolder.Name = "VXNQR_StealAnEgg_ESP"
espFolder.Parent = getSafeUiRoot()
local prevFullbright = false

task.spawn(function()
    while not Session.Unloaded do
        -- Only touch Lighting when Fullbright changes or is active (avoids firing Lighting hooks idle)
        if State.Fullbright then
            prevFullbright = true
            Lighting.Brightness = 2
            Lighting.ClockTime = 14
            Lighting.FogEnd = 1e5
            Lighting.GlobalShadows = false
        elseif prevFullbright then
            prevFullbright = false
            Lighting.Brightness = SavedLighting.Brightness
            Lighting.ClockTime = SavedLighting.ClockTime
            Lighting.FogEnd = SavedLighting.FogEnd
            Lighting.GlobalShadows = SavedLighting.GlobalShadows
        end

        -- Local barrier bypass
        local world = Workspace:FindFirstChild("World")
        local areas = world and world:FindFirstChild("Areas")
        if areas then
            local wall = areas:FindFirstChild("WallStartCollision")
            if wall and wall:IsA("BasePart") then
                if State.BypassBarriers then
                    if BarrierRestore[wall] == nil then BarrierRestore[wall] = wall.CanCollide end
                    wall.CanCollide = false
                elseif BarrierRestore[wall] ~= nil then
                    wall.CanCollide = BarrierRestore[wall]
                    BarrierRestore[wall] = nil
                end
            end
        end

        -- Radar & KPI updates
        local allField = collectFieldEggCandidates(false)
        local matchingField = collectFieldEggCandidates(true)
        local best = matchingField[1] or allField[1]
        local carry = EggState and select(2, pcall(EggState.ReadCarryState)) or nil
        local carryTxt = (type(carry) == "table" and carry.IsCarrying) and "Carrying" or "Idle"
        UI.KpiSteal:Set("Carry", carryTxt, if carryTxt == "Carrying" then "Delivering" else "Ready", if carryTxt == "Carrying" then "Success" else "Default")
        UI.KpiSteal:Set("Best", if best then best.Name else "None", if best then (best.Rarity .. " · " .. best.AreaId) else "Field", if best then "Accent" else "Muted")
        UI.KpiSteal:Set("Count", tostring(#allField), tostring(#matchingField) .. " matching")
        UI.KpiSteal:Set("Stolen", tostring(Session.StolenCount), "Session")

        local mps = tonumber(LocalPlayer:GetAttribute("MoneyPerSecond")) or 0
        local save = SaveMod and select(2, pcall(SaveMod.Await)) or nil
        local invN = 0
        if type(save) == "table" and type(save.EggInventory) == "table" then
            for _ in pairs(save.EggInventory) do invN += 1 end
        end
        UI.KpiBase:Set("Mps", "$" .. formatNumber(mps) .. "/s", "Income")
        UI.KpiBase:Set("Tier", tostring(type(save) == "table" and save.BaseUpgradeLevel or 0), "Base tier")
        UI.KpiBase:Set("Inv", tostring(invN), "Satchel")
        UI.KpiBase:Set("Hatched", tostring(Session.HatchedCount), "Session")

        local radarLines = {}
        for i = 1, math.min(4, #matchingField) do
            local e = matchingField[i]
            local mTxt = (#e.Mutations > 0) and (" [" .. table.concat(e.Mutations, ",") .. "]") or ""
            table.insert(radarLines, string.format("%d. %s (%s)%s · %s · %dm", i, e.Name, e.Rarity, mTxt, e.AreaId, math.floor(e.Distance)))
        end
        UI.ParaRadar:SetDesc(if #radarLines > 0 then table.concat(radarLines, "\n") else "No matching field eggs right now.")

        -- Refresh lightweight ESP markers
        espFolder:ClearAllChildren()
        if State.EggEsp then
            local slots = Workspace:FindFirstChild("AreaEggSlotsClient")
            if slots then
                local shown = 0
                for _, model in ipairs(slots:GetChildren()) do
                    if shown >= 25 then break end
                    local baked = tostring(model:GetAttribute("UG_REPLAY_BAKED_ID") or "")
                    local eggName = string.match(baked, "([^/]+)$") or model.Name
                    local rName = resolveAssetMeta(eggName)
                    if model:IsA("Model") and (next(toStringSet(State.TargetRarities)) == nil or toStringSet(State.TargetRarities)[rName]) then
                        shown += 1
                        local hl = Instance.new("Highlight")
                        hl.Adornee = model
                        hl.FillColor = RARITY_COLORS[rName] or Color3.fromRGB(96, 165, 250)
                        hl.FillTransparency = 0.65
                        hl.OutlineTransparency = 0.1
                        hl.Parent = espFolder
                    end
                end
            end
        end
        if State.PlayerEsp then
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer and plr.Character then
                    local hl = Instance.new("Highlight")
                    hl.Adornee = plr.Character
                    hl.FillColor = Color3.fromRGB(59, 130, 246)
                    hl.FillTransparency = 0.72
                    hl.OutlineTransparency = 0.15
                    hl.Parent = espFolder
                end
            end
        end

        task.wait(0.6)
    end
end)

-- Cleanup hook
local function cleanup()
    if Session.Unloaded then return end
    Session.Unloaded = true
    for _, fn in ipairs(UnloadHooks) do pcall(fn) end
    for _, c in ipairs(Connections) do pcall(function() c:Disconnect() end) end
    for part, orig in pairs(BarrierRestore) do
        if part and part.Parent then pcall(function() part.CanCollide = orig end) end
    end
    pcall(function() espFolder:Destroy() end)
    Lighting.Brightness = SavedLighting.Brightness
    Lighting.ClockTime = SavedLighting.ClockTime
    Lighting.FogEnd = SavedLighting.FogEnd
    Lighting.GlobalShadows = SavedLighting.GlobalShadows
    local cam = Workspace.CurrentCamera
    if cam then cam.FieldOfView = DefaultFov end
end

Window:OnUnload(cleanup)
_G.__VxnqrCleanup = function()
    cleanup()
    pcall(function() Window:Destroy() end)
end

-- Auto-load saved StealAnEggHub config if present
if type(isfile) == "function" and type(readfile) == "function" and isfile("StealAnEggHub/config_v1.json") then
    local okR, raw = pcall(readfile, "StealAnEggHub/config_v1.json")
    if okR and type(raw) == "string" then
        local okD, data = pcall(HttpService.JSONDecode, HttpService, raw)
        if okD and type(data) == "table" then
            if data.AutoSteal ~= nil then UI.AutoSteal:Set(data.AutoSteal) end
            if data.StealPriority then UI.StealPriority:Select(data.StealPriority) end
            if data.TravelMode then UI.TravelMode:Select(data.TravelMode) end
            if data.TweenSpeed then UI.TweenSpeed:Set(data.TweenSpeed) end
            if data.StealCooldown then UI.StealCooldown:Set(data.StealCooldown) end
            if data.SafeGuardCheck ~= nil then UI.SafeGuardCheck:Set(data.SafeGuardCheck) end
            if data.AutoReturnOnCarry ~= nil then UI.AutoReturnOnCarry:Set(data.AutoReturnOnCarry) end
            if data.TargetRarities then UI.TargetRarities:Select(toStringArray(data.TargetRarities)) end
            if data.TargetMutations then UI.TargetMutations:Select(toStringArray(data.TargetMutations)) end
            if data.RequireMutation ~= nil then UI.RequireMutation:Set(data.RequireMutation) end
            if data.AreaFilter then UI.AreaFilter:Select(data.AreaFilter) end
            if data.AutoPlaceEggs ~= nil then UI.AutoPlaceEggs:Set(data.AutoPlaceEggs) end
            if data.AutoHatch ~= nil then UI.AutoHatch:Set(data.AutoHatch) end
            if data.AutoEquipBest ~= nil then UI.AutoEquipBest:Set(data.AutoEquipBest) end
            if data.AutoAwayEarnings ~= nil then UI.AutoAwayEarnings:Set(data.AutoAwayEarnings) end
            if data.AutoUpgradeBase ~= nil then UI.AutoUpgradeBase:Set(data.AutoUpgradeBase) end
            if data.AutoAfkTreadmill ~= nil then UI.AutoAfkTreadmill:Set(data.AutoAfkTreadmill) end
            if data.AutoUpgradeTreadmill ~= nil then UI.AutoUpgradeTreadmill:Set(data.AutoUpgradeTreadmill) end
            if data.WalkSpeedEnabled ~= nil then UI.WalkSpeedEnabled:Set(data.WalkSpeedEnabled) end
            if data.WalkSpeed then UI.WalkSpeed:Set(data.WalkSpeed) end
            if data.InfiniteJump ~= nil then UI.InfiniteJump:Set(data.InfiniteJump) end
            if data.Noclip ~= nil then UI.Noclip:Set(data.Noclip) end
            if data.AutoCodex ~= nil then UI.AutoCodex:Set(data.AutoCodex) end
            if data.AutoQuests ~= nil then UI.AutoQuests:Set(data.AutoQuests) end
            if data.AutoWheel ~= nil then UI.AutoWheel:Set(data.AutoWheel) end
            if data.EggEsp ~= nil then UI.EggEsp:Set(data.EggEsp) end
            if data.GuardEsp ~= nil then UI.GuardEsp:Set(data.GuardEsp) end
            if data.PlayerEsp ~= nil then UI.PlayerEsp:Set(data.PlayerEsp) end
            if data.BypassBarriers ~= nil then UI.BypassBarriers:Set(data.BypassBarriers) end
            if data.CustomFovEnabled ~= nil then UI.CustomFovEnabled:Set(data.CustomFovEnabled) end
            if data.CustomFov then UI.CustomFov:Set(data.CustomFov) end
            if data.Fullbright ~= nil then UI.Fullbright:Set(data.Fullbright) end
            if data.AntiAfk ~= nil then UI.AntiAfk:Set(data.AntiAfk) end
            if data.UiTheme then UI.UiTheme:Select(data.UiTheme) end
            if data.UiTransparent ~= nil then UI.UiTransparent:Set(data.UiTransparent) end
            if data.UiOpacity then UI.UiOpacity:Set(data.UiOpacity) end
            if data.ToggleKey then UI.ToggleKey:Set(data.ToggleKey) end
        end
    end
end

local function revealHub()
    pcall(function() Window:SelectTab(1) end)
    pcall(function() Window:Reveal() end)
end

if type(LoaderCtx) == "table" and type(LoaderCtx.OnReady) == "function" then
    LoaderCtx.OnReady(revealHub)
else
    task.defer(revealHub)
end
