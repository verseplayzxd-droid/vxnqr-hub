--[[
    VXNQR HUB - Snipe For Animals Dedicated Module
    Built on custom frosted-glass VXNQR UI (supports Loader context & standalone run)
    Target PlaceId: 134649509355224 | GameId: 10776692342
]]

local LoaderCtx = ...
if type(LoaderCtx) ~= "table" and _G.__VxnqrCleanup then
    pcall(_G.__VxnqrCleanup)
end
if _G.__SnipeAnimalsHubCleanup then
    pcall(_G.__SnipeAnimalsHubCleanup)
end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local MarketplaceService = game:GetService("MarketplaceService")
local SoundService = game:GetService("SoundService")
local TeleportService = game:GetService("TeleportService")
local TweenService = game:GetService("TweenService")
local VirtualUser = game:GetService("VirtualUser")

local ExperienceName = (type(LoaderCtx) == "table" and LoaderCtx.Route and LoaderCtx.Route.ExperienceName) or "Snipe For Animals"
if not (type(LoaderCtx) == "table" and LoaderCtx.Route and LoaderCtx.Route.ExperienceName) then
    local ok, info = pcall(function()
        if type(MarketplaceService.GetProductInfoAsync) == "function" then
            return MarketplaceService:GetProductInfoAsync(game.PlaceId)
        end
        return MarketplaceService:GetProductInfo(game.PlaceId)
    end)
    if ok and type(info) == "table" and type(info.Name) == "string" and info.Name ~= "" then
        ExperienceName = info.Name
    end
end

local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
    Players.PlayerAdded:Wait()
    LocalPlayer = Players.LocalPlayer
end

-- Executor capability helpers
local httpRequest = (type(request) == "function" and request)
    or (type(http_request) == "function" and http_request)
    or (syn and type(syn.request) == "function" and syn.request)

local canFs = type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
local CONFIG_DIR = "SnipeForAnimalsHub"
local CONFIG_PATH = CONFIG_DIR .. "/config_v2.json"

local function httpGetText(url)
    for attempt = 1, 2 do
        if httpRequest then
            local ok, res = pcall(httpRequest, { Url = url, Method = "GET" })
            if ok and type(res) == "table" and res.StatusCode == 200 and type(res.Body) == "string" and #res.Body > 100 then
                return res.Body
            end
        end
        local ok, body = pcall(game.HttpGet, game, url)
        if ok and type(body) == "string" and #body > 100 then
            return body
        end
        if attempt == 1 then
            task.wait(0.35)
        end
    end
    return nil
end

-- Lifecycle & cleanup registry
local Env = {
    Unloaded = false,
    Connections = {},
    Restore = {},
    Highlights = {},
    Billboards = {},
    SpecialBillboards = {},
    PlayerHighlights = {},
}

local function track(conn)
    if conn then
        table.insert(Env.Connections, conn)
    end
    return conn
end

local function onUnload(fn)
    table.insert(Env.Restore, fn)
end

local function spawnLoop(intervalOrFn, fn)
    task.spawn(function()
        while not Env.Unloaded do
            local ok, err = pcall(fn)
            if not ok and not Env.Unloaded then
                warn("[SnipeHub]", err)
            end
            if Env.Unloaded then
                break
            end
            local waitSec = if type(intervalOrFn) == "function" then intervalOrFn() else intervalOrFn
            task.wait(math.max(0.05, waitSec or 0.25))
        end
    end)
end

-- ============================================================================
-- VERIFIED GAME MODULES & REMOTES
-- ============================================================================
local Shared = ReplicatedStorage:WaitForChild("Shared", 10)
local Remotes = ReplicatedStorage:WaitForChild("Remotes", 10)

local function safeRequire(parent, name)
    if not parent then
        return nil
    end
    local mod = parent:FindFirstChild(name)
    if mod and mod:IsA("ModuleScript") then
        local ok, res = pcall(require, mod)
        if ok then
            return res
        end
    end
    return nil
end

local function remote(name)
    return Remotes and Remotes:FindFirstChild(name)
end

local Mod = {
    Eggs = safeRequire(Shared, "Eggs"),
    Creatures = safeRequire(Shared, "Creatures"),
    Herd = safeRequire(Shared, "Herd"),
    ScopeReach = safeRequire(Shared, "ScopeReach"),
    Farm = safeRequire(Shared, "Farm"),
    AfkStation = safeRequire(Shared, "AfkStation"),
    GunShop = safeRequire(Shared, "GunShop"),
    AnimalIndex = safeRequire(Shared, "AnimalIndex"),
    Pets = safeRequire(Shared, "Pets"),
    Luck = safeRequire(Shared, "Luck"),
    Config = safeRequire(Shared, "Config"),
    ChristmasPass = safeRequire(Shared, "ChristmasPass"),
    Clock = safeRequire(Shared, "Clock"),
    Format = safeRequire(Shared, "Format"),
}

local GoldMineFolder = Shared and Shared:FindFirstChild("GoldMine")
Mod.GoldMineStock = safeRequire(GoldMineFolder, "Stock")
Mod.GoldMineConfig = safeRequire(GoldMineFolder, "Config")

local ClientFolder = LocalPlayer:FindFirstChild("PlayerScripts") and LocalPlayer.PlayerScripts:FindFirstChild("Client")
local InventoryMod = safeRequire(ClientFolder, "Inventory")
local ScopeMod = safeRequire(ClientFolder, "Scope")
local TakeoverMod = safeRequire(ClientFolder, "Takeover")
local ScreenFadeMod = safeRequire(ClientFolder, "ScreenFade")
local LuckySwitchMod = safeRequire(ClientFolder, "LuckySnipeSwitch")
local GoblinFightMod = ClientFolder and ClientFolder:FindFirstChild("Events")
    and ClientFolder.Events:FindFirstChild("GoblinKing")
    and safeRequire(ClientFolder.Events.GoblinKing, "Fight")

-- Formatting helpers
local function formatNum(n)
    if type(n) ~= "number" or n ~= n then
        return "0"
    end
    if Mod.Format and type(Mod.Format.short) == "function" then
        local ok, res = pcall(Mod.Format.short, n)
        if ok and type(res) == "string" then
            return res
        end
    end
    local abs = math.abs(n)
    local suffixes = {
        { 1e15, "Qa" }, { 1e12, "T" }, { 1e9, "B" },
        { 1e6, "M" }, { 1e3, "K" },
    }
    for _, s in ipairs(suffixes) do
        if abs >= s[1] then
            local v = math.floor((n / s[1]) * 100) / 100
            return tostring(v) .. s[2]
        end
    end
    return tostring(math.floor(n))
end

local function parseShortNum(str)
    if type(str) == "number" then
        return str
    end
    if type(str) ~= "string" then
        return 0
    end
    local cleaned = string.gsub(string.upper(str), "[%s,%$]", "")
    local numPart, suf = string.match(cleaned, "^([%d%.]+)([A-Z]*)$")
    local base = tonumber(numPart)
    if not base then
        return 0
    end
    local mults = {
        K = 1e3, M = 1e6, B = 1e9, T = 1e12,
        QA = 1e15, QI = 1e18, SX = 1e21, SP = 1e24,
    }
    return base * (mults[suf] or 1)
end

local function nowClock()
    if Mod.Clock and type(Mod.Clock.now) == "function" then
        local ok, v = pcall(Mod.Clock.now)
        if ok and type(v) == "number" then
            return v
        end
    end
    return workspace:GetServerTimeNow()
end

local function toLookupSet(arrOrMap)
    local set = {}
    if type(arrOrMap) ~= "table" then
        return set
    end
    for k, v in pairs(arrOrMap) do
        if type(k) == "number" and type(v) == "string" then
            set[v] = true
        elseif type(k) == "string" and v == true then
            set[k] = true
        end
    end
    return set
end

local function toStringArray(arrOrMap)
    local out = {}
    if type(arrOrMap) ~= "table" then
        return out
    end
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

-- Game metadata & lookup tables
local TIER_ORDER = (Mod.Eggs and Mod.Eggs.TierOrder) or {
    "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic",
    "Humanoid", "Secret", "Ancient", "Divine", "Ethereal",
    "Cosmic", "Eternal", "Ascended", "Infinite", "Mystery",
}
local TIER_RANK = {}
for idx, t in ipairs(TIER_ORDER) do
    TIER_RANK[t] = (Mod.Eggs and Mod.Eggs.TierRank and Mod.Eggs.TierRank[t]) or idx
end

local TIER_COLORS = {
    Common = Color3.fromRGB(168, 178, 195),
    Uncommon = Color3.fromRGB(74, 222, 128),
    Rare = Color3.fromRGB(56, 189, 248),
    Epic = Color3.fromRGB(192, 132, 252),
    Legendary = Color3.fromRGB(251, 191, 36),
    Mythic = Color3.fromRGB(244, 63, 94),
    Humanoid = Color3.fromRGB(45, 212, 191),
    Secret = Color3.fromRGB(250, 204, 21),
    Ancient = Color3.fromRGB(249, 115, 22),
    Divine = Color3.fromRGB(253, 224, 71),
    Ethereal = Color3.fromRGB(103, 232, 249),
    Cosmic = Color3.fromRGB(129, 140, 248),
    Eternal = Color3.fromRGB(232, 121, 249),
    Ascended = Color3.fromRGB(255, 255, 255),
    Infinite = Color3.fromRGB(255, 115, 179),
    Mystery = Color3.fromRGB(251, 113, 133),
}

local MUTATIONS = {}
if Mod.Config and type(Mod.Config.Mutations) == "table" then
    for k in pairs(Mod.Config.Mutations) do
        table.insert(MUTATIONS, k)
    end
    table.sort(MUTATIONS)
else
    MUTATIONS = {
        "Silver", "Gold", "Ruby", "Emerald", "Amethyst",
        "Void", "Diamond", "Obsidian", "Rainbow", "Glitch", "Peppermint",
    }
end

local AllAnimals = {}
local AnimalByName = {}
local AnimalLabelByName = {}
local AnimalNameByLabel = {}
if Mod.Creatures and type(Mod.Creatures.index) == "function" then
    local ok, list = pcall(Mod.Creatures.index)
    if ok and type(list) == "table" then
        for _, entry in ipairs(list) do
            if type(entry) == "table" and type(entry.Name) == "string" then
                table.insert(AllAnimals, entry)
                AnimalByName[entry.Name] = entry
                local disp = entry.DisplayName or entry.Name
                local tier = entry.Tier or (Mod.Eggs and Mod.Eggs.info and Mod.Eggs.info(entry.Name) and Mod.Eggs.info(entry.Name).tier) or "Common"
                local lbl = `{disp} ({tier})`
                if AnimalNameByLabel[lbl] then
                    lbl = `{disp} [{entry.Name}]`
                end
                AnimalLabelByName[entry.Name] = lbl
                AnimalNameByLabel[lbl] = entry.Name
            end
        end
    end
end
table.sort(AllAnimals, function(a, b)
    local da = a.DisplayName or a.Name
    local db = b.DisplayName or b.Name
    return da < db
end)

local AnimalOptionLabels = {}
for _, entry in ipairs(AllAnimals) do
    table.insert(AnimalOptionLabels, AnimalLabelByName[entry.Name])
end

local function getTier(animalName)
    local c = AnimalByName[animalName]
    if c and c.Tier then
        return c.Tier
    end
    if Mod.Eggs and type(Mod.Eggs.info) == "function" then
        local info = Mod.Eggs.info(animalName)
        if info and info.tier then
            return info.tier
        end
    end
    return "Common"
end

local function getAnimalCash(animalName, mutation)
    if Mod.Eggs and type(Mod.Eggs.scaledCash) == "function" then
        local ok, v = pcall(Mod.Eggs.scaledCash, animalName, mutation, 1)
        if ok and type(v) == "number" then
            return v
        end
    end
    local c = AnimalByName[animalName]
    local base = (c and c.Cash) or 1
    if mutation and Mod.Config and Mod.Config.Mutations and Mod.Config.Mutations[mutation] then
        local mult = Mod.Config.Mutations[mutation].Multiplier
        if type(mult) == "number" then
            return base * mult
        end
    end
    return base
end

local function getUnlockedSet()
    local set = {}
    local raw = LocalPlayer:GetAttribute("UnlockedAnimals")
    if type(raw) == "string" and raw ~= "" then
        for token in string.gmatch(raw, "[^,]+") do
            local trimmed = string.match(token, "^%s*(.-)%s*$")
            if trimmed and trimmed ~= "" then
                set[trimmed] = true
            end
        end
    end
    return set
end

local function getReachEdge()
    local zoom = LocalPlayer:GetAttribute("ScopeZoom") or 1
    if Mod.ScopeReach and type(Mod.ScopeReach.edge) == "function" then
        local ok, edge = pcall(Mod.ScopeReach.edge, zoom)
        if ok and type(edge) == "number" then
            return edge
        end
    end
    return 180
end

local function canShootZ(z)
    if Mod.ScopeReach and type(Mod.ScopeReach.canShoot) == "function" then
        local zoom = LocalPlayer:GetAttribute("ScopeZoom") or 1
        local ok, can = pcall(Mod.ScopeReach.canShoot, zoom, z)
        if ok then
            return can == true
        end
    end
    return z < getReachEdge()
end

local function getRoot()
    local char = LocalPlayer.Character
    if not char then
        return nil, nil
    end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    if hum and hum.Health > 0 and root and root:IsA("BasePart") then
        return root, hum
    end
    return nil, nil
end

-- Forward state declaration for travel helpers
local State
local Session

local function cancelActiveTravel()
    if Session and Session.ActiveTravelTween then
        pcall(function() Session.ActiveTravelTween:Cancel() end)
        Session.ActiveTravelTween = nil
    end
end

local function teleportToCFrame(cf, forceInstant)
    if not cf then
        return false
    end
    local root = getRoot()
    if not root then
        return false
    end
    if LocalPlayer:GetAttribute("AfkTraining") == true then
        local afkLeave = remote("AfkLeave")
        if afkLeave then
            afkLeave:FireServer()
            task.wait(0.18)
        end
        root = getRoot()
        if not root then
            return false
        end
    end
    cancelActiveTravel()
    local dist = (root.Position - cf.Position).Magnitude
    if not forceInstant and State and State.TravelMode == "Smooth tween" and dist > 6 then
        local speed = math.clamp(State.TweenSpeed or 110, 35, 300)
        local dur = math.clamp(dist / speed, 0.08, 4.5)
        root.AssemblyLinearVelocity = Vector3.zero
        local tw = TweenService:Create(root, TweenInfo.new(dur, Enum.EasingStyle.Linear), { CFrame = cf })
        if Session then
            Session.ActiveTravelTween = tw
        end
        local finished = false
        local c = tw.Completed:Connect(function()
            finished = true
        end)
        tw:Play()
        local deadline = os.clock() + dur + 0.25
        while not finished and not Env.Unloaded and os.clock() < deadline and (not Session or Session.ActiveTravelTween == tw) do
            local r = getRoot()
            if not r then break end
            r.AssemblyLinearVelocity = Vector3.zero
            task.wait(0.03)
        end
        pcall(function() c:Disconnect() end)
        if Session and Session.ActiveTravelTween == tw then
            Session.ActiveTravelTween = nil
        end
        local r2 = getRoot()
        if r2 then
            r2.AssemblyLinearVelocity = Vector3.zero
        end
        return finished
    end
    root.AssemblyLinearVelocity = Vector3.zero
    root.CFrame = cf
    return true
end

-- ============================================================================
-- STATE & SESSION
-- ============================================================================
State = {
    -- Snipe & Scope
    AutoSnipe = false,
    SnipePriority = "Missing index first",
    ShotDelay = 0.40,
    RespectKillLock = true,
    AutoStandScopeLine = true,
    SuppressScopeCamera = true,
    AutoShootTargets = false,
    SyncHerdWatch = true,
    MissingIndexOnly = false,
    StageFilterMode = "All unlocked stages",
    TargetStage = 1,
    MinTargetDistText = "0",
    MinTargetDist = 0,
    MaxTargetDistText = "0",
    MaxTargetDist = 0,
    TargetTiers = {},
    TargetTierSet = {},
    TargetMutations = {},
    TargetMutationSet = {},
    RequireMutation = false,
    TargetAnimals = {},
    TargetAnimalSet = {},
    MinBaseCashText = "0",
    MinBaseCash = 0,
    LuckySnipeMode = "Target filters only",
    ClearFogWalls = false,
    HideReachWall = false,
    CustomFovEnabled = false,
    CustomFov = 70,

    -- Smart Auto-Cycle
    SmartAutoCycle = false,
    SmartCycleInterval = 20,
    SmartEggThreshold = 1,
    SmartAfkFallback = true,

    -- Farm & Inventory
    AutoEquipBest = false,
    AutoPlaceEggs = false,
    AutoUpgradePen = false,
    AutoSellTrash = false,
    AutoSellAll = false,
    AutoSellBelowCash = false,
    MaxSellCashText = "0",
    MaxSellCash = 0,
    AutoClaimOffline = true,

    -- Train & Shop
    AutoAfkTrain = false,
    AutoAfkBoost = false,
    AutoAfkUpgrade = false,
    AutoBuyGun = false,
    AutoEquipGun = false,
    AutoClaimTrails = false,

    -- Events & Gold Mine
    AutoPassQuests = false,
    AutoPassTiers = false,
    SelectedPassShopItem = "",
    AutoGoblinAltar = false,
    AutoShootRift = false,
    ClearMineDarkness = false,
    AutoGoblinKing = false,
    AutoShootChest = false,

    -- Visuals & Alerts
    AnimalEsp = false,
    EspMode = "Match snipe filters",
    EspLabels = true,
    PlayerEsp = false,
    TargetEsp = false,
    SpawnAlertEnabled = false,
    SpawnAlertMinTier = "Secret",
    SpawnAlertMutations = true,
    SpawnAlertMissing = false,
    SpawnAlertSound = true,
    WebhookEnabled = false,
    WebhookUrl = "",
    WebhookMinTier = "Mythic",
    WebhookRareOnly = true,

    -- Player, Movement, FPS & UI
    WalkSpeedEnabled = false,
    WalkSpeed = 24,
    JumpPowerEnabled = false,
    JumpPower = 55,
    InfiniteJump = false,
    TravelMode = "Instant snap",
    TweenSpeed = 110,
    Noclip = false,
    FlyEnabled = false,
    FlySpeed = 70,
    Fullbright = false,
    PotatoMode = false,
    AntiAfk = true,
    HideOtherPets = false,
    AntiStaffEnabled = false,
    AntiStaffAction = "Warn + Pause Auto",
    UiTheme = "Obsidian",
    UiTransparent = true,
    UiOpacity = 96,
    ToggleKey = "RightShift",
}

Session = {
    Catches = 0,
    BestAnimal = "None",
    BestCash = 0,
    ShotSeq = 0,
    GoblinShotSeq = 0,
    ShotBlockedUntil = 0,
    IgnoreHerdIds = {},
    AlertedSpawnKeys = {},
    AlertedSpawnCount = 0,
    AlertedStaffIds = {},
    StaffRankCache = {},
    ActiveTravelTween = nil,
    LastTutorialWarn = 0,
    LastWatchSync = 0,
    NextGunBuyAttempt = 0,
    NextAfkUpgradeAttempt = 0,
    NextFarmUpgradeAttempt = 0,
    NextAfkEnterAttempt = 0,
    NextSpawnChimeAt = 0,
    NextCycleMaintAt = 0,
    LastTargetSeenAt = os.clock(),
    CyclePhase = "Idle",
}

-- Snapshot baseline character & Lighting properties for clean restore on disable / unload
local DefaultWalkSpeed = 16
local DefaultJumpPower = 50
local DefaultFov = 70
do
    local _, hum = getRoot()
    if hum then
        DefaultWalkSpeed = hum.WalkSpeed
        DefaultJumpPower = hum.JumpPower
    end
    local cam = workspace.CurrentCamera
    if cam then
        DefaultFov = cam.FieldOfView
    end
end

local DefaultAtmosphereDensity = nil
local DefaultDofEnabled = nil
local function setFogCleared(cleared)
    local atmo = Lighting:FindFirstChildOfClass("Atmosphere")
    if atmo then
        if cleared then
            if DefaultAtmosphereDensity == nil then
                DefaultAtmosphereDensity = atmo.Density
            end
            atmo.Density = 0
        elseif DefaultAtmosphereDensity ~= nil then
            atmo.Density = DefaultAtmosphereDensity
        end
    end
    local dof = Lighting:FindFirstChildOfClass("DepthOfFieldEffect")
    if dof then
        if cleared then
            if DefaultDofEnabled == nil then
                DefaultDofEnabled = dof.Enabled
            end
            dof.Enabled = false
        elseif DefaultDofEnabled ~= nil then
            dof.Enabled = DefaultDofEnabled
        end
    end
end

local function setReachWallHidden(hidden)
    local wall = workspace:FindFirstChild("ReachWall")
    if wall and wall:IsA("BasePart") then
        wall.Transparency = if hidden then 1 else 0.72
        local lbl = wall:FindFirstChild("Label")
        if lbl and lbl:IsA("SurfaceGui") then
            lbl.Enabled = not hidden
        end
    end
end

local DefaultLightingState = nil
local function setFullbrightEnabled(enabled)
    if enabled then
        if not DefaultLightingState then
            DefaultLightingState = {
                Brightness = Lighting.Brightness,
                ClockTime = Lighting.ClockTime,
                Ambient = Lighting.Ambient,
                OutdoorAmbient = Lighting.OutdoorAmbient,
                GlobalShadows = Lighting.GlobalShadows,
            }
        end
        Lighting.Brightness = 2
        Lighting.ClockTime = 14
        Lighting.Ambient = Color3.fromRGB(165, 165, 165)
        Lighting.OutdoorAmbient = Color3.fromRGB(165, 165, 165)
        Lighting.GlobalShadows = false
    elseif DefaultLightingState then
        Lighting.Brightness = DefaultLightingState.Brightness
        Lighting.ClockTime = DefaultLightingState.ClockTime
        Lighting.Ambient = DefaultLightingState.Ambient
        Lighting.OutdoorAmbient = DefaultLightingState.OutdoorAmbient
        if not State.PotatoMode then
            Lighting.GlobalShadows = DefaultLightingState.GlobalShadows
        end
    end
end

local PotatoSavedEffects = {}
local PotatoSavedShadows = nil
local PotatoSavedQuality = nil
local function setPotatoModeEnabled(enabled)
    if enabled then
        if PotatoSavedShadows == nil then
            PotatoSavedShadows = Lighting.GlobalShadows
        end
        Lighting.GlobalShadows = false
        pcall(function()
            local rsSettings = settings():GetService("RenderSettings")
            if PotatoSavedQuality == nil then
                PotatoSavedQuality = rsSettings.QualityLevel
            end
            rsSettings.QualityLevel = Enum.QualityLevel.Level01
        end)
        for _, inst in ipairs(Lighting:GetChildren()) do
            if inst:IsA("PostEffect") and not PotatoSavedEffects[inst] then
                PotatoSavedEffects[inst] = inst.Enabled
                inst.Enabled = false
            end
        end
        for _, inst in ipairs(workspace:GetDescendants()) do
            if inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Beam") or inst:IsA("Sparkles") or inst:IsA("Smoke") or inst:IsA("Fire") then
                if PotatoSavedEffects[inst] == nil then
                    PotatoSavedEffects[inst] = inst.Enabled
                end
                inst.Enabled = false
            end
        end
    else
        for inst, prev in pairs(PotatoSavedEffects) do
            if inst and inst.Parent then
                pcall(function() inst.Enabled = prev end)
            end
        end
        table.clear(PotatoSavedEffects)
        if PotatoSavedShadows ~= nil and not State.Fullbright then
            Lighting.GlobalShadows = PotatoSavedShadows
        end
        PotatoSavedShadows = nil
        if PotatoSavedQuality ~= nil then
            pcall(function()
                settings():GetService("RenderSettings").QualityLevel = PotatoSavedQuality
            end)
            PotatoSavedQuality = nil
        end
    end
end

local NoclipSavedCollide = {}
local function restoreNoclip()
    for part, prev in pairs(NoclipSavedCollide) do
        if part and part.Parent and part:IsA("BasePart") then
            pcall(function() part.CanCollide = prev end)
        end
    end
    table.clear(NoclipSavedCollide)
end

local function restoreFly()
    local root, hum = getRoot()
    if root then
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
    end
    if hum then
        hum.PlatformStand = false
    end
end

-- Dedicated workspace folder for ESP Highlights (guarantees 3D outline/fill rendering on all models)
local EspWorkspaceFolder = workspace:FindFirstChild("__SnipeAnimalsEspFolder")
if EspWorkspaceFolder then
    EspWorkspaceFolder:Destroy()
end
EspWorkspaceFolder = Instance.new("Folder")
EspWorkspaceFolder.Name = "__SnipeAnimalsEspFolder"
EspWorkspaceFolder.Parent = workspace

local EspBillboardGui = Instance.new("ScreenGui")
EspBillboardGui.Name = "__SnipeAnimalsEspTags"
EspBillboardGui.ResetOnSpawn = false
EspBillboardGui.IgnoreGuiInset = true
EspBillboardGui.Parent = (type(gethui) == "function" and gethui()) or game:GetService("CoreGui")

-- Hook Takeover.run ONLY for "ScopeLine" while AutoSnipe + Keep camera unlocked are on
if TakeoverMod and type(TakeoverMod.run) == "function" then
    local origTakeoverRun = TakeoverMod.run
    TakeoverMod.run = function(name, options, callback, ...)
        if not Env.Unloaded and name == "ScopeLine" and State.SuppressScopeCamera and (State.AutoSnipe or State.SmartAutoCycle) then
            return true
        end
        return origTakeoverRun(name, options, callback, ...)
    end
    onUnload(function()
        if TakeoverMod then
            TakeoverMod.run = origTakeoverRun
        end
    end)
end

onUnload(function()
    local _, hum = getRoot()
    if hum then
        hum.WalkSpeed = DefaultWalkSpeed
        hum.JumpPower = DefaultJumpPower
    end
    local cam = workspace.CurrentCamera
    if cam and State.CustomFovEnabled then
        cam.FieldOfView = DefaultFov
    end
    cancelActiveTravel()
    setFogCleared(false)
    setReachWallHidden(false)
    setFullbrightEnabled(false)
    setPotatoModeEnabled(false)
    restoreNoclip()
    restoreFly()
    if EspWorkspaceFolder and EspWorkspaceFolder.Parent then
        EspWorkspaceFolder:Destroy()
    end
    if EspBillboardGui and EspBillboardGui.Parent then
        EspBillboardGui:Destroy()
    end
    table.clear(Env.Highlights)
    table.clear(Env.Billboards)
    table.clear(Env.PlayerHighlights)
    table.clear(Env.SpecialBillboards)
end)

-- ============================================================================
-- INITIALIZE CUSTOM VXNQR UI (TRANSPARENT ANIMATED GLASS + CUSTOM PFP/ICONS)
-- ============================================================================
local ConfigMeta = (type(LoaderCtx) == "table" and LoaderCtx.Config) or {
    HubName = "VXNQR HUB",
    RepoBase = "https://raw.githubusercontent.com/verseplayzxd-droid/vxnqr-hub/main",
    CustomPfp = "assets/vxnqr_pfp.png",
}

local function loadStandaloneCore(relPath)
    if type(LoaderCtx) == "table" and type(LoaderCtx.CompileModule) == "function" then
        return LoaderCtx.CompileModule(relPath)
    end
    if type(isfile) == "function" and type(readfile) == "function" then
        for _, p in ipairs({ "vxnqr-hub/" .. relPath, relPath }) do
            if isfile(p) then
                local ok, raw = pcall(readfile, p)
                if ok and type(raw) == "string" then
                    local fn = loadstring(raw)
                    if fn then return fn() end
                end
            end
        end
    end
    local base = ConfigMeta.RepoBase
    if type(base) == "string" and base ~= "" then
        local url = string.gsub(base, "/+$", "") .. "/" .. relPath
        local ok, raw = pcall(game.HttpGet, game, url)
        if ok and type(raw) == "string" and #raw > 20 then
            local fn = loadstring(raw)
            if fn then return fn() end
        end
    end
    return nil
end

local UILib = (type(LoaderCtx) == "table" and LoaderCtx.UI) or loadStandaloneCore("core/ui.luau")
local IconsMod = (type(LoaderCtx) == "table" and LoaderCtx.Icons) or loadStandaloneCore("core/icons.luau")
if not UILib then
    warn("[VXNQR HUB] Could not load core/ui.luau for Snipe For Animals")
    return
end

if IconsMod and type(IconsMod.PreloadAtlas) == "function" then
    pcall(IconsMod.PreloadAtlas, ConfigMeta.RepoBase or "")
end

local Window = UILib.CreateWindow({
    Title = ConfigMeta.HubName or "VXNQR HUB",
    Author = ExperienceName,
    TagText = ExperienceName,
    Icon = "crosshair",
    Theme = State.UiTheme,
    Transparent = State.UiTransparent,
    Opacity = State.UiOpacity,
    DeferShow = true,
    CustomPfp = ConfigMeta.CustomPfp or "assets/vxnqr_pfp.png",
    RepoBase = ConfigMeta.RepoBase or "",
    Icons = IconsMod,
})

local function applyGlassVisibility()
    Window:ToggleTransparency(State.UiTransparent)
    Window:SetOpacity(State.UiOpacity)
end

local function playAlertChime()
    local now = os.clock()
    if now < Session.NextSpawnChimeAt then
        return
    end
    Session.NextSpawnChimeAt = now + 1.5
    pcall(function()
        local snd = Instance.new("Sound")
        snd.SoundId = "rbxassetid://4590662766"
        snd.Volume = 0.55
        snd.Parent = SoundService
        SoundService:PlayLocalSound(snd)
        snd.Ended:Connect(function()
            pcall(snd.Destroy, snd)
        end)
        task.delay(4, function()
            if snd.Parent then pcall(snd.Destroy, snd) end
        end)
    end)
end

local function notify(titleText, bodyText, duration)
    if Env.Unloaded then
        return
    end
    Window:Notify({
        Title = tostring(titleText),
        Content = tostring(bodyText or ""),
        Duration = duration or 3.5,
    })
end

local function confirmDialog(titleText, contentText, confirmLabel, onConfirm)
    Window:Dialog({
        Title = titleText,
        Content = contentText,
        ConfirmText = confirmLabel or "Confirm",
        CancelText = "Cancel",
        Danger = (confirmLabel == "Unload" or confirmLabel == "Sell"),
        OnConfirm = function()
            task.spawn(onConfirm)
        end,
    })
end

-- ============================================================================
-- CORE HUNTING & PARALLEL TARGET ENGINE
-- ============================================================================
local function getInventoryState()
    if InventoryMod and type(InventoryMod.state) == "table" then
        return InventoryMod.state
    end
    return { Pets = {}, Eggs = {}, Hats = {}, Equipped = {}, MaxEquipped = 8, Trash = 0, Shards = 0 }
end

local function isScopeActive()
    if ScopeMod and type(ScopeMod.isActive) == "function" then
        local ok, active = pcall(ScopeMod.isActive)
        if ok then
            return active == true
        end
    end
    return false
end

local function exitScopeIfNeeded()
    if not State.SuppressScopeCamera then
        return
    end
    if ScopeMod and type(ScopeMod.isActive) == "function" and type(ScopeMod.exit) == "function" then
        local ok, active = pcall(ScopeMod.isActive)
        if ok and active then
            pcall(ScopeMod.exit)
        end
    end
    if ScreenFadeMod and type(ScreenFadeMod.clear) == "function" then
        pcall(ScreenFadeMod.clear, 0.01)
    end
end

local function getScopeZonePart()
    return CollectionService:GetTagged("ScopeZone")[1]
end

local function ensureOnScopeLine()
    if LocalPlayer:GetAttribute("AfkTraining") == true then
        local afkLeave = remote("AfkLeave")
        if afkLeave then
            afkLeave:FireServer()
            task.wait(0.18)
        end
    end
    if not State.AutoStandScopeLine then
        return true
    end
    local root = getRoot()
    local zone = getScopeZonePart()
    if not (root and zone and zone:IsA("BasePart")) then
        return false
    end
    local rel = zone.CFrame:PointToObjectSpace(root.Position)
    local half = zone.Size / 2
    local inside = math.abs(rel.X) <= half.X - 1
        and math.abs(rel.Z) <= half.Z - 0.5
        and rel.Y >= -half.Y - 2
        and rel.Y <= half.Y + 6
    if not inside then
        root.AssemblyLinearVelocity = Vector3.zero
        root.CFrame = zone.CFrame * CFrame.new(0, half.Y + 3, 0)
        local deadline = os.clock() + 0.35
        while LocalPlayer:GetAttribute("OnScopeLine") ~= true and os.clock() < deadline do
            task.wait(0.05)
        end
        task.wait(0.22)
        exitScopeIfNeeded()
    elseif isScopeActive() then
        exitScopeIfNeeded()
    end
    return true
end

local CachedHerdEntries = {}
local LastHerdFetch = 0
local IsFetchingHerd = false

local function getLiveZ(entry, model)
    if model and model.Parent then
        return model:GetPivot().Position.Z
    end
    if Mod.Herd and type(Mod.Herd.pose) == "function" then
        local ok, cf = pcall(Mod.Herd.pose, entry, nowClock())
        if ok and typeof(cf) == "CFrame" then
            return cf.Position.Z
        end
    end
    return entry.Z or 0
end

local function collectLiveAnimals(useCustomFilters, filterOpts)
    local herdView = workspace:FindFirstChild("HerdView")
    local viewById = {}
    if herdView then
        for _, m in ipairs(herdView:GetChildren()) do
            if m:IsA("Model") then
                local id = m:GetAttribute("HerdId")
                if type(id) == "number" then
                    viewById[id] = m
                end
            end
        end
    end

    local t = os.clock()
    if not IsFetchingHerd and t - LastHerdFetch >= 0.45 then
        local herdList = remote("HerdList")
        if herdList then
            IsFetchingHerd = true
            LastHerdFetch = t
            local reachEdge = getReachEdge()
            local stagesFolder = workspace:FindFirstChild("Stages")
            local unlockedStages = {}
            if stagesFolder then
                for _, st in ipairs(stagesFolder:GetChildren()) do
                    local idx = st:GetAttribute("StageIndex") or tonumber(string.match(st.Name, "^Stage(%d+)$"))
                    local startZ = st:GetAttribute("StartZ")
                    local endZ = st:GetAttribute("EndZ")
                    local fogged = st:GetAttribute("Fogged") == true
                    if idx and not fogged and type(startZ) == "number" and type(endZ) == "number" then
                        if math.min(startZ, endZ) < reachEdge then
                            table.insert(unlockedStages, idx)
                        end
                    end
                end
            end
            table.sort(unlockedStages)
            local stagesToQuery = {}
            local stageMode = (useCustomFilters and filterOpts and filterOpts.StageFilterMode) or "All unlocked stages"
            if stageMode == "Selected stage only" then
                table.insert(stagesToQuery, math.max(1, math.floor((filterOpts and filterOpts.TargetStage) or 1)))
            elseif stageMode == "Highest unlocked stage" and #unlockedStages > 0 then
                table.insert(stagesToQuery, unlockedStages[#unlockedStages])
            else
                stagesToQuery = unlockedStages
            end
            if #stagesToQuery == 0 then
                table.insert(stagesToQuery, 1)
            end

            local fresh = {}
            local remaining = #stagesToQuery
            for _, idx in ipairs(stagesToQuery) do
                task.spawn(function()
                    local ok, list = pcall(function()
                        return herdList:InvokeServer(idx)
                    end)
                    if ok and type(list) == "table" then
                        for _, entry in ipairs(list) do
                            if type(entry) == "table" and type(entry.Id) == "number" then
                                table.insert(fresh, entry)
                            end
                        end
                    end
                    remaining -= 1
                end)
            end
            local waitUntil = os.clock() + 1.2
            while remaining > 0 and os.clock() < waitUntil and not Env.Unloaded do
                task.wait(0.03)
            end
            CachedHerdEntries = fresh
            LastHerdFetch = os.clock()
            IsFetchingHerd = false
        end
    end

    local root = getRoot()
    local rootPos = root and root.Position
    local merged = {}
    local seenIds = {}
    for _, entry in ipairs(CachedHerdEntries) do
        seenIds[entry.Id] = true
        local m = viewById[entry.Id]
        local z = getLiveZ(entry, m)
        if z and canShootZ(z) then
            local dist = if rootPos and m and m.Parent
                then (m:GetPivot().Position - rootPos).Magnitude
                elseif rootPos then math.abs(z - rootPos.Z)
                else z
            table.insert(merged, {
                Id = entry.Id,
                Name = entry.Name,
                Stage = entry.Stage or 1,
                Mutation = entry.Mutation or (m and m:GetAttribute("Mutation")),
                Z = z,
                Dist = dist,
                Model = m,
            })
        end
    end
    for id, m in pairs(viewById) do
        if not seenIds[id] then
            local pos = m:GetPivot().Position
            local z = pos.Z
            if canShootZ(z) then
                local inferredStage = 1
                if Mod.ScopeReach and type(Mod.ScopeReach.stageAt) == "function" then
                    local okS, _, stIdx = pcall(Mod.ScopeReach.stageAt, z)
                    if okS and type(stIdx) == "number" then
                        inferredStage = stIdx
                    end
                end
                local dist = if rootPos then (pos - rootPos).Magnitude else z
                table.insert(merged, {
                    Id = id,
                    Name = m.Name,
                    Stage = inferredStage,
                    Mutation = m:GetAttribute("Mutation"),
                    Z = z,
                    Dist = dist,
                    Model = m,
                })
            end
        end
    end

    local unlocked = getUnlockedSet()
    local f = filterOpts or State
    local tierSet = f.TargetTierSet or {}
    local mutSet = f.TargetMutationSet or {}
    local animalSet = f.TargetAnimalSet or {}
    local hasTiers = next(tierSet) ~= nil
    local hasMuts = next(mutSet) ~= nil
    local hasAnimals = next(animalSet) ~= nil
    local minCash = f.MinBaseCash or 0
    local minDist = f.MinTargetDist or 0
    local maxDist = f.MaxTargetDist or 0

    local highestUnlockedStage = 1
    if useCustomFilters and f.StageFilterMode == "Highest unlocked stage" then
        local reachEdge = getReachEdge()
        local stagesFolder = workspace:FindFirstChild("Stages")
        if stagesFolder then
            for _, st in ipairs(stagesFolder:GetChildren()) do
                local idx = st:GetAttribute("StageIndex") or tonumber(string.match(st.Name, "^Stage(%d+)$"))
                local startZ = st:GetAttribute("StartZ")
                local endZ = st:GetAttribute("EndZ")
                if idx and st:GetAttribute("Fogged") ~= true and type(startZ) == "number" and type(endZ) == "number" then
                    if math.min(startZ, endZ) < reachEdge and idx > highestUnlockedStage then
                        highestUnlockedStage = idx
                    end
                end
            end
        end
    end

    local results = {}
    local clockNow = os.clock()
    for _, item in ipairs(merged) do
        local tier = getTier(item.Name)
        local cash = getAnimalCash(item.Name, item.Mutation)
        local missing = not unlocked[item.Name]
        item.Tier = tier
        item.TierRank = TIER_RANK[tier] or 1
        item.Cash = cash
        item.Missing = missing

        if useCustomFilters then
            local skipUntil = Session.IgnoreHerdIds[item.Id]
            if skipUntil and clockNow < skipUntil then
                continue
            end
            if f.StageFilterMode == "Selected stage only" and item.Stage ~= (f.TargetStage or 1) then
                continue
            elseif f.StageFilterMode == "Highest unlocked stage" and item.Stage ~= highestUnlockedStage then
                continue
            end
            if minDist > 0 and item.Dist < minDist then
                continue
            end
            if maxDist > 0 and item.Dist > maxDist then
                continue
            end
            if f.MissingIndexOnly and not missing then
                continue
            end
            if hasTiers and not tierSet[tier] then
                continue
            end
            if hasAnimals and not animalSet[item.Name] then
                continue
            end
            if f.RequireMutation and not item.Mutation then
                continue
            end
            if hasMuts and (not item.Mutation or not mutSet[item.Mutation]) then
                continue
            end
            if minCash > 0 and cash < minCash then
                continue
            end
        end
        table.insert(results, item)
    end

    local prio = State.SnipePriority
    table.sort(results, function(a, b)
        if prio == "Missing index first" and a.Missing ~= b.Missing then
            return a.Missing
        end
        if prio == "Closest in range" then
            return (a.Dist or a.Z) < (b.Dist or b.Z)
        end
        if prio == "Rarest tier" and a.TierRank ~= b.TierRank then
            return a.TierRank > b.TierRank
        end
        if a.Cash ~= b.Cash then
            return a.Cash > b.Cash
        end
        return a.TierRank > b.TierRank
    end)

    return results
end

local function shouldUseLuckySnipe(item)
    local ready = LocalPlayer:GetAttribute("LuckySnipes") or 0
    if type(ready) ~= "number" or ready <= 0 then
        return false
    end
    if State.LuckySnipeMode == "Match game switch" then
        return LuckySwitchMod and type(LuckySwitchMod.isOn) == "function" and LuckySwitchMod.isOn() == true
    elseif State.LuckySnipeMode == "Always when ready" then
        return true
    elseif State.LuckySnipeMode == "Target filters only" then
        if next(State.TargetTierSet) ~= nil
            or next(State.TargetMutationSet) ~= nil
            or State.MissingIndexOnly
            or next(State.TargetAnimalSet) ~= nil then
            return true
        end
        return item.TierRank >= (TIER_RANK.Mythic or 6) or item.Mutation ~= nil
    end
    return false
end

local function snipeItem(item)
    local herdShoot = remote("HerdShoot")
    if not herdShoot then
        return false
    end
    if not ensureOnScopeLine() then
        return false
    end
    Session.ShotSeq += 1
    herdShoot:FireServer(item.Id, shouldUseLuckySnipe(item), tostring(Session.ShotSeq))
    return true
end

-- ============================================================================
-- HELPER ACTIONS (GUN SHOP, PASS, TRAILS, EVENTS)
-- ============================================================================
local function tryBuyBestAffordableGun()
    if not Mod.GunShop or os.clock() < Session.NextGunBuyAttempt then
        return false
    end
    local buy = remote("GunShopBuy")
    local root = getRoot()
    if not (buy and root) then
        return false
    end
    local owned = Mod.GunShop.owned(LocalPlayer)
    local money = LocalPlayer:GetAttribute("Money") or 0
    local bestInfo = nil
    for _, g in ipairs(Mod.GunShop.Guns) do
        local info = Mod.GunShop.ById[g[1]]
        if info and not owned[info.Id] and Mod.GunShop.onSale(info) then
            local price = Mod.GunShop.price(LocalPlayer, info)
            if type(price) == "number" and money >= price then
                bestInfo = info
            end
        end
    end
    if not bestInfo then
        return false
    end

    Session.NextGunBuyAttempt = os.clock() + 4.5
    local pad = CollectionService:GetTagged(Mod.GunShop.PadTag or "GunShopPad")[1]
    local prevCF = root.CFrame
    local wasAfk = LocalPlayer:GetAttribute("AfkTraining") == true
    if pad and pad:IsA("BasePart") and (root.Position - pad.Position).Magnitude > ((Mod.GunShop.ServerReach or 20) - 5) then
        if wasAfk then
            local afkLeave = remote("AfkLeave")
            if afkLeave then
                afkLeave:FireServer()
                task.wait(0.18)
            end
        end
        root = getRoot()
        if not root then
            return false
        end
        root.AssemblyLinearVelocity = Vector3.zero
        root.CFrame = pad.CFrame * CFrame.new(0, 3.2, 0)
        task.wait(0.24)
    end
    -- Re-verify money right before firing
    if (LocalPlayer:GetAttribute("Money") or 0) >= (Mod.GunShop.price(LocalPlayer, bestInfo) or 0) then
        buy:FireServer(bestInfo.Id)
        task.wait(0.28)
    end
    -- Return to AFK or prior CFrame if we moved to GunShopPad
    if pad and prevCF and (prevCF.Position - pad.Position).Magnitude > 22 and not State.AutoSnipe and Session.CyclePhase ~= "Hunting" then
        teleportToCFrame(prevCF)
    end
    return true
end

local function claimAvailableTrails()
    if not (Mod.AnimalIndex and type(Mod.AnimalIndex.claimable) == "function") then
        return 0
    end
    local ct = remote("ClaimTrail")
    if not ct then
        return 0
    end
    local ok, list = pcall(Mod.AnimalIndex.claimable, LocalPlayer)
    local claimedCount = 0
    if ok and type(list) == "table" then
        for stageName, flag in pairs(list) do
            if flag then
                ct:FireServer(stageName)
                claimedCount += 1
                task.wait(0.12)
            end
        end
    end
    return claimedCount
end

local function decodePassState()
    local raw = LocalPlayer:GetAttribute("ChristmasPass")
    if type(raw) ~= "string" or raw == "" then
        return nil
    end
    local ok, data = pcall(HttpService.JSONDecode, HttpService, raw)
    if ok and type(data) == "table" then
        return data
    end
    return nil
end

local function claimPassQuests()
    local passRemote = remote("ChristmasPass")
    local data = decodePassState()
    if not (passRemote and data) then
        return 0
    end
    local count = 0
    if type(data.Slots) == "table" then
        for slot, q in ipairs(data.Slots) do
            if type(q) == "table" and not q.Claimed and (q.Got or 0) >= (q.Goal or 1) then
                passRemote:FireServer("Quest", slot)
                count += 1
                task.wait(0.14)
            end
        end
    end
    if type(data.Daily) == "table" and type(data.Daily.Slots) == "table" then
        for slot, q in ipairs(data.Daily.Slots) do
            if type(q) == "table" and not q.Claimed and (q.Got or 0) >= (q.Goal or 1) then
                passRemote:FireServer("Daily", slot)
                count += 1
                task.wait(0.14)
            end
        end
    end
    return count
end

local function claimPassTiers()
    local passRemote = remote("ChristmasPass")
    local cp = Mod.ChristmasPass
    local data = decodePassState()
    if not (passRemote and cp and data) then
        return 0
    end
    local currentTier = cp.tier(data.XP or 0)
    local count = 0
    for i = 1, currentTier do
        if not cp.claimed(data.Free, i) then
            passRemote:FireServer("Tier", "Free", i)
            count += 1
            task.wait(0.12)
        end
        if cp.premiumOpen(i, data) and not cp.claimed(data.Prem, i) then
            passRemote:FireServer("Tier", "Premium", i)
            count += 1
            task.wait(0.12)
        end
    end
    return count
end

-- ============================================================================
-- BUILD VXNQR UI TABS & ELEMENTS
-- ============================================================================
local isApplyingConfig = false
local UI = {}

-- ---------------- TAB 1: SNIPE ----------------
do
local tab = Window:Tab({ Title = "Snipe", Icon = "crosshair", Category = "Automation" })
UI.KpiSnipe = tab:Stats({
    { Key = "Reach", Label = "Gun reach", Value = "0 studs", Sub = "Stage 1" },
    { Key = "Catches", Label = "Catches", Value = "0", Sub = "Lucky: 0" },
    { Key = "Best", Label = "Best catch", Value = "None", Sub = "Session high" },
    { Key = "State", Label = "Shot state", Value = "Ready", Sub = "Idle", Color = "Accent" },
})
local colL, colR = tab:Columns(2)

local sec = colL:Section({ Title = "Auto Snipe", Opened = true })
UI.AutoSnipe = sec:Toggle({
    Title = "Auto snipe",
    Desc = "Automatically targets and shoots filtered animals inside reach",
    Value = State.AutoSnipe,
    Callback = function(v) State.AutoSnipe = v end,
})
UI.SnipePriority = sec:Dropdown({
    Title = "Target priority",
    Values = { "Missing index first", "Highest cash", "Rarest tier", "Closest in range" },
    Value = State.SnipePriority,
    Callback = function(v) State.SnipePriority = v end,
})
UI.ShotDelay = sec:Slider({
    Title = "Shot cooldown (s)",
    Step = 0.01,
    Value = { Min = 0.38, Max = 2.0, Default = State.ShotDelay },
    Callback = function(v) State.ShotDelay = v end,
})
UI.RespectKillLock = sec:Toggle({
    Title = "Respect server KillLock (4s)",
    Desc = "Pauses shots cleanly after a catch so server never rejects with Wait",
    Value = State.RespectKillLock,
    Callback = function(v) State.RespectKillLock = v end,
})
UI.StandScope = sec:Toggle({
    Title = "Auto position on scope line",
    Desc = "Steps onto ScopeZone and waits for replication before shooting",
    Value = State.AutoStandScopeLine,
    Callback = function(v) State.AutoStandScopeLine = v end,
})
UI.SuppressCam = sec:Toggle({
    Title = "Keep camera unlocked",
    Desc = "Blocks ScopeLine zoom takeover and black fade while auto-sniping",
    Value = State.SuppressScopeCamera,
    Callback = function(v) State.SuppressScopeCamera = v end,
})
UI.AutoTargets = sec:Toggle({
    Title = "Auto shoot special targets",
    Desc = "Shoots ready StageGifts, open TreasureChestMouth and GoldMineRift",
    Value = State.AutoShootTargets,
    Callback = function(v) State.AutoShootTargets = v end,
})
UI.SyncWatch = sec:Toggle({
    Title = "Sync HerdWatch",
    Desc = "Keeps all reachable un-fogged stages subscribed for fast detection",
    Value = State.SyncHerdWatch,
    Callback = function(v) State.SyncHerdWatch = v end,
})

sec = colL:Section({ Title = "Smart Auto-Cycle", Opened = true })
UI.SmartCycle = sec:Toggle({
    Title = "Enable smart auto-cycle",
    Desc = "Rotates hunting, egg placing, pet equip/sell, and idle AFK training safely",
    Value = State.SmartAutoCycle,
    Callback = function(v)
        State.SmartAutoCycle = v
        Session.CyclePhase = if v then "Hunting" else "Idle"
        Session.LastTargetSeenAt = os.clock()
    end,
})
UI.SmartAfkFallback = sec:Toggle({
    Title = "AFK train when no match",
    Desc = "Trains at AFK pad while waiting for targets; leaves pad when one spawns",
    Value = State.SmartAfkFallback,
    Callback = function(v) State.SmartAfkFallback = v end,
})
UI.CycleInterval = sec:Slider({
    Title = "Maintenance interval (s)",
    Step = 1,
    Value = { Min = 8, Max = 60, Default = State.SmartCycleInterval },
    Callback = function(v) State.SmartCycleInterval = v end,
})
UI.EggThreshold = sec:Slider({
    Title = "Egg place threshold",
    Step = 1,
    Value = { Min = 1, Max = 10, Default = State.SmartEggThreshold },
    Callback = function(v) State.SmartEggThreshold = v end,
})

sec = colR:Section({ Title = "Target Filters", Opened = true })
UI.MissingOnly = sec:Toggle({
    Title = "Missing index only",
    Desc = "Only targets animals not yet in UnlockedAnimals",
    Value = State.MissingIndexOnly,
    Callback = function(v) State.MissingIndexOnly = v end,
})
UI.StageFilter = sec:Dropdown({
    Title = "Stage filter mode",
    Values = { "All unlocked stages", "Highest unlocked stage", "Selected stage only" },
    Value = State.StageFilterMode,
    Callback = function(v) State.StageFilterMode = v end,
})
UI.TargetStage = sec:Slider({
    Title = "Selected stage",
    Step = 1,
    Value = { Min = 1, Max = 19, Default = State.TargetStage },
    Callback = function(v) State.TargetStage = v end,
})
UI.MinDist = sec:Input({
    Title = "Min distance (studs)",
    Placeholder = "0 = no minimum",
    Value = State.MinTargetDistText,
    Callback = function(txt)
        State.MinTargetDistText = tostring(txt)
        State.MinTargetDist = math.max(0, tonumber(txt) or parseShortNum(txt))
    end,
})
UI.MaxDist = sec:Input({
    Title = "Max distance (studs)",
    Placeholder = "0 = unlimited (gun reach)",
    Value = State.MaxTargetDistText,
    Callback = function(txt)
        State.MaxTargetDistText = tostring(txt)
        State.MaxTargetDist = math.max(0, tonumber(txt) or parseShortNum(txt))
    end,
})
UI.TargetTiers = sec:Dropdown({
    Title = "Target rarities",
    Values = TIER_ORDER,
    Value = State.TargetTiers,
    Multi = true,
    AllowNone = true,
    Callback = function(vals)
        State.TargetTiers = toStringArray(vals)
        State.TargetTierSet = toLookupSet(vals)
    end,
})
UI.TargetMuts = sec:Dropdown({
    Title = "Target mutations",
    Values = MUTATIONS,
    Value = State.TargetMutations,
    Multi = true,
    AllowNone = true,
    Callback = function(vals)
        State.TargetMutations = toStringArray(vals)
        State.TargetMutationSet = toLookupSet(vals)
    end,
})
UI.RequireMut = sec:Toggle({
    Title = "Require any mutation",
    Desc = "Skips unmutated animals when enabled",
    Value = State.RequireMutation,
    Callback = function(v) State.RequireMutation = v end,
})
UI.TargetAnimals = sec:Dropdown({
    Title = "Specific animals",
    Values = AnimalOptionLabels,
    Value = {},
    Multi = true,
    AllowNone = true,
    Callback = function(vals)
        local keys = {}
        for _, lbl in ipairs(toStringArray(vals)) do
            local raw = AnimalNameByLabel[lbl] or lbl
            table.insert(keys, raw)
        end
        State.TargetAnimals = keys
        State.TargetAnimalSet = toLookupSet(keys)
    end,
})
UI.MinCash = sec:Input({
    Title = "Min base cash per sec",
    Placeholder = "0 or 10K or 2.5M",
    Value = State.MinBaseCashText,
    Callback = function(txt)
        State.MinBaseCashText = tostring(txt)
        State.MinBaseCash = parseShortNum(txt)
    end,
})
UI.LuckyMode = sec:Dropdown({
    Title = "Lucky snipe usage",
    Values = { "Target filters only", "Always when ready", "Match game switch", "Never" },
    Value = State.LuckySnipeMode,
    Callback = function(v) State.LuckySnipeMode = v end,
})

sec = colR:Section({ Title = "Scope & Vision Mods", Opened = false })
UI.ClearFog = sec:Toggle({
    Title = "Clear atmospheric fog & blur",
    Desc = "Removes Atmosphere haze and DepthOfField blur for distant sniping",
    Value = State.ClearFogWalls,
    Callback = function(v)
        State.ClearFogWalls = v
        setFogCleared(v)
    end,
})
UI.HideReachWall = sec:Toggle({
    Title = "Hide ReachWall barrier",
    Desc = "Makes the translucent range barrier invisible",
    Value = State.HideReachWall,
    Callback = function(v)
        State.HideReachWall = v
        setReachWallHidden(v)
    end,
})
UI.CustomFov = sec:Toggle({
    Title = "Enable custom FOV",
    Value = State.CustomFovEnabled,
    Callback = function(v)
        State.CustomFovEnabled = v
        local cam = workspace.CurrentCamera
        if cam then
            cam.FieldOfView = if v then State.CustomFov else DefaultFov
        end
    end,
})
UI.FovSlider = sec:Slider({
    Title = "Camera FOV",
    Step = 1,
    Value = { Min = 30, Max = 110, Default = State.CustomFov },
    Callback = function(v)
        State.CustomFov = v
        if State.CustomFovEnabled then
            local cam = workspace.CurrentCamera
            if cam then
                cam.FieldOfView = v
            end
        end
    end,
})
sec:Button({
    Title = "Toggle server LuckySnipe switch",
    Callback = function()
        local sw = remote("LuckySnipeSwitch")
        if sw then
            local cur = LuckySwitchMod and LuckySwitchMod.isOn and LuckySwitchMod.isOn() or false
            sw:FireServer(not cur)
            notify("Lucky snipe switch", "Sent toggle to " .. tostring(not cur), 2.5)
        end
    end,
})

sec = tab:Section({ Title = "Live Target Radar", Opened = true })
UI.ParaRadar = sec:Paragraph({
    Title = "Matching Animals in Range",
    Desc = "Scanning stages...",
})
sec:Button({
    Title = "Snipe best target now",
    Primary = true,
    Callback = function()
        local list = collectLiveAnimals(true, State)
        if #list == 0 then
            notify("No target", "No matching animal inside current reach", 2.5)
            return
        end
        local top = list[1]
        task.spawn(snipeItem, top)
        notify("Shot fired", `Aimed at {top.Name} ({top.Tier})`, 2.5)
    end,
})
end

-- ---------------- TAB 2: FARM ----------------
do
local tab = Window:Tab({ Title = "Farm", Icon = "warehouse", Category = "Automation" })
UI.KpiFarm = tab:Stats({
    { Key = "Slots", Label = "Equipped", Value = "0/8", Sub = "Active slots" },
    { Key = "Income", Label = "Income", Value = "$0/s", Sub = "Pet earnings", Color = "Success" },
    { Key = "Pen", Label = "Pen level", Value = "Lv 1", Sub = "Plot tier" },
    { Key = "Next", Label = "Next upgrade", Value = "$0", Sub = "Pen cost" },
})
local colL, colR = tab:Columns(2)

local sec = colL:Section({ Title = "Pen & Eggs", Opened = true })
UI.AutoEquipBest = sec:Toggle({
    Title = "Auto equip best",
    Desc = "Equips highest earning animals cleanly",
    Value = State.AutoEquipBest,
    Callback = function(v) State.AutoEquipBest = v end,
})
UI.AutoPlaceEggs = sec:Toggle({
    Title = "Auto place eggs",
    Desc = "Holds and places inventory eggs inside your farm plot bounds",
    Value = State.AutoPlaceEggs,
    Callback = function(v) State.AutoPlaceEggs = v end,
})
UI.AutoUpgradePen = sec:Toggle({
    Title = "Auto upgrade pen",
    Desc = "Upgrades pen slots when Money >= next FarmUpgrade cost",
    Value = State.AutoUpgradePen,
    Callback = function(v) State.AutoUpgradePen = v end,
})
sec:Button({
    Title = "Equip best now",
    Callback = function()
        local act = remote("EggAction")
        if act then
            act:FireServer("EquipBest")
            notify("Pen updated", "Equipped best pets from inventory", 2.5)
        end
    end,
})
sec:Button({
    Title = "Upgrade pen now",
    Callback = function()
        local fu = remote("FarmUpgrade")
        local lvl = LocalPlayer:GetAttribute("FarmLevel") or 1
        local cost = Mod.Farm and Mod.Farm.Prices and Mod.Farm.Prices[lvl + 1]
        local money = LocalPlayer:GetAttribute("Money") or 0
        if cost and money < cost then
            notify("Not enough cash", `Need $${formatNum(cost - money)} more for pen upgrade`, 3)
            return
        end
        if fu then
            fu:FireServer()
            notify("Pen upgrade", "Sent FarmUpgrade request", 2.5)
        end
    end,
})

sec = colR:Section({ Title = "Smart Selling", Opened = true })
UI.AutoSellTrash = sec:Toggle({
    Title = "Auto sell trash",
    Value = State.AutoSellTrash,
    Callback = function(v) State.AutoSellTrash = v end,
})
UI.AutoSellAll = sec:Toggle({
    Title = "Auto sell backpack",
    Desc = "Calls SellAll periodically (keeps equipped, favorited and limited)",
    Value = State.AutoSellAll,
    Callback = function(v) State.AutoSellAll = v end,
})
UI.AutoSellBelow = sec:Toggle({
    Title = "Auto sell weak pets",
    Desc = "Safely skips Equipped, Favorite, and Limited animals",
    Value = State.AutoSellBelowCash,
    Callback = function(v) State.AutoSellBelowCash = v end,
})
UI.MaxSellCash = sec:Input({
    Title = "Max sell cash per sec",
    Placeholder = "0 or 500 or 10K",
    Value = State.MaxSellCashText,
    Callback = function(txt)
        State.MaxSellCashText = tostring(txt)
        State.MaxSellCash = parseShortNum(txt)
    end,
})
sec:Button({
    Title = "Sell backpack now",
    Callback = function()
        confirmDialog("Sell backpack", "Sell all unequipped eligible animals in backpack?", "Sell", function()
            local act = remote("EggAction")
            if act then
                act:FireServer("SellAll")
                notify("Backpack sold", "Cleared unequipped eligible animals", 2.5)
            end
        end)
    end,
})

sec = colL:Section({ Title = "Rewards & Dice Inventory", Opened = true })
UI.AutoOffline = sec:Toggle({
    Title = "Auto claim offline earnings",
    Value = State.AutoClaimOffline,
    Callback = function(v) State.AutoClaimOffline = v end,
})
sec:Button({
    Title = "Claim free chest",
    Callback = function()
        local fc = remote("FreeChestClaim")
        if fc then
            fc:FireServer()
            notify("Free chest", "Sent FreeChestClaim check", 2.5)
        end
    end,
})
UI.ParaDice = sec:Paragraph({
    Title = "Owned Dice",
    Desc = "Gold: 0 | Void: 0 | Rainbow: 0 | Glitch: 0 | Christmas: 0",
})
end

-- ---------------- TAB 3: TRAIN ----------------
do
local tab = Window:Tab({ Title = "Train", Icon = "zap", Category = "Automation" })
UI.KpiTrain = tab:Stats({
    { Key = "Target", Label = "AFK target", Value = "Lv 1", Sub = "Next: $0" },
    { Key = "Scope", Label = "Scope points", Value = "0", Sub = "Training score" },
    { Key = "Gun", Label = "Equipped gun", Value = "Sidekick", Sub = "Weapon tier" },
    { Key = "Index", Label = "Animal index", Value = "0/0", Sub = "Unlocked", Color = "Accent" },
})
local colL, colR = tab:Columns(2)

local sec = colL:Section({ Title = "AFK Training", Opened = true })
UI.AutoAfkTrain = sec:Toggle({
    Title = "Auto AFK train",
    Desc = "Moves to your AFK station and triggers PadPrompt cleanly",
    Value = State.AutoAfkTrain,
    Callback = function(v) State.AutoAfkTrain = v end,
})
UI.AutoAfkBoost = sec:Toggle({
    Title = "Auto boost during training",
    Desc = "Clicks the genuine in-game x2 boost tap button when it spawns (anti-ban safe)",
    Value = State.AutoAfkBoost,
    Callback = function(v) State.AutoAfkBoost = v end,
})
UI.AutoAfkUpgrade = sec:Toggle({
    Title = "Auto upgrade AFK target",
    Desc = "Upgrades safely after tutorial when Money >= price inside your station",
    Value = State.AutoAfkUpgrade,
    Callback = function(v) State.AutoAfkUpgrade = v end,
})
sec:Button({
    Title = "Leave AFK training",
    Callback = function()
        local r = remote("AfkLeave")
        if r then
            r:FireServer()
            notify("Left AFK", "Exited AFK station", 2)
        end
    end,
})

sec = colR:Section({ Title = "Gun Shop & Index Trails", Opened = true })
UI.AutoBuyGun = sec:Toggle({
    Title = "Auto buy best gun",
    Desc = "Moves onto GunShopPad when an upgrade is affordable, buys and returns",
    Value = State.AutoBuyGun,
    Callback = function(v) State.AutoBuyGun = v end,
})
UI.AutoEquipGun = sec:Toggle({
    Title = "Auto equip best gun",
    Value = State.AutoEquipGun,
    Callback = function(v) State.AutoEquipGun = v end,
})
UI.AutoTrails = sec:Toggle({
    Title = "Auto claim index trails",
    Value = State.AutoClaimTrails,
    Callback = function(v) State.AutoClaimTrails = v end,
})
sec:Button({
    Title = "Buy affordable gun now",
    Callback = function()
        task.spawn(function()
            Session.NextGunBuyAttempt = 0
            local ok = tryBuyBestAffordableGun()
            if not ok then
                notify("Gun shop", "No affordable gun upgrade right now", 2.5)
            end
        end)
    end,
})
sec:Button({
    Title = "Claim available trails",
    Callback = function()
        local n = claimAvailableTrails()
        notify("Index trails", if n > 0 then `Claimed {n} trail reward` else "No unclaimed trails yet", 2.5)
    end,
})

sec = colR:Section({ Title = "Codes & Live Event Sign", Opened = false })
local codeText = ""
sec:Input({
    Title = "Promo code",
    Placeholder = "Enter code",
    Value = "",
    Callback = function(txt) codeText = tostring(txt) end,
})
sec:Button({
    Title = "Redeem code",
    Callback = function()
        local rc = remote("RedeemCode")
        if not rc or codeText == "" then
            notify("Promo code", "Enter a valid code first", 2.5)
            return
        end
        local ok, res = pcall(function() return rc:InvokeServer(codeText) end)
        notify("Code result", if ok then tostring(res) else "Failed to redeem", 3)
    end,
})
sec:Button({
    Title = "Claim live event sign boost",
    Callback = function()
        local ec = remote("EventClaim")
        if ec then
            local ok, res = pcall(function() return ec:InvokeServer() end)
            notify("Event sign", if ok then tostring(res or "Claimed") else "Unavailable", 2.5)
        end
    end,
})
end

-- ---------------- TAB 4: EVENTS ----------------
do
local tab = Window:Tab({ Title = "Events", Icon = "sparkles", Category = "World & Event" })
UI.KpiEvents = tab:Stats({
    { Key = "Pass", Label = "Pass tier", Value = "0/50", Sub = "Christmas Pass" },
    { Key = "Canes", Label = "Candy canes", Value = "0", Sub = "Event currency" },
    { Key = "Altar", Label = "Goblin altar", Value = "Empty", Sub = "Gold: 0", Color = "Warning" },
    { Key = "Boss", Label = "Goblin king", Value = "Idle", Sub = "World event" },
})
local colL, colR = tab:Columns(2)

local sec = colL:Section({ Title = "Christmas Pass & Candy Shop", Opened = true })
UI.AutoPassQuests = sec:Toggle({
    Title = "Auto claim pass quests",
    Desc = "Claims finished hourly & daily quests automatically",
    Value = State.AutoPassQuests,
    Callback = function(v) State.AutoPassQuests = v end,
})
UI.AutoPassTiers = sec:Toggle({
    Title = "Auto claim pass tiers",
    Value = State.AutoPassTiers,
    Callback = function(v) State.AutoPassTiers = v end,
})
sec:Button({
    Title = "Claim all ready pass rewards",
    Primary = true,
    Callback = function()
        local q = claimPassQuests()
        local t = claimPassTiers()
        notify("Christmas pass", `Claimed {q} quests and {t} tier rewards`, 3)
    end,
})

local passShopOptions = {}
local passShopItemByLabel = {}
if Mod.ChristmasPass and type(Mod.ChristmasPass.Shop) == "table" then
    for _, item in ipairs(Mod.ChristmasPass.Shop) do
        local lbl = `{item.Name or item.Id} ({formatNum(item.Price or 0)} canes)`
        table.insert(passShopOptions, lbl)
        passShopItemByLabel[lbl] = item
    end
end
if #passShopOptions > 0 then
    State.SelectedPassShopItem = passShopOptions[1]
    UI.PassShop = sec:Dropdown({
        Title = "Candy cane shop item",
        Values = passShopOptions,
        Value = State.SelectedPassShopItem,
        Callback = function(v) State.SelectedPassShopItem = v end,
    })
    sec:Button({
        Title = "Buy selected pass item",
        Callback = function()
            local item = passShopItemByLabel[State.SelectedPassShopItem]
            local pr = remote("ChristmasPass")
            local canes = LocalPlayer:GetAttribute("CandyCanes") or 0
            if pr and item then
                if canes < (item.Price or 0) then
                    notify("Not enough canes", `Need {formatNum((item.Price or 0) - canes)} more canes`, 3)
                    return
                end
                pr:FireServer("Buy", item.Id)
                notify("Christmas shop", `Bought {item.Name or item.Id}`, 2.5)
            end
        end,
    })
end

sec = colR:Section({ Title = "Gold Mine & Goblin Altar", Opened = true })
UI.AutoAltar = sec:Toggle({
    Title = "Auto collect goblin altar",
    Value = State.AutoGoblinAltar,
    Callback = function(v) State.AutoGoblinAltar = v end,
})
UI.AutoShootRift = sec:Toggle({
    Title = "Auto shoot Gold Mine Rift",
    Desc = "Shoots GoldMineRift.RiftTarget automatically when open",
    Value = State.AutoShootRift,
    Callback = function(v) State.AutoShootRift = v end,
})
UI.ClearMineDark = sec:Toggle({
    Title = "Disable mine cave darkness",
    Desc = "Neutralizes dark cave LightingTakeover effects in Gold Mine",
    Value = State.ClearMineDarkness,
    Callback = function(v) State.ClearMineDarkness = v end,
})
sec:Button({
    Title = "Collect goblin altar now",
    Callback = function()
        local gc = remote("GoblinCage")
        if gc then
            local ok, res = pcall(function() return gc:InvokeServer("Collect") end)
            notify("Goblin altar", if ok then tostring(res or "Collected") else "Altar not ready", 2.5)
        end
    end,
})
sec:Button({
    Title = "Buy 1 goblin dice side",
    Callback = function()
        local gsb = remote("GoblinShopBuy")
        local gold = LocalPlayer:GetAttribute("GoblinGold") or 0
        local cur = LocalPlayer:GetAttribute("GoblinSides") or 0
        local price = Mod.GoldMineStock and Mod.GoldMineStock.SidePrices and Mod.GoldMineStock.SidePrices[cur + 1]
        if price and gold < price then
            notify("Goblin gold low", `Need {formatNum(price - gold)} Goblin Gold`, 2.5)
            return
        end
        if gsb then
            local ok, success, msg = pcall(function() return gsb:InvokeServer("Side", cur, 1) end)
            notify("Goblin shop", if ok then tostring(msg or success) else "Purchase failed", 2.5)
        end
    end,
})
sec:Button({
    Title = "Buy 1 goblin potion",
    Callback = function()
        local gsb = remote("GoblinShopBuy")
        local gold = LocalPlayer:GetAttribute("GoblinGold") or 0
        local cur = LocalPlayer:GetAttribute("GoblinPotions") or 0
        local price = Mod.GoldMineStock and Mod.GoldMineStock.PotionPrices and Mod.GoldMineStock.PotionPrices[cur + 1]
        if price and gold < price then
            notify("Goblin gold low", `Need {formatNum(price - gold)} Goblin Gold`, 2.5)
            return
        end
        if gsb then
            local ok, success, msg = pcall(function() return gsb:InvokeServer("Potion", cur, 1) end)
            notify("Goblin shop", if ok then tostring(msg or success) else "Purchase failed", 2.5)
        end
    end,
})

sec = colR:Section({ Title = "World Bosses & Portals", Opened = true })
UI.AutoGoblinKing = sec:Toggle({
    Title = "Auto shoot Goblin King",
    Desc = "Aims directly at the live GoblinKing model while boss event is active",
    Value = State.AutoGoblinKing,
    Callback = function(v) State.AutoGoblinKing = v end,
})
UI.AutoShootChest = sec:Toggle({
    Title = "Auto shoot Treasure Chest",
    Desc = "Fires at TreasureChestMouth when the chest mouth opens",
    Value = State.AutoShootChest,
    Callback = function(v) State.AutoShootChest = v end,
})
sec:Button({
    Title = "Join Sleigh Run portal",
    Callback = function()
        local sr = remote("SleighRunJoin")
        if sr then
            local ok, success, msg = pcall(function() return sr:InvokeServer() end)
            if ok and success then
                notify("Sleigh Run", "Joined Sleigh Run event", 2.5)
            else
                notify("Sleigh Run", tostring(msg or "Portal closed right now"), 2.5)
            end
        end
    end,
})
end

-- ---------------- TAB 5: VISUALS ----------------
do
local tab = Window:Tab({ Title = "Visuals", Icon = "eye", Category = "World & Event" })
local colL, colR = tab:Columns(2)
local sec = colL:Section({ Title = "3D Workspace ESP", Opened = true })
UI.AnimalEsp = sec:Toggle({
    Title = "Animal ESP (max 25 highlights)",
    Desc = "Renders neon 3D outlines and distance tags on live HerdView animals",
    Value = State.AnimalEsp,
    Callback = function(v) State.AnimalEsp = v end,
})
UI.EspMode = sec:Dropdown({
    Title = "ESP filter mode",
    Values = { "Match snipe filters", "Rare and mutated only", "Missing index only", "All in range" },
    Value = State.EspMode,
    Callback = function(v) State.EspMode = v end,
})
UI.EspLabels = sec:Toggle({
    Title = "Show animal info tags",
    Desc = "Displays name, rarity, mutation, cash/s, and stud distance",
    Value = State.EspLabels,
    Callback = function(v) State.EspLabels = v end,
})
UI.PlayerEsp = sec:Toggle({
    Title = "Player ESP",
    Desc = "Highlights other players cleanly",
    Value = State.PlayerEsp,
    Callback = function(v) State.PlayerEsp = v end,
})
UI.TargetEsp = sec:Toggle({
    Title = "Special target ESP",
    Desc = "Tags ready StageGifts, GoldMineRift and TreasureChestMouth",
    Value = State.TargetEsp,
    Callback = function(v) State.TargetEsp = v end,
})

sec = colR:Section({ Title = "Quick Teleports", Opened = true })
sec:Button({
    Title = "Home Pen",
    Callback = function()
        local cf = Mod.Farm and Mod.Farm.frontOf and Mod.Farm.frontOf(LocalPlayer.UserId)
        if not teleportToCFrame(cf) then
            notify("Teleport", "Home pen not loaded yet", 2.5)
        end
    end,
})
sec:Button({
    Title = "Scope Line",
    Callback = function()
        local zone = getScopeZonePart()
        if zone then
            teleportToCFrame(zone.CFrame * CFrame.new(0, zone.Size.Y / 2 + 3, 0))
        end
    end,
})
sec:Button({
    Title = "AFK Station",
    Callback = function()
        local afkF = workspace:FindFirstChild("AfkStations")
        local mine = afkF and afkF:FindFirstChild(tostring(LocalPlayer.UserId))
        local origin = mine and mine:GetAttribute("Origin")
        if typeof(origin) == "CFrame" then
            teleportToCFrame(origin * CFrame.new(0, 3, 4))
        end
    end,
})
sec:Button({
    Title = "Gun Shop",
    Callback = function()
        local pad = CollectionService:GetTagged("GunShopPad")[1]
        if pad then teleportToCFrame(pad.CFrame * CFrame.new(0, 3, 0)) end
    end,
})
sec:Button({
    Title = "Sell Shop",
    Callback = function()
        local pad = CollectionService:GetTagged("SellPad")[1]
        if pad then teleportToCFrame(pad.CFrame * CFrame.new(0, 3, 0)) end
    end,
})
sec:Button({
    Title = "Skin Shop",
    Callback = function()
        local pad = CollectionService:GetTagged("SkinShopPad")[1]
        if pad then teleportToCFrame(pad.CFrame * CFrame.new(0, 3, 0)) end
    end,
})
sec:Button({
    Title = "Sleigh Run Portal",
    Callback = function()
        local p = CollectionService:GetTagged("SleighRunPortalZone")[1]
        if p and p:IsA("BasePart") then teleportToCFrame(p.CFrame * CFrame.new(0, 3, 0)) end
    end,
})

sec = colL:Section({ Title = "Rare Spawn Banner & Chime", Opened = true })
UI.SpawnAlertEnabled = sec:Toggle({
    Title = "Rare spawn alerts",
    Desc = "Shows banner & sound when rare or mutated animals spawn",
    Value = State.SpawnAlertEnabled,
    Callback = function(v) State.SpawnAlertEnabled = v end,
})
UI.SpawnAlertTier = sec:Dropdown({
    Title = "Minimum alert tier",
    Values = TIER_ORDER,
    Value = State.SpawnAlertMinTier,
    Callback = function(v) State.SpawnAlertMinTier = v end,
})
UI.SpawnAlertMut = sec:Toggle({
    Title = "Always alert on mutations",
    Value = State.SpawnAlertMutations,
    Callback = function(v) State.SpawnAlertMutations = v end,
})
UI.SpawnAlertMissing = sec:Toggle({
    Title = "Alert on missing index",
    Value = State.SpawnAlertMissing,
    Callback = function(v) State.SpawnAlertMissing = v end,
})
UI.SpawnAlertSound = sec:Toggle({
    Title = "Play alert chime",
    Value = State.SpawnAlertSound,
    Callback = function(v) State.SpawnAlertSound = v end,
})
sec:Button({
    Title = "Test spawn alert",
    Callback = function()
        playAlertChime()
        notify("Rare spawn detected!", "Rainbow Sabertooth (Mythic) - $1.2M/s @ Stage 6", 5)
    end,
})

sec = colR:Section({ Title = "Discord Webhook Alerts", Opened = false })
UI.WebhookEnabled = sec:Toggle({
    Title = "Catch alerts",
    Desc = "Posts rare/mutated HerdKill catches to Discord webhook",
    Value = State.WebhookEnabled,
    Callback = function(v) State.WebhookEnabled = v end,
})
UI.WebhookUrl = sec:Input({
    Title = "Webhook URL",
    Placeholder = "https://discord.com/api/webhooks/...",
    Value = State.WebhookUrl,
    Callback = function(txt) State.WebhookUrl = tostring(txt) end,
})
UI.WebhookTier = sec:Dropdown({
    Title = "Minimum tier",
    Values = TIER_ORDER,
    Value = State.WebhookMinTier,
    Callback = function(v) State.WebhookMinTier = v end,
})
UI.WebhookRareOnly = sec:Toggle({
    Title = "Always alert on mutations",
    Value = State.WebhookRareOnly,
    Callback = function(v) State.WebhookRareOnly = v end,
})
sec:Button({
    Title = "Send test webhook",
    Callback = function()
        if not (httpRequest and string.find(State.WebhookUrl, "^https://")) then
            notify("Webhook invalid", "Enter a valid https:// Discord webhook URL", 3)
            return
        end
        task.spawn(function()
            local ok = pcall(httpRequest, {
                Url = State.WebhookUrl,
                Method = "POST",
                Headers = { ["Content-Type"] = "application/json" },
                Body = HttpService:JSONEncode({
                    content = `VXNQR HUB ({ExperienceName}) webhook connected for {LocalPlayer.Name}`,
                }),
            })
            notify("Webhook test", if ok then "Test payload sent" else "Request failed", 3)
        end)
    end,
})
end

-- ---------------- TAB 6: SETTINGS ----------------
local function hopToPublicServer(lowestFirst)
    local cursor = ""
    local bestSrv = nil
    local openList = {}
    for _ = 1, 3 do
        local url = `https://games.roblox.com/v1/games/{game.PlaceId}/servers/Public?sortOrder=Asc&limit=100`
        if cursor ~= "" then
            url = url .. "&cursor=" .. HttpService:UrlEncode(cursor)
        end
        local raw = httpGetText(url)
        if not raw then break end
        local ok, parsed = pcall(HttpService.JSONDecode, HttpService, raw)
        if not (ok and type(parsed) == "table" and type(parsed.data) == "table") then break end
        for _, srv in ipairs(parsed.data) do
            if type(srv) == "table" and type(srv.id) == "string" and srv.id ~= game.JobId then
                local playing = srv.playing or 0
                local maxP = srv.maxPlayers or 99
                if playing > 0 and playing < maxP then
                    table.insert(openList, srv)
                    if not bestSrv or playing < (bestSrv.playing or 999) then
                        bestSrv = srv
                    end
                    if lowestFirst and playing <= 2 then
                        break
                    end
                end
            end
        end
        if (lowestFirst and bestSrv and (bestSrv.playing or 99) <= 2) or type(parsed.nextPageCursor) ~= "string" or parsed.nextPageCursor == "" then
            break
        end
        cursor = parsed.nextPageCursor
    end
    local picked = if lowestFirst then bestSrv elseif #openList > 0 then openList[math.random(1, #openList)] else nil
    if picked then
        notify("Server hop", `Joining server ({picked.playing or "?"}/{picked.maxPlayers or "?"} players)`, 3)
        TeleportService:TeleportToPlaceInstance(game.PlaceId, picked.id, LocalPlayer)
        return true
    end
    notify("Server hop", "No open alternative server found right now", 3)
    return false
end

do
local tab = Window:Tab({ Title = "Settings", Icon = "settings", Category = "System" })
local colL, colR = tab:Columns(2)
local sec = colL:Section({ Title = "Player, Movement & FPS", Opened = true })
UI.WalkSpeedEnabled = sec:Toggle({
    Title = "Custom walk speed",
    Value = State.WalkSpeedEnabled,
    Callback = function(v)
        State.WalkSpeedEnabled = v
        local _, hum = getRoot()
        if hum then
            hum.WalkSpeed = if v then State.WalkSpeed else DefaultWalkSpeed
        end
    end,
})
UI.WalkSpeed = sec:Slider({
    Title = "Walk speed",
    Step = 1,
    Value = { Min = 16, Max = 140, Default = State.WalkSpeed },
    Callback = function(v)
        State.WalkSpeed = v
        if State.WalkSpeedEnabled then
            local _, hum = getRoot()
            if hum then hum.WalkSpeed = v end
        end
    end,
})
UI.JumpPowerEnabled = sec:Toggle({
    Title = "Custom jump power",
    Value = State.JumpPowerEnabled,
    Callback = function(v)
        State.JumpPowerEnabled = v
        local _, hum = getRoot()
        if hum then
            hum.JumpPower = if v then State.JumpPower else DefaultJumpPower
        end
    end,
})
UI.JumpPower = sec:Slider({
    Title = "Jump power",
    Step = 1,
    Value = { Min = 50, Max = 200, Default = State.JumpPower },
    Callback = function(v)
        State.JumpPower = v
        if State.JumpPowerEnabled then
            local _, hum = getRoot()
            if hum then hum.JumpPower = v end
        end
    end,
})
UI.InfiniteJump = sec:Toggle({
    Title = "Infinite jump",
    Value = State.InfiniteJump,
    Callback = function(v) State.InfiniteJump = v end,
})
UI.TravelMode = sec:Segmented({
    Title = "Travel mode",
    Values = { "Instant snap", "Smooth tween" },
    Value = State.TravelMode,
    Callback = function(v) State.TravelMode = v end,
})
UI.TweenSpeed = sec:Slider({
    Title = "Tween speed (studs/s)",
    Step = 5,
    Value = { Min = 35, Max = 260, Default = State.TweenSpeed },
    Callback = function(v) State.TweenSpeed = v end,
})
UI.Noclip = sec:Toggle({
    Title = "Noclip",
    Desc = "Passes cleanly through walls and fences while enabled",
    Value = State.Noclip,
    Callback = function(v)
        State.Noclip = v
        if not v then restoreNoclip() end
    end,
})
UI.FlyEnabled = sec:Toggle({
    Title = "Fly (WASD + Space/Ctrl)",
    Value = State.FlyEnabled,
    Callback = function(v)
        State.FlyEnabled = v
        if not v then restoreFly() end
    end,
})
UI.FlySpeed = sec:Slider({
    Title = "Fly speed",
    Step = 5,
    Value = { Min = 20, Max = 220, Default = State.FlySpeed },
    Callback = function(v) State.FlySpeed = v end,
})
UI.Fullbright = sec:Toggle({
    Title = "Fullbright",
    Desc = "Brightens caves and shadows without breaking scene restore",
    Value = State.Fullbright,
    Callback = function(v)
        State.Fullbright = v
        setFullbrightEnabled(v)
    end,
})
UI.PotatoMode = sec:Toggle({
    Title = "Potato FPS mode",
    Desc = "Disables particles, shadows, and post-FX for smooth AFK",
    Value = State.PotatoMode,
    Callback = function(v)
        State.PotatoMode = v
        setPotatoModeEnabled(v)
    end,
})
UI.AntiAfk = sec:Toggle({
    Title = "Anti AFK",
    Desc = "Prevents 20-minute idle disconnect",
    Value = State.AntiAfk,
    Callback = function(v) State.AntiAfk = v end,
})
UI.HidePets = sec:Toggle({
    Title = "Hide other players' pets (FPS boost)",
    Value = State.HideOtherPets,
    Callback = function(v)
        State.HideOtherPets = v
        local r = remote("SetPetVisibility")
        if r then
            r:FireServer("Others", not v)
        end
    end,
})

sec = colR:Section({ Title = "Glass UI, Protection & Server", Opened = true })
UI.Theme = sec:Dropdown({
    Title = "Theme",
    Values = { "Obsidian", "Crimson", "Gold", "Emerald", "Violet" },
    Value = State.UiTheme,
    Callback = function(v)
        State.UiTheme = v
        Window:SetTheme(v)
        applyGlassVisibility()
    end,
})
UI.UiTransparent = sec:Toggle({
    Title = "Frosted glass transparency",
    Value = State.UiTransparent,
    Callback = function(v)
        State.UiTransparent = v
        applyGlassVisibility()
    end,
})
UI.UiOpacity = sec:Slider({
    Title = "Glass visibility (%)",
    Step = 2,
    Value = { Min = 40, Max = 100, Default = State.UiOpacity },
    Callback = function(v)
        State.UiOpacity = v
        applyGlassVisibility()
    end,
})
UI.ToggleKey = sec:Keybind({
    Title = "Window toggle key",
    Value = State.ToggleKey,
    Callback = function(keyName)
        State.ToggleKey = tostring(keyName)
        local kc = Enum.KeyCode[State.ToggleKey]
        if kc then
            Window:SetToggleKey(kc)
        end
    end,
})
UI.AntiStaff = sec:Toggle({
    Title = "Anti-staff / admin detector",
    Desc = "Alerts and guards automation when creator/admin joins",
    Value = State.AntiStaffEnabled,
    Callback = function(v) State.AntiStaffEnabled = v end,
})
UI.AntiStaffAction = sec:Dropdown({
    Title = "Anti-staff action",
    Values = { "Warn + Pause Auto", "Auto Server Hop", "Notify Only" },
    Value = State.AntiStaffAction,
    Callback = function(v) State.AntiStaffAction = v end,
})
local enteredJobId = ""
sec:Input({
    Title = "Target server JobId",
    Placeholder = "Paste JobId to join...",
    Value = "",
    Callback = function(txt) enteredJobId = string.match(tostring(txt), "^%s*(.-)%s*$") or "" end,
})
sec:Button({
    Title = "Copy current JobId",
    Callback = function()
        if type(setclipboard) == "function" then
            setclipboard(game.JobId)
            notify("JobId copied", string.sub(game.JobId, 1, 18) .. "...", 2.5)
        else
            notify("Current JobId", game.JobId, 5)
        end
    end,
})
sec:Button({
    Title = "Join entered JobId",
    Callback = function()
        if enteredJobId == "" then
            notify("Invalid JobId", "Paste a valid server JobId first", 2.5)
            return
        end
        TeleportService:TeleportToPlaceInstance(game.PlaceId, enteredJobId, LocalPlayer)
    end,
})
sec:Button({
    Title = "Rejoin current server",
    Callback = function()
        TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
    end,
})
sec:Button({
    Title = "Server hop (lowest players)",
    Primary = true,
    Callback = function()
        task.spawn(hopToPublicServer, true)
    end,
})
sec:Button({
    Title = "Server hop (random open)",
    Callback = function()
        task.spawn(hopToPublicServer, false)
    end,
})

UI.SecConfig = colR:Section({ Title = "Config & Lifecycle", Opened = true })
end

local function serializeConfig()
    return HttpService:JSONEncode({
        AutoSnipe = State.AutoSnipe,
        SnipePriority = State.SnipePriority,
        ShotDelay = State.ShotDelay,
        RespectKillLock = State.RespectKillLock,
        AutoStandScopeLine = State.AutoStandScopeLine,
        SuppressScopeCamera = State.SuppressScopeCamera,
        AutoShootTargets = State.AutoShootTargets,
        SyncHerdWatch = State.SyncHerdWatch,
        MissingIndexOnly = State.MissingIndexOnly,
        StageFilterMode = State.StageFilterMode,
        TargetStage = State.TargetStage,
        MinTargetDistText = State.MinTargetDistText,
        MaxTargetDistText = State.MaxTargetDistText,
        TargetTiers = State.TargetTiers,
        TargetMutations = State.TargetMutations,
        RequireMutation = State.RequireMutation,
        TargetAnimals = State.TargetAnimals,
        MinBaseCashText = State.MinBaseCashText,
        LuckySnipeMode = State.LuckySnipeMode,
        ClearFogWalls = State.ClearFogWalls,
        HideReachWall = State.HideReachWall,
        CustomFovEnabled = State.CustomFovEnabled,
        CustomFov = State.CustomFov,
        SmartAutoCycle = State.SmartAutoCycle,
        SmartCycleInterval = State.SmartCycleInterval,
        SmartEggThreshold = State.SmartEggThreshold,
        SmartAfkFallback = State.SmartAfkFallback,
        AutoEquipBest = State.AutoEquipBest,
        AutoPlaceEggs = State.AutoPlaceEggs,
        AutoUpgradePen = State.AutoUpgradePen,
        AutoSellTrash = State.AutoSellTrash,
        AutoSellAll = State.AutoSellAll,
        AutoSellBelowCash = State.AutoSellBelowCash,
        MaxSellCashText = State.MaxSellCashText,
        AutoClaimOffline = State.AutoClaimOffline,
        AutoAfkTrain = State.AutoAfkTrain,
        AutoAfkBoost = State.AutoAfkBoost,
        AutoAfkUpgrade = State.AutoAfkUpgrade,
        AutoBuyGun = State.AutoBuyGun,
        AutoEquipGun = State.AutoEquipGun,
        AutoClaimTrails = State.AutoClaimTrails,
        AutoPassQuests = State.AutoPassQuests,
        AutoPassTiers = State.AutoPassTiers,
        AutoGoblinAltar = State.AutoGoblinAltar,
        AutoShootRift = State.AutoShootRift,
        ClearMineDarkness = State.ClearMineDarkness,
        AutoGoblinKing = State.AutoGoblinKing,
        AutoShootChest = State.AutoShootChest,
        AnimalEsp = State.AnimalEsp,
        EspMode = State.EspMode,
        EspLabels = State.EspLabels,
        PlayerEsp = State.PlayerEsp,
        TargetEsp = State.TargetEsp,
        SpawnAlertEnabled = State.SpawnAlertEnabled,
        SpawnAlertMinTier = State.SpawnAlertMinTier,
        SpawnAlertMutations = State.SpawnAlertMutations,
        SpawnAlertMissing = State.SpawnAlertMissing,
        SpawnAlertSound = State.SpawnAlertSound,
        WebhookEnabled = State.WebhookEnabled,
        WebhookUrl = State.WebhookUrl,
        WebhookMinTier = State.WebhookMinTier,
        WebhookRareOnly = State.WebhookRareOnly,
        WalkSpeedEnabled = State.WalkSpeedEnabled,
        WalkSpeed = State.WalkSpeed,
        JumpPowerEnabled = State.JumpPowerEnabled,
        JumpPower = State.JumpPower,
        InfiniteJump = State.InfiniteJump,
        TravelMode = State.TravelMode,
        TweenSpeed = State.TweenSpeed,
        Noclip = State.Noclip,
        FlyEnabled = State.FlyEnabled,
        FlySpeed = State.FlySpeed,
        Fullbright = State.Fullbright,
        PotatoMode = State.PotatoMode,
        AntiAfk = State.AntiAfk,
        HideOtherPets = State.HideOtherPets,
        AntiStaffEnabled = State.AntiStaffEnabled,
        AntiStaffAction = State.AntiStaffAction,
        UiTheme = State.UiTheme,
        UiTransparent = State.UiTransparent,
        UiOpacity = State.UiOpacity,
        ToggleKey = State.ToggleKey,
    })
end

local function saveConfig()
    if not canFs then
        notify("Config unavailable", "Executor does not expose writefile", 3)
        return
    end
    if type(makefolder) == "function" and type(isfolder) == "function" and not isfolder(CONFIG_DIR) then
        pcall(makefolder, CONFIG_DIR)
    end
    local ok, err = pcall(writefile, CONFIG_PATH, serializeConfig())
    if ok then
        notify("Config saved", CONFIG_PATH, 2.5)
    else
        notify("Save failed", tostring(err), 3)
    end
end

local function applyLoadedConfig(data)
    if type(data) ~= "table" or isApplyingConfig then
        return
    end
    isApplyingConfig = true
    if data.AutoSnipe ~= nil then UI.AutoSnipe:Set(data.AutoSnipe) end
    if data.SnipePriority then UI.SnipePriority:Select(data.SnipePriority) end
    if data.ShotDelay then UI.ShotDelay:Set(math.clamp(tonumber(data.ShotDelay) or 0.40, 0.38, 2.0)) end
    if data.RespectKillLock ~= nil then UI.RespectKillLock:Set(data.RespectKillLock) end
    if data.AutoStandScopeLine ~= nil then UI.StandScope:Set(data.AutoStandScopeLine) end
    if data.SuppressScopeCamera ~= nil then UI.SuppressCam:Set(data.SuppressScopeCamera) end
    if data.AutoShootTargets ~= nil then UI.AutoTargets:Set(data.AutoShootTargets) end
    if data.SyncHerdWatch ~= nil then UI.SyncWatch:Set(data.SyncHerdWatch) end
    if data.MissingIndexOnly ~= nil then UI.MissingOnly:Set(data.MissingIndexOnly) end
    if data.StageFilterMode then UI.StageFilter:Select(data.StageFilterMode) end
    if data.TargetStage then UI.TargetStage:Set(data.TargetStage) end
    if data.MinTargetDistText then UI.MinDist:Set(data.MinTargetDistText) end
    if data.MaxTargetDistText then UI.MaxDist:Set(data.MaxTargetDistText) end
    if data.TargetTiers then UI.TargetTiers:Select(toStringArray(data.TargetTiers)) end
    if data.TargetMutations then UI.TargetMuts:Select(toStringArray(data.TargetMutations)) end
    if data.RequireMutation ~= nil then UI.RequireMut:Set(data.RequireMutation) end
    if data.TargetAnimals then
        local labels = {}
        for _, name in ipairs(toStringArray(data.TargetAnimals)) do
            table.insert(labels, AnimalLabelByName[name] or name)
        end
        UI.TargetAnimals:Select(labels)
    end
    if data.MinBaseCashText then UI.MinCash:Set(data.MinBaseCashText) end
    if data.LuckySnipeMode then UI.LuckyMode:Select(data.LuckySnipeMode) end
    if data.ClearFogWalls ~= nil then UI.ClearFog:Set(data.ClearFogWalls) end
    if data.HideReachWall ~= nil then UI.HideReachWall:Set(data.HideReachWall) end
    if data.CustomFovEnabled ~= nil then UI.CustomFov:Set(data.CustomFovEnabled) end
    if data.CustomFov then UI.FovSlider:Set(data.CustomFov) end
    if data.SmartAutoCycle ~= nil then UI.SmartCycle:Set(data.SmartAutoCycle) end
    if data.SmartCycleInterval then UI.CycleInterval:Set(data.SmartCycleInterval) end
    if data.SmartEggThreshold then UI.EggThreshold:Set(data.SmartEggThreshold) end
    if data.SmartAfkFallback ~= nil then UI.SmartAfkFallback:Set(data.SmartAfkFallback) end
    if data.AutoEquipBest ~= nil then UI.AutoEquipBest:Set(data.AutoEquipBest) end
    if data.AutoPlaceEggs ~= nil then UI.AutoPlaceEggs:Set(data.AutoPlaceEggs) end
    if data.AutoUpgradePen ~= nil then UI.AutoUpgradePen:Set(data.AutoUpgradePen) end
    if data.AutoSellTrash ~= nil then UI.AutoSellTrash:Set(data.AutoSellTrash) end
    if data.AutoSellAll ~= nil then UI.AutoSellAll:Set(data.AutoSellAll) end
    if data.AutoSellBelowCash ~= nil then UI.AutoSellBelow:Set(data.AutoSellBelowCash) end
    if data.MaxSellCashText then UI.MaxSellCash:Set(data.MaxSellCashText) end
    if data.AutoClaimOffline ~= nil then UI.AutoOffline:Set(data.AutoClaimOffline) end
    if data.AutoAfkTrain ~= nil then UI.AutoAfkTrain:Set(data.AutoAfkTrain) end
    if data.AutoAfkBoost ~= nil then UI.AutoAfkBoost:Set(data.AutoAfkBoost) end
    if data.AutoAfkUpgrade ~= nil then UI.AutoAfkUpgrade:Set(data.AutoAfkUpgrade) end
    if data.AutoBuyGun ~= nil then UI.AutoBuyGun:Set(data.AutoBuyGun) end
    if data.AutoEquipGun ~= nil then UI.AutoEquipGun:Set(data.AutoEquipGun) end
    if data.AutoClaimTrails ~= nil then UI.AutoTrails:Set(data.AutoClaimTrails) end
    if data.AutoPassQuests ~= nil then UI.AutoPassQuests:Set(data.AutoPassQuests) end
    if data.AutoPassTiers ~= nil then UI.AutoPassTiers:Set(data.AutoPassTiers) end
    if data.AutoGoblinAltar ~= nil then UI.AutoAltar:Set(data.AutoGoblinAltar) end
    if data.AutoShootRift ~= nil then UI.AutoShootRift:Set(data.AutoShootRift) end
    if data.ClearMineDarkness ~= nil then UI.ClearMineDark:Set(data.ClearMineDarkness) end
    if data.AutoGoblinKing ~= nil then UI.AutoGoblinKing:Set(data.AutoGoblinKing) end
    if data.AutoShootChest ~= nil then UI.AutoShootChest:Set(data.AutoShootChest) end
    if data.AnimalEsp ~= nil then UI.AnimalEsp:Set(data.AnimalEsp) end
    if data.EspMode then UI.EspMode:Select(data.EspMode) end
    if data.EspLabels ~= nil then UI.EspLabels:Set(data.EspLabels) end
    if data.PlayerEsp ~= nil then UI.PlayerEsp:Set(data.PlayerEsp) end
    if data.TargetEsp ~= nil then UI.TargetEsp:Set(data.TargetEsp) end
    if data.SpawnAlertEnabled ~= nil then UI.SpawnAlertEnabled:Set(data.SpawnAlertEnabled) end
    if data.SpawnAlertMinTier then UI.SpawnAlertTier:Select(data.SpawnAlertMinTier) end
    if data.SpawnAlertMutations ~= nil then UI.SpawnAlertMut:Set(data.SpawnAlertMutations) end
    if data.SpawnAlertMissing ~= nil then UI.SpawnAlertMissing:Set(data.SpawnAlertMissing) end
    if data.SpawnAlertSound ~= nil then UI.SpawnAlertSound:Set(data.SpawnAlertSound) end
    if data.WebhookEnabled ~= nil then UI.WebhookEnabled:Set(data.WebhookEnabled) end
    if data.WebhookUrl then UI.WebhookUrl:Set(data.WebhookUrl) end
    if data.WebhookMinTier then UI.WebhookTier:Select(data.WebhookMinTier) end
    if data.WebhookRareOnly ~= nil then UI.WebhookRareOnly:Set(data.WebhookRareOnly) end
    if data.WalkSpeedEnabled ~= nil then UI.WalkSpeedEnabled:Set(data.WalkSpeedEnabled) end
    if data.WalkSpeed then UI.WalkSpeed:Set(data.WalkSpeed) end
    if data.JumpPowerEnabled ~= nil then UI.JumpPowerEnabled:Set(data.JumpPowerEnabled) end
    if data.JumpPower then UI.JumpPower:Set(data.JumpPower) end
    if data.InfiniteJump ~= nil then UI.InfiniteJump:Set(data.InfiniteJump) end
    if data.TravelMode then UI.TravelMode:Select(data.TravelMode) end
    if data.TweenSpeed then UI.TweenSpeed:Set(data.TweenSpeed) end
    if data.Noclip ~= nil then UI.Noclip:Set(data.Noclip) end
    if data.FlyEnabled ~= nil then UI.FlyEnabled:Set(data.FlyEnabled) end
    if data.FlySpeed then UI.FlySpeed:Set(data.FlySpeed) end
    if data.Fullbright ~= nil then UI.Fullbright:Set(data.Fullbright) end
    if data.PotatoMode ~= nil then UI.PotatoMode:Set(data.PotatoMode) end
    if data.AntiAfk ~= nil then UI.AntiAfk:Set(data.AntiAfk) end
    if data.HideOtherPets ~= nil then UI.HidePets:Set(data.HideOtherPets) end
    if data.AntiStaffEnabled ~= nil then UI.AntiStaff:Set(data.AntiStaffEnabled) end
    if data.AntiStaffAction then UI.AntiStaffAction:Select(data.AntiStaffAction) end
    if data.UiTheme then
        local aliasMap = {
            Aurora = "Obsidian",
            GlassCyan = "Obsidian",
            Sky = "Obsidian",
            CyberCobalt = "Obsidian",
            Midnight = "Obsidian",
            Dark = "Obsidian",
            CrimsonNoir = "Crimson",
            Carbon = "Crimson",
            Rose = "Crimson",
            SakuraPlum = "Violet",
            AmethystDusk = "Violet",
            JadeForest = "Emerald",
        }
        UI.Theme:Select(aliasMap[data.UiTheme] or data.UiTheme)
    end
    if data.UiOpacity then UI.UiOpacity:Set(math.clamp(tonumber(data.UiOpacity) or 96, 40, 100)) end
    if data.UiTransparent ~= nil then UI.UiTransparent:Set(data.UiTransparent) end
    if data.ToggleKey then UI.ToggleKey:Set(data.ToggleKey) end
    applyGlassVisibility()
    for _, dd in pairs(Window.OpenDropdowns or {}) do
        if dd and dd.Close then
            pcall(dd.Close, dd)
        end
    end
    isApplyingConfig = false
end

local function loadConfig(quiet)
    if not (canFs and isfile(CONFIG_PATH)) then
        if not quiet then
            notify("No saved config", "Save your settings first", 2.5)
        end
        return
    end
    local ok, raw = pcall(readfile, CONFIG_PATH)
    if not ok then return end
    local ok2, data = pcall(HttpService.JSONDecode, HttpService, raw)
    if ok2 and type(data) == "table" then
        applyLoadedConfig(data)
        if not quiet then
            notify("Config loaded", "Restored saved settings", 2.5)
        end
    end
end

local function cleanup()
    if Env.Unloaded then
        return
    end
    Env.Unloaded = true
    for _, fn in ipairs(Env.Restore) do
        pcall(fn)
    end
    for _, conn in ipairs(Env.Connections) do
        pcall(function() conn:Disconnect() end)
    end
    table.clear(Env.Connections)
    pcall(function() Window:Destroy() end)
    _G.__SnipeAnimalsHubCleanup = nil
    _G.__VxnqrCleanup = nil
end
_G.__SnipeAnimalsHubCleanup = cleanup
_G.__VxnqrCleanup = cleanup

local function disableAllAutomation()
    UI.AutoSnipe:Set(false)
    UI.SmartCycle:Set(false)
    UI.AutoTargets:Set(false)
    UI.AutoEquipBest:Set(false)
    UI.AutoPlaceEggs:Set(false)
    UI.AutoUpgradePen:Set(false)
    UI.AutoSellAll:Set(false)
    UI.AutoSellBelow:Set(false)
    UI.AutoAfkTrain:Set(false)
    UI.AutoAfkBoost:Set(false)
    UI.AutoAfkUpgrade:Set(false)
    UI.AutoBuyGun:Set(false)
    UI.AutoEquipGun:Set(false)
    UI.AutoPassQuests:Set(false)
    UI.AutoPassTiers:Set(false)
    UI.AutoAltar:Set(false)
    UI.AutoShootRift:Set(false)
    UI.AutoGoblinKing:Set(false)
    UI.AutoShootChest:Set(false)
    UI.AnimalEsp:Set(false)
    UI.PlayerEsp:Set(false)
    UI.TargetEsp:Set(false)
    UI.Noclip:Set(false)
    UI.FlyEnabled:Set(false)
end

UI.SecConfig:Button({ Title = "Save config", Callback = saveConfig })
UI.SecConfig:Button({ Title = "Load config", Callback = function() loadConfig(false) end })
UI.SecConfig:Button({
    Title = "Reset automation toggles",
    Callback = function()
        confirmDialog("Reset toggles", "Turn off all active automation, movement, and ESP toggles?", "Reset", function()
            disableAllAutomation()
            notify("Reset complete", "Disabled active toggles", 2.5)
        end)
    end,
})
UI.SecConfig:Button({
    Title = "Unload hub",
    Callback = function()
        confirmDialog("Unload hub", "Stop all automation loops and remove the UI?", "Unload", cleanup)
    end,
})

-- ============================================================================
-- BACKGROUND AUTOMATION & EVENT LISTENERS
-- ============================================================================
local herdKill = remote("HerdKill")
if herdKill then
    track(herdKill.OnClientEvent:Connect(function(_, userId, animal, sizeScale, mutation, _, _, _, _, _, odds)
        if Env.Unloaded or userId ~= LocalPlayer.UserId or type(animal) ~= "string" then
            return
        end
        Session.Catches += 1
        if State.RespectKillLock then
            Session.ShotBlockedUntil = os.clock() + (Mod.Herd and Mod.Herd.KillLock or 4) + 0.15
        end
        local cInfo = AnimalByName[animal]
        local disp = (cInfo and cInfo.DisplayName) or animal
        local cash = getAnimalCash(animal, if type(mutation) == "string" then mutation else nil)
        if cash >= Session.BestCash then
            Session.BestCash = cash
            Session.BestAnimal = (if type(mutation) == "string" and mutation ~= "" then mutation .. " " else "") .. disp
        end

        if State.WebhookEnabled and httpRequest and string.find(State.WebhookUrl, "^https://") then
            local tier = getTier(animal)
            local tierOk = (TIER_RANK[tier] or 1) >= (TIER_RANK[State.WebhookMinTier] or 6)
            local mutOk = State.WebhookRareOnly and type(mutation) == "string" and mutation ~= ""
            if tierOk or mutOk then
                task.spawn(function()
                    local payload = {
                        embeds = { {
                            title = "Animal caught",
                            color = 3718904,
                            fields = {
                                { name = "Animal", value = disp, inline = true },
                                { name = "Tier", value = tier, inline = true },
                                { name = "Mutation", value = if type(mutation) == "string" and mutation ~= "" then mutation else "None", inline = true },
                                { name = "Size", value = tostring(sizeScale or 1) .. "x", inline = true },
                                { name = "Odds", value = if type(odds) == "number" then "1 in " .. formatNum(odds) else "N/A", inline = true },
                            },
                        } },
                    }
                    pcall(httpRequest, {
                        Url = State.WebhookUrl,
                        Method = "POST",
                        Headers = { ["Content-Type"] = "application/json" },
                        Body = HttpService:JSONEncode(payload),
                    })
                end)
            end
        end
    end))
end

local herdRefused = remote("HerdRefused")
if herdRefused then
    track(herdRefused.OnClientEvent:Connect(function(herdId, reason)
        if Env.Unloaded or not State.AutoSnipe then
            return
        end
        local now = os.clock()
        if reason == "Line" and State.AutoStandScopeLine then
            task.spawn(ensureOnScopeLine)
        elseif reason == "Wait" then
            Session.ShotBlockedUntil = math.max(Session.ShotBlockedUntil, now + 0.55)
        elseif reason == "Tutorial" then
            Session.ShotBlockedUntil = math.max(Session.ShotBlockedUntil, now + 3)
            if now - Session.LastTutorialWarn >= 12 then
                Session.LastTutorialWarn = now
                notify("Tutorial active", "Complete the intro tutorial step before using Auto snipe", 4)
            end
        elseif type(herdId) == "number" and (reason == "Gone" or reason == "Yours" or reason == "Event") then
            Session.IgnoreHerdIds[herdId] = now + 3
        end
    end))
end

local function triggerAntiStaffGuard(plr, reasonText)
    if Env.Unloaded or not State.AntiStaffEnabled then
        return
    end
    if Session.AlertedStaffIds[plr.UserId] then
        return
    end
    Session.AlertedStaffIds[plr.UserId] = true
    playAlertChime()
    notify("Staff detected!", `{plr.DisplayName} (@{plr.Name}) - {reasonText}`, 6)
    if State.AntiStaffAction == "Warn + Pause Auto" then
        disableAllAutomation()
    elseif State.AntiStaffAction == "Auto Server Hop" then
        disableAllAutomation()
        task.spawn(hopToPublicServer, true)
    end
end

local function checkStaffPlayer(plr)
    if not State.AntiStaffEnabled or plr == LocalPlayer or Session.AlertedStaffIds[plr.UserId] then
        return
    end
    if game.CreatorType == Enum.CreatorType.User and plr.UserId == game.CreatorId then
        triggerAntiStaffGuard(plr, "Game Creator")
        return
    end
    for _, attrName in ipairs({ "Role", "Admin", "AdminRole", "Staff" }) do
        local val = plr:GetAttribute(attrName)
        if val == true or (type(val) == "string" and val ~= "" and string.lower(val) ~= "player" and string.lower(val) ~= "none") then
            triggerAntiStaffGuard(plr, `{attrName}: {tostring(val)}`)
            return
        end
    end
    if game.CreatorType == Enum.CreatorType.Group and game.CreatorId > 0 then
        local cachedRank = Session.StaffRankCache[plr.UserId]
        if cachedRank == nil then
            local ok, r = pcall(plr.GetRankInGroup, plr, game.CreatorId)
            cachedRank = if ok and type(r) == "number" then r else 0
            Session.StaffRankCache[plr.UserId] = cachedRank
        end
        if cachedRank >= 100 then
            triggerAntiStaffGuard(plr, `Group Rank {cachedRank}`)
        end
    end
end

track(Players.PlayerAdded:Connect(function(plr)
    if Env.Unloaded or not State.AntiStaffEnabled then
        return
    end
    task.defer(checkStaffPlayer, plr)
end))

local function evaluateAndAlertSpawn(animalName, mutation, stage, z, id)
    if Env.Unloaded or not State.SpawnAlertEnabled or type(animalName) ~= "string" then
        return
    end
    local key = if id ~= nil then tostring(id) else (animalName .. "_" .. tostring(stage or 1) .. "_" .. tostring(math.floor(z or 0)))
    if Session.AlertedSpawnKeys[key] then
        return
    end
    local tier = getTier(animalName)
    local mutStr = if type(mutation) == "string" and mutation ~= "" then mutation else nil
    local unlocked = getUnlockedSet()
    local isMissing = not unlocked[animalName]
    local tierMatch = (TIER_RANK[tier] or 1) >= (TIER_RANK[State.SpawnAlertMinTier] or 8)
    local mutMatch = State.SpawnAlertMutations and mutStr ~= nil
    local missMatch = State.SpawnAlertMissing and isMissing
    if not (tierMatch or mutMatch or missMatch) then
        return
    end
    if Session.AlertedSpawnCount >= 400 then
        table.clear(Session.AlertedSpawnKeys)
        Session.AlertedSpawnCount = 0
    end
    Session.AlertedSpawnKeys[key] = true
    Session.AlertedSpawnCount += 1

    local cInfo = AnimalByName[animalName]
    local disp = (cInfo and cInfo.DisplayName) or animalName
    local cash = getAnimalCash(animalName, mutStr)
    local prefix = if mutStr then mutStr .. " " else ""
    local tag = if isMissing then "[NEW] " else ""
    if State.SpawnAlertSound then
        playAlertChime()
    end
    notify("Rare spawn detected!", `{tag}{prefix}{disp} ({tier}) - ${formatNum(cash)}/s • Stage {stage or 1}`, 5.5)
end

local herdSpawn = remote("HerdSpawn")
if herdSpawn then
    track(herdSpawn.OnClientEvent:Connect(function(entry)
        if not Env.Unloaded and State.SpawnAlertEnabled and type(entry) == "table" and type(entry.Name) == "string" then
            evaluateAndAlertSpawn(entry.Name, entry.Mutation, entry.Stage, entry.Z, entry.Id)
        end
    end))
end

track(RunService.Stepped:Connect(function()
    if Env.Unloaded or not State.Noclip then
        return
    end
    local char = LocalPlayer.Character
    if not char then
        return
    end
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") and p.CanCollide then
            if NoclipSavedCollide[p] == nil then
                NoclipSavedCollide[p] = true
            end
            p.CanCollide = false
        end
    end
end))

track(RunService.RenderStepped:Connect(function(dt)
    if Env.Unloaded or not State.FlyEnabled then
        return
    end
    local root, hum = getRoot()
    local cam = workspace.CurrentCamera
    if not (root and hum and cam) then
        return
    end
    hum.PlatformStand = true
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero
    if UserInputService:GetFocusedTextBox() then
        return
    end
    local dir = Vector3.zero
    local look = cam.CFrame.LookVector
    local right = cam.CFrame.RightVector
    if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += look end
    if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= look end
    if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += right end
    if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= right end
    if UserInputService:IsKeyDown(Enum.KeyCode.Space) or UserInputService:IsKeyDown(Enum.KeyCode.E) then
        dir += Vector3.new(0, 1, 0)
    end
    if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.Q) then
        dir -= Vector3.new(0, 1, 0)
    end
    if dir.Magnitude > 0.01 then
        local step = dir.Unit * (State.FlySpeed or 70) * math.min(dt, 0.1)
        root.CFrame = root.CFrame + step
    end
end))

local gunShopResult = remote("GunShopResult")
if gunShopResult then
    track(gunShopResult.OnClientEvent:Connect(function(data)
        if not Env.Unloaded and type(data) == "table" and not data.Ok then
            Session.NextGunBuyAttempt = math.max(Session.NextGunBuyAttempt, os.clock() + 6)
        end
    end))
end

local offlineRemote = remote("OfflineEarnings")
if offlineRemote then
    track(offlineRemote.OnClientEvent:Connect(function(amt)
        if not Env.Unloaded and State.AutoClaimOffline and type(amt) == "number" and amt > 0 then
            task.delay(0.3, function()
                if not Env.Unloaded then
                    offlineRemote:FireServer("claim")
                end
            end)
        end
    end))
end

track(LocalPlayer.Idled:Connect(function()
    if not Env.Unloaded and State.AntiAfk then
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
    end
end))

track(UserInputService.JumpRequest:Connect(function()
    if not Env.Unloaded and State.InfiniteJump then
        local _, hum = getRoot()
        if hum then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end))

track(LocalPlayer.CharacterAdded:Connect(function(char)
    local hum = char:WaitForChild("Humanoid", 10)
    if not hum or Env.Unloaded then
        return
    end
    DefaultWalkSpeed = hum.WalkSpeed
    DefaultJumpPower = hum.JumpPower
    if State.WalkSpeedEnabled then
        hum.WalkSpeed = State.WalkSpeed
    end
    if State.JumpPowerEnabled then
        hum.JumpPower = State.JumpPower
    end
end))

-- Loop 1: Auto Snipe + Special Targets + HerdWatch + Bosses
do
local lastShotTargetAt = setmetatable({}, { __mode = "k" })

spawnLoop(function()
    return if (State.AutoSnipe or State.SmartAutoCycle) then State.ShotDelay else 0.35
end, function()
    if State.SyncHerdWatch and os.clock() - Session.LastWatchSync >= 3 then
        Session.LastWatchSync = os.clock()
        local hw = remote("HerdWatch")
        local stagesFolder = workspace:FindFirstChild("Stages")
        if hw and stagesFolder then
            local reachEdge = getReachEdge()
            local list = {}
            for _, st in ipairs(stagesFolder:GetChildren()) do
                local idx = st:GetAttribute("StageIndex") or tonumber(string.match(st.Name, "^Stage(%d+)$"))
                local startZ = st:GetAttribute("StartZ")
                local endZ = st:GetAttribute("EndZ")
                if idx and st:GetAttribute("Fogged") ~= true and type(startZ) == "number" and type(endZ) == "number" then
                    if math.min(startZ, endZ) < reachEdge and #list < 6 then
                        table.insert(list, idx)
                    end
                end
            end
            if #list > 0 then
                hw:FireServer(list)
            end
        end
    end

    local tutStep = LocalPlayer:GetAttribute("Tutorial")
    local tutReady = tutStep == nil or (type(tutStep) == "number" and tutStep >= 8)

    if tutReady and (State.AutoShootTargets or State.AutoShootChest or State.AutoShootRift) then
        local stRemote = remote("ShotTarget")
        local fxRemote = remote("ShotFx")
        local nowT = os.clock()
        if stRemote then
            if State.AutoShootTargets then
                for _, part in ipairs(CollectionService:GetTagged("ShotTarget")) do
                    if part:IsA("BasePart") and part:IsDescendantOf(workspace) and part.CanQuery then
                        if nowT - (lastShotTargetAt[part] or 0) >= 1.5 then
                            local anyReach = part:GetAttribute("ShotAnyReach") == true
                            if anyReach or canShootZ(part.Position.Z) then
                                if State.AutoStandScopeLine then
                                    ensureOnScopeLine()
                                end
                                lastShotTargetAt[part] = nowT
                                if fxRemote then fxRemote:FireServer(part.Position) end
                                stRemote:FireServer(part, part.Position)
                                task.wait(0.15)
                            end
                        end
                    end
                end
            end
            if State.AutoShootRift then
                local gm = workspace:FindFirstChild("GoldMineRift")
                local rt = gm and gm:FindFirstChild("RiftTarget")
                if rt and rt:IsA("BasePart") and rt.CanQuery and (rt:GetAttribute("Open") == true or rt:HasTag("ShotTarget")) then
                    if nowT - (lastShotTargetAt[rt] or 0) >= 1.5 then
                        lastShotTargetAt[rt] = nowT
                        if fxRemote then fxRemote:FireServer(rt.Position) end
                        stRemote:FireServer(rt, rt.Position)
                    end
                end
            end
            if State.AutoShootChest then
                local mouth = workspace:FindFirstChild("TreasureChestMouth")
                if mouth and mouth:IsA("BasePart") and mouth:GetAttribute("Open") == true then
                    if nowT - (lastShotTargetAt[mouth] or 0) >= 1.2 then
                        lastShotTargetAt[mouth] = nowT
                        if fxRemote then fxRemote:FireServer(mouth.Position) end
                        stRemote:FireServer(mouth, mouth.Position)
                    end
                end
            end
        end
    end

    if State.SmartAutoCycle then
        local nowC = os.clock()
        local targets = collectLiveAnimals(true, State)
        if #targets > 0 then
            Session.LastTargetSeenAt = nowC
            if Session.CyclePhase ~= "Maintenance" and nowC >= Session.ShotBlockedUntil then
                Session.CyclePhase = "Hunting"
                snipeItem(targets[1])
            end
        else
            local tutC = LocalPlayer:GetAttribute("Tutorial")
            local tutReadyC = tutC == nil or (type(tutC) == "number" and tutC >= 8)
            if State.SmartAfkFallback and tutReadyC and (nowC - Session.LastTargetSeenAt) >= 4 then
                Session.CyclePhase = "Training (idle)"
            elseif Session.CyclePhase ~= "Maintenance" then
                Session.CyclePhase = "Scanning"
            end
        end
    elseif State.AutoSnipe and os.clock() >= Session.ShotBlockedUntil then
        local targets = collectLiveAnimals(true, State)
        if #targets > 0 then
            snipeItem(targets[1])
        end
    end
end)
end

-- Loop 2: Farm, Eggs, Selling, AFK, Gun Shop, Trails, Events, Mine Darkness
do
local lastEquipTime = 0
local lastSellTime = 0
local lastPlaceTime = 0
local lastBoostTime = 0
local lastEventTime = 0

spawnLoop(0.45, function()
    local inv = getInventoryState()
    local act = remote("EggAction")
    local money = LocalPlayer:GetAttribute("Money") or 0
    local now = os.clock()

    if State.CustomFovEnabled then
        local cam = workspace.CurrentCamera
        if cam and math.abs(cam.FieldOfView - State.CustomFov) > 0.5 then
            cam.FieldOfView = State.CustomFov
        end
    end
    if State.ClearFogWalls then
        setFogCleared(true)
    end
    if State.HideReachWall then
        setReachWallHidden(true)
    end
    if State.ClearMineDarkness then
        local cav = workspace:FindFirstChild("GoldMineCave")
        if cav and cav:HasTag("LightingTakeover") then
            pcall(function() cav:RemoveTag("LightingTakeover") end)
        end
    end
    if State.Fullbright then
        setFullbrightEnabled(true)
    end
    if State.AntiStaffEnabled and now - (Session.LastStaffScanAt or 0) >= 5 then
        Session.LastStaffScanAt = now
        for _, plr in ipairs(Players:GetPlayers()) do
            checkStaffPlayer(plr)
        end
    end

    local function placeOneFarmEgg()
        if not (act and Mod.Farm) then
            return false
        end
        local eggs = inv.Eggs or {}
        if #eggs == 0 then
            return false
        end
        local plot = Mod.Farm.plotOf and Mod.Farm.plotOf(LocalPlayer.UserId)
        local area = plot and plot:GetAttribute("Area")
        local areaSize = plot and plot:GetAttribute("AreaSize")
        if typeof(area) == "CFrame" and typeof(areaSize) == "Vector3" then
            local egg = eggs[1]
            local eggKey = if type(egg) == "table" then (egg.Key or egg.Id or egg.Name) else egg
            if eggKey then
                act:FireServer("HoldEgg", eggKey)
                task.wait(0.12)
                local rx = (math.random() - 0.5) * math.max(areaSize.X - 6, 4)
                local rz = (math.random() - 0.5) * math.max(areaSize.Z - 6, 4)
                local worldPos = (area * CFrame.new(rx, 0, rz)).Position
                if Mod.Farm.inside(LocalPlayer.UserId, worldPos) then
                    act:FireServer("PlaceEgg", worldPos)
                    return true
                end
            end
        end
        return false
    end

    local function sellWeakPetsBelow()
        if not (act and State.AutoSellBelowCash and State.MaxSellCash > 0) then
            return
        end
        for _, pet in ipairs(inv.Pets or {}) do
            local cInfo = AnimalByName[pet.Animal]
            local isLimited = pet.Limited or (cInfo and cInfo.Limited)
            if not pet.Equipped and not pet.Favorite and not isLimited and (pet.Cash or 0) <= State.MaxSellCash then
                act:FireServer("Sell", pet.Id)
                task.wait(0.08)
            end
        end
    end

    -- Smart Auto-Cycle Maintenance (eggs, equip best, sell rules, upgrades)
    if State.SmartAutoCycle then
        local eggCount = #(inv.Eggs or {})
        local dueMaint = now >= Session.NextCycleMaintAt or eggCount >= (State.SmartEggThreshold or 1)
        if dueMaint then
            Session.NextCycleMaintAt = now + (State.SmartCycleInterval or 20)
            local prevPhase = Session.CyclePhase
            Session.CyclePhase = "Maintenance"
            if eggCount > 0 then
                placeOneFarmEgg()
            end
            if act then
                if (inv.Trash or 0) > 0 then
                    act:FireServer("SellTrash")
                end
                act:FireServer("EquipBest")
                sellWeakPetsBelow()
            end
            Session.CyclePhase = if prevPhase == "Maintenance" then "Hunting" else prevPhase
        end
    end

    -- Equip best
    if State.AutoEquipBest and act and now - lastEquipTime >= 3 then
        lastEquipTime = now
        act:FireServer("EquipBest")
    end

    -- Place eggs inside plot
    if State.AutoPlaceEggs and act and Mod.Farm and now - lastPlaceTime >= 1.5 then
        if placeOneFarmEgg() then
            lastPlaceTime = now
        end
    end

    -- Upgrade pen safely (no spam if broke)
    if State.AutoUpgradePen and Mod.Farm and Mod.Farm.Prices and now >= Session.NextFarmUpgradeAttempt then
        local lvl = LocalPlayer:GetAttribute("FarmLevel") or 1
        local plot = Mod.Farm.plotOf and Mod.Farm.plotOf(LocalPlayer.UserId)
        local maxLvl = plot and plot:GetAttribute("MaxLevel") or 6
        local nextPrice = Mod.Farm.Prices[lvl + 1]
        if lvl < maxLvl and nextPrice and money >= nextPrice then
            local fu = remote("FarmUpgrade")
            if fu then
                Session.NextFarmUpgradeAttempt = now + 3
                fu:FireServer()
            end
        end
    end

    -- Selling
    if act then
        if State.AutoSellTrash and (inv.Trash or 0) > 0 then
            act:FireServer("SellTrash")
        end
        if State.AutoSellAll and now - lastSellTime >= 4 then
            lastSellTime = now
            act:FireServer("SellAll")
        elseif State.AutoSellBelowCash and State.MaxSellCash > 0 and now - lastSellTime >= 2 then
            lastSellTime = now
            sellWeakPetsBelow()
        end
    end

    -- AFK Training & Upgrades (strictly debounced, checks Money before firing, never overlaps with active Hunting)
    local wantCycleTrain = State.SmartAutoCycle and State.SmartAfkFallback and Session.CyclePhase == "Training (idle)"
    local wantManualTrain = State.AutoAfkTrain and not State.AutoSnipe and not State.SmartAutoCycle
    if (wantManualTrain or wantCycleTrain) and LocalPlayer:GetAttribute("AfkTraining") ~= true and now >= Session.NextAfkEnterAttempt then
        Session.NextAfkEnterAttempt = now + 1.8
        local afkF = workspace:FindFirstChild("AfkStations")
        local mine = afkF and afkF:FindFirstChild(tostring(LocalPlayer.UserId))
        local prompt = mine and mine:FindFirstChild("PadPrompt", true)
        local origin = mine and mine:GetAttribute("Origin")
        if typeof(origin) == "CFrame" then
            local root = getRoot()
            if root and (root.Position - origin.Position).Magnitude > 14 then
                teleportToCFrame(origin * CFrame.new(0, 3, 2))
                task.wait(0.25)
            end
        end
        if prompt and prompt:IsA("ProximityPrompt") and type(fireproximityprompt) == "function" then
            pcall(fireproximityprompt, prompt)
        end
    end

    -- Track genuinely clicked in-game AFK Tap buttons (never sends raw AfkBoost packets)
    -- Genuine boost tap watcher: waits for Client.AfkStation's spawned x2 Tap button and fires Activated once
    if State.AutoAfkBoost and LocalPlayer:GetAttribute("AfkTraining") == true and type(getconnections) == "function" then
        local pg = LocalPlayer:FindFirstChild("PlayerGui")
        if pg then
            for _, d in ipairs(pg:GetDescendants()) do
                if d:IsA("TextLabel") and d.Name == "Times" and d.Text == "x2" then
                    local btn = d.Parent
                    local tapFrame = btn and btn.Parent
                    if btn and btn:IsA("GuiButton") and btn.Active and btn.Visible and tapFrame and tapFrame.Name == "Tap" then
                        if not lastBoostTime or type(lastBoostTime) ~= "table" then
                            lastBoostTime = setmetatable({}, { __mode = "k" })
                        end
                        if not lastBoostTime[btn] then
                            lastBoostTime[btn] = true
                            task.delay(0.32 + math.random() * 0.14, function()
                                if not Env.Unloaded and State.AutoAfkBoost and btn.Parent and btn.Active and LocalPlayer:GetAttribute("AfkTraining") == true then
                                    for _, conn in ipairs(getconnections(btn.Activated)) do
                                        pcall(conn.Fire, conn)
                                    end
                                end
                            end)
                        end
                    end
                end
            end
        end
    end

    if State.AutoAfkUpgrade and Mod.AfkStation and now >= Session.NextAfkUpgradeAttempt then
        local tut = LocalPlayer:GetAttribute("Tutorial")
        local rawAfkLvl = LocalPlayer:GetAttribute("AfkTargetLevel")
        if (tut == nil or (type(tut) == "number" and tut >= 8)) and type(rawAfkLvl) == "number" then
            local inTraining = LocalPlayer:GetAttribute("AfkTraining") == true
            local nearBoard = false
            if not inTraining then
                local afkF = workspace:FindFirstChild("AfkStations")
                local mine = afkF and afkF:FindFirstChild(tostring(LocalPlayer.UserId))
                local sign = mine and mine:FindFirstChild("Sign")
                local root = getRoot()
                if sign and root and (root.Position - sign:GetPivot().Position).Magnitude <= 18 then
                    nearBoard = true
                end
            end
            if inTraining or nearBoard then
                local curLvl = Mod.AfkStation.level(LocalPlayer)
                local nextInfo = Mod.AfkStation.after(curLvl)
                local freshMoney = LocalPlayer:GetAttribute("Money") or 0
                if nextInfo and nextInfo.Price and freshMoney >= nextInfo.Price then
                    local au = remote("AfkUpgrade")
                    if au then
                        Session.NextAfkUpgradeAttempt = now + 5
                        au:FireServer(curLvl + 1)
                    end
                end
            end
        end
    end

    -- Gun Shop Buy (walks onto GunShopPad cleanly to avoid "Walk up to the shop!") & Equip
    if State.AutoBuyGun then
        tryBuyBestAffordableGun()
    end
    if State.AutoEquipGun and Mod.GunShop then
        local bestGun = Mod.GunShop.best(LocalPlayer)
        if bestGun and LocalPlayer:GetAttribute("GunId") ~= bestGun.Id then
            local eq = remote("GunShopEquip")
            if eq then
                eq:FireServer(bestGun.Id)
            end
        end
    end

    -- Trails
    if State.AutoClaimTrails then
        claimAvailableTrails()
    end

    -- Events & Pass (2s interval)
    if now - lastEventTime >= 2 then
        lastEventTime = now
        if State.AutoPassQuests then
            claimPassQuests()
        end
        if State.AutoPassTiers then
            claimPassTiers()
        end
        if State.AutoGoblinAltar and inv.GoblinCage then
            local readyAt = inv.GoblinCage.ReadyAt or 0
            if readyAt > 0 and readyAt <= nowClock() then
                local gc = remote("GoblinCage")
                if gc then
                    pcall(function() gc:InvokeServer("Collect") end)
                end
            end
        end
        local gkState = ReplicatedStorage:GetAttribute("GoblinKingState")
        if State.AutoGoblinKing and type(gkState) == "string" and gkState ~= "" then
            local gks = remote("GoblinKingShot")
            if gks then
                local gkFolder = workspace:FindFirstChild("GoblinKingClient")
                local kingModel = gkFolder and gkFolder:FindFirstChildWhichIsA("Model")
                if kingModel then
                    local targetPos = kingModel:GetPivot().Position + Vector3.new(0, 6, 0)
                    local root = getRoot()
                    local origin = (workspace.CurrentCamera and workspace.CurrentCamera.CFrame.Position) or (root and root.Position) or Vector3.zero
                    local delta = targetPos - origin
                    local look = if delta.Magnitude > 0.01 then delta.Unit else Vector3.new(0, 0, 1)
                    Session.GoblinShotSeq += 1
                    gks:FireServer(Session.GoblinShotSeq, look, "King", nil, targetPos)
                end
            end
        end
    end
end)
end

-- Loop 3: Live Telemetry + Radar + 3D Workspace ESP (Animals, Players, Targets)
do
local function clearPoolMap(map, activeSet, envBucket)
    for key, inst in pairs(map) do
        if not activeSet[key] or (typeof(key) == "Instance" and not key.Parent) or not inst.Parent then
            pcall(function() inst:Destroy() end)
            map[key] = nil
            if envBucket then envBucket[key] = nil end
        end
    end
end

local function makeBillboardTag(adornee, maxDist)
    local bb = Instance.new("BillboardGui")
    bb.Size = UDim2.fromOffset(180, 36)
    bb.StudsOffset = Vector3.new(0, 4.5, 0)
    bb.AlwaysOnTop = true
    bb.MaxDistance = maxDist or 800
    bb.Adornee = adornee
    bb.Parent = EspBillboardGui

    local txt = Instance.new("TextLabel")
    txt.Name = "Label"
    txt.Size = UDim2.fromScale(1, 1)
    txt.BackgroundTransparency = 1
    txt.Font = Enum.Font.BuilderSansBold
    txt.TextSize = 13
    txt.Parent = bb

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(0, 0, 0)
    stroke.Thickness = 1.6
    stroke.Transparency = 0.15
    stroke.Parent = txt

    return bb, txt
end

local espPoolHighlights = {}
local espPoolBillboards = {}
local espPlayerHighlights = {}
local espTargetBillboards = {}

spawnLoop(0.35, function()
    local inv = getInventoryState()
    local edge = getReachEdge()
    local unlocked = getUnlockedSet()

    -- Live Bento KPI Card Updates
    local luckyCount = LocalPlayer:GetAttribute("LuckySnipes") or 0
    local reachStage = LocalPlayer:GetAttribute("ReachStage") or 1
    local lockRem = math.max(0, math.ceil((Session.ShotBlockedUntil - os.clock()) * 10) / 10)
    local shotStat = if lockRem > 0 then `Lock {lockRem}s` else "Ready"
    local cycleSub = if State.SmartAutoCycle then `Cycle: {Session.CyclePhase}` else "Manual"
    UI.KpiSnipe:Set("Reach", `{formatNum(edge)} studs`, `Stage {reachStage}`)
    UI.KpiSnipe:Set("Catches", formatNum(Session.Catches), `Lucky: {luckyCount}`)
    UI.KpiSnipe:Set("Best", Session.BestAnimal, "Session best")
    UI.KpiSnipe:Set("State", shotStat, cycleSub, if lockRem > 0 then "Warning" else "Accent")

    if State.SpawnAlertEnabled then
        local allVisible = collectLiveAnimals(false, State)
        for _, item in ipairs(allVisible) do
            evaluateAndAlertSpawn(item.Name, item.Mutation, item.Stage, item.Z, item.Id)
        end
    end

    local radarList = collectLiveAnimals(true, State)
    if #radarList == 0 then
        UI.ParaRadar:SetDesc("No matching animals currently inside reach.")
    else
        local lines = {}
        for i = 1, math.min(5, #radarList) do
            local it = radarList[i]
            local mut = if it.Mutation then it.Mutation .. " " else ""
            local tag = if it.Missing then "[NEW] " else ""
            local cInfo = AnimalByName[it.Name]
            local disp = (cInfo and cInfo.DisplayName) or it.Name
            table.insert(lines, `{i}. {tag}{mut}{disp} ({it.Tier}) - ${formatNum(it.Cash)}/s @ {math.floor(it.Z)}m`)
        end
        UI.ParaRadar:SetDesc(table.concat(lines, "\n"))
    end

    local farmLvl = LocalPlayer:GetAttribute("FarmLevel") or 1
    local nextPenCost = Mod.Farm and Mod.Farm.Prices and Mod.Farm.Prices[farmLvl + 1]
    UI.KpiFarm:Set("Slots", `{#(inv.Equipped or {})}/{inv.MaxEquipped or 8}`, "Equipped pets")
    UI.KpiFarm:Set("Income", `${formatNum(LocalPlayer:GetAttribute("PetIncome") or 0)}/s`, "Total rate")
    UI.KpiFarm:Set("Pen", `Lv {farmLvl}`, "Farm tier")
    UI.KpiFarm:Set("Next", if nextPenCost then "$" .. formatNum(nextPenCost) else "MAX", "Upgrade cost")

    UI.ParaDice:SetDesc(string.format(
        "Gold: %d | Void: %d | Rainbow: %d | Glitch: %d | Christmas: %d",
        LocalPlayer:GetAttribute("OwnedGoldDice") or 0,
        LocalPlayer:GetAttribute("OwnedVoidDice") or 0,
        LocalPlayer:GetAttribute("OwnedRainbowDice") or 0,
        LocalPlayer:GetAttribute("OwnedGlitchDice") or 0,
        LocalPlayer:GetAttribute("OwnedChristmasDice") or 0
    ))

    local afkLvl = (Mod.AfkStation and Mod.AfkStation.level(LocalPlayer)) or (LocalPlayer:GetAttribute("AfkTargetLevel") or 1)
    local afkName = (Mod.AfkStation and Mod.AfkStation.Levels[afkLvl] and Mod.AfkStation.Levels[afkLvl].Name) or ("Lv " .. afkLvl)
    local afkNext = Mod.AfkStation and Mod.AfkStation.after and Mod.AfkStation.after(afkLvl)
    local gunId = LocalPlayer:GetAttribute("GunId") or 1
    local gunInfo = Mod.GunShop and Mod.GunShop.ById and Mod.GunShop.ById[gunId]
    local unlockedCount = 0
    for _ in pairs(unlocked) do unlockedCount += 1 end
    UI.KpiTrain:Set("Target", `Lv {afkLvl} ({afkName})`, if afkNext and afkNext.Price then "Next: $" .. formatNum(afkNext.Price) else "MAX level")
    UI.KpiTrain:Set("Scope", formatNum(LocalPlayer:GetAttribute("ScopePoints") or 0), "Scope points")
    UI.KpiTrain:Set("Gun", tostring(gunInfo and gunInfo.Name or gunId), "Current gun")
    UI.KpiTrain:Set("Index", `{unlockedCount}/{#AllAnimals}`, "Unlocked animals")

    local passData = decodePassState()
    local passTier = (Mod.ChristmasPass and passData and Mod.ChristmasPass.tier(passData.XP or 0)) or 0
    local altarTxt = "Empty"
    if inv.GoblinCage then
        local left = math.max(0, math.ceil((inv.GoblinCage.ReadyAt or 0) - nowClock()))
        altarTxt = if left <= 0 then "Ready!" else `{left}s`
    end
    local gkState = ReplicatedStorage:GetAttribute("GoblinKingState")
    UI.KpiEvents:Set("Pass", `{passTier}/{Mod.ChristmasPass and Mod.ChristmasPass.Tiers or 50}`, "Christmas Pass")
    UI.KpiEvents:Set("Canes", formatNum(LocalPlayer:GetAttribute("CandyCanes") or 0), "Event currency")
    UI.KpiEvents:Set("Altar", altarTxt, `Gold: {formatNum(LocalPlayer:GetAttribute("GoblinGold") or 0)}`, if altarTxt == "Ready!" then "Success" else "Warning")
    UI.KpiEvents:Set("Boss", if type(gkState) == "string" and gkState ~= "" then gkState else "Idle", "Goblin King")

    -- 3D Workspace Animal ESP (Highlight in workspace folder + outlined BillboardGui)
    local activeAnimalModels = {}
    if State.AnimalEsp then
        local espOpts = if State.EspMode == "Match snipe filters" then State
            elseif State.EspMode == "Missing index only" then { MissingIndexOnly = true }
            elseif State.EspMode == "All in range" then {}
            else {
                TargetTierSet = {
                    Legendary = true, Mythic = true, Humanoid = true, Secret = true,
                    Ancient = true, Divine = true, Ethereal = true, Cosmic = true,
                    Eternal = true, Ascended = true, Infinite = true, Mystery = true,
                },
            }

        local root = getRoot()
        local rootPos = root and root.Position
        local candidates = collectLiveAnimals(State.EspMode ~= "All in range", espOpts)
        local count = 0
        for _, item in ipairs(candidates) do
            if count >= 25 then
                break
            end
            local m = item.Model
            if m and m.Parent then
                count += 1
                activeAnimalModels[m] = true
                local col = TIER_COLORS[item.Tier] or Color3.fromRGB(56, 189, 248)

                local hl = espPoolHighlights[m]
                if not hl then
                    hl = Instance.new("Highlight")
                    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    hl.FillTransparency = 0.55
                    hl.OutlineTransparency = 0.05
                    hl.Adornee = m
                    hl.Parent = EspWorkspaceFolder
                    espPoolHighlights[m] = hl
                    Env.Highlights[m] = hl
                end
                hl.FillColor = col
                hl.OutlineColor = col

                if State.EspLabels then
                    local bb = espPoolBillboards[m]
                    if not bb then
                        local adornee = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart")
                        if adornee then
                            bb = makeBillboardTag(adornee, 850)
                            espPoolBillboards[m] = bb
                            Env.Billboards[m] = bb
                        end
                    end
                    local lbl = bb and bb:FindFirstChild("Label")
                    if lbl then
                        local mut = if item.Mutation then item.Mutation .. " " else ""
                        local cInfo = AnimalByName[item.Name]
                        local disp = (cInfo and cInfo.DisplayName) or item.Name
                        local dist = if rootPos then math.floor((m:GetPivot().Position - rootPos).Magnitude) else math.floor(item.Z)
                        lbl.Text = `{mut}{disp} ({item.Tier})\n${formatNum(item.Cash)}/s | {dist}m`
                        lbl.TextColor3 = col
                    end
                end
            end
        end
    end
    clearPoolMap(espPoolHighlights, activeAnimalModels, Env.Highlights)
    if not State.EspLabels or not State.AnimalEsp then
        clearPoolMap(espPoolBillboards, {}, Env.Billboards)
    else
        clearPoolMap(espPoolBillboards, activeAnimalModels, Env.Billboards)
    end

    -- Player ESP (up to 15 highlights)
    local activePlayers = {}
    if State.PlayerEsp then
        local pCount = 0
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character and pCount < 15 then
                pCount += 1
                local char = plr.Character
                activePlayers[char] = true
                if not espPlayerHighlights[char] then
                    local hl = Instance.new("Highlight")
                    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    hl.FillColor = Color3.fromRGB(56, 189, 248)
                    hl.OutlineColor = Color3.fromRGB(224, 242, 254)
                    hl.FillTransparency = 0.7
                    hl.OutlineTransparency = 0.1
                    hl.Adornee = char
                    hl.Parent = EspWorkspaceFolder
                    espPlayerHighlights[char] = hl
                    Env.PlayerHighlights[char] = hl
                end
            end
        end
    end
    clearPoolMap(espPlayerHighlights, activePlayers, Env.PlayerHighlights)

    -- Special Target ESP (Gifts, Rift, Treasure Chest)
    local activeTargets = {}
    if State.TargetEsp then
        local parts = {}
        for _, p in ipairs(CollectionService:GetTagged("ShotTarget")) do
            if p:IsA("BasePart") and p.CanQuery then
                table.insert(parts, { part = p, label = "Ready ShotTarget", color = Color3.fromRGB(251, 191, 36) })
            end
        end
        local gm = workspace:FindFirstChild("GoldMineRift")
        local rt = gm and gm:FindFirstChild("RiftTarget")
        if rt and rt:IsA("BasePart") and rt:GetAttribute("Open") == true then
            table.insert(parts, { part = rt, label = "Gold Mine Rift (OPEN)", color = Color3.fromRGB(250, 204, 21) })
        end
        local mouth = workspace:FindFirstChild("TreasureChestMouth")
        if mouth and mouth:IsA("BasePart") and mouth:GetAttribute("Open") == true then
            table.insert(parts, { part = mouth, label = "Treasure Chest (OPEN)", color = Color3.fromRGB(244, 63, 94) })
        end
        for _, info in ipairs(parts) do
            activeTargets[info.part] = true
            local bb = espTargetBillboards[info.part]
            if not bb then
                bb = makeBillboardTag(info.part, 1200)
                espTargetBillboards[info.part] = bb
                Env.SpecialBillboards[info.part] = bb
            end
            local lbl = bb:FindFirstChild("Label")
            if lbl then
                lbl.Text = info.label
                lbl.TextColor3 = info.color
            end
        end
    end
    clearPoolMap(espTargetBillboards, activeTargets, Env.SpecialBillboards)
end)
end

pcall(function() Window:SetToTheCenter() end)

-- Auto-load saved v2 config quietly if present, then ensure all dropdown popups stay closed
loadConfig(true)
applyGlassVisibility()

local function revealHub()
    pcall(function() Window:SelectTab(1) end)
    for _, dd in pairs(Window.OpenDropdowns or {}) do
        if dd and dd.Close then
            pcall(dd.Close, dd)
        end
    end
    pcall(function() Window:Reveal() end)
end

if type(LoaderCtx) == "table" and type(LoaderCtx.OnReady) == "function" then
    LoaderCtx.OnReady(revealHub)
else
    task.defer(revealHub)
end
