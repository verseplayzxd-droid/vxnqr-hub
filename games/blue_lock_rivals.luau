--[[
    VXNQR HUB - Dedicated Blue Lock: Rivals Module (Anti-Kick Hardened)
    PlaceIds: 18668065416 (Main), 115110570222234 (New Player Servers) | UniverseId: 6325068386
    Safety hardened against CharRepBooster, BallWatcherService, and AntiCheatService:
      - Zero __namecall hooks (never desyncs DecreaseStamina / server cooldowns)
      - Zero raw CFrame teleports across field (uses Humanoid:MoveTo)
      - Zero unowned Football velocity edits
      - Uses official Knit BallController / GoalieController / AwakeningController & SetIsHoldingShoot
]]

local LoaderCtx = ...

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local Teams = game:GetService("Teams")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local VirtualUser = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer
if type(getgenv) == "function" and type(getgenv().VXNQR_BLR_STOP) == "function" then
    pcall(getgenv().VXNQR_BLR_STOP)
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

local Config = {
    -- Match & Ball (safe defaults, all intrusive combat toggles opt-in)
    AutoGoal = false,
    AutoGoalRange = 68,
    GoalCorner = "Center",
    ShootPower = 105,
    ShotPowerMult = 1.0,
    GoalAimAssist = false,
    AutoChaseBall = false,
    TouchPickupBoost = false,
    AutoSteal = false,
    StealRange = 22,
    AutoDribble = false,
    DribbleRange = 14,
    SafeReach = false,
    ReachSize = 7,
    AutoPass = false,
    PassRange = 18,
    -- Movement & Stamina (CharRepBooster safe ranges)
    StaminaFloorAssist = false,
    AutoSprint = false,
    SpeedBoostEnabled = false,
    SpeedBoostAmount = 8,
    JumpBoostEnabled = false,
    JumpHeightVal = 12,
    FastRecover = false,
    WalkGoalTarget = "None",
    -- Goalie
    AutoGK = false,
    GKRange = 75,
    GKAutoClear = true,
    -- Abilities & Flow
    AutoFlow = false,
    AutoAwakening = false,
    AutoAbility1 = false,
    AutoAbility2 = false,
    AutoAbility3 = false,
    -- Spins
    TargetStyle = "NEL Isagi",
    StyleSpinMode = "Normal",
    AutoSpinStyle = false,
    TargetFlow = "Emperor",
    FlowSpinMode = "Normal",
    AutoSpinFlow = false,
    AutoSpinWheel = false,
    -- Teams & Rewards
    TeamChoice = "Home",
    PositionChoice = "CF",
    AutoJoinTeam = false,
    AutoClaimRewards = false,
    CustomCode = "",
    -- Visuals & System
    BallESP = false,
    PlayerESP = false,
    GoalESP = false,
    FpsBoost = false,
    AntiAfk = true,
    UiTheme = "Rainbow",
    UiOpacity = 68,
}

local State = {
    Running = true,
    StatusText = "Ready",
    Connections = {},
    EspFolder = nil,
    HlFolder = nil,
    HadAnyEsp = false,
    SavedCharHitbox = nil,
    KnitMod = nil,
    StatesCtrl = nil,
    BallCtrl = nil,
    GoalieCtrl = nil,
    AwkCtrl = nil,
    LastShoot = 0,
    LastSlide = 0,
    LastDribble = 0,
    LastPass = 0,
    LastDive = 0,
    LastStyleSpin = 0,
    LastFlowSpin = 0,
    LastWheelSpin = 0,
    LastTeamTry = 0,
    LastRewardTry = 0,
    LastAbility = 0,
    LastMoveTick = 0,
}

local H = {}

local function getServicesFolder()
    local pkgs = ReplicatedStorage:FindFirstChild("Packages")
    local knit = pkgs and pkgs:FindFirstChild("Knit")
    return knit and knit:FindFirstChild("Services") or nil
end

function H.GetRE(srvName, reName)
    local sf = getServicesFolder()
    local srv = sf and sf:FindFirstChild(srvName)
    local re = srv and srv:FindFirstChild("RE")
    return re and re:FindFirstChild(reName) or nil
end

function H.GetRF(srvName, rfName)
    local sf = getServicesFolder()
    local srv = sf and sf:FindFirstChild(srvName)
    local rf = srv and srv:FindFirstChild("RF")
    return rf and rf:FindFirstChild(rfName) or nil
end

function H.FireRE(srvName, reName, ...)
    local ev = H.GetRE(srvName, reName)
    if ev and ev:IsA("RemoteEvent") then
        return pcall(ev.FireServer, ev, ...)
    end
    return false
end

function H.InvokeRF(srvName, rfName, ...)
    local fn = H.GetRF(srvName, rfName)
    if fn and fn:IsA("RemoteFunction") then
        return pcall(fn.InvokeServer, fn, ...)
    end
    return false, "RemoteFunction missing"
end

function H.GetKnit()
    if State.KnitMod then return State.KnitMod end
    local pkgs = ReplicatedStorage:FindFirstChild("Packages")
    local km = pkgs and pkgs:FindFirstChild("Knit")
    if km then
        local ok, k = pcall(require, km)
        if ok and k then State.KnitMod = k return k end
    end
    return nil
end

function H.GetCtrl(name, fieldKey, fallbackPath)
    if State[fieldKey] then return State[fieldKey] end
    local k = H.GetKnit()
    if k and type(k.GetController) == "function" then
        local ok, c = pcall(k.GetController, name)
        if ok and type(c) == "table" then State[fieldKey] = c return c end
    end
    if fallbackPath then
        local ctrls = ReplicatedStorage:FindFirstChild("Controllers")
        local mod = ctrls and ctrls:FindFirstChild(fallbackPath)
        if mod then
            local ok, c = pcall(require, mod)
            if ok and type(c) == "table" then State[fieldKey] = c return c end
        end
    end
    return nil
end

function H.GetStatesController() return H.GetCtrl("StatesController", "StatesCtrl", "StatesController") end
function H.GetBallController() return H.GetCtrl("BallController", "BallCtrl", "BallController") end
function H.GetGoalieController() return H.GetCtrl("GoalieController", "GoalieCtrl", "GoalieController") end
function H.GetAwakeningController() return H.GetCtrl("AwakeningController", "AwkCtrl", "AwakeningController") end

function H.JobIdClean()
    return tostring(string.gsub(game.JobId or "", "-", ""))
end

function H.GetChar()
    local char = LocalPlayer.Character
    if not char then return nil, nil, nil end
    return char, char:FindFirstChild("HumanoidRootPart"), char:FindFirstChildOfClass("Humanoid")
end

function H.GetBall()
    local fv = ReplicatedStorage:FindFirstChild("Football")
    local ball = (fv and fv:IsA("ObjectValue") and fv.Value) or Workspace:FindFirstChild("Football")
    if ball and ball:IsDescendantOf(Workspace) and ball:IsA("BasePart") then
        return ball
    end
    return nil
end

function H.GetStat(folderName, statName, fallback)
    local f = LocalPlayer:FindFirstChild(folderName)
    local v = f and f:FindFirstChild(statName)
    return (v and v:IsA("ValueBase")) and v.Value or fallback
end

function H.Fmt(n)
    n = tonumber(n) or 0
    if n >= 1e9 then return string.format("%.2fB", n / 1e9)
    elseif n >= 1e6 then return string.format("%.2fM", n / 1e6)
    elseif n >= 1e3 then return string.format("%.1fK", n / 1e3) end
    return tostring(math.floor(n))
end

function H.GetEnemyGoalPos()
    local goals = Workspace:FindFirstChild("Goals")
    local teamName = LocalPlayer.Team and LocalPlayer.Team.Name or "Home"
    local targetName = (teamName == "Away") and "Home" or "Away"
    local gPart = goals and goals:FindFirstChild(targetName)
    local basePos = (gPart and gPart:IsA("BasePart")) and gPart.Position
        or ((targetName == "Away") and Vector3.new(319.8, 10.8, -49.2) or Vector3.new(-242.4, 10.8, -49.2))
    local zOff = 0
    if Config.GoalCorner == "Left" then zOff = -15
    elseif Config.GoalCorner == "Right" then zOff = 15 end
    return basePos + Vector3.new(0, 2, zOff)
end

function H.GetOwnGoalPos()
    local goals = Workspace:FindFirstChild("Goals")
    local teamName = LocalPlayer.Team and LocalPlayer.Team.Name or "Home"
    local ownName = (teamName == "Away") and "Away" or "Home"
    local gPart = goals and goals:FindFirstChild(ownName)
    if gPart and gPart:IsA("BasePart") then return gPart.Position end
    return (ownName == "Away") and Vector3.new(319.8, 10.8, -49.2) or Vector3.new(-242.4, 10.8, -49.2)
end

-- Official shoot sequence matching BallController (SetIsHoldingShoot true -> Shoot 50..110 -> false)
function H.LegitShoot(dir, power)
    local pwr = math.clamp(tonumber(power) or Config.ShootPower, 50, 110)
    H.FireRE("BallService", "SetIsHoldingShoot", true)
    task.delay(0.06, function()
        H.FireRE("BallService", "Shoot", pwr, nil, nil, dir)
        H.FireRE("BallService", "SetIsHoldingShoot", false)
    end)
end

function H.LoadListFromModule(modInst, fallbackList)
    local arr = {}
    if modInst and modInst:IsA("ModuleScript") then
        local ok, tbl = pcall(require, modInst)
        if ok and type(tbl) == "table" then
            for k, _ in pairs(tbl) do
                if type(k) == "string" then
                    table.insert(arr, k)
                end
            end
            table.sort(arr)
        end
    end
    if #arr == 0 then return fallbackList end
    return arr
end

function H.RedeemCode(code)
    code = tostring(code or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if code == "" then return false, "Empty code" end
    local ok, success, msg = H.InvokeRF("CodesService", "Redeem", code)
    if ok then
        return success ~= false, tostring(msg or (success and "Redeemed!" or "Invalid/Expired"))
    end
    return false, tostring(success)
end

function H.GetDisplayedCode()
    local raw = Workspace:GetAttribute("displayedMenuCode")
    if type(raw) ~= "string" then return nil end
    local stripped = raw:gsub("<[^>]+>", "")
    return string.match(stripped, "USE CODE%s+([%w_%-]+)") or string.match(stripped, "CODE%s+([%w_%-]+)")
end

function H.SpinStyleOnce(mode)
    local spins = tonumber(H.GetStat("ProfileStats", "Spins", 0)) or 0
    local lucky = tonumber(H.GetStat("ProfileStats", "LuckySpins", 0)) or 0
    local money = tonumber(H.GetStat("ProfileStats", "Money", 0)) or 0
    if mode == "Lucky" and lucky <= 0 then
        return false, "No Lucky Style Spins"
    elseif mode ~= "Lucky" and spins <= 0 and money < 2500 then
        return false, "Need Spins or $2,500"
    end
    if Config.TargetStyle ~= "" then
        H.InvokeRF("StyleService", "SetTargetRollStyle", Config.TargetStyle)
    end
    local ok, res = H.InvokeRF("StyleService", "SpinStyle", mode or Config.StyleSpinMode)
    return ok, res
end

function H.SpinFlowOnce(mode)
    local fSpins = tonumber(H.GetStat("ProfileStats", "FlowSpins", 0)) or 0
    if fSpins <= 0 then
        return false, "No Flow Spins"
    end
    if Config.TargetFlow ~= "" then
        H.InvokeRF("FlowService", "SetTargetRollStyle", Config.TargetFlow)
    end
    local ok, res = H.InvokeRF("FlowService", "SpinFlow", mode or Config.FlowSpinMode)
    return ok, res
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

local sharedFolder = ReplicatedStorage:FindFirstChild("Shared")
local STYLE_LIST = H.LoadListFromModule(sharedFolder and sharedFolder:FindFirstChild("PlrStyles"), {
    "Isagi", "Bachira", "Chigiri", "Kunigami", "Nagi", "Barou", "Reo", "Rin", "Shidou",
    "Sae", "Kaiser", "Don Lorenzo", "Loki", "NEL Isagi", "NEL Rin", "NEL Bachira"
})
local FLOW_LIST = H.LoadListFromModule(sharedFolder and sharedFolder:FindFirstChild("Flows"), {
    "Puzzle", "Emperor", "Demon King", "Awakened Genius", "Godspeed", "Singularity", "Bee Freestyle", "Monster"
})
local PROMO_CODES = {
    "YUKIMIYAREVAMP", "BLR2026", "NEWEASTER", "SOCCER", "NELISAGI", "KAISER", "SHIDOU", "LOKI", "CHIGIRI",
}

-- Build VXNQR UI Window
local Window = UILib.CreateWindow({
    Title = "VXNQR HUB",
    SubTitle = "Blue Lock: Rivals",
    Theme = Config.UiTheme,
    Opacity = Config.UiOpacity,
    Transparent = true,
    DeferShow = (type(LoaderCtx) == "table" and LoaderCtx.DeferShow == true),
    Icons = IconsMod,
    RepoBase = REPO_BASE,
    CustomPfp = "assets/vxnqr_pfp.png",
})

local MatchTab    = Window:Tab({ Title = "Match & Ball",  Icon = "farm",      Category = "GAMEPLAY" })
local MoveTab     = Window:Tab({ Title = "Movement",      Icon = "zap",       Category = "GAMEPLAY" })
local GkTab       = Window:Tab({ Title = "Goalie & AI",   Icon = "crosshair", Category = "GAMEPLAY" })
local AbilityTab  = Window:Tab({ Title = "Abilities",     Icon = "sparkles",  Category = "GAMEPLAY" })
local SpinTab     = Window:Tab({ Title = "Spins",         Icon = "sparkles",  Category = "PROGRESSION" })
local RewardTab   = Window:Tab({ Title = "Teams & Codes", Icon = "user",      Category = "PROGRESSION" })
local VisualTab   = Window:Tab({ Title = "Visuals",       Icon = "eye",       Category = "SYSTEM" })
local SetTab      = Window:Tab({ Title = "Settings",      Icon = "settings",  Category = "SYSTEM" })

-- ========================
-- TAB 1: MATCH & BALL
-- ========================
local kpi = MatchTab:Stats({
    { Key = "Style", Label = "Style",       Value = "Isagi", Sub = "Active",  Color = "Accent" },
    { Key = "Cash",  Label = "Cash",        Value = "$0",    Sub = "Balance", Color = "Success" },
    { Key = "Spins", Label = "Spins",       Value = "0 / 0", Sub = "Style / Flow", Color = "Warning" },
    { Key = "Match", Label = "Match State", Value = "Ready", Sub = "Score",   Color = "Default" },
})

local mL, mR = MatchTab:Columns(2)
local sOffense = mL:Section({ Title = "Scoring & Shooting (Anti-Kick Safe)" })
sOffense:Toggle({ Title = "Auto Goal (Walk Into Range & Shoot)", Desc = "Walks into shooting range & aims open goal corner", Value = false, Callback = function(v) Config.AutoGoal = v end })
sOffense:Slider({ Title = "Auto Shoot Distance", Min = 35, Max = 110, Step = 5, Value = 68, Callback = function(v) Config.AutoGoalRange = v end })
sOffense:Segmented({ Title = "Target Goal Corner", Values = { "Left", "Center", "Right" }, Value = "Center", Callback = function(v) Config.GoalCorner = v end })
sOffense:Slider({ Title = "Shoot Power (Max 110)", Min = 50, Max = 110, Step = 5, Value = 105, Callback = function(v) Config.ShootPower = v end })
sOffense:Slider({ Title = "Shot Power Multiplier", Min = 1.0, Max = 1.8, Step = 0.05, Value = 1.0, Suffix = "x", Callback = function(v) Config.ShotPowerMult = v end })
sOffense:Toggle({ Title = "Goal Camera Aim Assist", Desc = "Gently steers camera toward enemy goal when holding ball", Value = false, Callback = function(v) Config.GoalAimAssist = v end })
sOffense:Button({ Title = "Shoot At Enemy Goal Now", Callback = function()
    local char, hrp = H.GetChar()
    local vals = char and char:FindFirstChild("Values")
    if not hrp or not (vals and vals:FindFirstChild("HasBall") and vals.HasBall.Value) then
        Window:Notify({ Title = "Shoot", Content = "You need the ball first.", Duration = 2 })
        return
    end
    local gPos = H.GetEnemyGoalPos()
    H.LegitShoot((gPos - hrp.Position).Unit + Vector3.new(0, 0.06, 0), Config.ShootPower)
end })

local sControl = mR:Section({ Title = "Ball Control & Defense" })
sControl:Toggle({ Title = "Auto Chase Loose Ball", Desc = "Walks cleanly to loose ball during active play", Value = false, Callback = function(v) Config.AutoChaseBall = v end })
sControl:Toggle({ Title = "Close-Range Touch Pickup", Desc = "Fires touch interest on loose ball within 10 studs", Value = false, Callback = function(v) Config.TouchPickupBoost = v end })
sControl:Toggle({ Title = "Auto Steal (Slide Tackle)", Desc = "Triggers BallController:Slide when opponent carrier is in range", Value = false, Callback = function(v) Config.AutoSteal = v end })
sControl:Slider({ Title = "Steal Range", Min = 10, Max = 35, Step = 1, Value = 22, Callback = function(v) Config.StealRange = v end })
sControl:Toggle({ Title = "Auto Dribble (Ankle Break)", Desc = "Triggers BallController:Dribble when pressured", Value = false, Callback = function(v) Config.AutoDribble = v end })
sControl:Slider({ Title = "Dribble Trigger Range", Min = 8, Max = 24, Step = 1, Value = 14, Callback = function(v) Config.DribbleRange = v end })
sControl:Toggle({ Title = "Subtle Character Reach (Max 10)", Desc = "Safely enlarges Character Hitbox only (anti-kick capped)", Value = false, Callback = function(v)
    Config.SafeReach = v
    if not v then
        local char = LocalPlayer.Character
        local chb = char and char:FindFirstChild("Hitbox")
        if chb and State.SavedCharHitbox then chb.Size = State.SavedCharHitbox end
    end
end })
sControl:Slider({ Title = "Reach Hitbox Size", Min = 5, Max = 10, Step = 0.5, Value = 7, Callback = function(v) Config.ReachSize = v end })

-- ========================
-- TAB 2: MOVEMENT & STAMINA
-- ========================
local mvL, mvR = MoveTab:Columns(2)
local sStam = mvL:Section({ Title = "Stamina & Speed (CharRep Safe)" })
sStam:Toggle({ Title = "Auto Sprint", Value = false, Callback = function(v) Config.AutoSprint = v end })
sStam:Toggle({ Title = "Speed Boost", Desc = "Safe +SpeedBoost via StatesController (no rubberband)", Value = false, Callback = function(v)
    Config.SpeedBoostEnabled = v
    local sc = H.GetStatesController()
    if sc and not v then sc.SpeedBoost = 0 end
end })
sStam:Slider({ Title = "Speed Boost (+Studs/s)", Min = 0, Max = 22, Step = 1, Value = 8, Callback = function(v) Config.SpeedBoostAmount = v end })
sStam:Toggle({ Title = "Jump Height Boost", Value = false, Callback = function(v) Config.JumpBoostEnabled = v end })
sStam:Slider({ Title = "Jump Height", Min = 8, Max = 18, Step = 1, Value = 12, Callback = function(v) Config.JumpHeightVal = v end })
sStam:Toggle({ Title = "Stamina Floor Assist (Min 25)", Desc = "Prevents sprint lockout without blocking server stamina remotes", Value = false, Callback = function(v) Config.StaminaFloorAssist = v end })
sStam:Toggle({ Title = "Fast Stand-Up Recover", Value = false, Callback = function(v) Config.FastRecover = v end })

local sTp = mvR:Section({ Title = "Safe Field Navigation (Walk-To)" })
sTp:Button({ Title = "Walk To Football", Callback = function()
    local _, _, hum = H.GetChar()
    local ball = H.GetBall()
    if hum and ball then hum:MoveTo(ball.Position) end
end })
sTp:Button({ Title = "Walk To Enemy Goal", Callback = function()
    local _, _, hum = H.GetChar()
    if hum then hum:MoveTo(H.GetEnemyGoalPos()) end
end })
sTp:Button({ Title = "Walk To Own Goal", Callback = function()
    local _, _, hum = H.GetChar()
    if hum then hum:MoveTo(H.GetOwnGoalPos()) end
end })
sTp:Button({ Title = "Walk To Field Center", Callback = function()
    local _, _, hum = H.GetChar()
    local sp = Workspace:FindFirstChild("BallSpawn")
    local pos = (sp and sp:IsA("BasePart")) and sp.Position or Vector3.new(38, 9, -49)
    if hum then hum:MoveTo(pos) end
end })

-- ========================
-- TAB 3: GOALIE & AI
-- ========================
local gkL, gkR = GkTab:Columns(2)
local sGk = gkL:Section({ Title = "Goalkeeper Automation" })
sGk:Toggle({ Title = "Auto GK Save & Dive", Desc = "Uses GoalieController:Dive on incoming shots in box", Value = false, Callback = function(v) Config.AutoGK = v end })
sGk:Slider({ Title = "GK Intercept Range", Min = 30, Max = 120, Step = 5, Value = 75, Callback = function(v) Config.GKRange = v end })
sGk:Toggle({ Title = "Auto Clear Ball On GK Catch", Value = true, Callback = function(v) Config.GKAutoClear = v end })
sGk:Button({ Title = "Manual Goalie Clear Now", Callback = function()
    local _, hrp = H.GetChar()
    if not hrp then return end
    local sp = Workspace:FindFirstChild("BallSpawn")
    local dir = ((sp and sp.Position or Vector3.new(38, 9, -49)) - hrp.Position).Unit + Vector3.new(0, 0.65, 0)
    H.FireRE("BallService", "GoalieShoot", 230, nil, nil, dir)
end })

local sAi = gkR:Section({ Title = "Playmaking Actions" })
sAi:Toggle({ Title = "Auto Pass When Pressured", Value = false, Callback = function(v) Config.AutoPass = v end })
sAi:Slider({ Title = "Pass Pressure Range", Min = 8, Max = 32, Step = 2, Value = 18, Callback = function(v) Config.PassRange = v end })
sAi:Button({ Title = "Dribble Now (Legit)", Callback = function()
    local bc = H.GetBallController()
    if bc and type(bc.Dribble) == "function" then pcall(bc.Dribble, bc) end
end })
sAi:Button({ Title = "Slide Tackle Now (Legit)", Callback = function()
    local bc = H.GetBallController()
    if bc and type(bc.Slide) == "function" then pcall(bc.Slide, bc) end
end })

-- ========================
-- TAB 4: ABILITIES & FLOW
-- ========================
local abL, abR = AbilityTab:Columns(2)
local sAb = abL:Section({ Title = "Auto Flow & Awakening" })
sAb:Toggle({ Title = "Auto Activate Flow (100%)", Value = false, Callback = function(v) Config.AutoFlow = v end })
sAb:Toggle({ Title = "Auto Activate Awakening (100%)", Value = false, Callback = function(v) Config.AutoAwakening = v end })
sAb:Button({ Title = "Activate Flow Now", Callback = function() H.FireRE("FlowService", "Activate") end })
sAb:Button({ Title = "Activate Awakening Now", Callback = function()
    local ac = H.GetAwakeningController()
    if ac and type(ac.Awakening) == "function" then pcall(ac.Awakening, ac) end
end })

local sSkills = abR:Section({ Title = "Auto Abilities" })
sSkills:Toggle({ Title = "Auto Use Ability 1", Value = false, Callback = function(v) Config.AutoAbility1 = v end })
sSkills:Toggle({ Title = "Auto Use Ability 2", Value = false, Callback = function(v) Config.AutoAbility2 = v end })
sSkills:Toggle({ Title = "Auto Use Ability 3", Value = false, Callback = function(v) Config.AutoAbility3 = v end })

-- ========================
-- TAB 5: SPINS (STYLE & FLOW)
-- ========================
local spL, spR = SpinTab:Columns(2)
local sStyleSpin = spL:Section({ Title = "Style Auto Roller (" .. #STYLE_LIST .. " Styles)" })
sStyleSpin:Dropdown({ Title = "Target Style", Values = STYLE_LIST, Value = Config.TargetStyle, Callback = function(v) Config.TargetStyle = v end })
sStyleSpin:Segmented({ Title = "Style Spin Type", Values = { "Normal", "Lucky" }, Value = "Normal", Callback = function(v) Config.StyleSpinMode = v end })
sStyleSpin:Toggle({ Title = "Auto Spin Until Target Style", Value = false, Callback = function(v) Config.AutoSpinStyle = v end })
sStyleSpin:Button({ Title = "Spin Style Once Now", Callback = function()
    task.spawn(function()
        local ok, res = H.SpinStyleOnce(Config.StyleSpinMode)
        Window:Notify({ Title = "Style Spin", Content = ok and ("Rolled: " .. tostring(res)) or tostring(res), Duration = 4 })
    end)
end })
sStyleSpin:Button({ Title = "Buy Style Spin ($2,500)", Callback = function()
    H.FireRE("StyleService", "BuySpin")
    Window:Notify({ Title = "Style Shop", Content = "Requested Style spin purchase.", Duration = 2 })
end })

local sFlowSpin = spR:Section({ Title = "Flow Auto Roller (" .. #FLOW_LIST .. " Flows)" })
sFlowSpin:Dropdown({ Title = "Target Flow", Values = FLOW_LIST, Value = Config.TargetFlow, Callback = function(v) Config.TargetFlow = v end })
sFlowSpin:Segmented({ Title = "Flow Spin Type", Values = { "Normal", "Lucky" }, Value = "Normal", Callback = function(v) Config.FlowSpinMode = v end })
sFlowSpin:Toggle({ Title = "Auto Spin Until Target Flow", Value = false, Callback = function(v) Config.AutoSpinFlow = v end })
sFlowSpin:Button({ Title = "Spin Flow Once Now", Callback = function()
    task.spawn(function()
        local ok, res = H.SpinFlowOnce(Config.FlowSpinMode)
        Window:Notify({ Title = "Flow Spin", Content = ok and ("Rolled: " .. tostring(res)) or tostring(res), Duration = 4 })
    end)
end })
sFlowSpin:Button({ Title = "Buy Flow Spin", Callback = function()
    H.FireRE("FlowService", "BuySpin")
    Window:Notify({ Title = "Flow Shop", Content = "Requested Flow spin purchase.", Duration = 2 })
end })
sFlowSpin:Toggle({ Title = "Auto Spin Prize Wheels", Value = false, Callback = function(v) Config.AutoSpinWheel = v end })

-- ========================
-- TAB 6: TEAMS & REWARDS
-- ========================
local rwL, rwR = RewardTab:Columns(2)
local sTeam = rwL:Section({ Title = "Team & Position Selector" })
sTeam:Segmented({ Title = "Team", Values = { "Home", "Away" }, Value = "Home", Callback = function(v) Config.TeamChoice = v end })
sTeam:Dropdown({ Title = "Position", Values = { "CF", "LW", "RW", "CM", "GK", "LM", "RM", "CFL", "CFR" }, Value = "CF", Callback = function(v) Config.PositionChoice = v end })
sTeam:Toggle({ Title = "Auto Join Selected Team/Pos", Value = false, Callback = function(v) Config.AutoJoinTeam = v end })
sTeam:Button({ Title = "Join Team & Position Now", Callback = function()
    H.FireRE("TeamService", "Select", Config.TeamChoice, Config.PositionChoice)
    Window:Notify({ Title = "Team", Content = "Requested " .. Config.TeamChoice .. " (" .. Config.PositionChoice .. ")", Duration = 2 })
end })
sTeam:Button({ Title = "Return To Lobby (Visitor)", Callback = function() H.FireRE("TeamService", "Return") end })

local sCodes = rwR:Section({ Title = "Codes, Daily & Quests" })
sCodes:Toggle({ Title = "Auto Claim Daily & Quests", Value = false, Callback = function(v) Config.AutoClaimRewards = v end })
sCodes:Button({ Title = "Claim Daily & All Quests Now", Callback = function()
    task.spawn(function()
        H.InvokeRF("DailyRewardsService", "Redeem")
        H.InvokeRF("QuestsService", "CompleteNELQuest")
        for _, srv in ipairs({ "Quests3v3Service", "BattlepassEventService", "EasterQuestsService", "WheelOfIsagiQuestsService" }) do
            H.InvokeRF(srv, "ClaimAll")
        end
        Window:Notify({ Title = "Rewards", Content = "Claimed available Daily & Quest rewards!", Duration = 3 })
    end)
end })
sCodes:Button({ Title = "Redeem Live Banner + Promo Codes", Callback = function()
    task.spawn(function()
        local live = H.GetDisplayedCode()
        local count = 0
        local lastMsg = ""
        if live then
            local ok, msg = H.RedeemCode(live)
            lastMsg = msg
            if ok then count += 1 end
        end
        for _, code in ipairs(PROMO_CODES) do
            if code ~= live then
                local ok = H.RedeemCode(code)
                if ok then count += 1 end
                task.wait(0.12)
            end
        end
        Window:Notify({ Title = "Codes", Content = "Banner (" .. tostring(live or "?") .. "): " .. (count > 0 and ("redeemed " .. count) or lastMsg), Duration = 4 })
    end)
end })
sCodes:Input({ Title = "Custom Code", Placeholder = "Enter code...", Value = "", Callback = function(v) Config.CustomCode = v end })
sCodes:Button({ Title = "Redeem Custom Code", Callback = function()
    task.spawn(function()
        local ok, msg = H.RedeemCode(Config.CustomCode)
        Window:Notify({ Title = "Codes", Content = (ok and "OK: " or "Failed: ") .. msg, Duration = 3 })
    end)
end })

-- ========================
-- TAB 7: VISUALS
-- ========================
local vL, vR = VisualTab:Columns(2)
local sEsp = vL:Section({ Title = "FPS-Style ESP" })
sEsp:Toggle({ Title = "Football ESP (Highlight + Dist)", Value = false, Callback = function(v) Config.BallESP = v end })
sEsp:Toggle({ Title = "Player ESP (Team + Style/Flow)", Value = false, Callback = function(v) Config.PlayerESP = v end })
sEsp:Toggle({ Title = "Goal Box ESP", Value = false, Callback = function(v) Config.GoalESP = v end })

local sPerf = vR:Section({ Title = "Performance & Utility" })
sPerf:Toggle({ Title = "FPS Boost (Disable VFX)", Value = false, Callback = function(v)
    Config.FpsBoost = v
    if v then
        for _, d in ipairs(Workspace:GetDescendants()) do
            if d:IsA("ParticleEmitter") or d:IsA("Trail") then d.Enabled = false end
        end
    end
end })
sPerf:Toggle({ Title = "Anti-AFK", Value = true, Callback = function(v) Config.AntiAfk = v end })

-- ========================
-- TAB 8: SETTINGS
-- ========================
local stL, stR = SetTab:Columns(2)
local sSrv = stL:Section({ Title = "Server Controls" })
sSrv:Button({ Title = "Rejoin Current Server", Callback = function()
    pcall(TeleportService.TeleportToPlaceInstance, TeleportService, game.PlaceId, game.JobId, LocalPlayer)
end })
sSrv:Button({ Title = "Server Hop (Normal)", Callback = function() H.ServerHop(false) end })
sSrv:Button({ Title = "Server Hop (Low Players)", Callback = function() H.ServerHop(true) end })

local sUi = stR:Section({ Title = "VXNQR Interface" })
sUi:Dropdown({ Title = "Theme", Values = { "Rainbow", "Obsidian", "Graphite", "Tokyo Night", "Nord", "Catppuccin", "Dracula", "Mint", "Jester", "Gruvbox" }, Value = Config.UiTheme, Callback = function(v) Window:SetTheme(v) end })
sUi:Slider({ Title = "Glass Opacity (%)", Min = 40, Max = 100, Step = 2, Value = Config.UiOpacity, Suffix = "%", Callback = function(v) Window:SetOpacity(v) end })
sUi:Button({ Title = "Unload VXNQR HUB", Callback = function() Window:Destroy() end })

-- ========================
-- BACKGROUND LOOPS (Anti-Kick Safe)
-- ========================
task.spawn(function()
    local sc = H.GetStatesController()
    if sc and sc.CharacterEvents and sc.CharacterEvents.PostUpdate then
        table.insert(State.Connections, sc.CharacterEvents.PostUpdate:Connect(function(hum)
            if not State.Running or not hum then return end
            if Config.JumpBoostEnabled then
                hum.JumpHeight = Config.JumpHeightVal
            end
        end))
    end
end)

table.insert(State.Connections, LocalPlayer.Idled:Connect(function()
    if State.Running and Config.AntiAfk then
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
    end
end))

table.insert(State.Connections, RunService.Heartbeat:Connect(function()
    if not State.Running then return end
    local char, hrp, hum = H.GetChar()
    if not char or not hrp or not hum then return end

    if Config.StaminaFloorAssist then
        local pStats = LocalPlayer:FindFirstChild("PlayerStats")
        local stam = pStats and pStats:FindFirstChild("Stamina")
        if stam and stam.Value < 25 then stam.Value = 25 end
    end

    local sc = H.GetStatesController()
    if sc and sc.States then
        if Config.AutoSprint then sc.States.Running = true end
        if Config.SpeedBoostEnabled then
            sc.SpeedBoost = math.clamp(Config.SpeedBoostAmount, 0, 22)
        end
        if Config.ShotPowerMult and Config.ShotPowerMult > 1.0 then
            sc.ShotPowerMultiplier = math.clamp(Config.ShotPowerMult, 1.0, 1.8)
        end
        if Config.FastRecover then
            sc.States.StandingUp = false
        end
    end

    if Config.SafeReach then
        local chb = char:FindFirstChild("Hitbox")
        if chb and chb:IsA("BasePart") then
            if not State.SavedCharHitbox then State.SavedCharHitbox = chb.Size end
            local sz = math.clamp(Config.ReachSize, 5, 10)
            chb.Size = Vector3.new(sz, 6, sz)
        end
    end

    local gv = ReplicatedStorage:FindFirstChild("GameValues")
    local matchState = gv and gv:FindFirstChild("State") and gv.State.Value or ""
    local scored = gv and gv:FindFirstChild("Scored") and gv.Scored.Value
    local inTeam = LocalPlayer.Team and LocalPlayer.Team ~= Teams:FindFirstChild("Visitor")
    if not inTeam or matchState ~= "Playing" or scored then return end

    local vals = char:FindFirstChild("Values")
    if not vals then return end
    local hasBall = vals:FindFirstChild("HasBall") and vals.HasBall.Value == true
    local inCutscene = vals:FindFirstChild("InCutscene") and vals.InCutscene.Value == true
    local isRagdoll = char:FindFirstChild("IsRagdoll") and char.IsRagdoll.Value == true
    if inCutscene or isRagdoll then return end

    local ball = H.GetBall()

    -- Smooth Goal Camera Aim Assist
    if Config.GoalAimAssist and hasBall and Workspace.CurrentCamera then
        local gPos = H.GetEnemyGoalPos()
        local curCF = Workspace.CurrentCamera.CFrame
        Workspace.CurrentCamera.CFrame = curCF:Lerp(CFrame.new(curCF.Position, gPos), 0.25)
    end

    -- Auto Goal (walks smoothly into range, then shoots cleanly via SetIsHoldingShoot + Shoot)
    if Config.AutoGoal and hasBall then
        local gPos = H.GetEnemyGoalPos()
        local dist = (gPos - hrp.Position).Magnitude
        if dist > Config.AutoGoalRange then
            if os.clock() - State.LastMoveTick > 0.12 then
                State.LastMoveTick = os.clock()
                hum:MoveTo(gPos)
            end
        elseif os.clock() - State.LastShoot > 1.25 then
            State.LastShoot = os.clock()
            local dir = (gPos - hrp.Position).Unit + Vector3.new(0, 0.06, 0)
            H.LegitShoot(dir, Config.ShootPower)
        end
        return
    end

    local bc = H.GetBallController()

    -- Auto Dribble via official BallController:Dribble (respects >=3.1s cooldown)
    if Config.AutoDribble and hasBall and bc and type(bc.Dribble) == "function" and (os.clock() - State.LastDribble > 3.1) then
        for _, op in ipairs(Players:GetPlayers()) do
            if op ~= LocalPlayer and op.Team ~= LocalPlayer.Team and op.Character and op.Character:FindFirstChild("HumanoidRootPart") then
                if (op.Character.HumanoidRootPart.Position - hrp.Position).Magnitude <= Config.DribbleRange then
                    State.LastDribble = os.clock()
                    pcall(bc.Dribble, bc)
                    break
                end
            end
        end
    end

    -- Auto Pass via official BallController:Pass
    if Config.AutoPass and hasBall and bc and type(bc.Pass) == "function" and (os.clock() - State.LastPass > 1.5) then
        for _, op in ipairs(Players:GetPlayers()) do
            if op ~= LocalPlayer and op.Team ~= LocalPlayer.Team and op.Character and op.Character:FindFirstChild("HumanoidRootPart") then
                if (op.Character.HumanoidRootPart.Position - hrp.Position).Magnitude <= Config.PassRange then
                    State.LastPass = os.clock()
                    pcall(bc.Pass, bc)
                    break
                end
            end
        end
    end

    if ball then
        local onPlr = ball:FindFirstChild("OnPlayer") and ball.OnPlayer.Value == true
        local carrierChar = ball:FindFirstChild("Char") and ball.Char.Value
        local carrierPlr = carrierChar and Players:GetPlayerFromCharacter(carrierChar)

        if Config.TouchPickupBoost and not onPlr and not hasBall and type(firetouchinterest) == "function" then
            if (ball.Position - hrp.Position).Magnitude <= 10 then
                pcall(function()
                    firetouchinterest(hrp, ball, 0)
                    firetouchinterest(hrp, ball, 1)
                end)
            end
        end

        -- Auto Steal via official BallController:Slide (>=3.1s cooldown)
        if Config.AutoSteal and not hasBall and onPlr and carrierPlr and carrierPlr.Team ~= LocalPlayer.Team then
            local cHrp = carrierChar:FindFirstChild("HumanoidRootPart")
            if cHrp then
                local d = (cHrp.Position - hrp.Position).Magnitude
                if d <= Config.StealRange and bc and type(bc.Slide) == "function" and (os.clock() - State.LastSlide > 3.1) then
                    State.LastSlide = os.clock()
                    pcall(bc.Slide, bc)
                elseif Config.AutoChaseBall and os.clock() - State.LastMoveTick > 0.12 then
                    State.LastMoveTick = os.clock()
                    hum:MoveTo(cHrp.Position)
                end
            end
        elseif Config.AutoChaseBall and not hasBall and (not carrierPlr or carrierPlr.Team ~= LocalPlayer.Team) then
            if os.clock() - State.LastMoveTick > 0.12 then
                State.LastMoveTick = os.clock()
                hum:MoveTo(ball.Position)
            end
        end

        -- Auto GK Save & Dive via official GoalieController:Dive
        local isGoalie = vals:FindFirstChild("Goalie") and vals.Goalie.Value == true
        local inPen = vals:FindFirstChild("IsInPenalty") and vals.IsInPenalty.Value == true
        if Config.AutoGK and (isGoalie or inPen) then
            if Config.GKAutoClear and hasBall and (os.clock() - State.LastShoot > 1.0) then
                State.LastShoot = os.clock()
                local sp = Workspace:FindFirstChild("BallSpawn")
                local dir = ((sp and sp.Position or Vector3.new(38, 9, -49)) - hrp.Position).Unit + Vector3.new(0, 0.65, 0)
                H.FireRE("BallService", "GoalieShoot", 230, nil, nil, dir)
            elseif not onPlr and (ball.Position - hrp.Position).Magnitude <= Config.GKRange and ball.AssemblyLinearVelocity.Magnitude > 22 then
                local ownGoal = H.GetOwnGoalPos()
                if (ball.Position - ownGoal).Magnitude < Config.GKRange then
                    if os.clock() - State.LastMoveTick > 0.1 then
                        State.LastMoveTick = os.clock()
                        hum:MoveTo(Vector3.new(ownGoal.X, hrp.Position.Y, math.clamp(ball.Position.Z, ownGoal.Z - 20, ownGoal.Z + 20)))
                    end
                    local gc = H.GetGoalieController()
                    if (ball.Position - hrp.Position).Magnitude <= 35 and gc and type(gc.Dive) == "function" and (os.clock() - State.LastDive > 3.1) then
                        State.LastDive = os.clock()
                        pcall(gc.Dive, gc)
                    end
                end
            end
        end
    end
end))

-- Throttled Loop (KPI, Abilities, Flow/Awk, Spins, Teams, Rewards)
task.spawn(function()
    while State.Running do
        task.wait(0.5)
        local style = tostring(H.GetStat("PlayerStats", "Style", "Isagi"))
        local flow = tostring(H.GetStat("PlayerStats", "Flow", "Puzzle"))
        local money = H.GetStat("ProfileStats", "Money", 0)
        local sSpins = tostring(H.GetStat("ProfileStats", "Spins", 0))
        local fSpins = tostring(H.GetStat("ProfileStats", "FlowSpins", 0))
        local gv = ReplicatedStorage:FindFirstChild("GameValues")
        local mState = gv and gv:FindFirstChild("State") and tostring(gv.State.Value) or "Lobby"
        local gF = ReplicatedStorage:FindFirstChild("Goals")
        local scHome = gF and gF:FindFirstChild("Home") and tostring(gF.Home.Value) or "0"
        local scAway = gF and gF:FindFirstChild("Away") and tostring(gF.Away.Value) or "0"
        local tName = LocalPlayer.Team and LocalPlayer.Team.Name or "Visitor"

        kpi:Update({
            Style = style,
            Cash  = "$" .. H.Fmt(money),
            Spins = sSpins .. " / " .. fSpins,
            Match = mState .. " (" .. scHome .. "-" .. scAway .. ")",
        })

        if Config.AutoFlow then
            local fBar = tonumber(H.GetStat("PlayerStats", "FlowBar", 0)) or 0
            local inFlow = H.GetStat("PlayerStats", "InFlow", false)
            if fBar >= 100 and not inFlow then
                H.FireRE("FlowService", "Activate")
            end
        end
        if Config.AutoAwakening then
            local aBar = tonumber(H.GetStat("PlayerStats", "AwakeningBar", 0)) or 0
            local inAwk = H.GetStat("PlayerStats", "InAwakening", false)
            if aBar >= 99 and not inAwk then
                local ac = H.GetAwakeningController()
                if ac and type(ac.Awakening) == "function" then pcall(ac.Awakening, ac) end
            end
        end

        if (Config.AutoAbility1 or Config.AutoAbility2 or Config.AutoAbility3) and tName ~= "Visitor" and mState == "Playing" and (os.clock() - State.LastAbility > 1.5) then
            local kickoffBlocked = Workspace:GetAttribute("KickoffAbilityBlocked")
            if not kickoffBlocked then
                State.LastAbility = os.clock()
                if Config.AutoAbility1 then H.FireRE("AbilityService", "Ability", "AbilityOne") end
                if Config.AutoAbility2 then H.FireRE("AbilityService", "Ability", "AbilityTwo") end
                if Config.AutoAbility3 then H.FireRE("AbilityService", "Ability", "AbilityThree") end
            end
        end

        if Config.AutoSpinStyle and (os.clock() - State.LastStyleSpin > 1.2) then
            State.LastStyleSpin = os.clock()
            if style == Config.TargetStyle then
                Config.AutoSpinStyle = false
                Window:Notify({ Title = "Style Unlocked!", Content = "Rolled target Style: " .. style, Duration = 6 })
            else
                local ok, res = H.SpinStyleOnce(Config.StyleSpinMode)
                if not ok or not res then
                    Config.AutoSpinStyle = false
                    Window:Notify({ Title = "Style Spin Stopped", Content = tostring(res), Duration = 4 })
                end
            end
        end

        if Config.AutoSpinFlow and (os.clock() - State.LastFlowSpin > 1.2) then
            State.LastFlowSpin = os.clock()
            if flow == Config.TargetFlow then
                Config.AutoSpinFlow = false
                Window:Notify({ Title = "Flow Unlocked!", Content = "Rolled target Flow: " .. flow, Duration = 6 })
            else
                local ok, res = H.SpinFlowOnce(Config.FlowSpinMode)
                if not ok or not res then
                    Config.AutoSpinFlow = false
                    Window:Notify({ Title = "Flow Spin Stopped", Content = tostring(res), Duration = 4 })
                end
            end
        end

        if Config.AutoSpinWheel and (os.clock() - State.LastWheelSpin > 2.5) then
            State.LastWheelSpin = os.clock()
            local wSpins = tonumber(H.GetStat("ProfileStats", "SpinwheelSpins", 0)) or 0
            if wSpins > 0 then H.InvokeRF("SpinwheelService", "Spin") end
            H.InvokeRF("WheelOfIsagiService", "Spin")
        end

        if Config.AutoJoinTeam and tName == "Visitor" and (os.clock() - State.LastTeamTry > 2.5) then
            State.LastTeamTry = os.clock()
            H.FireRE("TeamService", "Select", Config.TeamChoice, Config.PositionChoice)
        end

        if Config.AutoClaimRewards and (os.clock() - State.LastRewardTry > 10) then
            State.LastRewardTry = os.clock()
            H.InvokeRF("DailyRewardsService", "Redeem")
            H.InvokeRF("QuestsService", "CompleteNELQuest")
            for _, srv in ipairs({ "Quests3v3Service", "BattlepassEventService", "EasterQuestsService", "WheelOfIsagiQuestsService" }) do
                H.InvokeRF(srv, "ClaimAll")
            end
        end
    end
end)

-- Zero-Lag Cached FPS-Style ESP Loop (Ball, Players, Goals)
task.spawn(function()
    local guiParent = LocalPlayer:FindFirstChildOfClass("PlayerGui") or Workspace
    local folder = Instance.new("Folder")
    folder.Name = "VXNQR_BLR_ESP"
    folder.Parent = guiParent
    State.EspFolder = folder

    local hlParent = (type(gethui) == "function" and gethui()) or game:GetService("CoreGui") or Workspace
    local hlFolder = Instance.new("Folder")
    hlFolder.Name = "VXNQR_BLR_HL"
    hlFolder.Parent = hlParent
    State.HlFolder = hlFolder

    local espCache = {}
    local espGen = 0

    local function clearEsp()
        for k, entry in pairs(espCache) do
            if entry.bb then pcall(function() entry.bb:Destroy() end) end
            if entry.hl then pcall(function() entry.hl:Destroy() end) end
            espCache[k] = nil
        end
    end

    local function upsertTag(adornee, text, col, targetModel, hlCountRef)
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
            end
            return
        end

        local bb = Instance.new("BillboardGui")
        bb.Adornee = adornee
        bb.Size = UDim2.fromOffset(220, 32)
        bb.StudsOffset = Vector3.new(0, 3.2, 0)
        bb.AlwaysOnTop = true
        bb.MaxDistance = 5000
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
        task.wait(0.8)
        local anyEsp = Config.BallESP or Config.PlayerESP or Config.GoalESP
        if not anyEsp then
            if State.HadAnyEsp then clearEsp() State.HadAnyEsp = false end
            continue
        end
        State.HadAnyEsp = true
        local _, hrp = H.GetChar()
        if not hrp then continue end
        espGen += 1
        local hlCount = { n = 0 }

        if Config.BallESP then
            local ball = H.GetBall()
            if ball then
                local d = math.floor((ball.Position - hrp.Position).Magnitude)
                local carrier = ball:FindFirstChild("Char") and ball.Char.Value
                local cTxt = carrier and tostring(carrier.Name) or "Free"
                upsertTag(ball, "BALL [" .. cTxt .. " | " .. d .. "m]", Color3.fromRGB(250, 204, 21), ball, hlCount)
            end
        end

        if Config.PlayerESP then
            for _, pl in ipairs(Players:GetPlayers()) do
                if pl ~= LocalPlayer and pl.Character and pl.Character:FindFirstChild("Head") then
                    local d = math.floor((pl.Character.Head.Position - hrp.Position).Magnitude)
                    local st = pl:FindFirstChild("PlayerStats") and pl.PlayerStats:FindFirstChild("Style") and pl.PlayerStats.Style.Value or "?"
                    local col = (pl.Team and pl.Team.Name == "Home") and Color3.fromRGB(56, 189, 248)
                        or ((pl.Team and pl.Team.Name == "Away") and Color3.fromRGB(248, 113, 113) or Color3.fromRGB(163, 230, 53))
                    upsertTag(pl.Character.Head, pl.Name .. " [" .. tostring(st) .. " | " .. d .. "m]", col, pl.Character, hlCount)
                end
            end
        end

        if Config.GoalESP then
            local goals = Workspace:FindFirstChild("Goals")
            if goals then
                for _, gn in ipairs({ "Home", "Away" }) do
                    local gp = goals:FindFirstChild(gn)
                    if gp and gp:IsA("BasePart") then
                        local d = math.floor((gp.Position - hrp.Position).Magnitude)
                        local col = (gn == "Home") and Color3.fromRGB(56, 189, 248) or Color3.fromRGB(248, 113, 113)
                        upsertTag(gp, gn .. " Goal [" .. d .. "m]", col, nil, hlCount)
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

Window:OnUnload(function()
    State.Running = false
    local sc = H.GetStatesController()
    if sc then sc.SpeedBoost = 0 end
    for _, c in ipairs(State.Connections) do pcall(function() c:Disconnect() end) end
    if State.EspFolder then pcall(function() State.EspFolder:Destroy() end) end
    if State.HlFolder then pcall(function() State.HlFolder:Destroy() end) end
    local char = LocalPlayer.Character
    local chb = char and char:FindFirstChild("Hitbox")
    if chb and State.SavedCharHitbox then chb.Size = State.SavedCharHitbox end
end)

if type(getgenv) == "function" then
    getgenv().VXNQR_BLR_STOP = function()
        pcall(function() Window:Destroy() end)
    end
end

Window:Notify({
    Title = "VXNQR HUB  |  Blue Lock: Rivals",
    Content = "Anti-kick safe build loaded (" .. #STYLE_LIST .. " styles, " .. #FLOW_LIST .. " flows).",
    Duration = 4,
})

return Window
