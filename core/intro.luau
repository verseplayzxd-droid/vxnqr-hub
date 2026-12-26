--[[
    VXNQR HUB V3 - Aurora Dusk Animated Boot Splash
    Features:
      - Cohesive Aurora Dusk color palette (Deep Indigo-Plum canvas + Cyan/Violet/Coral gradients)
      - Custom typography pairing: TitilliumWeb (Display) + Montserrat (UI) + RobotoMono (Metrics)
      - Clean connected 4-node progress rail (no boxy AI pills)
      - Smooth non-blocking backdrop scrim + instant Retry / Dismiss error recovery
]]

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")

local Intro = {}

local function applyFont(lbl, familyJson, weight, fallbackEnum)
    local ok = pcall(function()
        lbl.FontFace = Font.new(familyJson, weight)
    end)
    if not ok and fallbackEnum then
        lbl.Font = fallbackEnum
    end
end

local FONT_DISPLAY = "rbxasset://fonts/families/TitilliumWeb.json"
local FONT_UI = "rbxasset://fonts/families/Montserrat.json"
local FONT_MONO = "rbxasset://fonts/families/RobotoMono.json"

local function getGuiParent()
    if type(gethui) == "function" then
        local ok, root = pcall(gethui)
        if ok and typeof(root) == "Instance" then
            return root
        end
    end
    local okCg, cg = pcall(game.GetService, game, "CoreGui")
    if okCg and typeof(cg) == "Instance" then
        return cg
    end
    local lp = Players.LocalPlayer
    return lp and lp:FindFirstChildOfClass("PlayerGui")
end

local function safeTween(inst, info, props)
    if not inst or not inst.Parent then
        return nil
    end
    local ok, tw = pcall(TweenService.Create, TweenService, inst, info, props)
    if ok and tw then
        tw:Play()
        return tw
    end
    return nil
end

function Intro.Start(opts)
    opts = opts or {}
    local Icons = opts.Icons
    local repoBase = opts.RepoBase or ""
    local hubName = opts.HubName or "VXNQR HUB"
    local fastMode = opts.FastMode == true

    local rootParent = getGuiParent()
    if rootParent then
        local oldBoot = rootParent:FindFirstChild("VxnqrBootLoader")
        if oldBoot then pcall(oldBoot.Destroy, oldBoot) end
    end

    local gui = Instance.new("ScreenGui")
    gui.Name = "VxnqrBootLoader"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 180
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = rootParent

    -- Subtle focus scrim behind card
    local scrim = Instance.new("Frame")
    scrim.Size = UDim2.fromScale(1, 1)
    scrim.BackgroundColor3 = Color3.fromRGB(6, 5, 14)
    scrim.BackgroundTransparency = 1
    scrim.BorderSizePixel = 0
    scrim.Parent = gui

    local baseW, baseH = 472, 246
    local card = Instance.new("Frame")
    card.Name = "BootCard"
    card.Size = UDim2.fromOffset(baseW, baseH)
    card.Position = UDim2.fromScale(0.5, 0.5)
    card.AnchorPoint = Vector2.new(0.5, 0.5)
    card.BackgroundColor3 = Color3.fromRGB(16, 15, 28)
    card.BackgroundTransparency = 1
    card.Active = true
    card.ClipsDescendants = true
    card.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 16)
    corner.Parent = card

    -- Rich deep twilight-indigo gradient
    local cardBgGrad = Instance.new("UIGradient")
    cardBgGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(24, 21, 44)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(14, 14, 24)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 24, 42)),
    })
    cardBgGrad.Rotation = 32
    cardBgGrad.Parent = card

    -- Soft ambient color washes inside corners (restrained Aurora feel)
    local washLeft = Instance.new("Frame")
    washLeft.Size = UDim2.fromOffset(220, 220)
    washLeft.Position = UDim2.fromOffset(-70, -80)
    washLeft.BackgroundColor3 = Color3.fromRGB(129, 140, 248)
    washLeft.BackgroundTransparency = 0.90
    washLeft.BorderSizePixel = 0
    washLeft.Parent = card
    local wlC = Instance.new("UICorner")
    wlC.CornerRadius = UDim.new(1, 0)
    wlC.Parent = washLeft

    local washRight = Instance.new("Frame")
    washRight.Size = UDim2.fromOffset(210, 210)
    washRight.Position = UDim2.new(1, 55, 1, 55)
    washRight.AnchorPoint = Vector2.new(1, 1)
    washRight.BackgroundColor3 = Color3.fromRGB(244, 114, 182)
    washRight.BackgroundTransparency = 0.92
    washRight.BorderSizePixel = 0
    washRight.Parent = card
    local wrC = Instance.new("UICorner")
    wrC.CornerRadius = UDim.new(1, 0)
    wrC.Parent = washRight

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.new(1, 1, 1)
    stroke.Thickness = 1.4
    stroke.Transparency = 1
    stroke.Parent = card

    local strokeGrad = Instance.new("UIGradient")
    strokeGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(34, 211, 238)),
        ColorSequenceKeypoint.new(0.45, Color3.fromRGB(129, 140, 248)),
        ColorSequenceKeypoint.new(0.8, Color3.fromRGB(244, 114, 182)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(34, 211, 238)),
    })
    strokeGrad.Parent = stroke

    local scale = Instance.new("UIScale")
    scale.Scale = 0.85
    scale.Parent = card

    -- Flowing colorful top Aurora ribbon
    local shimmerBar = Instance.new("Frame")
    shimmerBar.Size = UDim2.new(1, 0, 0, 3)
    shimmerBar.BorderSizePixel = 0
    shimmerBar.BackgroundColor3 = Color3.new(1, 1, 1)
    shimmerBar.ZIndex = 5
    shimmerBar.Parent = card
    local shimmerGrad = Instance.new("UIGradient")
    shimmerGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(56, 189, 248)),
        ColorSequenceKeypoint.new(0.35, Color3.fromRGB(167, 139, 250)),
        ColorSequenceKeypoint.new(0.7, Color3.fromRGB(251, 113, 133)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(56, 189, 248)),
    })
    shimmerGrad.Offset = Vector2.new(-1, 0)
    shimmerGrad.Parent = shimmerBar

    -- Kinetic orbital ring + Anime PFP
    local auraRing = Instance.new("Frame")
    auraRing.Size = UDim2.fromOffset(78, 78)
    auraRing.Position = UDim2.new(0, 58, 0, 56)
    auraRing.AnchorPoint = Vector2.new(0.5, 0.5)
    auraRing.BackgroundTransparency = 1
    auraRing.Parent = card
    local auraC = Instance.new("UICorner")
    auraC.CornerRadius = UDim.new(1, 0)
    auraC.Parent = auraRing
    local auraStroke = Instance.new("UIStroke")
    auraStroke.Color = Color3.fromRGB(167, 139, 250)
    auraStroke.Thickness = 1.6
    auraStroke.Transparency = 0.45
    auraStroke.Parent = auraRing
    local auraScale = Instance.new("UIScale")
    auraScale.Scale = 1
    auraScale.Parent = auraRing

    local ringFrame = Instance.new("Frame")
    ringFrame.Size = UDim2.fromOffset(66, 66)
    ringFrame.Position = UDim2.new(0, 58, 0, 56)
    ringFrame.AnchorPoint = Vector2.new(0.5, 0.5)
    ringFrame.BackgroundColor3 = Color3.new(1, 1, 1)
    ringFrame.ZIndex = 2
    ringFrame.Parent = card
    local ringC = Instance.new("UICorner")
    ringC.CornerRadius = UDim.new(1, 0)
    ringC.Parent = ringFrame
    local ringGrad = Instance.new("UIGradient")
    ringGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(34, 211, 238)),
        ColorSequenceKeypoint.new(0.45, Color3.fromRGB(139, 92, 246)),
        ColorSequenceKeypoint.new(0.85, Color3.fromRGB(244, 114, 182)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(34, 211, 238)),
    })
    ringGrad.Parent = ringFrame

    local pfpInner = Instance.new("ImageLabel")
    pfpInner.Size = UDim2.fromOffset(60, 60)
    pfpInner.Position = UDim2.fromScale(0.5, 0.5)
    pfpInner.AnchorPoint = Vector2.new(0.5, 0.5)
    pfpInner.BackgroundColor3 = Color3.fromRGB(22, 20, 38)
    pfpInner.ScaleType = Enum.ScaleType.Crop
    pfpInner.Image = ""
    pfpInner.ZIndex = 3
    pfpInner.Parent = ringFrame
    local pfpC = Instance.new("UICorner")
    pfpC.CornerRadius = UDim.new(1, 0)
    pfpC.Parent = pfpInner
    local pfpScale = Instance.new("UIScale")
    pfpScale.Scale = 1
    pfpScale.Parent = pfpInner

    -- Top-right Key badge + Dismiss button
    local modeBadge = Instance.new("Frame")
    modeBadge.Position = UDim2.new(1, -50, 0, 20)
    modeBadge.AnchorPoint = Vector2.new(1, 0)
    modeBadge.Size = UDim2.fromOffset(0, 22)
    modeBadge.AutomaticSize = Enum.AutomaticSize.X
    modeBadge.BackgroundColor3 = Color3.fromRGB(49, 46, 129)
    modeBadge.BackgroundTransparency = 0.2
    modeBadge.Parent = card
    local mbC = Instance.new("UICorner")
    mbC.CornerRadius = UDim.new(0, 6)
    mbC.Parent = modeBadge
    local mbP = Instance.new("UIPadding")
    mbP.PaddingLeft = UDim.new(0, 9)
    mbP.PaddingRight = UDim.new(0, 9)
    mbP.Parent = modeBadge
    local badgeLbl = Instance.new("TextLabel")
    badgeLbl.Size = UDim2.fromScale(0, 1)
    badgeLbl.AutomaticSize = Enum.AutomaticSize.X
    badgeLbl.BackgroundTransparency = 1
    applyFont(badgeLbl, FONT_MONO, Enum.FontWeight.Bold, Enum.Font.BuilderSansBold)
    badgeLbl.TextSize = 10
    badgeLbl.TextColor3 = Color3.fromRGB(199, 210, 254)
    badgeLbl.Text = if opts.RequireKey then "KEY GATE" else "KEYLESS"
    badgeLbl.Parent = modeBadge

    local dismissBtn = Instance.new("TextButton")
    dismissBtn.Size = UDim2.fromOffset(22, 22)
    dismissBtn.Position = UDim2.new(1, -20, 0, 20)
    dismissBtn.AnchorPoint = Vector2.new(1, 0)
    dismissBtn.BackgroundColor3 = Color3.fromRGB(32, 30, 54)
    dismissBtn.BackgroundTransparency = 0.2
    applyFont(dismissBtn, FONT_UI, Enum.FontWeight.Bold, Enum.Font.BuilderSansBold)
    dismissBtn.TextSize = 11
    dismissBtn.TextColor3 = Color3.fromRGB(165, 180, 252)
    dismissBtn.Text = "X"
    dismissBtn.AutoButtonColor = false
    dismissBtn.ZIndex = 6
    dismissBtn.Parent = card
    local disC = Instance.new("UICorner")
    disC.CornerRadius = UDim.new(0, 6)
    disC.Parent = dismissBtn

    -- Wordmark + subtitle
    local titleLbl = Instance.new("TextLabel")
    titleLbl.Position = UDim2.new(0, 108, 0, 24)
    titleLbl.Size = UDim2.new(1, -210, 0, 28)
    titleLbl.BackgroundTransparency = 1
    applyFont(titleLbl, FONT_DISPLAY, Enum.FontWeight.Bold, Enum.Font.BuilderSansBold)
    titleLbl.TextSize = 23
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.TextColor3 = Color3.fromRGB(248, 250, 252)
    titleLbl.Text = hubName
    titleLbl.Parent = card

    local subLbl = Instance.new("TextLabel")
    subLbl.Position = UDim2.new(0, 108, 0, 52)
    subLbl.Size = UDim2.new(1, -132, 0, 16)
    subLbl.BackgroundTransparency = 1
    applyFont(subLbl, FONT_UI, Enum.FontWeight.Medium, Enum.Font.BuilderSansMedium)
    subLbl.TextSize = 12
    subLbl.TextXAlignment = Enum.TextXAlignment.Left
    subLbl.TextColor3 = Color3.fromRGB(165, 180, 252)
    subLbl.Text = "Curated multi-game workspace"
    subLbl.Parent = card

    -- Detected Experience Card
    local expStrip = Instance.new("Frame")
    expStrip.Position = UDim2.new(0, 22, 0, 100)
    expStrip.Size = UDim2.new(1, -44, 0, 48)
    expStrip.BackgroundColor3 = Color3.fromRGB(24, 22, 42)
    expStrip.BackgroundTransparency = 0.08
    expStrip.Parent = card
    local expC = Instance.new("UICorner")
    expC.CornerRadius = UDim.new(0, 10)
    expC.Parent = expStrip
    local expStroke = Instance.new("UIStroke")
    expStroke.Color = Color3.fromRGB(67, 56, 202)
    expStroke.Thickness = 1
    expStroke.Transparency = 0.35
    expStroke.Parent = expStrip

    local gameIcon = Instance.new("ImageLabel")
    gameIcon.Size = UDim2.fromOffset(32, 32)
    gameIcon.Position = UDim2.new(0, 8, 0.5, 0)
    gameIcon.AnchorPoint = Vector2.new(0, 0.5)
    gameIcon.BackgroundColor3 = Color3.fromRGB(36, 33, 62)
    gameIcon.ScaleType = Enum.ScaleType.Crop
    gameIcon.Image = if Icons and type(Icons.ResolveGameIcon) == "function" then Icons.ResolveGameIcon() else ""
    gameIcon.Parent = expStrip
    local giC = Instance.new("UICorner")
    giC.CornerRadius = UDim.new(0, 7)
    giC.Parent = gameIcon

    local gameTitleLbl = Instance.new("TextLabel")
    gameTitleLbl.Position = UDim2.new(0, 50, 0, 7)
    gameTitleLbl.Size = UDim2.new(1, -152, 0, 18)
    gameTitleLbl.BackgroundTransparency = 1
    applyFont(gameTitleLbl, FONT_DISPLAY, Enum.FontWeight.Bold, Enum.Font.BuilderSansBold)
    gameTitleLbl.TextSize = 14
    gameTitleLbl.TextXAlignment = Enum.TextXAlignment.Left
    gameTitleLbl.TextTruncate = Enum.TextTruncate.AtEnd
    gameTitleLbl.TextColor3 = Color3.fromRGB(248, 250, 252)
    gameTitleLbl.Text = "Scanning experience"
    gameTitleLbl.Parent = expStrip

    local gameSubLbl = Instance.new("TextLabel")
    gameSubLbl.Position = UDim2.new(0, 50, 0, 26)
    gameSubLbl.Size = UDim2.new(1, -152, 0, 14)
    gameSubLbl.BackgroundTransparency = 1
    applyFont(gameSubLbl, FONT_UI, Enum.FontWeight.Regular, Enum.Font.BuilderSans)
    gameSubLbl.TextSize = 11
    gameSubLbl.TextXAlignment = Enum.TextXAlignment.Left
    gameSubLbl.TextColor3 = Color3.fromRGB(148, 163, 184)
    gameSubLbl.Text = "Place " .. tostring(game.PlaceId)
    gameSubLbl.Parent = expStrip

    local routePill = Instance.new("Frame")
    routePill.Position = UDim2.new(1, -10, 0.5, 0)
    routePill.AnchorPoint = Vector2.new(1, 0.5)
    routePill.Size = UDim2.fromOffset(86, 22)
    routePill.BackgroundColor3 = Color3.fromRGB(45, 42, 74)
    routePill.Parent = expStrip
    local rpC = Instance.new("UICorner")
    rpC.CornerRadius = UDim.new(0, 6)
    rpC.Parent = routePill
    local routeGrad = Instance.new("UIGradient")
    routeGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(14, 165, 233)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(129, 140, 248)),
    })
    routeGrad.Enabled = false
    routeGrad.Parent = routePill
    local routeLbl = Instance.new("TextLabel")
    routeLbl.Size = UDim2.fromScale(1, 1)
    routeLbl.BackgroundTransparency = 1
    applyFont(routeLbl, FONT_MONO, Enum.FontWeight.Bold, Enum.Font.BuilderSansBold)
    routeLbl.TextSize = 10
    routeLbl.TextColor3 = Color3.fromRGB(224, 242, 254)
    routeLbl.Text = "SCANNING"
    routeLbl.Parent = routePill

    -- Connected minimal 4-node milestone rail (replaces clunky pills)
    local railRow = Instance.new("Frame")
    railRow.Position = UDim2.new(0, 26, 0, 160)
    railRow.Size = UDim2.new(1, -52, 0, 20)
    railRow.BackgroundTransparency = 1
    railRow.Parent = card

    local railLine = Instance.new("Frame")
    railLine.Position = UDim2.new(0, 12, 0, 6)
    railLine.Size = UDim2.new(1, -24, 0, 2)
    railLine.BackgroundColor3 = Color3.fromRGB(45, 42, 74)
    railLine.BorderSizePixel = 0
    railLine.Parent = railRow

    local stageNames = { "Router", "Detect", "Assets", "UI Ready" }
    local stageThresholds = { 0.14, 0.34, 0.56, 0.88 }
    local stageColors = {
        Color3.fromRGB(34, 211, 238),
        Color3.fromRGB(129, 140, 248),
        Color3.fromRGB(192, 132, 252),
        Color3.fromRGB(244, 114, 182),
    }
    local stageNodes = {}
    for i = 1, 4 do
        local frac = (i - 1) / 3
        local node = Instance.new("Frame")
        node.Size = UDim2.fromOffset(70, 20)
        node.Position = UDim2.new(frac, 0, 0, 0)
        node.AnchorPoint = Vector2.new(frac, 0)
        node.BackgroundTransparency = 1
        node.ZIndex = 2
        node.Parent = railRow

        local dot = Instance.new("Frame")
        dot.Size = UDim2.fromOffset(10, 10)
        dot.Position = UDim2.new(frac, 0, 0, 2)
        dot.AnchorPoint = Vector2.new(frac, 0)
        dot.BackgroundColor3 = Color3.fromRGB(45, 42, 74)
        dot.Parent = node
        local dC = Instance.new("UICorner")
        dC.CornerRadius = UDim.new(1, 0)
        dC.Parent = dot
        local dStroke = Instance.new("UIStroke")
        dStroke.Thickness = 1.5
        dStroke.Color = Color3.fromRGB(71, 85, 105)
        dStroke.Parent = dot

        local lbl = Instance.new("TextLabel")
        lbl.Position = UDim2.fromOffset(0, 12)
        lbl.Size = UDim2.new(1, 0, 0, 12)
        lbl.BackgroundTransparency = 1
        applyFont(lbl, FONT_UI, Enum.FontWeight.Medium, Enum.Font.BuilderSansMedium)
        lbl.TextSize = 10
        lbl.TextXAlignment = if i == 1 then Enum.TextXAlignment.Left elseif i == 4 then Enum.TextXAlignment.Right else Enum.TextXAlignment.Center
        lbl.TextColor3 = Color3.fromRGB(110, 118, 148)
        lbl.Text = stageNames[i]
        lbl.Parent = node

        stageNodes[i] = { Dot = dot, Stroke = dStroke, Lbl = lbl, Threshold = stageThresholds[i], Color = stageColors[i], Active = false }
    end

    -- Step text + tabular percentage
    local stepLbl = Instance.new("TextLabel")
    stepLbl.Position = UDim2.new(0, 22, 0, 194)
    stepLbl.Size = UDim2.new(1, -96, 0, 16)
    stepLbl.BackgroundTransparency = 1
    applyFont(stepLbl, FONT_UI, Enum.FontWeight.Medium, Enum.Font.BuilderSansMedium)
    stepLbl.TextSize = 12
    stepLbl.TextXAlignment = Enum.TextXAlignment.Left
    stepLbl.TextTruncate = Enum.TextTruncate.AtEnd
    stepLbl.TextColor3 = Color3.fromRGB(199, 210, 254)
    stepLbl.Text = "Preparing runtime..."
    stepLbl.Parent = card

    local pctLbl = Instance.new("TextLabel")
    pctLbl.Position = UDim2.new(1, -22, 0, 194)
    pctLbl.AnchorPoint = Vector2.new(1, 0)
    pctLbl.Size = UDim2.fromOffset(54, 16)
    pctLbl.BackgroundTransparency = 1
    applyFont(pctLbl, FONT_MONO, Enum.FontWeight.Bold, Enum.Font.BuilderSansBold)
    pctLbl.TextSize = 12
    pctLbl.TextXAlignment = Enum.TextXAlignment.Right
    pctLbl.TextColor3 = Color3.fromRGB(34, 211, 238)
    pctLbl.Text = "5%"
    pctLbl.Parent = card

    -- Aurora flowing progress bar
    local barTrack = Instance.new("Frame")
    barTrack.Position = UDim2.new(0, 22, 0, 217)
    barTrack.Size = UDim2.new(1, -44, 0, 7)
    barTrack.BackgroundColor3 = Color3.fromRGB(32, 30, 56)
    barTrack.BorderSizePixel = 0
    barTrack.ClipsDescendants = true
    barTrack.Parent = card
    local trC = Instance.new("UICorner")
    trC.CornerRadius = UDim.new(1, 0)
    trC.Parent = barTrack

    local barFill = Instance.new("Frame")
    barFill.Size = UDim2.new(0.05, 0, 1, 0)
    barFill.BackgroundColor3 = Color3.new(1, 1, 1)
    barFill.BorderSizePixel = 0
    barFill.Parent = barTrack
    local flC = Instance.new("UICorner")
    flC.CornerRadius = UDim.new(1, 0)
    flC.Parent = barFill
    local fillGrad = Instance.new("UIGradient")
    fillGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(34, 211, 238)),
        ColorSequenceKeypoint.new(0.45, Color3.fromRGB(129, 140, 248)),
        ColorSequenceKeypoint.new(0.85, Color3.fromRGB(244, 114, 182)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(34, 211, 238)),
    })
    fillGrad.Offset = Vector2.new(-0.8, 0)
    fillGrad.Parent = barFill

    -- Action row (errors only)
    local actionRow = Instance.new("Frame")
    actionRow.Position = UDim2.new(0, 22, 1, -40)
    actionRow.Size = UDim2.new(1, -44, 0, 30)
    actionRow.BackgroundTransparency = 1
    actionRow.Visible = false
    actionRow.Parent = card

    local retryBtn = Instance.new("TextButton")
    retryBtn.Size = UDim2.fromOffset(112, 28)
    retryBtn.BackgroundColor3 = Color3.fromRGB(99, 102, 241)
    retryBtn.TextColor3 = Color3.fromRGB(248, 250, 252)
    applyFont(retryBtn, FONT_UI, Enum.FontWeight.Bold, Enum.Font.BuilderSansBold)
    retryBtn.TextSize = 12
    retryBtn.Text = "Retry"
    retryBtn.AutoButtonColor = false
    retryBtn.Parent = actionRow
    local rc = Instance.new("UICorner")
    rc.CornerRadius = UDim.new(0, 7)
    rc.Parent = retryBtn

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.fromOffset(92, 28)
    closeBtn.Position = UDim2.fromOffset(120, 0)
    closeBtn.BackgroundColor3 = Color3.fromRGB(38, 36, 62)
    closeBtn.TextColor3 = Color3.fromRGB(203, 213, 225)
    applyFont(closeBtn, FONT_UI, Enum.FontWeight.Medium, Enum.Font.BuilderSansMedium)
    closeBtn.TextSize = 12
    closeBtn.Text = "Close"
    closeBtn.AutoButtonColor = false
    closeBtn.Parent = actionRow
    local cc = Instance.new("UICorner")
    cc.CornerRadius = UDim.new(0, 7)
    cc.Parent = closeBtn

    local dead = false
    local t0 = os.clock()
    local animConn = RunService.RenderStepped:Connect(function()
        if dead or not gui.Parent then return end
        local elapsed = os.clock() - t0
        ringGrad.Rotation = (elapsed * 185) % 360
        strokeGrad.Rotation = (elapsed * 55) % 360
        shimmerGrad.Offset = Vector2.new(-1 + ((elapsed * 1.45) % 2), 0)
        fillGrad.Offset = Vector2.new(-1 + ((elapsed * 1.85) % 2), 0)
        local wave = (math.sin(elapsed * 4.2) + 1) * 0.5
        auraScale.Scale = 0.96 + wave * 0.14
        auraStroke.Transparency = 0.30 + wave * 0.52
    end)

    task.spawn(function()
        if Icons then
            local img, okLogo = if type(Icons.ResolveHubLogo) == "function"
                then Icons.ResolveHubLogo(opts.CustomPfp or "assets/vxnqr_pfp.png", repoBase)
                else Icons.ResolveAvatar(opts.CustomPfp or "assets/vxnqr_pfp.png", repoBase)
            if not dead and pfpInner.Parent and type(img) == "string" and img ~= "" then
                pfpInner.Image = img
                if okLogo then
                    pfpScale.Scale = 0.82
                    safeTween(pfpScale, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
                end
            end
        end
    end)

    safeTween(scrim, TweenInfo.new(if fastMode then 0.14 else 0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { BackgroundTransparency = 0.50 })
    safeTween(card, TweenInfo.new(if fastMode then 0.14 else 0.30, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { BackgroundTransparency = 0.04 })
    safeTween(stroke, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Transparency = 0.18 })
    safeTween(scale, TweenInfo.new(if fastMode then 0.16 else 0.34, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })

    local ctrl = {}

    dismissBtn.MouseEnter:Connect(function()
        safeTween(dismissBtn, TweenInfo.new(0.14), { BackgroundTransparency = 0, TextColor3 = Color3.fromRGB(244, 63, 94) })
    end)
    dismissBtn.MouseLeave:Connect(function()
        safeTween(dismissBtn, TweenInfo.new(0.14), { BackgroundTransparency = 0.2, TextColor3 = Color3.fromRGB(165, 180, 252) })
    end)
    dismissBtn.Activated:Connect(function()
        ctrl:Close(true)
    end)

    function ctrl:SetGameText(expName, routeKind)
        if dead or not expStrip.Parent then return end
        local nameTxt = tostring(expName or "Roblox Experience")
        local kindTxt = tostring(routeKind or "Dedicated")
        local isDed = string.lower(kindTxt) == "dedicated"
        gameTitleLbl.Text = nameTxt
        gameSubLbl.Text = if isDed then "Dedicated module matched" else "Universal fallback module"
        routeLbl.Text = string.upper(kindTxt)
        routePill.BackgroundColor3 = Color3.new(1, 1, 1)
        routeGrad.Enabled = true
        if not isDed then
            routeGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(139, 92, 246)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(244, 114, 182)),
            })
        end
        safeTween(expStroke, TweenInfo.new(0.25), { Color = Color3.fromRGB(129, 140, 248), Transparency = 0.22 })
    end

    function ctrl:SetProgress(pct, statusText)
        if dead or not gui.Parent then return end
        local clamped = math.clamp(pct or 0, 0.04, 1)
        pctLbl.Text = tostring(math.round(clamped * 100)) .. "%"
        if statusText then
            stepLbl.Text = tostring(statusText)
        end
        for _, node in ipairs(stageNodes) do
            if not node.Active and clamped >= node.Threshold then
                node.Active = true
                safeTween(node.Dot, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { BackgroundColor3 = node.Color })
                safeTween(node.Stroke, TweenInfo.new(0.22), { Color = node.Color })
                node.Lbl.TextColor3 = Color3.fromRGB(241, 245, 249)
            end
        end
        safeTween(barFill, TweenInfo.new(if fastMode then 0.10 else 0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
            Size = UDim2.new(clamped, 0, 1, 0),
        })
    end

    function ctrl:ShowError(errMsg, onRetry)
        if dead or not gui.Parent then return end
        strokeGrad.Color = ColorSequence.new(Color3.fromRGB(244, 63, 94))
        fillGrad.Color = ColorSequence.new(Color3.fromRGB(244, 63, 94))
        pctLbl.TextColor3 = Color3.fromRGB(251, 113, 133)
        gameTitleLbl.TextColor3 = Color3.fromRGB(251, 113, 133)
        gameTitleLbl.Text = "Loader interrupted"
        gameSubLbl.Text = tostring(errMsg or "Download failed")
        stepLbl.Text = "Check connection or retry"
        card.Size = UDim2.fromOffset(baseW, baseH + 38)
        actionRow.Visible = true
        retryBtn.Visible = type(onRetry) == "function"

        local rConn, cConn
        cConn = closeBtn.Activated:Connect(function()
            if rConn then rConn:Disconnect() end
            if cConn then cConn:Disconnect() end
            ctrl:Close(true)
        end)
        if type(onRetry) == "function" then
            rConn = retryBtn.Activated:Connect(function()
                if rConn then rConn:Disconnect() end
                if cConn then cConn:Disconnect() end
                actionRow.Visible = false
                card.Size = UDim2.fromOffset(baseW, baseH)
                strokeGrad.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(34, 211, 238)),
                    ColorSequenceKeypoint.new(0.45, Color3.fromRGB(129, 140, 248)),
                    ColorSequenceKeypoint.new(0.8, Color3.fromRGB(244, 114, 182)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(34, 211, 238)),
                })
                fillGrad.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(34, 211, 238)),
                    ColorSequenceKeypoint.new(0.45, Color3.fromRGB(129, 140, 248)),
                    ColorSequenceKeypoint.new(0.85, Color3.fromRGB(244, 114, 182)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(34, 211, 238)),
                })
                pctLbl.TextColor3 = Color3.fromRGB(34, 211, 238)
                gameTitleLbl.TextColor3 = Color3.fromRGB(248, 250, 252)
                task.spawn(onRetry)
            end)
        end
    end

    function ctrl:Close(immediate)
        if dead then return end
        dead = true
        if animConn then animConn:Disconnect() end
        if immediate or fastMode then
            if gui.Parent then gui:Destroy() end
            return
        end
        safeTween(scrim, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.In), { BackgroundTransparency = 1 })
        safeTween(scale, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In), { Scale = 0.90 })
        safeTween(card, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In), { BackgroundTransparency = 1 })
        safeTween(stroke, TweenInfo.new(0.20), { Transparency = 1 })
        task.wait(0.24)
        if gui.Parent then gui:Destroy() end
    end

    return ctrl
end

return Intro
