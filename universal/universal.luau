--[[
    VXNQR HUB - Universal Fallback Module
    Works cleanly across any Roblox experience when no dedicated game script matches.
    Supports both Loader context invocation and standalone execution.
]]

local ctx = ...
if type(ctx) ~= "table" then
    if _G.__VxnqrCleanup then
        pcall(_G.__VxnqrCleanup)
    end
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local MarketplaceService = game:GetService("MarketplaceService")
local SoundService = game:GetService("SoundService")
local TeleportService = game:GetService("TeleportService")
local VirtualUser = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
    Players.PlayerAdded:Wait()
    LocalPlayer = Players.LocalPlayer
end

local ConfigMeta = (type(ctx) == "table" and ctx.Config) or {
    HubName = "VXNQR HUB",
    RepoBase = "https://raw.githubusercontent.com/verseplayzxd-droid/vxnqr-hub/main",
    CustomPfp = "assets/vxnqr_pfp.png",
}

local function loadStandalone(relPath)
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

local UILib = (type(ctx) == "table" and ctx.UI) or loadStandalone("core/ui.luau")
local IconsMod = (type(ctx) == "table" and ctx.Icons) or loadStandalone("core/icons.luau")
if not UILib then
    warn("[VXNQR HUB] Could not load core/ui.luau")
    return
end

local ExperienceName = (type(ctx) == "table" and ctx.Route and ctx.Route.ExperienceName) or nil
if not ExperienceName then
    local ok, info = pcall(function()
        if type(MarketplaceService.GetProductInfoAsync) == "function" then
            return MarketplaceService:GetProductInfoAsync(game.PlaceId)
        end
        return MarketplaceService:GetProductInfo(game.PlaceId)
    end)
    ExperienceName = if ok and type(info) == "table" and type(info.Name) == "string" and info.Name ~= ""
        then info.Name
        else ("Universal (" .. tostring(game.PlaceId) .. ")")
end

local canFs = type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
local CONFIG_DIR = "VXNQRHub"
local CONFIG_PATH = CONFIG_DIR .. "/universal.json"

local function httpGetText(url)
    local req = (type(request) == "function" and request)
        or (type(http_request) == "function" and http_request)
        or (syn and type(syn.request) == "function" and syn.request)
    if req then
        local ok, res = pcall(req, { Url = url, Method = "GET" })
        if ok and type(res) == "table" and res.StatusCode == 200 and type(res.Body) == "string" then
            return res.Body
        end
    end
    local ok2, body = pcall(game.HttpGet, game, url)
    if ok2 and type(body) == "string" then
        return body
    end
    return nil
end

local Env = {
    Unloaded = false,
    Connections = {},
    Restore = {},
}

local function track(conn)
    if conn then table.insert(Env.Connections, conn) end
    return conn
end

local function onUnload(fn)
    table.insert(Env.Restore, fn)
end

local function getRoot()
    local char = LocalPlayer.Character
    if not char then return nil, nil end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    if hum and hum.Health > 0 and root and root:IsA("BasePart") then
        return root, hum
    end
    return nil, nil
end

local State = {
    PlayerEsp = false,
    EspTeamCheck = false,
    EspLabels = true,
    CustomFovEnabled = false,
    CustomFov = 70,
    UnlockZoom = false,
    Fullbright = false,
    PotatoMode = false,

    WalkSpeedEnabled = false,
    WalkSpeed = 24,
    JumpPowerEnabled = false,
    JumpPower = 55,
    InfiniteJump = false,
    FlyEnabled = false,
    FlySpeed = 70,
    Noclip = false,
    ClickTp = false,

    Spectating = false,
    SelectedPlayer = "",

    AntiAfk = true,
    AntiStaffEnabled = false,
    AntiStaffAction = "Warn + Pause Auto",
    UiTheme = "Aurora",
    UiTransparent = true,
    UiOpacity = 94,
    ToggleKey = "RightShift",
}

local DefaultWalkSpeed, DefaultJumpPower, DefaultFov = 16, 50, 70
local DefaultMaxZoom = LocalPlayer.CameraMaxZoomDistance
do
    local _, hum = getRoot()
    if hum then
        DefaultWalkSpeed = hum.WalkSpeed
        DefaultJumpPower = hum.JumpPower
    end
    local cam = workspace.CurrentCamera
    if cam then DefaultFov = cam.FieldOfView end
end

local DefaultLighting = nil
local function setFullbright(on)
    if on then
        if not DefaultLighting then
            DefaultLighting = {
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
    elseif DefaultLighting then
        Lighting.Brightness = DefaultLighting.Brightness
        Lighting.ClockTime = DefaultLighting.ClockTime
        Lighting.Ambient = DefaultLighting.Ambient
        Lighting.OutdoorAmbient = DefaultLighting.OutdoorAmbient
        if not State.PotatoMode then
            Lighting.GlobalShadows = DefaultLighting.GlobalShadows
        end
    end
end

local PotatoSaved = {}
local PotatoShadows, PotatoQuality = nil, nil
local function setPotatoMode(on)
    if on then
        if PotatoShadows == nil then PotatoShadows = Lighting.GlobalShadows end
        Lighting.GlobalShadows = false
        pcall(function()
            local rs = settings():GetService("RenderSettings")
            if PotatoQuality == nil then PotatoQuality = rs.QualityLevel end
            rs.QualityLevel = Enum.QualityLevel.Level01
        end)
        for _, inst in ipairs(Lighting:GetChildren()) do
            if inst:IsA("PostEffect") and PotatoSaved[inst] == nil then
                PotatoSaved[inst] = inst.Enabled
                inst.Enabled = false
            end
        end
        for _, inst in ipairs(workspace:GetDescendants()) do
            if inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Beam") or inst:IsA("Sparkles") then
                if PotatoSaved[inst] == nil then PotatoSaved[inst] = inst.Enabled end
                inst.Enabled = false
            end
        end
    else
        for inst, prev in pairs(PotatoSaved) do
            if inst and inst.Parent then pcall(function() inst.Enabled = prev end) end
        end
        table.clear(PotatoSaved)
        if PotatoShadows ~= nil and not State.Fullbright then Lighting.GlobalShadows = PotatoShadows end
        PotatoShadows = nil
        if PotatoQuality ~= nil then
            pcall(function() settings():GetService("RenderSettings").QualityLevel = PotatoQuality end)
            PotatoQuality = nil
        end
    end
end

local NoclipSaved = {}
local function restoreNoclip()
    for part, prev in pairs(NoclipSaved) do
        if part and part.Parent and part:IsA("BasePart") then
            pcall(function() part.CanCollide = prev end)
        end
    end
    table.clear(NoclipSaved)
end

local function restoreFly()
    local root, hum = getRoot()
    if root then
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
    end
    if hum then hum.PlatformStand = false end
end

local EspFolder = workspace:FindFirstChild("__VxnqrUniversalEsp")
if EspFolder then EspFolder:Destroy() end
EspFolder = Instance.new("Folder")
EspFolder.Name = "__VxnqrUniversalEsp"
EspFolder.Parent = workspace

local EspGui = Instance.new("ScreenGui")
EspGui.Name = "__VxnqrUniversalTags"
EspGui.ResetOnSpawn = false
EspGui.IgnoreGuiInset = true
EspGui.Parent = (type(gethui) == "function" and gethui()) or game:GetService("CoreGui")

if IconsMod and type(IconsMod.PreloadAtlas) == "function" then
    pcall(IconsMod.PreloadAtlas, ConfigMeta.RepoBase or "")
end

local Window = UILib.CreateWindow({
    Title = ConfigMeta.HubName or "VXNQR HUB",
    Author = ExperienceName,
    TagText = ExperienceName,
    Icon = "compass",
    Theme = State.UiTheme,
    Transparent = State.UiTransparent,
    Opacity = State.UiOpacity,
    DeferShow = true,
    CustomPfp = ConfigMeta.CustomPfp,
    RepoBase = ConfigMeta.RepoBase,
    Icons = IconsMod,
})

local function notify(title, content, dur)
    if not Env.Unloaded then
        Window:Notify({ Title = title, Content = content, Duration = dur or 3.5 })
    end
end

local function hopServer(lowestFirst)
    local cursor = ""
    local bestSrv = nil
    local openList = {}
    for _ = 1, 3 do
        local url = `https://games.roblox.com/v1/games/{game.PlaceId}/servers/Public?sortOrder=Asc&limit=100`
        if cursor ~= "" then url = url .. "&cursor=" .. HttpService:UrlEncode(cursor) end
        local raw = httpGetText(url)
        if not raw then break end
        local ok, parsed = pcall(HttpService.JSONDecode, HttpService, raw)
        if not (ok and type(parsed) == "table" and type(parsed.data) == "table") then break end
        for _, srv in ipairs(parsed.data) do
            if type(srv) == "table" and type(srv.id) == "string" and srv.id ~= game.JobId then
                local p = srv.playing or 0
                local mp = srv.maxPlayers or 99
                if p > 0 and p < mp then
                    table.insert(openList, srv)
                    if not bestSrv or p < (bestSrv.playing or 999) then bestSrv = srv end
                    if lowestFirst and p <= 2 then break end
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
    else
        notify("Server hop", "No open alternative server found", 3)
    end
end

local UI = {}
local function applySpectate()
    local cam = workspace.CurrentCamera
    if not cam then return end
    if State.Spectating and State.SelectedPlayer ~= "" then
        local target = Players:FindFirstChild(State.SelectedPlayer)
        local hum = target and target.Character and target.Character:FindFirstChildOfClass("Humanoid")
        if hum then
            cam.CameraSubject = hum
            return
        end
    end
    local _, myHum = getRoot()
    if myHum then cam.CameraSubject = myHum end
end

onUnload(function()
    local _, hum = getRoot()
    if hum then
        hum.WalkSpeed = DefaultWalkSpeed
        hum.JumpPower = DefaultJumpPower
    end
    local cam = workspace.CurrentCamera
    if cam then
        if State.CustomFovEnabled then cam.FieldOfView = DefaultFov end
        if hum then cam.CameraSubject = hum end
    end
    LocalPlayer.CameraMaxZoomDistance = DefaultMaxZoom
    setFullbright(false)
    setPotatoMode(false)
    restoreNoclip()
    restoreFly()
    if EspFolder.Parent then EspFolder:Destroy() end
    if EspGui.Parent then EspGui:Destroy() end
end)

-- Build V2 Bento UI Tabs
local KpiVisuals = nil
do
    local tab = Window:Tab({ Title = "Visuals", Icon = "eye", Category = "Core" })
    KpiVisuals = tab:Stats({
        { Key = "Game", Label = "EXPERIENCE", Value = ExperienceName, Sub = "Universal Mode", Color = "Accent" },
        { Key = "Players", Label = "PLAYERS", Value = tostring(#Players:GetPlayers()), Sub = "Live in server" },
        { Key = "Fov", Label = "CAMERA FOV", Value = tostring(math.round(DefaultFov)), Sub = "Default zoom" },
        { Key = "State", Label = "STATUS", Value = "Ready", Sub = "No dedicated module", Color = "Success" },
    })
    local colL, colR = tab:Columns(2)
    local sec = colL:Section({ Title = "Player ESP", Opened = true })
    UI.PlayerEsp = sec:Toggle({ Title = "Player ESP", Desc = "Renders 3D outlines and info tags up to 28 players", Value = State.PlayerEsp, Callback = function(v) State.PlayerEsp = v end })
    UI.EspTeamCheck = sec:Toggle({ Title = "Team check", Desc = "Skips players on the same team", Value = State.EspTeamCheck, Callback = function(v) State.EspTeamCheck = v end })
    UI.EspLabels = sec:Toggle({ Title = "Show player tags", Desc = "Displays name, health, and distance", Value = State.EspLabels, Callback = function(v) State.EspLabels = v end })

    sec = colR:Section({ Title = "Camera & World", Opened = true })
    UI.CustomFovEnabled = sec:Toggle({
        Title = "Custom camera FOV",
        Value = State.CustomFovEnabled,
        Callback = function(v)
            State.CustomFovEnabled = v
            local cam = workspace.CurrentCamera
            if cam then cam.FieldOfView = if v then State.CustomFov else DefaultFov end
        end,
    })
    UI.CustomFov = sec:Slider({
        Title = "Field of view",
        Step = 1,
        Value = { Min = 35, Max = 115, Default = State.CustomFov },
        Callback = function(v)
            State.CustomFov = v
            if State.CustomFovEnabled then
                local cam = workspace.CurrentCamera
                if cam then cam.FieldOfView = v end
            end
        end,
    })
    UI.UnlockZoom = sec:Toggle({
        Title = "Unlock max camera zoom",
        Value = State.UnlockZoom,
        Callback = function(v)
            State.UnlockZoom = v
            LocalPlayer.CameraMaxZoomDistance = if v then 600 else DefaultMaxZoom
        end,
    })
    UI.Fullbright = sec:Toggle({
        Title = "Fullbright",
        Desc = "Brightens dark areas without breaking scene restore",
        Value = State.Fullbright,
        Callback = function(v) State.Fullbright = v setFullbright(v) end,
    })
    UI.PotatoMode = sec:Toggle({
        Title = "Potato FPS mode",
        Desc = "Disables heavy particles, shadows, and post-FX",
        Value = State.PotatoMode,
        Callback = function(v) State.PotatoMode = v setPotatoMode(v) end,
    })
end

do
    local tab = Window:Tab({ Title = "Movement", Icon = "zap", Category = "Core" })
    local colL, colR = tab:Columns(2)
    local sec = colL:Section({ Title = "Walk & Jump", Opened = true })
    UI.WalkSpeedEnabled = sec:Toggle({
        Title = "Custom walk speed",
        Value = State.WalkSpeedEnabled,
        Callback = function(v)
            State.WalkSpeedEnabled = v
            local _, hum = getRoot()
            if hum then hum.WalkSpeed = if v then State.WalkSpeed else DefaultWalkSpeed end
        end,
    })
    UI.WalkSpeed = sec:Slider({
        Title = "Walk speed",
        Step = 1,
        Value = { Min = 16, Max = 150, Default = State.WalkSpeed },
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
            if hum then hum.JumpPower = if v then State.JumpPower else DefaultJumpPower end
        end,
    })
    UI.JumpPower = sec:Slider({
        Title = "Jump power",
        Step = 1,
        Value = { Min = 50, Max = 220, Default = State.JumpPower },
        Callback = function(v)
            State.JumpPower = v
            if State.JumpPowerEnabled then
                local _, hum = getRoot()
                if hum then hum.JumpPower = v end
            end
        end,
    })
    UI.InfiniteJump = sec:Toggle({ Title = "Infinite jump", Value = State.InfiniteJump, Callback = function(v) State.InfiniteJump = v end })

    sec = colR:Section({ Title = "Flight & Phase", Opened = true })
    UI.FlyEnabled = sec:Toggle({
        Title = "Fly (WASD and Space/Ctrl)",
        Value = State.FlyEnabled,
        Callback = function(v) State.FlyEnabled = v if not v then restoreFly() end end,
    })
    UI.FlySpeed = sec:Slider({ Title = "Fly speed", Step = 5, Value = { Min = 20, Max = 220, Default = State.FlySpeed }, Callback = function(v) State.FlySpeed = v end })
    UI.Noclip = sec:Toggle({
        Title = "Noclip",
        Value = State.Noclip,
        Callback = function(v) State.Noclip = v if not v then restoreNoclip() end end,
    })
    UI.ClickTp = sec:Toggle({ Title = "Ctrl + Click teleport", Desc = "Hold Left Control and click to teleport cleanly", Value = State.ClickTp, Callback = function(v) State.ClickTp = v end })
end

do
    local tab = Window:Tab({ Title = "Players", Icon = "user", Category = "Social" })
    local sec = tab:Section({ Title = "Player Target", Opened = true })
    local function getPlayerNames()
        local list = {}
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then table.insert(list, plr.Name) end
        end
        table.sort(list)
        if #list == 0 then table.insert(list, "None") end
        return list
    end
    local names = getPlayerNames()
    State.SelectedPlayer = if names[1] ~= "None" then names[1] else ""
    UI.SelectedPlayer = sec:Dropdown({
        Title = "Target player",
        Values = names,
        Value = names[1],
        Callback = function(v)
            State.SelectedPlayer = if v == "None" then "" else v
            if State.Spectating then applySpectate() end
        end,
    })
    UI.Spectating = sec:Toggle({
        Title = "Spectate player",
        Value = State.Spectating,
        Callback = function(v) State.Spectating = v applySpectate() end,
    })
    sec:Button({
        Title = "Teleport to player",
        Primary = true,
        Callback = function()
            local tgt = State.SelectedPlayer ~= "" and Players:FindFirstChild(State.SelectedPlayer)
            local tRoot = tgt and tgt.Character and tgt.Character:FindFirstChild("HumanoidRootPart")
            local myRoot = getRoot()
            if myRoot and tRoot then
                myRoot.AssemblyLinearVelocity = Vector3.zero
                myRoot.CFrame = tRoot.CFrame * CFrame.new(0, 2, 3)
            else
                notify("Teleport failed", "Selected player character is not loaded", 2.5)
            end
        end,
    })
end

local function disableAll()
    UI.PlayerEsp:Set(false)
    UI.FlyEnabled:Set(false)
    UI.Noclip:Set(false)
    UI.Spectating:Set(false)
    UI.ClickTp:Set(false)
    UI.Fullbright:Set(false)
    UI.PotatoMode:Set(false)
end

local function cleanup()
    if Env.Unloaded then return end
    Env.Unloaded = true
    for _, fn in ipairs(Env.Restore) do pcall(fn) end
    for _, c in ipairs(Env.Connections) do pcall(function() c:Disconnect() end) end
    table.clear(Env.Connections)
    Window:Destroy()
    _G.__VxnqrCleanup = nil
end
_G.__VxnqrCleanup = cleanup

do
    local tab = Window:Tab({ Title = "Settings", Icon = "settings", Category = "System" })
    local colL, colR = tab:Columns(2)
    local sec = colL:Section({ Title = "Protection & Server", Opened = true })
    UI.AntiAfk = sec:Toggle({ Title = "Anti AFK", Desc = "Prevents 20-minute idle disconnect", Value = State.AntiAfk, Callback = function(v) State.AntiAfk = v end })
    UI.AntiStaffEnabled = sec:Toggle({ Title = "Anti-staff guard", Value = State.AntiStaffEnabled, Callback = function(v) State.AntiStaffEnabled = v end })
    UI.AntiStaffAction = sec:Dropdown({ Title = "Staff action", Values = { "Warn + Pause Auto", "Auto Server Hop", "Notify Only" }, Value = State.AntiStaffAction, Callback = function(v) State.AntiStaffAction = v end })
    local jobInput = ""
    sec:Input({ Title = "Target JobId", Placeholder = "Paste JobId", Value = "", Callback = function(t) jobInput = string.match(tostring(t), "^%s*(.-)%s*$") or "" end })
    sec:Button({
        Title = "Copy current JobId",
        Callback = function()
            if type(setclipboard) == "function" then
                setclipboard(game.JobId)
                notify("JobId copied", string.sub(game.JobId, 1, 18), 2.5)
            else
                notify("JobId", game.JobId, 4)
            end
        end,
    })
    sec:Button({
        Title = "Join entered JobId",
        Callback = function()
            if jobInput ~= "" then TeleportService:TeleportToPlaceInstance(game.PlaceId, jobInput, LocalPlayer) end
        end,
    })
    sec:Button({ Title = "Server hop (lowest players)", Primary = true, Callback = function() task.spawn(hopServer, true) end })
    sec:Button({ Title = "Server hop (random open)", Callback = function() task.spawn(hopServer, false) end })
    sec:Button({ Title = "Rejoin server", Callback = function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer) end })

    sec = colR:Section({ Title = "Interface & Config", Opened = true })
    UI.UiTheme = sec:Dropdown({
        Title = "Theme",
        Values = { "Aurora", "CrimsonNoir", "CyberCobalt", "SakuraPlum", "JadeForest", "AmethystDusk" },
        Value = State.UiTheme,
        Callback = function(v) State.UiTheme = v Window:SetTheme(v) end,
    })
    UI.UiTransparent = sec:Toggle({ Title = "Frosted transparency", Value = State.UiTransparent, Callback = function(v) State.UiTransparent = v Window:ToggleTransparency(v) end })
    UI.UiOpacity = sec:Slider({ Title = "Glass visibility (%)", Step = 2, Value = { Min = 40, Max = 100, Default = State.UiOpacity }, Callback = function(v) State.UiOpacity = v Window:SetOpacity(v) end })
    UI.ToggleKey = sec:Keybind({
        Title = "Window keybind",
        Value = State.ToggleKey,
        Callback = function(k)
            State.ToggleKey = k
            local kc = Enum.KeyCode[k]
            if kc then Window:SetToggleKey(kc) end
        end,
    })

    local function serialize()
        return HttpService:JSONEncode({
            PlayerEsp = State.PlayerEsp, EspTeamCheck = State.EspTeamCheck, EspLabels = State.EspLabels,
            CustomFovEnabled = State.CustomFovEnabled, CustomFov = State.CustomFov, UnlockZoom = State.UnlockZoom,
            Fullbright = State.Fullbright, PotatoMode = State.PotatoMode, WalkSpeedEnabled = State.WalkSpeedEnabled,
            WalkSpeed = State.WalkSpeed, JumpPowerEnabled = State.JumpPowerEnabled, JumpPower = State.JumpPower,
            InfiniteJump = State.InfiniteJump, FlySpeed = State.FlySpeed, ClickTp = State.ClickTp,
            AntiAfk = State.AntiAfk, AntiStaffEnabled = State.AntiStaffEnabled, AntiStaffAction = State.AntiStaffAction,
            UiTheme = State.UiTheme, UiTransparent = State.UiTransparent, UiOpacity = State.UiOpacity, ToggleKey = State.ToggleKey,
        })
    end
    local function applyData(d)
        if type(d) ~= "table" then return end
        if d.PlayerEsp ~= nil then UI.PlayerEsp:Set(d.PlayerEsp) end
        if d.EspTeamCheck ~= nil then UI.EspTeamCheck:Set(d.EspTeamCheck) end
        if d.EspLabels ~= nil then UI.EspLabels:Set(d.EspLabels) end
        if d.CustomFovEnabled ~= nil then UI.CustomFovEnabled:Set(d.CustomFovEnabled) end
        if d.CustomFov then UI.CustomFov:Set(d.CustomFov) end
        if d.UnlockZoom ~= nil then UI.UnlockZoom:Set(d.UnlockZoom) end
        if d.Fullbright ~= nil then UI.Fullbright:Set(d.Fullbright) end
        if d.PotatoMode ~= nil then UI.PotatoMode:Set(d.PotatoMode) end
        if d.WalkSpeedEnabled ~= nil then UI.WalkSpeedEnabled:Set(d.WalkSpeedEnabled) end
        if d.WalkSpeed then UI.WalkSpeed:Set(d.WalkSpeed) end
        if d.JumpPowerEnabled ~= nil then UI.JumpPowerEnabled:Set(d.JumpPowerEnabled) end
        if d.JumpPower then UI.JumpPower:Set(d.JumpPower) end
        if d.InfiniteJump ~= nil then UI.InfiniteJump:Set(d.InfiniteJump) end
        if d.FlySpeed then UI.FlySpeed:Set(d.FlySpeed) end
        if d.ClickTp ~= nil then UI.ClickTp:Set(d.ClickTp) end
        if d.AntiAfk ~= nil then UI.AntiAfk:Set(d.AntiAfk) end
        if d.AntiStaffEnabled ~= nil then UI.AntiStaffEnabled:Set(d.AntiStaffEnabled) end
        if d.AntiStaffAction then UI.AntiStaffAction:Select(d.AntiStaffAction) end
        if d.UiTheme then UI.UiTheme:Select(d.UiTheme) end
        if d.UiOpacity then UI.UiOpacity:Set(d.UiOpacity) end
        if d.UiTransparent ~= nil then UI.UiTransparent:Set(d.UiTransparent) end
        if d.ToggleKey then UI.ToggleKey:Set(d.ToggleKey) end
    end

    sec:Button({
        Title = "Save config",
        Callback = function()
            if not canFs then notify("Save unavailable", "Executor lacks writefile", 2.5) return end
            if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder(CONFIG_DIR) then
                pcall(makefolder, CONFIG_DIR)
            end
            if pcall(writefile, CONFIG_PATH, serialize()) then
                notify("Config saved", CONFIG_PATH, 2.5)
            end
        end,
    })
    sec:Button({
        Title = "Load config",
        Callback = function()
            if not (canFs and isfile(CONFIG_PATH)) then notify("No saved config", "Save settings first", 2.5) return end
            local ok, raw = pcall(readfile, CONFIG_PATH)
            local ok2, d = ok and pcall(HttpService.JSONDecode, HttpService, raw)
            if ok2 and type(d) == "table" then
                applyData(d)
                notify("Config loaded", "Applied saved settings", 2.5)
            end
        end,
    })
    sec:Button({ Title = "Reset active toggles", Callback = function() disableAll() notify("Reset complete", "Turned off active features", 2.5) end })
    sec:Button({
        Title = "Unload hub",
        Callback = function()
            Window:Dialog({
                Title = "Unload hub",
                Content = "Stop all automation and remove VXNQR HUB?",
                ConfirmText = "Unload",
                Danger = true,
                OnConfirm = cleanup,
            })
        end,
    })
    if canFs and isfile(CONFIG_PATH) then
        local ok, raw = pcall(readfile, CONFIG_PATH)
        local ok2, d = ok and pcall(HttpService.JSONDecode, HttpService, raw)
        if ok2 and type(d) == "table" then applyData(d) end
    end
end

local function revealHub()
    pcall(function() Window:SelectTab(1) end)
    for _, dd in pairs(Window.OpenDropdowns or {}) do
        if dd and dd.Close then pcall(dd.Close, dd) end
    end
    pcall(function() Window:Reveal() end)
end
if type(ctx) == "table" and type(ctx.OnReady) == "function" then
    ctx.OnReady(revealHub)
else
    task.defer(revealHub)
end

-- Runtime Listeners (tracked cleanly)
track(LocalPlayer.Idled:Connect(function()
    if not Env.Unloaded and State.AntiAfk then
        pcall(function() VirtualUser:CaptureController() VirtualUser:ClickButton2(Vector2.new()) end)
    end
end))

track(UserInputService.JumpRequest:Connect(function()
    if not Env.Unloaded and State.InfiniteJump then
        local _, hum = getRoot()
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end))

track(UserInputService.InputBegan:Connect(function(input, gpe)
    if Env.Unloaded or gpe or not State.ClickTp then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 and UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
        local mouse = LocalPlayer:GetMouse()
        local root = getRoot()
        if root and mouse and mouse.Hit then
            root.AssemblyLinearVelocity = Vector3.zero
            root.CFrame = mouse.Hit * CFrame.new(0, 3, 0)
        end
    end
end))

track(LocalPlayer.CharacterAdded:Connect(function(char)
    local hum = char:WaitForChild("Humanoid", 10)
    if not hum or Env.Unloaded then return end
    DefaultWalkSpeed = hum.WalkSpeed
    DefaultJumpPower = hum.JumpPower
    if State.WalkSpeedEnabled then hum.WalkSpeed = State.WalkSpeed end
    if State.JumpPowerEnabled then hum.JumpPower = State.JumpPower end
end))

track(RunService.Stepped:Connect(function()
    if Env.Unloaded or not State.Noclip then return end
    local char = LocalPlayer.Character
    if not char then return end
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") and p.CanCollide then
            if NoclipSaved[p] == nil then NoclipSaved[p] = true end
            p.CanCollide = false
        end
    end
end))

track(RunService.RenderStepped:Connect(function(dt)
    if Env.Unloaded or not State.FlyEnabled then return end
    local root, hum = getRoot()
    local cam = workspace.CurrentCamera
    if not (root and hum and cam) then return end
    hum.PlatformStand = true
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero
    if UserInputService:GetFocusedTextBox() then return end
    local dir = Vector3.zero
    if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.Space) or UserInputService:IsKeyDown(Enum.KeyCode.E) then dir += Vector3.new(0, 1, 0) end
    if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.Q) then dir -= Vector3.new(0, 1, 0) end
    if dir.Magnitude > 0.01 then
        root.CFrame = root.CFrame + dir.Unit * (State.FlySpeed or 70) * math.min(dt, 0.1)
    end
end))

-- Player ESP & Staff Monitor Loop
do
    local espHL, espBB = {}, {}
    local alertedStaff, rankCache = {}, {}
    local function checkStaff(plr)
        if not State.AntiStaffEnabled or plr == LocalPlayer or alertedStaff[plr.UserId] then return end
        local isStaff, reason = false, nil
        if game.CreatorType == Enum.CreatorType.User and plr.UserId == game.CreatorId then
            isStaff, reason = true, "Creator"
        elseif game.CreatorType == Enum.CreatorType.Group and game.CreatorId > 0 then
            if rankCache[plr.UserId] == nil then
                local ok, r = pcall(plr.GetRankInGroup, plr, game.CreatorId)
                rankCache[plr.UserId] = if ok and type(r) == "number" then r else 0
            end
            if rankCache[plr.UserId] >= 100 then
                isStaff, reason = true, "Group Rank " .. tostring(rankCache[plr.UserId])
            end
        end
        if isStaff then
            alertedStaff[plr.UserId] = true
            notify("Staff detected", `{plr.DisplayName} (@{plr.Name}) - {reason}`, 5)
            if State.AntiStaffAction == "Warn + Pause Auto" then
                disableAll()
            elseif State.AntiStaffAction == "Auto Server Hop" then
                disableAll()
                task.spawn(hopServer, true)
            end
        end
    end
    track(Players.PlayerAdded:Connect(function(p) task.defer(checkStaff, p) end))

    task.spawn(function()
        while not Env.Unloaded do
            if State.AntiStaffEnabled then
                for _, plr in ipairs(Players:GetPlayers()) do checkStaff(plr) end
            end
            if KpiVisuals then
                KpiVisuals:Set("Players", tostring(#Players:GetPlayers()), "Live in server")
                KpiVisuals:Set("Fov", tostring(math.round(if State.CustomFovEnabled then State.CustomFov else DefaultFov)), if State.CustomFovEnabled then "Custom active" else "Default zoom")
            end
            if State.Fullbright then setFullbright(true) end
            if State.UnlockZoom and LocalPlayer.CameraMaxZoomDistance < 500 then
                LocalPlayer.CameraMaxZoomDistance = 600
            end

            local active = {}
            if State.PlayerEsp then
                local myRoot = getRoot()
                local count = 0
                for _, plr in ipairs(Players:GetPlayers()) do
                    if plr ~= LocalPlayer and count < 28 then
                        local sameTeam = State.EspTeamCheck and LocalPlayer.Team and plr.Team == LocalPlayer.Team
                        local char = plr.Character
                        local hrp = char and char:FindFirstChild("HumanoidRootPart")
                        local hum = char and char:FindFirstChildOfClass("Humanoid")
                        if not sameTeam and char and hrp and hum and hum.Health > 0 then
                            count += 1
                            active[char] = true
                            local hl = espHL[char]
                            if not hl then
                                hl = Instance.new("Highlight")
                                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                                hl.FillColor = Color3.fromRGB(56, 189, 248)
                                hl.OutlineColor = Color3.fromRGB(224, 242, 254)
                                hl.FillTransparency = 0.72
                                hl.OutlineTransparency = 0.1
                                hl.Adornee = char
                                hl.Parent = EspFolder
                                espHL[char] = hl
                            end
                            if State.EspLabels then
                                local bb = espBB[char]
                                if not bb then
                                    bb = Instance.new("BillboardGui")
                                    bb.Size = UDim2.fromOffset(170, 34)
                                    bb.StudsOffset = Vector3.new(0, 3.8, 0)
                                    bb.AlwaysOnTop = true
                                    bb.MaxDistance = 1200
                                    bb.Adornee = hrp
                                    bb.Parent = EspGui
                                    local txt = Instance.new("TextLabel")
                                    txt.Name = "Label"
                                    txt.Size = UDim2.fromScale(1, 1)
                                    txt.BackgroundTransparency = 1
                                    txt.Font = Enum.Font.BuilderSansMedium
                                    txt.TextSize = 12
                                    txt.TextColor3 = Color3.fromRGB(241, 245, 249)
                                    txt.Parent = bb
                                    local st = Instance.new("UIStroke")
                                    st.Thickness = 1.4
                                    st.Color = Color3.new(0, 0, 0)
                                    st.Parent = txt
                                    espBB[char] = bb
                                end
                                local dist = if myRoot then math.floor((hrp.Position - myRoot.Position).Magnitude) else 0
                                local lbl = bb:FindFirstChild("Label")
                                if lbl then
                                    lbl.Text = `{plr.DisplayName}\n{math.floor(hum.Health)} HP | {dist}m`
                                end
                            elseif espBB[char] then
                                pcall(espBB[char].Destroy, espBB[char])
                                espBB[char] = nil
                            end
                        end
                    end
                end
            end
            for char, hl in pairs(espHL) do
                if not active[char] or not char.Parent then
                    pcall(hl.Destroy, hl)
                    espHL[char] = nil
                end
            end
            for char, bb in pairs(espBB) do
                if not active[char] or not State.EspLabels or not char.Parent then
                    pcall(bb.Destroy, bb)
                    espBB[char] = nil
                end
            end
            task.wait(0.35)
        end
    end)
end
