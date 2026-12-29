--[[
    VXNQR UI v2.6 - Pure-Luau Smoked Frosted Glass UI Library
    Zero external UI dependencies, gethui()-native, zero Lighting/Camera anti-cheat triggers.
    Features: True smoked translucent glass, Anime PFP header logo, BuilderSans/RobotoMono
    Apple-clean typography, live Rainbow/Chroma animated accents + rotating border sheen, tactile click
    ripple + bounce on every interaction, animated dropdowns & tab transitions, 4-card KPI strip,
    true 2-column layout, global search bar, 10 themes, notifications, dialogs, & safe PFP reopen pill.
]]

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local REPO_BASE_DEFAULT = "https://raw.githubusercontent.com/verseplayzxd-droid/vxnqr-hub/main"

local FALLBACK_ICON_IDS = {
    crosshair = "rbxassetid://18821914323",
    farm = "rbxassetid://121484455191370",
    zap = "rbxassetid://90336395745819",
    sparkles = "rbxassetid://18821914323",
    eye = "rbxassetid://86737463322606",
    settings = "rbxassetid://10734950309",
    compass = "rbxassetid://108952102602834",
    user = "rbxassetid://18821914323",
    vxnqr = "rbxassetid://121484455191370",
}

local THEMES = {
    Rainbow = {
        Shell = Color3.fromRGB(10, 14, 24),
        Sidebar = Color3.fromRGB(7, 10, 18),
        Card = Color3.fromRGB(15, 20, 34),
        Control = Color3.fromRGB(22, 29, 48),
        Accent = Color3.fromRGB(59, 130, 246),
        AccentAlt = Color3.fromRGB(56, 189, 248),
        Stroke = Color3.fromRGB(59, 130, 246),
        Text = Color3.fromRGB(246, 248, 255),
        Muted = Color3.fromRGB(165, 178, 200),
        IsRainbow = true,
    },
    Obsidian = {
        Shell = Color3.fromRGB(10, 14, 24),
        Sidebar = Color3.fromRGB(8, 11, 19),
        Card = Color3.fromRGB(16, 21, 35),
        Control = Color3.fromRGB(22, 29, 48),
        Accent = Color3.fromRGB(59, 130, 246),
        AccentAlt = Color3.fromRGB(56, 189, 248),
        Stroke = Color3.fromRGB(59, 130, 246),
        Text = Color3.fromRGB(244, 247, 252),
        Muted = Color3.fromRGB(156, 170, 192),
    },
    Graphite = {
        Shell = Color3.fromRGB(16, 17, 22),
        Sidebar = Color3.fromRGB(12, 13, 17),
        Card = Color3.fromRGB(24, 26, 33),
        Control = Color3.fromRGB(33, 36, 46),
        Accent = Color3.fromRGB(99, 102, 241),
        AccentAlt = Color3.fromRGB(129, 140, 248),
        Stroke = Color3.fromRGB(148, 163, 184),
        Text = Color3.fromRGB(244, 245, 248),
        Muted = Color3.fromRGB(162, 170, 184),
    },
    ["Tokyo Night"] = {
        Shell = Color3.fromRGB(14, 17, 28),
        Sidebar = Color3.fromRGB(10, 13, 22),
        Card = Color3.fromRGB(20, 25, 42),
        Control = Color3.fromRGB(28, 35, 58),
        Accent = Color3.fromRGB(122, 162, 247),
        AccentAlt = Color3.fromRGB(125, 207, 255),
        Stroke = Color3.fromRGB(122, 162, 247),
        Text = Color3.fromRGB(236, 242, 255),
        Muted = Color3.fromRGB(158, 170, 210),
    },
    Nord = {
        Shell = Color3.fromRGB(20, 25, 34),
        Sidebar = Color3.fromRGB(16, 20, 28),
        Card = Color3.fromRGB(28, 35, 48),
        Control = Color3.fromRGB(38, 47, 63),
        Accent = Color3.fromRGB(136, 192, 208),
        AccentAlt = Color3.fromRGB(143, 188, 187),
        Stroke = Color3.fromRGB(136, 192, 208),
        Text = Color3.fromRGB(236, 239, 244),
        Muted = Color3.fromRGB(168, 180, 198),
    },
    Catppuccin = {
        Shell = Color3.fromRGB(19, 18, 30),
        Sidebar = Color3.fromRGB(15, 14, 24),
        Card = Color3.fromRGB(28, 26, 43),
        Control = Color3.fromRGB(38, 35, 58),
        Accent = Color3.fromRGB(180, 190, 254),
        AccentAlt = Color3.fromRGB(203, 166, 247),
        Stroke = Color3.fromRGB(180, 190, 254),
        Text = Color3.fromRGB(240, 242, 252),
        Muted = Color3.fromRGB(170, 178, 206),
    },
    Dracula = {
        Shell = Color3.fromRGB(20, 18, 28),
        Sidebar = Color3.fromRGB(15, 14, 22),
        Card = Color3.fromRGB(30, 27, 42),
        Control = Color3.fromRGB(41, 37, 56),
        Accent = Color3.fromRGB(189, 147, 249),
        AccentAlt = Color3.fromRGB(255, 121, 198),
        Stroke = Color3.fromRGB(189, 147, 249),
        Text = Color3.fromRGB(248, 248, 242),
        Muted = Color3.fromRGB(174, 180, 210),
    },
    Mint = {
        Shell = Color3.fromRGB(10, 20, 18),
        Sidebar = Color3.fromRGB(8, 15, 14),
        Card = Color3.fromRGB(16, 30, 27),
        Control = Color3.fromRGB(22, 42, 37),
        Accent = Color3.fromRGB(52, 211, 153),
        AccentAlt = Color3.fromRGB(45, 212, 191),
        Stroke = Color3.fromRGB(52, 211, 153),
        Text = Color3.fromRGB(236, 253, 245),
        Muted = Color3.fromRGB(154, 192, 178),
    },
    Jester = {
        Shell = Color3.fromRGB(22, 13, 18),
        Sidebar = Color3.fromRGB(16, 10, 14),
        Card = Color3.fromRGB(33, 20, 27),
        Control = Color3.fromRGB(45, 27, 36),
        Accent = Color3.fromRGB(244, 63, 94),
        AccentAlt = Color3.fromRGB(251, 113, 133),
        Stroke = Color3.fromRGB(244, 63, 94),
        Text = Color3.fromRGB(253, 242, 246),
        Muted = Color3.fromRGB(194, 160, 172),
    },
    Gruvbox = {
        Shell = Color3.fromRGB(24, 21, 18),
        Sidebar = Color3.fromRGB(18, 16, 14),
        Card = Color3.fromRGB(34, 30, 26),
        Control = Color3.fromRGB(46, 40, 34),
        Accent = Color3.fromRGB(250, 189, 47),
        AccentAlt = Color3.fromRGB(254, 128, 25),
        Stroke = Color3.fromRGB(250, 189, 47),
        Text = Color3.fromRGB(251, 241, 199),
        Muted = Color3.fromRGB(192, 178, 152),
    },
}

local STAT_COLORS = {
    Accent = Color3.fromRGB(96, 165, 250),
    Success = Color3.fromRGB(74, 222, 128),
    Warning = Color3.fromRGB(251, 191, 36),
    Danger = Color3.fromRGB(248, 113, 113),
    Muted = Color3.fromRGB(160, 174, 196),
    Default = Color3.fromRGB(246, 248, 255),
}

local VxnqrUI = {}

local function getSafeUiRoot()
    if RunService:IsStudio() and LocalPlayer then
        local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        if pg then return pg end
    end
    if type(gethui) == "function" then
        local ok, h = pcall(gethui)
        if ok and typeof(h) == "Instance" then
            return h
        end
    end
    return CoreGui
end

local function tw(inst, dur, props, style, dir)
    local t = TweenService:Create(
        inst,
        TweenInfo.new(dur, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out),
        props
    )
    t:Play()
    return t
end

local function applyFont(obj, familyUrl, weight, fallbackEnum)
    local ok = pcall(function()
        obj.FontFace = Font.new(familyUrl, weight or Enum.FontWeight.Medium, Enum.FontStyle.Normal)
    end)
    if not ok and fallbackEnum then
        pcall(function() obj.Font = fallbackEnum end)
    end
end

local FONT_DISPLAY = "rbxasset://fonts/families/BuilderSans.json"
local FONT_BODY = "rbxasset://fonts/families/BuilderSans.json"
local FONT_MONO = "rbxasset://fonts/families/RobotoMono.json"

local function styleDisplayFont(obj, extraBold)
    applyFont(obj, FONT_DISPLAY, extraBold and Enum.FontWeight.ExtraBold or Enum.FontWeight.Bold, Enum.Font.GothamBold)
end

local function styleBodyFont(obj, semi)
    applyFont(obj, FONT_BODY, semi and Enum.FontWeight.SemiBold or Enum.FontWeight.Medium, semi and Enum.Font.GothamMedium or Enum.Font.Gotham)
end

local function styleMonoFont(obj)
    applyFont(obj, FONT_MONO, Enum.FontWeight.Bold, Enum.Font.Code)
end

local function resolveIconAsset(Icons, iconName, repoBase)
    if type(iconName) ~= "string" or iconName == "" then
        return nil
    end
    if string.match(iconName, "^rbxassetid://") or string.match(iconName, "^rbxthumb://") then
        return iconName
    end
    if Icons and type(Icons.ResolveMaclibIcon) == "function" then
        local ok, res = pcall(Icons.ResolveMaclibIcon, iconName, repoBase)
        if ok and type(res) == "string" and res ~= "" then
            return res
        end
    end
    return FALLBACK_ICON_IDS[iconName] or "rbxassetid://18821914323"
end

local function resolveKeyCode(raw)
    if typeof(raw) == "EnumItem" and raw.EnumType == Enum.KeyCode then
        return raw
    end
    if type(raw) == "string" and raw ~= "" then
        local clean = string.match(raw, "([^%.]+)$") or raw
        local ok, kc = pcall(function() return Enum.KeyCode[clean] end)
        if ok and typeof(kc) == "EnumItem" then
            return kc
        end
    end
    return Enum.KeyCode.RightControl
end

local function toStringArray(val)
    local arr = {}
    if type(val) ~= "table" then return arr end
    local seen = {}
    for k, v in pairs(val) do
        if type(k) == "number" and type(v) == "string" then
            if not seen[v] then seen[v] = true table.insert(arr, v) end
        elseif type(k) == "string" and v == true then
            if not seen[k] then seen[k] = true table.insert(arr, k) end
        end
    end
    table.sort(arr)
    return arr
end

local function calcRounding(step)
    local s = tonumber(step) or 1
    if s >= 1 then return 0 end
    local txt = string.format("%.4f", s):gsub("0+$", ""):gsub("%.$", "")
    local dot = string.find(txt, "%.")
    return if dot then math.min(3, #txt - dot) else 0
end

local function snapSlider(raw, minV, maxV, step, prec)
    local clamped = math.clamp(tonumber(raw) or minV, minV, maxV)
    local s = tonumber(step) or 1
    if s > 0 then
        clamped = math.clamp(minV + math.floor((clamped - minV) / s + 0.5) * s, minV, maxV)
    end
    if prec <= 0 then return math.round(clamped) end
    local m = 10 ^ prec
    return math.round(clamped * m) / m
end

local function formatSliderText(val, prec, suffix)
    local txt = if prec > 0 then string.format("%." .. prec .. "f", val) else tostring(math.round(val))
    return txt .. (suffix or "")
end

-- Tactile click ripple + subtle spring bounce on every clickable element
local function attachClickFX(btn, getAccentColor)
    btn.ClipsDescendants = true
    local sc = Instance.new("UIScale")
    sc.Scale = 1
    sc.Parent = btn

    btn.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            tw(sc, 0.08, { Scale = 0.96 }, Enum.EasingStyle.Quad)

            local rip = Instance.new("Frame")
            rip.AnchorPoint = Vector2.new(0.5, 0.5)
            local relX = inp.Position.X - btn.AbsolutePosition.X
            local relY = inp.Position.Y - btn.AbsolutePosition.Y
            rip.Position = UDim2.fromOffset(relX, relY)
            rip.Size = UDim2.fromOffset(6, 6)
            rip.BackgroundColor3 = (getAccentColor and getAccentColor()) or Color3.new(1, 1, 1)
            rip.BackgroundTransparency = 0.55
            rip.BorderSizePixel = 0
            rip.ZIndex = btn.ZIndex + 2
            rip.Parent = btn
            Instance.new("UICorner", rip).CornerRadius = UDim.new(1, 0)

            local maxD = math.max(btn.AbsoluteSize.X, btn.AbsoluteSize.Y) * 2.1
            local rTw = tw(rip, 0.36, { Size = UDim2.fromOffset(maxD, maxD), BackgroundTransparency = 1 }, Enum.EasingStyle.Quint)
            rTw.Completed:Once(function() pcall(function() rip:Destroy() end) end)
        end
    end)

    btn.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            tw(sc, 0.22, { Scale = 1 }, Enum.EasingStyle.Back)
        end
    end)
end

local function makeDraggable(handle, target)
    local dragging = false
    local dragInput = nil
    local dragStart, startPos
    handle.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragInput = inp
            dragStart = inp.Position
            startPos = target.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(inp)
        if not dragging then return end
        if inp.UserInputType == Enum.UserInputType.MouseMovement then
            if not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
                dragging = false
                dragInput = nil
                return
            end
            local d = inp.Position - dragStart
            target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        elseif inp.UserInputType == Enum.UserInputType.Touch and inp == dragInput then
            local d = inp.Position - dragStart
            target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(inp)
        if inp == dragInput or inp.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
            dragInput = nil
        end
    end)
    UserInputService.WindowFocusReleased:Connect(function()
        dragging = false
        dragInput = nil
    end)
    target:GetPropertyChangedSignal("Visible"):Connect(function()
        if not target.Visible then
            dragging = false
            dragInput = nil
        end
    end)
end

local function createFloatingPill(opts)
    local pill = Instance.new("TextButton")
    pill.Name = "ReopenPill"
    pill.AutoButtonColor = false
    pill.Text = ""
    pill.Visible = false
    pill.AnchorPoint = Vector2.new(0.5, 0)
    pill.Position = UDim2.new(0.5, 0, 0, 68)
    pill.Size = UDim2.fromOffset(154, 40)
    pill.BackgroundColor3 = Color3.fromRGB(12, 16, 28)
    pill.BackgroundTransparency = 0.22
    pill.BorderSizePixel = 0
    pill.ZIndex = 50
    pill.Parent = opts.Parent
    Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

    local stroke = Instance.new("UIStroke")
    stroke.Color = opts.Accent or Color3.fromRGB(59, 130, 246)
    stroke.Thickness = 1.35
    stroke.Transparency = 0.22
    stroke.Parent = pill

    local pfpFrame = Instance.new("Frame")
    pfpFrame.Size = UDim2.fromOffset(28, 28)
    pfpFrame.Position = UDim2.new(0, 7, 0.5, -14)
    pfpFrame.BackgroundColor3 = Color3.fromRGB(22, 28, 44)
    pfpFrame.BorderSizePixel = 0
    pfpFrame.Parent = pill
    Instance.new("UICorner", pfpFrame).CornerRadius = UDim.new(1, 0)

    local pfpImg = Instance.new("ImageLabel")
    pfpImg.Size = UDim2.fromScale(1, 1)
    pfpImg.BackgroundTransparency = 1
    pfpImg.ScaleType = Enum.ScaleType.Crop
    pfpImg.Parent = pfpFrame
    Instance.new("UICorner", pfpImg).CornerRadius = UDim.new(1, 0)

    if opts.Icons and type(opts.Icons.ResolveHubLogo) == "function" then
        task.spawn(function()
            local ok, img = pcall(opts.Icons.ResolveHubLogo, opts.CustomPfp or "assets/vxnqr_pfp.png", opts.RepoBase)
            if ok and type(img) == "string" and img ~= "" then
                pfpImg.Image = img
            end
        end)
    end

    local lbl = Instance.new("TextLabel")
    lbl.BackgroundTransparency = 1
    lbl.Position = UDim2.fromOffset(42, 0)
    lbl.Size = UDim2.new(1, -60, 1, 0)
    styleDisplayFont(lbl, true)
    lbl.Text = tostring(opts.Title or "VXNQR HUB")
    lbl.TextColor3 = Color3.fromRGB(246, 248, 255)
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = pill

    local dot = Instance.new("Frame")
    dot.Size = UDim2.fromOffset(7, 7)
    dot.AnchorPoint = Vector2.new(1, 0.5)
    dot.Position = UDim2.new(1, -12, 0.5, 0)
    dot.BackgroundColor3 = Color3.fromRGB(74, 222, 128)
    dot.BorderSizePixel = 0
    dot.Parent = pill
    Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

    local dragging, dragged = false, false
    local dragInput = nil
    local dragStart, startPos
    local lastRestore = 0
    local function tryRestore()
        if dragged then return end
        local now = os.clock()
        if now - lastRestore < 0.25 then return end
        lastRestore = now
        dragging = false
        dragInput = nil
        if opts.OnRestore then
            opts.OnRestore()
        end
    end

    pill.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging, dragged = true, false
            dragInput = inp
            dragStart, startPos = inp.Position, pill.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(inp)
        if not dragging then return end
        if inp.UserInputType == Enum.UserInputType.MouseMovement then
            if not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
                dragging = false
                dragInput = nil
                return
            end
            local d = inp.Position - dragStart
            if d.Magnitude > 9 then
                dragged = true
                pill.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
            end
        elseif inp.UserInputType == Enum.UserInputType.Touch and inp == dragInput then
            local d = inp.Position - dragStart
            if d.Magnitude > 9 then
                dragged = true
                pill.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
            end
        end
    end)
    pill.Activated:Connect(function()
        tryRestore()
    end)
    pill.MouseButton1Click:Connect(function()
        tryRestore()
    end)
    UserInputService.InputEnded:Connect(function(inp)
        if inp == dragInput or inp.UserInputType == Enum.UserInputType.MouseButton1 then
            local wasDown = dragging
            dragging = false
            dragInput = nil
            if wasDown and not dragged then
                tryRestore()
            end
            task.defer(function() dragged = false end)
        end
    end)
    UserInputService.WindowFocusReleased:Connect(function()
        dragging = false
        dragInput = nil
    end)
    pill:GetPropertyChangedSignal("Visible"):Connect(function()
        if not pill.Visible then
            dragging = false
            dragInput = nil
        end
    end)

    return pill, stroke
end

function VxnqrUI.CreateWindow(opts)
    opts = opts or {}
    local Icons = opts.Icons
    local repoBase = opts.RepoBase or REPO_BASE_DEFAULT
    local toggleKc = resolveKeyCode(opts.ToggleKey or opts.Keybind)
    local isTransparent = (opts.Transparent ~= false)
    -- Default smoked glass opacity = 68% (0.32 transparency so world shows through cleanly)
    local opacityPct = math.clamp(tonumber(opts.Opacity) or 68, 40, 100)
    local reqTheme = tostring(opts.Theme or "Rainbow")
    local currentThemeName = THEMES[reqTheme] and reqTheme or "Rainbow"
    local theme = table.clone(THEMES[currentThemeName])
    local isRainbow = (currentThemeName == "Rainbow")
    local isRevealed = not (opts.DeferShow == true)

    local cam = workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
    local winW = math.clamp(math.floor(vp.X - 48), 540, 790)
    local winH = math.clamp(math.floor(vp.Y - 72), 380, 525)

    local rootParent = getSafeUiRoot()
    for _, c in ipairs(rootParent:GetChildren()) do
        if c:IsA("ScreenGui") and (c.Name == "VxnqrUIGui" or c:GetAttribute("VXNQR_UI") == true) and c.Name ~= "VxnqrBootLoader" then
            pcall(function() c:Destroy() end)
        end
    end

    local gui = Instance.new("ScreenGui")
    gui.Name = "VxnqrUIGui"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.DisplayOrder = 2147483640
    gui:SetAttribute("VXNQR_UI", true)
    gui.Parent = rootParent

    -- Theme & Rainbow hook registries
    local themeHooks = {}
    local accentHooks = {}
    local function registerThemeHook(fn)
        table.insert(themeHooks, fn)
        fn(theme, isTransparent, opacityPct)
    end
    local function registerAccentHook(fn)
        table.insert(accentHooks, fn)
        fn(theme.Accent, theme.AccentAlt)
    end
    local function getLiveAccent() return theme.Accent end

    local function getGlassAlpha(role)
        if not isTransparent then return 0 end
        local baseT = math.clamp(1 - (opacityPct / 100), 0.06, 0.56)
        if role == "Shell" then return baseT
        elseif role == "Sidebar" then return math.clamp(baseT + 0.04, 0.08, 0.60)
        elseif role == "Card" then return math.clamp(baseT - 0.08, 0.04, 0.44)
        else return math.clamp(baseT - 0.12, 0.02, 0.36) end
    end

    -- Main centered frosted glass shell
    local shell = Instance.new("Frame")
    shell.Name = "MainShell"
    shell.AnchorPoint = Vector2.new(0.5, 0.5)
    shell.Position = UDim2.fromScale(0.5, 0.5)
    shell.Size = UDim2.fromOffset(winW, winH)
    shell.BorderSizePixel = 0
    shell.ClipsDescendants = true
    shell.Visible = isRevealed
    shell.Parent = gui
    Instance.new("UICorner", shell).CornerRadius = UDim.new(0, 15)

    local shellStroke = Instance.new("UIStroke")
    shellStroke.Thickness = 1.6
    shellStroke.Transparency = 0.20
    shellStroke.Parent = shell

    local strokeGrad = Instance.new("UIGradient")
    strokeGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(59, 130, 246)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(34, 211, 238)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(168, 85, 247)),
    })
    strokeGrad.Parent = shellStroke

    local shellScale = Instance.new("UIScale")
    shellScale.Scale = 1
    shellScale.Parent = shell

    registerThemeHook(function(th)
        shell.BackgroundColor3 = th.Shell
        shell.BackgroundTransparency = getGlassAlpha("Shell")
        shellStroke.Color = Color3.new(1, 1, 1)
    end)

    -- Top Header Bar (52px)
    local header = Instance.new("Frame")
    header.Size = UDim2.new(1, 0, 0, 52)
    header.BackgroundTransparency = 1
    header.Parent = shell
    makeDraggable(header, shell)

    local headerDiv = Instance.new("Frame")
    headerDiv.Position = UDim2.new(0, 0, 1, -1)
    headerDiv.Size = UDim2.new(1, 0, 0, 1)
    headerDiv.BackgroundColor3 = Color3.new(1, 1, 1)
    headerDiv.BackgroundTransparency = 0.88
    headerDiv.BorderSizePixel = 0
    headerDiv.Parent = header

    -- Circular VXNQR Anime PFP Logo in top-left header with glowing animated ring
    local logoRing = Instance.new("Frame")
    logoRing.Position = UDim2.new(0, 14, 0.5, -15)
    logoRing.Size = UDim2.fromOffset(30, 30)
    logoRing.BackgroundColor3 = Color3.fromRGB(18, 24, 38)
    logoRing.BorderSizePixel = 0
    logoRing.Parent = header
    Instance.new("UICorner", logoRing).CornerRadius = UDim.new(1, 0)
    local logoStroke = Instance.new("UIStroke")
    logoStroke.Thickness = 1.6
    logoStroke.Color = theme.Accent
    logoStroke.Parent = logoRing
    registerAccentHook(function(acc) logoStroke.Color = acc end)

    local logoImg = Instance.new("ImageLabel")
    logoImg.Size = UDim2.fromScale(1, 1)
    logoImg.BackgroundTransparency = 1
    logoImg.ScaleType = Enum.ScaleType.Crop
    logoImg.Image = resolveIconAsset(Icons, "vxnqr", repoBase) or ""
    logoImg.Parent = logoRing
    Instance.new("UICorner", logoImg).CornerRadius = UDim.new(1, 0)

    if Icons and type(Icons.ResolveHubLogo) == "function" then
        task.spawn(function()
            local ok, img = pcall(Icons.ResolveHubLogo, opts.CustomPfp or "assets/vxnqr_pfp.png", repoBase)
            if ok and type(img) == "string" and img ~= "" then
                logoImg.Image = img
            end
        end)
    end

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Position = UDim2.fromOffset(52, 0)
    titleLbl.Size = UDim2.new(0, 108, 1, 0)
    titleLbl.BackgroundTransparency = 1
    styleDisplayFont(titleLbl, true)
    titleLbl.Text = tostring(opts.Title or "VXNQR HUB")
    titleLbl.TextSize = 15
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Parent = header
    registerThemeHook(function(th) titleLbl.TextColor3 = th.Text end)

    local subTxt = tostring(opts.SubTitle or opts.Subtitle or opts.TagText or opts.Author or "")
    local expPill = Instance.new("TextLabel")
    expPill.Visible = subTxt ~= ""
    expPill.AnchorPoint = Vector2.new(0, 0.5)
    expPill.Position = UDim2.new(0, 160, 0.5, 0)
    expPill.Size = UDim2.fromOffset(0, 22)
    expPill.AutomaticSize = Enum.AutomaticSize.X
    expPill.TextTruncate = Enum.TextTruncate.AtEnd
    expPill.BackgroundColor3 = Color3.fromRGB(20, 83, 45)
    expPill.BackgroundTransparency = 0.22
    styleBodyFont(expPill, true)
    expPill.Text = subTxt
    expPill.TextColor3 = Color3.fromRGB(74, 222, 128)
    expPill.TextSize = 11
    expPill.Parent = header
    Instance.new("UICorner", expPill).CornerRadius = UDim.new(1, 0)
    local expMax = Instance.new("UISizeConstraint")
    expMax.MaxSize = Vector2.new(math.max(100, winW - 430), 22)
    expMax.Parent = expPill
    local epPad = Instance.new("UIPadding")
    epPad.PaddingLeft = UDim.new(0, 10)
    epPad.PaddingRight = UDim.new(0, 10)
    epPad.Parent = expPill

    -- Global Search Box in Header
    local searchBox = Instance.new("Frame")
    searchBox.AnchorPoint = Vector2.new(1, 0.5)
    searchBox.Position = UDim2.new(1, -108, 0.5, 0)
    searchBox.Size = UDim2.fromOffset(math.clamp(winW - 450, 104, 185), 28)
    searchBox.BorderSizePixel = 0
    searchBox.Parent = header
    Instance.new("UICorner", searchBox).CornerRadius = UDim.new(0, 8)
    local searchStroke = Instance.new("UIStroke")
    searchStroke.Color = Color3.new(1, 1, 1)
    searchStroke.Transparency = 0.88
    searchStroke.Parent = searchBox
    registerThemeHook(function(th)
        searchBox.BackgroundColor3 = th.Control
        searchBox.BackgroundTransparency = getGlassAlpha("Control")
    end)

    local searchInput = Instance.new("TextBox")
    searchInput.Position = UDim2.fromOffset(10, 0)
    searchInput.Size = UDim2.new(1, -20, 1, 0)
    searchInput.BackgroundTransparency = 1
    styleBodyFont(searchInput, false)
    searchInput.PlaceholderText = "Search features..."
    searchInput.Text = ""
    searchInput.TextSize = 12
    searchInput.TextXAlignment = Enum.TextXAlignment.Left
    searchInput.ClearTextOnFocus = false
    searchInput.Parent = searchBox
    registerThemeHook(function(th)
        searchInput.TextColor3 = th.Text
        searchInput.PlaceholderColor3 = th.Muted
    end)

    local function makeHeaderBtn(xOff, txt)
        local b = Instance.new("TextButton")
        b.AutoButtonColor = false
        b.AnchorPoint = Vector2.new(1, 0.5)
        b.Position = UDim2.new(1, xOff, 0.5, 0)
        b.Size = UDim2.fromOffset(26, 26)
        b.BorderSizePixel = 0
        styleDisplayFont(b, false)
        b.Text = txt
        b.TextSize = 13
        b.Parent = header
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
        registerThemeHook(function(th)
            b.BackgroundColor3 = th.Control
            b.BackgroundTransparency = 0.30
            b.TextColor3 = th.Muted
        end)
        attachClickFX(b, getLiveAccent)
        b.MouseEnter:Connect(function() tw(b, 0.12, { BackgroundTransparency = 0.08, TextColor3 = theme.Text }) end)
        b.MouseLeave:Connect(function() tw(b, 0.12, { BackgroundTransparency = 0.30, TextColor3 = theme.Muted }) end)
        return b
    end

    local themeBtn = makeHeaderBtn(-72, "🌈")
    local minBtn = makeHeaderBtn(-42, "–")
    local closeBtn = makeHeaderBtn(-12, "×")

    -- Left Sidebar
    local sideW = if winW < 600 then 136 else 160
    local sidebar = Instance.new("Frame")
    sidebar.Position = UDim2.fromOffset(0, 52)
    sidebar.Size = UDim2.new(0, sideW, 1, -52)
    sidebar.BorderSizePixel = 0
    sidebar.Parent = shell
    registerThemeHook(function(th)
        sidebar.BackgroundColor3 = th.Sidebar
        sidebar.BackgroundTransparency = getGlassAlpha("Sidebar")
    end)

    local sideDiv = Instance.new("Frame")
    sideDiv.Position = UDim2.new(1, -1, 0, 0)
    sideDiv.Size = UDim2.new(0, 1, 1, 0)
    sideDiv.BackgroundColor3 = Color3.new(1, 1, 1)
    sideDiv.BackgroundTransparency = 0.88
    sideDiv.BorderSizePixel = 0
    sideDiv.Parent = sidebar

    local tabScroll = Instance.new("ScrollingFrame")
    tabScroll.Position = UDim2.fromOffset(8, 8)
    tabScroll.Size = UDim2.new(1, -16, 1, -64)
    tabScroll.BackgroundTransparency = 1
    tabScroll.ScrollBarThickness = 2
    tabScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    tabScroll.CanvasSize = UDim2.new()
    tabScroll.Parent = sidebar
    registerAccentHook(function(acc) tabScroll.ScrollBarImageColor3 = acc end)
    local tabLayout = Instance.new("UIListLayout")
    tabLayout.Padding = UDim.new(0, 2)
    tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
    tabLayout.Parent = tabScroll

    -- Bottom-left Player Avatar Card
    local userCard = Instance.new("Frame")
    userCard.Position = UDim2.new(0, 8, 1, -54)
    userCard.Size = UDim2.new(1, -16, 0, 44)
    userCard.BorderSizePixel = 0
    userCard.Parent = sidebar
    Instance.new("UICorner", userCard).CornerRadius = UDim.new(0, 10)
    registerThemeHook(function(th)
        userCard.BackgroundColor3 = th.Card
        userCard.BackgroundTransparency = getGlassAlpha("Card")
    end)

    local uAvatar = Instance.new("ImageLabel")
    uAvatar.Position = UDim2.new(0, 8, 0.5, -14)
    uAvatar.Size = UDim2.fromOffset(28, 28)
    uAvatar.BackgroundColor3 = Color3.fromRGB(30, 36, 54)
    uAvatar.Image = LocalPlayer and ("rbxthumb://type=AvatarHeadShot&id=" .. tostring(LocalPlayer.UserId) .. "&w=150&h=150") or ""
    uAvatar.Parent = userCard
    Instance.new("UICorner", uAvatar).CornerRadius = UDim.new(1, 0)

    local uName = Instance.new("TextLabel")
    uName.Position = UDim2.fromOffset(42, 7)
    uName.Size = UDim2.new(1, -48, 0, 16)
    uName.BackgroundTransparency = 1
    styleBodyFont(uName, true)
    uName.Text = LocalPlayer and LocalPlayer.DisplayName or "Player"
    uName.TextSize = 11
    uName.TextXAlignment = Enum.TextXAlignment.Left
    uName.TextTruncate = Enum.TextTruncate.AtEnd
    uName.Parent = userCard
    registerThemeHook(function(th) uName.TextColor3 = th.Text end)

    local uStatusDot = Instance.new("Frame")
    uStatusDot.Position = UDim2.fromOffset(42, 27)
    uStatusDot.Size = UDim2.fromOffset(6, 6)
    uStatusDot.BackgroundColor3 = Color3.fromRGB(74, 222, 128)
    uStatusDot.BorderSizePixel = 0
    uStatusDot.Parent = userCard
    Instance.new("UICorner", uStatusDot).CornerRadius = UDim.new(1, 0)

    local uStatus = Instance.new("TextLabel")
    uStatus.Position = UDim2.fromOffset(52, 22)
    uStatus.Size = UDim2.new(1, -56, 0, 14)
    uStatus.BackgroundTransparency = 1
    styleBodyFont(uStatus, false)
    uStatus.Text = "Connected"
    uStatus.TextColor3 = Color3.fromRGB(74, 222, 128)
    uStatus.TextSize = 10
    uStatus.TextXAlignment = Enum.TextXAlignment.Left
    uStatus.Parent = userCard

    -- Content Workspace
    local contentHost = Instance.new("Frame")
    contentHost.Position = UDim2.fromOffset(sideW, 52)
    contentHost.Size = UDim2.new(1, -sideW, 1, -52)
    contentHost.BackgroundTransparency = 1
    contentHost.ClipsDescendants = true
    contentHost.Parent = shell

    -- Overlay layers
    local notifyStack = Instance.new("Frame")
    notifyStack.AnchorPoint = Vector2.new(1, 1)
    notifyStack.Position = UDim2.new(1, -18, 1, -18)
    notifyStack.Size = UDim2.fromOffset(296, 320)
    notifyStack.BackgroundTransparency = 1
    notifyStack.ZIndex = 40
    notifyStack.Parent = gui
    local notifyLayout = Instance.new("UIListLayout")
    notifyLayout.Padding = UDim.new(0, 8)
    notifyLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
    notifyLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
    notifyLayout.Parent = notifyStack

    local modalDim = Instance.new("Frame")
    modalDim.Visible = false
    modalDim.Active = true
    modalDim.Size = UDim2.fromScale(1, 1)
    modalDim.BackgroundColor3 = Color3.new(0, 0, 0)
    modalDim.BackgroundTransparency = 0.45
    modalDim.ZIndex = 30
    modalDim.Parent = shell
    Instance.new("UICorner", modalDim).CornerRadius = UDim.new(0, 15)

    local searchableItems = {}
    local tabs = {}
    local catHeaders = {}
    local tabOrder = 0
    local activeTab = nil

    local function selectTabObj(tabRec)
        activeTab = tabRec
        for _, t in ipairs(tabs) do
            local sel = (t == tabRec)
            if sel and not t.Page.Visible then
                t.Page.Position = UDim2.fromOffset(0, 10)
                t.Page.Visible = true
                tw(t.Page, 0.22, { Position = UDim2.fromOffset(0, 0) })
            elseif not sel then
                t.Page.Visible = false
            end
            tw(t.Btn, 0.16, { BackgroundTransparency = sel and 0.14 or 1 })
            tw(t.Bar, 0.16, { BackgroundTransparency = sel and 0 or 1 })
            tw(t.IconLbl, 0.16, { ImageColor3 = sel and theme.AccentAlt or theme.Muted })
            tw(t.TxtLbl, 0.16, { TextColor3 = sel and theme.Text or theme.Muted })
        end
    end

    searchInput:GetPropertyChangedSignal("Text"):Connect(function()
        local q = string.lower(searchInput.Text or "")
        local firstMatchTab = nil
        local activeHasMatch = false
        for _, item in ipairs(searchableItems) do
            if item.Row and item.Row.Parent then
                local hit = (q == "" or string.find(item.Key, q, 1, true) ~= nil)
                item.Row.Visible = hit
                if hit and q ~= "" and item.Tab then
                    if not firstMatchTab then firstMatchTab = item.Tab end
                    if item.Tab == activeTab then activeHasMatch = true end
                end
            end
        end
        if q ~= "" and not activeHasMatch and firstMatchTab then
            selectTabObj(firstMatchTab)
        end
    end)

    local isAlive = true
    local isOpen = isRevealed
    local unloadCallbacks = {}
    local WindowApi = {}
    local reopenPill, pillStroke = createFloatingPill({
        Parent = gui,
        Title = tostring(opts.Title or "VXNQR HUB"),
        CustomPfp = opts.CustomPfp or "assets/vxnqr_pfp.png",
        RepoBase = repoBase,
        Icons = Icons,
        Accent = theme.Accent,
        OnRestore = function()
            if isAlive then WindowApi:SetVisible(true) end
        end,
    })
    registerAccentHook(function(acc) pillStroke.Color = acc end)

    -- Live Rainbow / Chroma Engine + Rotating Border Specular Sheen
    local rainbowHue = 0.58
    local rainbowConn = RunService.RenderStepped:Connect(function(dt)
        if not isAlive then return end
        strokeGrad.Rotation = (strokeGrad.Rotation + dt * 55) % 360
        if isRainbow then
            rainbowHue = (rainbowHue + dt * 0.14) % 1
            local c1 = Color3.fromHSV(rainbowHue, 0.78, 1)
            local c2 = Color3.fromHSV((rainbowHue + 0.14) % 1, 0.72, 1)
            local c3 = Color3.fromHSV((rainbowHue + 0.28) % 1, 0.78, 1)
            theme.Accent = c1
            theme.AccentAlt = c2
            strokeGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, c1),
                ColorSequenceKeypoint.new(0.5, c2),
                ColorSequenceKeypoint.new(1, c3),
            })
            for _, fn in ipairs(accentHooks) do
                fn(c1, c2)
            end
        end
    end)

    function WindowApi:SetVisible(visible)
        if not isAlive then return end
        isOpen = visible == true
        if isOpen then
            isRevealed = true
            reopenPill.Visible = false
            shell.Visible = true
            shellScale.Scale = 0.90
            tw(shellScale, 0.26, { Scale = 1 }, Enum.EasingStyle.Back)
        else
            local sTw = tw(shellScale, 0.16, { Scale = 0.92 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            sTw.Completed:Once(function()
                if not isOpen then
                    shell.Visible = false
                    reopenPill.Visible = true
                end
            end)
        end
    end

    minBtn.MouseButton1Click:Connect(function() WindowApi:SetVisible(false) end)

    closeBtn.MouseButton1Click:Connect(function()
        WindowApi:Dialog({
            Title = "Close VXNQR HUB",
            Content = "Unload all running loops and close the interface?",
            ConfirmText = "Unload",
            CancelText = "Cancel",
            Danger = true,
            OnConfirm = function() WindowApi:Destroy() end,
        })
    end)

    local themeKeys = {}
    for k in pairs(THEMES) do table.insert(themeKeys, k) end
    table.sort(themeKeys)
    themeBtn.MouseButton1Click:Connect(function()
        local idx = table.find(themeKeys, currentThemeName) or 1
        local nextName = themeKeys[(idx % #themeKeys) + 1]
        WindowApi:SetTheme(nextName)
        WindowApi:Notify({ Title = "Theme", Content = "Switched to " .. nextName, Duration = 2 })
    end)

    -- Ctrl/keyboard hide disabled so mobile & PC both use the Minimize button & floating pill cleanly

    function WindowApi:Tab(tOpts)
        tOpts = tOpts or {}
        local cat = tostring(tOpts.Category or "General")
        if not catHeaders[cat] then
            tabOrder += 1
            local ch = Instance.new("TextLabel")
            ch.Size = UDim2.new(1, 0, 0, 16)
            ch.BackgroundTransparency = 1
            ch.LayoutOrder = tabOrder
            styleDisplayFont(ch, false)
            ch.Text = "  " .. string.upper(cat)
            ch.TextSize = 9
            ch.TextXAlignment = Enum.TextXAlignment.Left
            ch.Parent = tabScroll
            registerThemeHook(function(th) ch.TextColor3 = th.Muted end)
            catHeaders[cat] = ch
        end

        tabOrder += 1
        local btn = Instance.new("TextButton")
        btn.AutoButtonColor = false
        btn.Text = ""
        btn.Size = UDim2.new(1, 0, 0, 28)
        btn.BackgroundTransparency = 1
        btn.BorderSizePixel = 0
        btn.LayoutOrder = tabOrder
        btn.Parent = tabScroll
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
        attachClickFX(btn, getLiveAccent)
        registerThemeHook(function(th)
            btn.BackgroundColor3 = th.Control
            if activeTab and activeTab.Btn == btn then btn.BackgroundTransparency = 0.14 end
        end)

        local bar = Instance.new("Frame")
        bar.Position = UDim2.new(0, 2, 0.5, -8)
        bar.Size = UDim2.fromOffset(3, 16)
        bar.BackgroundTransparency = 1
        bar.BorderSizePixel = 0
        bar.Parent = btn
        Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)
        registerAccentHook(function(acc) bar.BackgroundColor3 = acc end)

        local iconLbl = Instance.new("ImageLabel")
        iconLbl.Position = UDim2.new(0, 12, 0.5, -8)
        iconLbl.Size = UDim2.fromOffset(16, 16)
        iconLbl.BackgroundTransparency = 1
        iconLbl.Image = resolveIconAsset(Icons, tOpts.Icon, repoBase) or ""
        iconLbl.Parent = btn

        local txtLbl = Instance.new("TextLabel")
        txtLbl.Position = UDim2.fromOffset(34, 0)
        txtLbl.Size = UDim2.new(1, -40, 1, 0)
        txtLbl.BackgroundTransparency = 1
        styleBodyFont(txtLbl, true)
        txtLbl.Text = tostring(tOpts.Title or tOpts.Name or "Tab")
        txtLbl.TextSize = 12
        txtLbl.TextXAlignment = Enum.TextXAlignment.Left
        txtLbl.TextTruncate = Enum.TextTruncate.AtEnd
        txtLbl.Parent = btn

        local page = Instance.new("ScrollingFrame")
        page.Visible = false
        page.Size = UDim2.fromScale(1, 1)
        page.BackgroundTransparency = 1
        page.BorderSizePixel = 0
        page.ScrollBarThickness = 3
        page.AutomaticCanvasSize = Enum.AutomaticSize.Y
        page.CanvasSize = UDim2.new()
        page.Parent = contentHost
        registerAccentHook(function(acc) page.ScrollBarImageColor3 = acc end)

        local pad = Instance.new("UIPadding")
        pad.PaddingLeft = UDim.new(0, 14)
        pad.PaddingRight = UDim.new(0, 14)
        pad.PaddingTop = UDim.new(0, 12)
        pad.PaddingBottom = UDim.new(0, 14)
        pad.Parent = page

        local pageLayout = Instance.new("UIListLayout")
        pageLayout.Padding = UDim.new(0, 10)
        pageLayout.SortOrder = Enum.SortOrder.LayoutOrder
        pageLayout.Parent = page

        local tabRec = { Btn = btn, Bar = bar, IconLbl = iconLbl, TxtLbl = txtLbl, Page = page }
        table.insert(tabs, tabRec)

        registerThemeHook(function(th)
            local sel = (activeTab == tabRec)
            iconLbl.ImageColor3 = sel and th.AccentAlt or th.Muted
            txtLbl.TextColor3 = sel and th.Text or th.Muted
        end)
        registerAccentHook(function(_, alt)
            if activeTab == tabRec then iconLbl.ImageColor3 = alt end
        end)

        btn.MouseButton1Click:Connect(function() selectTabObj(tabRec) end)
        if #tabs == 1 then selectTabObj(tabRec) end

        local tabApi = {}
        local pageOrder = 0

        function tabApi:Stats(items)
            pageOrder += 1
            local strip = Instance.new("Frame")
            strip.Size = UDim2.new(1, 0, 0, 62)
            strip.BackgroundTransparency = 1
            strip.LayoutOrder = pageOrder
            strip.Parent = page

            local grid = Instance.new("UIGridLayout")
            local count = math.max(1, #(items or {}))
            grid.CellSize = UDim2.new(1 / count, -7, 1, 0)
            grid.CellPadding = UDim2.fromOffset(9, 0)
            grid.SortOrder = Enum.SortOrder.LayoutOrder
            grid.Parent = strip

            local cardsByKey = {}
            for i, item in ipairs(items or {}) do
                local card = Instance.new("Frame")
                card.LayoutOrder = i
                card.BorderSizePixel = 0
                card.Parent = strip
                Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)
                local st = Instance.new("UIStroke")
                st.Color = Color3.new(1, 1, 1)
                st.Transparency = 0.88
                st.Parent = card
                registerThemeHook(function(th)
                    card.BackgroundColor3 = th.Card
                    card.BackgroundTransparency = getGlassAlpha("Card")
                end)

                local kLbl = Instance.new("TextLabel")
                kLbl.Position = UDim2.fromOffset(10, 7)
                kLbl.Size = UDim2.new(1, -20, 0, 14)
                kLbl.BackgroundTransparency = 1
                styleBodyFont(kLbl, false)
                kLbl.Text = tostring(item.Label or item.Key or "")
                kLbl.TextSize = 10
                kLbl.TextXAlignment = Enum.TextXAlignment.Left
                kLbl.TextTruncate = Enum.TextTruncate.AtEnd
                kLbl.Parent = card
                registerThemeHook(function(th) kLbl.TextColor3 = th.Muted end)

                local vLbl = Instance.new("TextLabel")
                vLbl.Position = UDim2.fromOffset(10, 22)
                vLbl.Size = UDim2.new(1, -20, 0, 20)
                vLbl.BackgroundTransparency = 1
                styleMonoFont(vLbl)
                vLbl.Text = tostring(item.Value or "-")
                vLbl.TextColor3 = STAT_COLORS[tostring(item.Color or "Default")] or STAT_COLORS.Default
                vLbl.TextSize = 14
                vLbl.TextXAlignment = Enum.TextXAlignment.Left
                vLbl.TextTruncate = Enum.TextTruncate.AtEnd
                vLbl.Parent = card

                local sLbl = Instance.new("TextLabel")
                sLbl.Position = UDim2.fromOffset(10, 43)
                sLbl.Size = UDim2.new(1, -20, 0, 12)
                sLbl.BackgroundTransparency = 1
                styleBodyFont(sLbl, false)
                sLbl.Text = tostring(item.Sub or "")
                sLbl.TextSize = 10
                sLbl.TextXAlignment = Enum.TextXAlignment.Left
                sLbl.TextTruncate = Enum.TextTruncate.AtEnd
                sLbl.Parent = card
                registerThemeHook(function(th) sLbl.TextColor3 = th.Muted end)

                cardsByKey[tostring(item.Key or item.Label or i)] = { ValueLbl = vLbl, SubLbl = sLbl }
            end

            local statsApi = {}
            function statsApi:Set(key, val, sub, colorRole)
                local rec = cardsByKey[tostring(key)]
                if not rec then return end
                if val ~= nil then rec.ValueLbl.Text = tostring(val) end
                if sub ~= nil then rec.SubLbl.Text = tostring(sub) end
                if colorRole ~= nil then
                    rec.ValueLbl.TextColor3 = STAT_COLORS[tostring(colorRole)] or STAT_COLORS.Default
                end
            end
            function statsApi:Update(map)
                if type(map) ~= "table" then return end
                for k, v in pairs(map) do
                    if type(v) == "table" then statsApi:Set(v.Key or k, v.Value, v.Sub, v.Color)
                    else statsApi:Set(k, v) end
                end
            end
            return statsApi
        end

        local function createSectionInParent(parentFrame, sOpts, orderNum)
            sOpts = sOpts or {}
            local card = Instance.new("Frame")
            card.Size = UDim2.new(1, 0, 0, 0)
            card.AutomaticSize = Enum.AutomaticSize.Y
            card.BorderSizePixel = 0
            card.LayoutOrder = orderNum
            card.Parent = parentFrame
            Instance.new("UICorner", card).CornerRadius = UDim.new(0, 11)

            local cStroke = Instance.new("UIStroke")
            cStroke.Color = Color3.new(1, 1, 1)
            cStroke.Transparency = 0.88
            cStroke.Parent = card
            registerThemeHook(function(th)
                card.BackgroundColor3 = th.Card
                card.BackgroundTransparency = getGlassAlpha("Card")
            end)

            local cp = Instance.new("UIPadding")
            cp.PaddingLeft = UDim.new(0, 12)
            cp.PaddingRight = UDim.new(0, 12)
            cp.PaddingTop = UDim.new(0, 10)
            cp.PaddingBottom = UDim.new(0, 12)
            cp.Parent = card

            local cl = Instance.new("UIListLayout")
            cl.Padding = UDim.new(0, 7)
            cl.SortOrder = Enum.SortOrder.LayoutOrder
            cl.Parent = card

            local sTitle = Instance.new("TextLabel")
            sTitle.Size = UDim2.new(1, 0, 0, 20)
            sTitle.BackgroundTransparency = 1
            sTitle.LayoutOrder = 0
            styleDisplayFont(sTitle, false)
            sTitle.Text = tostring(sOpts.Title or "Section")
            sTitle.TextSize = 13
            sTitle.TextXAlignment = Enum.TextXAlignment.Left
            sTitle.Parent = card
            registerThemeHook(function(th) sTitle.TextColor3 = th.Text end)

            local secApi = {}
            local itemOrder = 0

            local function trackSearch(row, text)
                table.insert(searchableItems, { Row = row, Key = string.lower(tostring(text or "")), Tab = tabRec })
            end

            function secApi:Paragraph(pOpts)
                pOpts = pOpts or {}
                itemOrder += 1
                local box = Instance.new("Frame")
                box.Size = UDim2.new(1, 0, 0, 0)
                box.AutomaticSize = Enum.AutomaticSize.Y
                box.BorderSizePixel = 0
                box.LayoutOrder = itemOrder
                box.Parent = card
                Instance.new("UICorner", box).CornerRadius = UDim.new(0, 8)
                registerThemeHook(function(th)
                    box.BackgroundColor3 = th.Control
                    box.BackgroundTransparency = getGlassAlpha("Control")
                end)

                local bp = Instance.new("UIPadding")
                bp.PaddingLeft = UDim.new(0, 10)
                bp.PaddingRight = UDim.new(0, 10)
                bp.PaddingTop = UDim.new(0, 8)
                bp.PaddingBottom = UDim.new(0, 8)
                bp.Parent = box
                local bl = Instance.new("UIListLayout")
                bl.Padding = UDim.new(0, 3)
                bl.Parent = box

                local hLbl = Instance.new("TextLabel")
                hLbl.Size = UDim2.new(1, 0, 0, 16)
                hLbl.BackgroundTransparency = 1
                styleBodyFont(hLbl, true)
                hLbl.Text = tostring(pOpts.Title or "")
                hLbl.TextSize = 12
                hLbl.TextXAlignment = Enum.TextXAlignment.Left
                hLbl.Parent = box
                registerThemeHook(function(th) hLbl.TextColor3 = th.Text end)

                local dLbl = Instance.new("TextLabel")
                dLbl.Size = UDim2.new(1, 0, 0, 0)
                dLbl.AutomaticSize = Enum.AutomaticSize.Y
                dLbl.BackgroundTransparency = 1
                dLbl.TextWrapped = true
                dLbl.RichText = true
                styleBodyFont(dLbl, false)
                dLbl.Text = tostring(pOpts.Desc or pOpts.Text or "")
                dLbl.TextSize = 11
                dLbl.TextXAlignment = Enum.TextXAlignment.Left
                dLbl.Parent = box
                registerThemeHook(function(th) dLbl.TextColor3 = th.Muted end)

                trackSearch(box, pOpts.Title)
                local pApi = {}
                function pApi:SetTitle(v) hLbl.Text = tostring(v or "") end
                function pApi:SetDesc(v) dLbl.Text = tostring(v or "") end
                function pApi:Set(t, d) pApi:SetTitle(t) pApi:SetDesc(d) end
                return pApi
            end

            function secApi:Toggle(tOpts)
                tOpts = tOpts or {}
                itemOrder += 1
                local val = tOpts.Value == true
                local descTxt = tostring(tOpts.Desc or tOpts.Description or "")
                local hasDesc = (descTxt ~= "")
                local row = Instance.new("TextButton")
                row.AutoButtonColor = false
                row.Text = ""
                row.Size = UDim2.new(1, 0, 0, hasDesc and 42 or 32)
                row.BackgroundTransparency = 1
                row.LayoutOrder = itemOrder
                row.Parent = card
                attachClickFX(row, getLiveAccent)

                local lbl = Instance.new("TextLabel")
                lbl.Position = hasDesc and UDim2.fromOffset(0, 3) or UDim2.fromOffset(0, 0)
                lbl.Size = UDim2.new(1, -48, 0, hasDesc and 18 or 32)
                lbl.BackgroundTransparency = 1
                styleBodyFont(lbl, false)
                lbl.Text = tostring(tOpts.Title or "Toggle")
                lbl.TextSize = 12
                lbl.TextXAlignment = Enum.TextXAlignment.Left
                lbl.TextTruncate = Enum.TextTruncate.AtEnd
                lbl.Parent = row
                registerThemeHook(function(th) lbl.TextColor3 = th.Text end)

                if hasDesc then
                    local dLbl = Instance.new("TextLabel")
                    dLbl.Position = UDim2.fromOffset(0, 21)
                    dLbl.Size = UDim2.new(1, -48, 0, 16)
                    dLbl.BackgroundTransparency = 1
                    styleBodyFont(dLbl, false)
                    dLbl.Text = descTxt
                    dLbl.TextSize = 10
                    dLbl.TextXAlignment = Enum.TextXAlignment.Left
                    dLbl.TextTruncate = Enum.TextTruncate.AtEnd
                    dLbl.Parent = row
                    registerThemeHook(function(th) dLbl.TextColor3 = th.Muted end)
                end

                local pillBg = Instance.new("Frame")
                pillBg.AnchorPoint = Vector2.new(1, 0.5)
                pillBg.Position = UDim2.new(1, 0, 0.5, 0)
                pillBg.Size = UDim2.fromOffset(38, 20)
                pillBg.BorderSizePixel = 0
                pillBg.Parent = row
                Instance.new("UICorner", pillBg).CornerRadius = UDim.new(1, 0)

                local knob = Instance.new("Frame")
                knob.AnchorPoint = Vector2.new(0, 0.5)
                knob.Size = UDim2.fromOffset(14, 14)
                knob.BackgroundColor3 = Color3.new(1, 1, 1)
                knob.BorderSizePixel = 0
                knob.Parent = pillBg
                Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

                local function paintToggle(anim)
                    local targetBg = if val then theme.Accent else theme.Control
                    local targetPos = if val then UDim2.new(0, 21, 0.5, 0) else UDim2.new(0, 3, 0.5, 0)
                    if anim then
                        tw(pillBg, 0.18, { BackgroundColor3 = targetBg })
                        tw(knob, 0.22, { Position = targetPos }, Enum.EasingStyle.Back)
                    else
                        pillBg.BackgroundColor3 = targetBg
                        knob.Position = targetPos
                    end
                end
                registerThemeHook(function() paintToggle(false) end)
                registerAccentHook(function(acc) if val then pillBg.BackgroundColor3 = acc end end)

                row.MouseButton1Click:Connect(function()
                    val = not val
                    paintToggle(true)
                    if tOpts.Callback then task.spawn(pcall, tOpts.Callback, val) end
                end)

                trackSearch(row, tOpts.Title)
                local tApi = {}
                function tApi:Set(nextVal, silent)
                    val = nextVal == true
                    paintToggle(true)
                    if silent ~= true and tOpts.Callback then
                        task.spawn(pcall, tOpts.Callback, val)
                    end
                end
                function tApi:Get() return val end
                return tApi
            end

            function secApi:Button(bOpts)
                bOpts = bOpts or {}
                itemOrder += 1
                local btn = Instance.new("TextButton")
                btn.AutoButtonColor = false
                btn.Size = UDim2.new(1, 0, 0, 32)
                btn.BorderSizePixel = 0
                btn.LayoutOrder = itemOrder
                styleBodyFont(btn, true)
                btn.Text = tostring(bOpts.Title or "Action")
                btn.TextSize = 12
                btn.Parent = card
                Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
                attachClickFX(btn, getLiveAccent)
                local isPrimary = (bOpts.Variant == "Primary")
                registerThemeHook(function(th)
                    btn.BackgroundColor3 = isPrimary and th.Accent or th.Control
                    btn.BackgroundTransparency = isPrimary and 0.12 or getGlassAlpha("Control")
                    btn.TextColor3 = th.Text
                end)
                registerAccentHook(function(acc) if isPrimary then btn.BackgroundColor3 = acc end end)
                btn.MouseEnter:Connect(function() tw(btn, 0.12, { BackgroundTransparency = 0.02 }) end)
                btn.MouseLeave:Connect(function() tw(btn, 0.12, { BackgroundTransparency = isPrimary and 0.12 or getGlassAlpha("Control") }) end)
                btn.MouseButton1Click:Connect(function()
                    if bOpts.Callback then task.spawn(pcall, bOpts.Callback) end
                end)
                trackSearch(btn, bOpts.Title)
                local bApi = {}
                function bApi:SetTitle(v) btn.Text = tostring(v or "") end
                return bApi
            end

            function secApi:Slider(sOpts)
                sOpts = sOpts or {}
                itemOrder += 1
                local vs = type(sOpts.Value) == "table" and sOpts.Value or sOpts
                local minV = tonumber(vs.Min) or 0
                local maxV = tonumber(vs.Max) or 100
                local step = tonumber(sOpts.Step) or 1
                local prec = calcRounding(step)
                local rawDef = type(sOpts.Value) == "table" and sOpts.Value.Default
                    or (sOpts.Default ~= nil and sOpts.Default or sOpts.Value)
                local val = snapSlider(rawDef or minV, minV, maxV, step, prec)

                local box = Instance.new("Frame")
                box.Size = UDim2.new(1, 0, 0, 44)
                box.BackgroundTransparency = 1
                box.LayoutOrder = itemOrder
                box.Parent = card

                local lbl = Instance.new("TextLabel")
                lbl.Size = UDim2.new(1, -64, 0, 18)
                lbl.BackgroundTransparency = 1
                styleBodyFont(lbl, false)
                lbl.Text = tostring(sOpts.Title or "Slider")
                lbl.TextSize = 12
                lbl.TextXAlignment = Enum.TextXAlignment.Left
                lbl.TextTruncate = Enum.TextTruncate.AtEnd
                lbl.Parent = box
                registerThemeHook(function(th) lbl.TextColor3 = th.Text end)

                local valPill = Instance.new("TextLabel")
                valPill.AnchorPoint = Vector2.new(1, 0)
                valPill.Position = UDim2.new(1, 0, 0, 0)
                valPill.Size = UDim2.fromOffset(56, 18)
                valPill.BorderSizePixel = 0
                styleMonoFont(valPill)
                valPill.Text = formatSliderText(val, prec, sOpts.Suffix)
                valPill.TextSize = 11
                valPill.Parent = box
                Instance.new("UICorner", valPill).CornerRadius = UDim.new(0, 5)
                registerThemeHook(function(th)
                    valPill.BackgroundColor3 = th.Control
                    valPill.BackgroundTransparency = 0.25
                    valPill.TextColor3 = th.AccentAlt
                end)
                registerAccentHook(function(_, alt) valPill.TextColor3 = alt end)

                local trackHit = Instance.new("TextButton")
                trackHit.AutoButtonColor = false
                trackHit.Text = ""
                trackHit.Position = UDim2.fromOffset(0, 18)
                trackHit.Size = UDim2.new(1, 0, 0, 24)
                trackHit.BackgroundTransparency = 1
                trackHit.Parent = box

                local track = Instance.new("Frame")
                track.AnchorPoint = Vector2.new(0, 0.5)
                track.Position = UDim2.fromScale(0, 0.5)
                track.Size = UDim2.new(1, 0, 0, 6)
                track.BorderSizePixel = 0
                track.Parent = trackHit
                Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)
                registerThemeHook(function(th) track.BackgroundColor3 = th.Control end)

                local fill = Instance.new("Frame")
                fill.Size = UDim2.fromScale(0, 1)
                fill.BorderSizePixel = 0
                fill.Parent = track
                Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
                registerThemeHook(function(th) fill.BackgroundColor3 = th.Accent end)
                registerAccentHook(function(acc) fill.BackgroundColor3 = acc end)

                local knob = Instance.new("Frame")
                knob.AnchorPoint = Vector2.new(0.5, 0.5)
                knob.Position = UDim2.fromScale(1, 0.5)
                knob.Size = UDim2.fromOffset(14, 14)
                knob.BackgroundColor3 = Color3.new(1, 1, 1)
                knob.BorderSizePixel = 0
                knob.Parent = fill
                Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

                local function applyVal(nextV, fireCb)
                    val = snapSlider(nextV, minV, maxV, step, prec)
                    local frac = if maxV > minV then (val - minV) / (maxV - minV) else 0
                    fill.Size = UDim2.fromScale(math.clamp(frac, 0, 1), 1)
                    valPill.Text = formatSliderText(val, prec, sOpts.Suffix)
                    if fireCb and sOpts.Callback then task.spawn(pcall, sOpts.Callback, val) end
                end
                applyVal(val, false)

                local dragging, dragInp = false, nil
                local function updateFromInput(xPos)
                    local rel = (xPos - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X)
                    applyVal(minV + math.clamp(rel, 0, 1) * (maxV - minV), true)
                end
                trackHit.InputBegan:Connect(function(inp)
                    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                        dragging = true
                        dragInp = inp
                        tw(knob, 0.12, { Size = UDim2.fromOffset(17, 17) })
                        updateFromInput(inp.Position.X)
                    end
                end)
                UserInputService.InputChanged:Connect(function(inp)
                    if not dragging then return end
                    if inp.UserInputType == Enum.UserInputType.MouseMovement then
                        if not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
                            dragging = false
                            dragInp = nil
                            tw(knob, 0.14, { Size = UDim2.fromOffset(14, 14) })
                            return
                        end
                        updateFromInput(inp.Position.X)
                    elseif inp.UserInputType == Enum.UserInputType.Touch and inp == dragInp then
                        updateFromInput(inp.Position.X)
                    end
                end)
                UserInputService.InputEnded:Connect(function(inp)
                    if inp == dragInp or inp.UserInputType == Enum.UserInputType.MouseButton1 then
                        dragging = false
                        dragInp = nil
                        tw(knob, 0.14, { Size = UDim2.fromOffset(14, 14) })
                    end
                end)
                UserInputService.WindowFocusReleased:Connect(function()
                    dragging = false
                    dragInp = nil
                end)

                trackSearch(box, sOpts.Title)
                local sApi = {}
                function sApi:Set(v, silent) applyVal(v, silent ~= true) end
                function sApi:Get() return val end
                return sApi
            end

            function secApi:Input(iOpts)
                iOpts = iOpts or {}
                itemOrder += 1
                local row = Instance.new("Frame")
                row.Size = UDim2.new(1, 0, 0, 32)
                row.BackgroundTransparency = 1
                row.LayoutOrder = itemOrder
                row.Parent = card

                local lbl = Instance.new("TextLabel")
                lbl.Size = UDim2.new(0.55, 0, 1, 0)
                lbl.BackgroundTransparency = 1
                styleBodyFont(lbl, false)
                lbl.Text = tostring(iOpts.Title or "Input")
                lbl.TextSize = 12
                lbl.TextXAlignment = Enum.TextXAlignment.Left
                lbl.TextTruncate = Enum.TextTruncate.AtEnd
                lbl.Parent = row
                registerThemeHook(function(th) lbl.TextColor3 = th.Text end)

                local tb = Instance.new("TextBox")
                tb.AnchorPoint = Vector2.new(1, 0.5)
                tb.Position = UDim2.new(1, 0, 0.5, 0)
                tb.Size = UDim2.new(0.42, 0, 0, 26)
                tb.BorderSizePixel = 0
                styleMonoFont(tb)
                tb.Text = tostring(iOpts.Value or "")
                tb.PlaceholderText = tostring(iOpts.Placeholder or "...")
                tb.TextSize = 11
                tb.ClearTextOnFocus = false
                tb.Parent = row
                Instance.new("UICorner", tb).CornerRadius = UDim.new(0, 6)
                registerThemeHook(function(th)
                    tb.BackgroundColor3 = th.Control
                    tb.TextColor3 = th.Text
                    tb.PlaceholderColor3 = th.Muted
                end)

                local silentLock = false
                tb.FocusLost:Connect(function()
                    if not silentLock and iOpts.Callback then
                        task.spawn(pcall, iOpts.Callback, tb.Text)
                    end
                end)

                trackSearch(row, iOpts.Title)
                local iApi = {}
                function iApi:Set(txt, silent)
                    silentLock = (silent == true)
                    tb.Text = tostring(txt or "")
                    if not silentLock and iOpts.Callback then task.spawn(pcall, iOpts.Callback, tb.Text) end
                    silentLock = false
                end
                function iApi:Get() return tb.Text end
                return iApi
            end

            function secApi:Keybind(kOpts)
                kOpts = kOpts or {}
                itemOrder += 1
                local curKc = resolveKeyCode(kOpts.Value)
                local listening = false

                local row = Instance.new("Frame")
                row.Size = UDim2.new(1, 0, 0, 32)
                row.BackgroundTransparency = 1
                row.LayoutOrder = itemOrder
                row.Parent = card

                local lbl = Instance.new("TextLabel")
                lbl.Size = UDim2.new(1, -96, 1, 0)
                lbl.BackgroundTransparency = 1
                styleBodyFont(lbl, false)
                lbl.Text = tostring(kOpts.Title or "Keybind")
                lbl.TextSize = 12
                lbl.TextXAlignment = Enum.TextXAlignment.Left
                lbl.Parent = row
                registerThemeHook(function(th) lbl.TextColor3 = th.Text end)

                local kBtn = Instance.new("TextButton")
                kBtn.AutoButtonColor = false
                kBtn.AnchorPoint = Vector2.new(1, 0.5)
                kBtn.Position = UDim2.new(1, 0, 0.5, 0)
                kBtn.Size = UDim2.fromOffset(88, 24)
                kBtn.BorderSizePixel = 0
                styleMonoFont(kBtn)
                kBtn.Text = curKc.Name
                kBtn.TextSize = 11
                kBtn.Parent = row
                Instance.new("UICorner", kBtn).CornerRadius = UDim.new(0, 6)
                attachClickFX(kBtn, getLiveAccent)
                registerThemeHook(function(th)
                    kBtn.BackgroundColor3 = th.Control
                    kBtn.TextColor3 = th.AccentAlt
                end)
                registerAccentHook(function(_, alt) kBtn.TextColor3 = alt end)

                kBtn.MouseButton1Click:Connect(function()
                    listening = true
                    kBtn.Text = "..."
                end)
                UserInputService.InputBegan:Connect(function(inp)
                    if listening and inp.UserInputType == Enum.UserInputType.Keyboard and inp.KeyCode ~= Enum.KeyCode.Unknown then
                        listening = false
                        curKc = inp.KeyCode
                        kBtn.Text = curKc.Name
                        if kOpts.Callback then task.spawn(pcall, kOpts.Callback, curKc.Name) end
                    end
                end)

                trackSearch(row, kOpts.Title)
                local kApi = {}
                function kApi:Set(val, silent)
                    curKc = resolveKeyCode(val)
                    kBtn.Text = curKc.Name
                    if silent ~= true and kOpts.Callback then task.spawn(pcall, kOpts.Callback, curKc.Name) end
                end
                function kApi:Get() return curKc.Name end
                return kApi
            end

            function secApi:Segmented(sgOpts)
                sgOpts = sgOpts or {}
                itemOrder += 1
                local vals = sgOpts.Values or sgOpts.Options or {}
                local cur = tostring(sgOpts.Value or vals[1] or "")

                local wrap = Instance.new("Frame")
                wrap.Size = UDim2.new(1, 0, 0, 52)
                wrap.BackgroundTransparency = 1
                wrap.LayoutOrder = itemOrder
                wrap.Parent = card

                local lbl = Instance.new("TextLabel")
                lbl.Size = UDim2.new(1, 0, 0, 18)
                lbl.BackgroundTransparency = 1
                styleBodyFont(lbl, false)
                lbl.Text = tostring(sgOpts.Title or "Mode")
                lbl.TextSize = 12
                lbl.TextXAlignment = Enum.TextXAlignment.Left
                lbl.Parent = wrap
                registerThemeHook(function(th) lbl.TextColor3 = th.Text end)

                local bar = Instance.new("Frame")
                bar.Position = UDim2.fromOffset(0, 22)
                bar.Size = UDim2.new(1, 0, 0, 28)
                bar.BorderSizePixel = 0
                bar.Parent = wrap
                Instance.new("UICorner", bar).CornerRadius = UDim.new(0, 8)
                registerThemeHook(function(th) bar.BackgroundColor3 = th.Control end)

                local bl = Instance.new("UIListLayout")
                bl.FillDirection = Enum.FillDirection.Horizontal
                bl.Padding = UDim.new(0, 4)
                bl.Parent = bar
                local bp = Instance.new("UIPadding")
                bp.PaddingLeft = UDim.new(0, 3)
                bp.PaddingRight = UDim.new(0, 3)
                bp.PaddingTop = UDim.new(0, 3)
                bp.PaddingBottom = UDim.new(0, 3)
                bp.Parent = bar

                local segBtns = {}
                local function refreshSeg()
                    for vName, b in pairs(segBtns) do
                        local active = (vName == cur)
                        tw(b, 0.14, {
                            BackgroundColor3 = active and theme.Accent or theme.Control,
                            BackgroundTransparency = active and 0.1 or 1,
                            TextColor3 = active and Color3.new(1, 1, 1) or theme.Muted,
                        })
                    end
                end

                local cnt = math.max(1, #vals)
                for _, v in ipairs(vals) do
                    local vStr = tostring(v)
                    local sb = Instance.new("TextButton")
                    sb.AutoButtonColor = false
                    sb.Size = UDim2.new(1 / cnt, -3, 1, 0)
                    sb.BorderSizePixel = 0
                    styleBodyFont(sb, true)
                    sb.Text = vStr
                    sb.TextSize = 11
                    sb.Parent = bar
                    Instance.new("UICorner", sb).CornerRadius = UDim.new(0, 6)
                    attachClickFX(sb, getLiveAccent)
                    segBtns[vStr] = sb
                    sb.MouseButton1Click:Connect(function()
                        cur = vStr
                        refreshSeg()
                        if sgOpts.Callback then task.spawn(pcall, sgOpts.Callback, cur) end
                    end)
                end
                registerThemeHook(function() refreshSeg() end)
                registerAccentHook(function(acc)
                    local activeBtn = segBtns[cur]
                    if activeBtn then activeBtn.BackgroundColor3 = acc end
                end)

                trackSearch(wrap, sgOpts.Title)
                local segApi = {}
                function segApi:Select(v, silent)
                    cur = tostring(v or "")
                    refreshSeg()
                    if silent ~= true and sgOpts.Callback then task.spawn(pcall, sgOpts.Callback, cur) end
                end
                segApi.Set = segApi.Select
                function segApi:Get() return cur end
                return segApi
            end

            function secApi:Dropdown(dOpts)
                dOpts = dOpts or {}
                itemOrder += 1
                local multi = dOpts.Multi == true
                local values = {}
                for _, v in ipairs(dOpts.Values or {}) do table.insert(values, tostring(v)) end
                local selectedSet = {}
                local singleVal = tostring(dOpts.Value or values[1] or "")
                if multi then
                    for _, v in ipairs(toStringArray(dOpts.Value)) do selectedSet[v] = true end
                end

                local wrap = Instance.new("Frame")
                wrap.Size = UDim2.new(1, 0, 0, 0)
                wrap.AutomaticSize = Enum.AutomaticSize.Y
                wrap.BackgroundTransparency = 1
                wrap.LayoutOrder = itemOrder
                wrap.Parent = card
                local wl = Instance.new("UIListLayout")
                wl.Padding = UDim.new(0, 4)
                wl.SortOrder = Enum.SortOrder.LayoutOrder
                wl.Parent = wrap

                local headerBtn = Instance.new("TextButton")
                headerBtn.AutoButtonColor = false
                headerBtn.Text = ""
                headerBtn.Size = UDim2.new(1, 0, 0, 34)
                headerBtn.BorderSizePixel = 0
                headerBtn.LayoutOrder = 1
                headerBtn.Parent = wrap
                Instance.new("UICorner", headerBtn).CornerRadius = UDim.new(0, 8)
                attachClickFX(headerBtn, getLiveAccent)
                registerThemeHook(function(th)
                    headerBtn.BackgroundColor3 = th.Control
                    headerBtn.BackgroundTransparency = getGlassAlpha("Control")
                end)

                local tLbl = Instance.new("TextLabel")
                tLbl.Position = UDim2.fromOffset(10, 0)
                tLbl.Size = UDim2.new(0.48, 0, 1, 0)
                tLbl.BackgroundTransparency = 1
                styleBodyFont(tLbl, false)
                tLbl.Text = tostring(dOpts.Title or "Select")
                tLbl.TextSize = 12
                tLbl.TextXAlignment = Enum.TextXAlignment.Left
                tLbl.TextTruncate = Enum.TextTruncate.AtEnd
                tLbl.Parent = headerBtn
                registerThemeHook(function(th) tLbl.TextColor3 = th.Text end)

                local valLbl = Instance.new("TextLabel")
                valLbl.AnchorPoint = Vector2.new(1, 0)
                valLbl.Position = UDim2.new(1, -24, 0, 0)
                valLbl.Size = UDim2.new(0.45, -16, 1, 0)
                valLbl.BackgroundTransparency = 1
                styleBodyFont(valLbl, false)
                valLbl.TextSize = 11
                valLbl.TextXAlignment = Enum.TextXAlignment.Right
                valLbl.TextTruncate = Enum.TextTruncate.AtEnd
                valLbl.Parent = headerBtn
                registerThemeHook(function(th) valLbl.TextColor3 = th.AccentAlt end)
                registerAccentHook(function(_, alt) valLbl.TextColor3 = alt end)

                local arrowLbl = Instance.new("TextLabel")
                arrowLbl.AnchorPoint = Vector2.new(1, 0.5)
                arrowLbl.Position = UDim2.new(1, -8, 0.5, 0)
                arrowLbl.Size = UDim2.fromOffset(14, 14)
                arrowLbl.BackgroundTransparency = 1
                styleDisplayFont(arrowLbl, false)
                arrowLbl.Text = "v"
                arrowLbl.TextSize = 10
                arrowLbl.Parent = headerBtn
                registerThemeHook(function(th) arrowLbl.TextColor3 = th.Muted end)

                local listFrame = Instance.new("Frame")
                listFrame.Visible = false
                listFrame.Size = UDim2.new(1, 0, 0, 0)
                listFrame.BorderSizePixel = 0
                listFrame.LayoutOrder = 2
                listFrame.ClipsDescendants = true
                listFrame.Parent = wrap
                Instance.new("UICorner", listFrame).CornerRadius = UDim.new(0, 8)
                registerThemeHook(function(th)
                    listFrame.BackgroundColor3 = th.Sidebar
                    listFrame.BackgroundTransparency = 0.08
                end)

                local filterBox = Instance.new("TextBox")
                filterBox.Visible = (#values > 6)
                filterBox.Position = UDim2.fromOffset(6, 6)
                filterBox.Size = UDim2.new(1, -12, 0, 24)
                filterBox.BorderSizePixel = 0
                styleBodyFont(filterBox, false)
                filterBox.PlaceholderText = "Search..."
                filterBox.Text = ""
                filterBox.TextSize = 11
                filterBox.Parent = listFrame
                Instance.new("UICorner", filterBox).CornerRadius = UDim.new(0, 6)
                registerThemeHook(function(th)
                    filterBox.BackgroundColor3 = th.Control
                    filterBox.TextColor3 = th.Text
                    filterBox.PlaceholderColor3 = th.Muted
                end)

                local topOff = (#values > 6) and 34 or 6
                local optScroll = Instance.new("ScrollingFrame")
                optScroll.Position = UDim2.fromOffset(6, topOff)
                optScroll.Size = UDim2.new(1, -12, 1, -topOff - 6)
                optScroll.BackgroundTransparency = 1
                optScroll.ScrollBarThickness = 2
                optScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
                optScroll.CanvasSize = UDim2.new()
                optScroll.Parent = listFrame
                local ol = Instance.new("UIListLayout")
                ol.Padding = UDim.new(0, 3)
                ol.Parent = optScroll

                local function updateDisplayText()
                    if multi then
                        local arr = toStringArray(selectedSet)
                        valLbl.Text = if #arr == 0 then "None" elseif #arr <= 2 then table.concat(arr, ", ") else (#arr .. " selected")
                    else
                        valLbl.Text = if singleVal ~= "" then singleVal else "None"
                    end
                end

                local optRecs = {}
                local isDropped = false
                local function toggleList(open)
                    isDropped = open
                    tw(arrowLbl, 0.18, { Rotation = open and 180 or 0 })
                    if open then
                        listFrame.Visible = true
                        tw(listFrame, 0.2, { Size = UDim2.new(1, 0, 0, 148) })
                    else
                        local cTw = tw(listFrame, 0.16, { Size = UDim2.new(1, 0, 0, 0) })
                        cTw.Completed:Once(function()
                            if not isDropped then listFrame.Visible = false end
                        end)
                    end
                end

                local function repaintAllOptions()
                    for _, rec in ipairs(optRecs) do
                        local on = if multi then selectedSet[rec.Val] == true else (singleVal == rec.Val)
                        rec.Btn.BackgroundColor3 = on and theme.Accent or theme.Control
                        rec.Btn.BackgroundTransparency = on and 0.25 or 0.55
                        rec.Btn.TextColor3 = on and Color3.new(1, 1, 1) or theme.Muted
                    end
                end

                local function rebuildOptions()
                    for _, rec in ipairs(optRecs) do rec.Btn:Destroy() end
                    optRecs = {}
                    local hasSearch = (#values > 6)
                    filterBox.Visible = hasSearch
                    filterBox.Text = ""
                    local tOff = hasSearch and 34 or 6
                    optScroll.Position = UDim2.fromOffset(6, tOff)
                    optScroll.Size = UDim2.new(1, -12, 1, -tOff - 6)

                    for _, v in ipairs(values) do
                        local ob = Instance.new("TextButton")
                        ob.AutoButtonColor = false
                        ob.Size = UDim2.new(1, 0, 0, 24)
                        ob.BorderSizePixel = 0
                        styleBodyFont(ob, false)
                        ob.Text = "  " .. v
                        ob.TextSize = 11
                        ob.TextXAlignment = Enum.TextXAlignment.Left
                        ob.Parent = optScroll
                        Instance.new("UICorner", ob).CornerRadius = UDim.new(0, 5)
                        attachClickFX(ob, getLiveAccent)
                        table.insert(optRecs, { Btn = ob, Val = v })
                        ob.MouseButton1Click:Connect(function()
                            if multi then
                                selectedSet[v] = not selectedSet[v]
                                if not selectedSet[v] then selectedSet[v] = nil end
                                updateDisplayText()
                                repaintAllOptions()
                                if dOpts.Callback then task.spawn(pcall, dOpts.Callback, toStringArray(selectedSet)) end
                            else
                                singleVal = v
                                updateDisplayText()
                                repaintAllOptions()
                                toggleList(false)
                                if dOpts.Callback then task.spawn(pcall, dOpts.Callback, singleVal) end
                            end
                        end)
                    end
                    repaintAllOptions()
                    updateDisplayText()
                end
                rebuildOptions()

                filterBox:GetPropertyChangedSignal("Text"):Connect(function()
                    local q = string.lower(filterBox.Text or "")
                    for _, rec in ipairs(optRecs) do
                        rec.Btn.Visible = (q == "" or string.find(string.lower(rec.Val), q, 1, true) ~= nil)
                    end
                end)

                headerBtn.MouseButton1Click:Connect(function()
                    toggleList(not isDropped)
                end)

                trackSearch(wrap, dOpts.Title)
                local dApi = {}
                function dApi:Select(valOrList, silent)
                    if multi then
                        selectedSet = {}
                        for _, v in ipairs(toStringArray(valOrList)) do selectedSet[v] = true end
                        rebuildOptions()
                        if silent ~= true and dOpts.Callback then task.spawn(pcall, dOpts.Callback, toStringArray(selectedSet)) end
                    else
                        singleVal = tostring(valOrList or "")
                        rebuildOptions()
                        if silent ~= true and dOpts.Callback then task.spawn(pcall, dOpts.Callback, singleVal) end
                    end
                end
                dApi.Set = dApi.Select
                function dApi:Refresh(newValues, newDefault)
                    values = {}
                    for _, v in ipairs(newValues or {}) do table.insert(values, tostring(v)) end
                    if newDefault ~= nil then dApi:Select(newDefault, true) else rebuildOptions() end
                end
                function dApi:Get()
                    return if multi then toStringArray(selectedSet) else singleVal
                end
                return dApi
            end

            return secApi
        end

        function tabApi:Section(sOpts)
            pageOrder += 1
            return createSectionInParent(page, sOpts, pageOrder)
        end

        function tabApi:Columns(n)
            pageOrder += 1
            local row = Instance.new("Frame")
            row.Size = UDim2.new(1, 0, 0, 0)
            row.AutomaticSize = Enum.AutomaticSize.Y
            row.BackgroundTransparency = 1
            row.LayoutOrder = pageOrder
            row.Parent = page

            local colLFrame = Instance.new("Frame")
            colLFrame.Size = UDim2.new(0.5, -5, 0, 0)
            colLFrame.AutomaticSize = Enum.AutomaticSize.Y
            colLFrame.BackgroundTransparency = 1
            colLFrame.Parent = row
            local ll = Instance.new("UIListLayout")
            ll.Padding = UDim.new(0, 10)
            ll.SortOrder = Enum.SortOrder.LayoutOrder
            ll.Parent = colLFrame

            local colRFrame = Instance.new("Frame")
            colRFrame.Position = UDim2.new(0.5, 5, 0, 0)
            colRFrame.Size = UDim2.new(0.5, -5, 0, 0)
            colRFrame.AutomaticSize = Enum.AutomaticSize.Y
            colRFrame.BackgroundTransparency = 1
            colRFrame.Parent = row
            local rl = Instance.new("UIListLayout")
            rl.Padding = UDim.new(0, 10)
            rl.SortOrder = Enum.SortOrder.LayoutOrder
            rl.Parent = colRFrame

            local lOrd, rOrd = 0, 0
            local colL = {
                Section = function(_, sOpts)
                    lOrd += 1
                    return createSectionInParent(colLFrame, sOpts, lOrd)
                end,
            }
            local colR = {
                Section = function(_, sOpts)
                    rOrd += 1
                    return createSectionInParent(colRFrame, sOpts, rOrd)
                end,
            }
            return colL, colR
        end

        return tabApi
    end

    function WindowApi:SelectTab(idx)
        local t = tabs[tonumber(idx) or 1]
        if t then selectTabObj(t) end
    end

    function WindowApi:Notify(nOpts)
        nOpts = nOpts or {}
        if not isAlive then return end
        local card = Instance.new("Frame")
        card.Size = UDim2.new(1, 0, 0, 56)
        card.BackgroundColor3 = theme.Card
        card.BackgroundTransparency = 0.14
        card.BorderSizePixel = 0
        card.ZIndex = 41
        card.Parent = notifyStack
        Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)
        local st = Instance.new("UIStroke")
        st.Color = theme.Accent
        st.Transparency = 0.40
        st.Parent = card

        local bar = Instance.new("Frame")
        bar.Position = UDim2.new(0, 0, 0, 8)
        bar.Size = UDim2.new(0, 3, 1, -16)
        bar.BackgroundColor3 = theme.Accent
        bar.BorderSizePixel = 0
        bar.Parent = card
        Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

        local nt = Instance.new("TextLabel")
        nt.Position = UDim2.fromOffset(12, 8)
        nt.Size = UDim2.new(1, -20, 0, 18)
        nt.BackgroundTransparency = 1
        styleDisplayFont(nt, false)
        nt.Text = tostring(nOpts.Title or "VXNQR HUB")
        nt.TextColor3 = theme.Text
        nt.TextSize = 12
        nt.TextXAlignment = Enum.TextXAlignment.Left
        nt.Parent = card

        local nc = Instance.new("TextLabel")
        nc.Position = UDim2.fromOffset(12, 27)
        nc.Size = UDim2.new(1, -20, 0, 22)
        nc.BackgroundTransparency = 1
        styleBodyFont(nc, false)
        nc.Text = tostring(nOpts.Content or nOpts.Description or "")
        nc.TextColor3 = theme.Muted
        nc.TextSize = 11
        nc.TextXAlignment = Enum.TextXAlignment.Left
        nc.TextTruncate = Enum.TextTruncate.AtEnd
        nc.Parent = card

        task.delay(tonumber(nOpts.Duration) or 3.5, function()
            if card and card.Parent then
                local out = tw(card, 0.2, { BackgroundTransparency = 1 })
                out.Completed:Once(function() pcall(function() card:Destroy() end) end)
            end
        end)
    end

    function WindowApi:Dialog(dOpts)
        dOpts = dOpts or {}
        for _, c in ipairs(modalDim:GetChildren()) do
            if c:IsA("Frame") then c:Destroy() end
        end
        modalDim.Visible = true

        local box = Instance.new("Frame")
        box.AnchorPoint = Vector2.new(0.5, 0.5)
        box.Position = UDim2.fromScale(0.5, 0.5)
        box.Size = UDim2.fromOffset(310, 146)
        box.BackgroundColor3 = theme.Card
        box.BackgroundTransparency = 0.08
        box.BorderSizePixel = 0
        box.ZIndex = 31
        box.Parent = modalDim
        Instance.new("UICorner", box).CornerRadius = UDim.new(0, 12)
        local bst = Instance.new("UIStroke")
        bst.Color = dOpts.Danger and Color3.fromRGB(248, 113, 113) or theme.Accent
        bst.Transparency = 0.30
        bst.Parent = box

        local dt = Instance.new("TextLabel")
        dt.Position = UDim2.fromOffset(16, 14)
        dt.Size = UDim2.new(1, -32, 0, 22)
        dt.BackgroundTransparency = 1
        styleDisplayFont(dt, true)
        dt.Text = tostring(dOpts.Title or "Confirm")
        dt.TextColor3 = theme.Text
        dt.TextSize = 15
        dt.TextXAlignment = Enum.TextXAlignment.Left
        dt.Parent = box

        local dc = Instance.new("TextLabel")
        dc.Position = UDim2.fromOffset(16, 40)
        dc.Size = UDim2.new(1, -32, 0, 46)
        dc.BackgroundTransparency = 1
        dc.TextWrapped = true
        styleBodyFont(dc, false)
        dc.Text = tostring(dOpts.Content or dOpts.Description or "")
        dc.TextColor3 = theme.Muted
        dc.TextSize = 12
        dc.TextXAlignment = Enum.TextXAlignment.Left
        dc.TextYAlignment = Enum.TextYAlignment.Top
        dc.Parent = box

        local cBtn = Instance.new("TextButton")
        cBtn.AutoButtonColor = false
        cBtn.Position = UDim2.new(0, 16, 1, -44)
        cBtn.Size = UDim2.new(0.46, 0, 0, 30)
        cBtn.BackgroundColor3 = theme.Control
        styleBodyFont(cBtn, true)
        cBtn.Text = tostring(dOpts.CancelText or "Cancel")
        cBtn.TextColor3 = theme.Text
        cBtn.TextSize = 12
        cBtn.Parent = box
        Instance.new("UICorner", cBtn).CornerRadius = UDim.new(0, 7)
        attachClickFX(cBtn, getLiveAccent)

        local okBtn = Instance.new("TextButton")
        okBtn.AutoButtonColor = false
        okBtn.Position = UDim2.new(0.54, 0, 1, -44)
        okBtn.Size = UDim2.new(0.46, -16, 0, 30)
        okBtn.BackgroundColor3 = dOpts.Danger and Color3.fromRGB(220, 38, 38) or theme.Accent
        styleBodyFont(okBtn, true)
        okBtn.Text = tostring(dOpts.ConfirmText or "Confirm")
        okBtn.TextColor3 = Color3.new(1, 1, 1)
        okBtn.TextSize = 12
        okBtn.Parent = box
        Instance.new("UICorner", okBtn).CornerRadius = UDim.new(0, 7)
        attachClickFX(okBtn, getLiveAccent)

        cBtn.MouseButton1Click:Connect(function()
            modalDim.Visible = false
            if dOpts.OnCancel then task.spawn(pcall, dOpts.OnCancel) end
        end)
        okBtn.MouseButton1Click:Connect(function()
            modalDim.Visible = false
            if dOpts.OnConfirm then task.spawn(pcall, dOpts.OnConfirm) end
        end)
    end

    function WindowApi:SetTheme(themeName)
        local key = tostring(themeName or "Rainbow")
        local src = THEMES[key]
        if src then
            currentThemeName = key
            isRainbow = (src.IsRainbow == true)
            theme = table.clone(src)
            if not isRainbow then
                strokeGrad.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, theme.Accent),
                    ColorSequenceKeypoint.new(0.5, theme.AccentAlt),
                    ColorSequenceKeypoint.new(1, theme.Stroke),
                })
            end
            for _, fn in ipairs(themeHooks) do fn(theme, isTransparent, opacityPct) end
            for _, fn in ipairs(accentHooks) do fn(theme.Accent, theme.AccentAlt) end
        end
    end

    function WindowApi:ToggleTransparency(enabled)
        isTransparent = enabled == true
        for _, fn in ipairs(themeHooks) do fn(theme, isTransparent, opacityPct) end
    end

    function WindowApi:SetOpacity(pct)
        opacityPct = math.clamp(tonumber(pct) or 68, 40, 100)
        for _, fn in ipairs(themeHooks) do fn(theme, isTransparent, opacityPct) end
    end

    function WindowApi:SetToggleKey(kc)
        toggleKc = resolveKeyCode(kc)
    end

    function WindowApi:SetToTheCenter()
        shell.AnchorPoint = Vector2.new(0.5, 0.5)
        shell.Position = UDim2.fromScale(0.5, 0.5)
    end

    function WindowApi:Reveal()
        isRevealed = true
        if #tabs > 0 and not activeTab then selectTabObj(tabs[1]) end
        shell.AnchorPoint = Vector2.new(0.5, 0.5)
        shell.Position = UDim2.new(0.5, 0, 0.5, 18)
        shellScale.Scale = 0.90
        shell.Visible = true
        isOpen = true
        reopenPill.Visible = false
        tw(shell, 0.28, { Position = UDim2.fromScale(0.5, 0.5) })
        tw(shellScale, 0.28, { Scale = 1 }, Enum.EasingStyle.Back)
    end

    function WindowApi:OnUnload(fn)
        if type(fn) == "function" then table.insert(unloadCallbacks, fn) end
    end

    function WindowApi:Destroy()
        if not isAlive then return end
        isAlive = false
        if rainbowConn then pcall(function() rainbowConn:Disconnect() end) end
        for _, fn in ipairs(unloadCallbacks) do task.spawn(pcall, fn) end
        pcall(function() gui:Destroy() end)
    end

    return WindowApi
end

return VxnqrUI
