--[[
    VXNQR HUB V2 - Cinematic Non-Blocking Animated Boot Intro
    Features:
      - Lightweight focus scrim backdrop (never blocks input or gameplay; dismissible anytime)
      - Hero obsidian card with multi-arc kinetic orbital spinner & VXNQR anime PFP
      - Detected Experience card showing live Roblox GameIcon thumbnail & route badge
      - 4-stage live progress stepper (Router -> Detect -> UI -> Launch) + sweeping bar
      - Clean Retry / Close recovery card on errors & smooth scale-handoff to main UI
]]

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")

local Intro = {}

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
        if oldBoot then
            pcall(oldBoot.Destroy, oldBoot)
        end
    end

    local gui = Instance.new("ScreenGui")
    gui.Name = "VxnqrBootLoader"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 180
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = rootParent

    -- Focus backdrop scrim
    local scrim = Instance.new("Frame")
    scrim.Name = "FocusScrim"
    scrim.Size = UDim2.fromScale(1, 1)
    scrim.BackgroundColor3 = Color3.fromRGB(4, 7, 14)
    scrim.BackgroundTransparency = 1
    scrim.BorderSizePixel = 0
    scrim.Parent = gui

    local baseW, baseH = 468, 250
    local card = Instance.new("Frame")
    card.Name = "BootCard"
    card.Size = UDim2.fromOffset(baseW, baseH)
    card.Position = UDim2.fromScale(0.5, 0.5)
    card.AnchorPoint = Vector2.new(0.5, 0.5)
    card.BackgroundColor3 = Color3.fromRGB(9, 13, 22)
    card.BackgroundTransparency = 1
    card.Active = true
    card.ClipsDescendants = true
    card.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 16)
    corner.Parent = card

    local cardBgGrad = Instance.new("UIGradient")
    cardBgGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(16, 23, 39)),
        ColorSequenceKeypoint.new(0.55, Color3.fromRGB(8, 12, 20)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(13, 20, 34)),
    })
    cardBgGrad.Rotation = 38
    cardBgGrad.Parent = card

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(56, 189, 248)
    stroke.Thickness = 1.3
    stroke.Transparency = 1
    stroke.Parent = card

    local strokeGrad = Instance.new("UIGradient")
    strokeGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(56, 189, 248)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(186, 230, 253)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(30, 58, 138)),
    })
    strokeGrad.Parent = stroke

    local scale = Instance.new("UIScale")
    scale.Scale = 0.84
    scale.Parent = card

    -- Sweeping top light beam
    local shimmerBar = Instance.new("Frame")
    shimmerBar.Size = UDim2.new(1, 0, 0, 2)
    shimmerBar.BorderSizePixel = 0
    shimmerBar.BackgroundColor3 = Color3.new(1, 1, 1)
    shimmerBar.ZIndex = 5
    shimmerBar.Parent = card
    local shimmerGrad = Instance.new("UIGradient")
    shimmerGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(14, 116, 144)),
        ColorSequenceKeypoint.new(0.42, Color3.fromRGB(56, 189, 248)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(224, 242, 254)),
        ColorSequenceKeypoint.new(0.58, Color3.fromRGB(56, 189, 248)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 116, 144)),
    })
    shimmerGrad.Offset = Vector2.new(-1, 0)
    shimmerGrad.Parent = shimmerBar

    -- Multi-arc kinetic emblem + custom VXNQR anime PFP
    local auraRing = Instance.new("Frame")
    auraRing.Size = UDim2.fromOffset(78, 78)
    auraRing.Position = UDim2.new(0, 58, 0, 58)
    auraRing.AnchorPoint = Vector2.new(0.5, 0.5)
    auraRing.BackgroundTransparency = 1
    auraRing.Parent = card
    local auraCorner = Instance.new("UICorner")
    auraCorner.CornerRadius = UDim.new(1, 0)
    auraCorner.Parent = auraRing
    local auraStroke = Instance.new("UIStroke")
    auraStroke.Color = Color3.fromRGB(56, 189, 248)
    auraStroke.Thickness = 1.6
    auraStroke.Transparency = 0.5
    auraStroke.Parent = auraRing
    local auraScale = Instance.new("UIScale")
    auraScale.Scale = 1
    auraScale.Parent = auraRing

    local ringFrame = Instance.new("Frame")
    ringFrame.Size = UDim2.fromOffset(66, 66)
    ringFrame.Position = UDim2.new(0, 58, 0, 58)
    ringFrame.AnchorPoint = Vector2.new(0.5, 0.5)
    ringFrame.BackgroundColor3 = Color3.new(1, 1, 1)
    ringFrame.ZIndex = 2
    ringFrame.Parent = card
    local ringCorner = Instance.new("UICorner")
    ringCorner.CornerRadius = UDim.new(1, 0)
    ringCorner.Parent = ringFrame
    local ringGrad = Instance.new("UIGradient")
    ringGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(56, 189, 248)),
        ColorSequenceKeypoint.new(0.45, Color3.fromRGB(167, 139, 250)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(15, 23, 42)),
    })
    ringGrad.Parent = ringFrame

    local pfpInner = Instance.new("ImageLabel")
    pfpInner.Size = UDim2.fromOffset(60, 60)
    pfpInner.Position = UDim2.fromScale(0.5, 0.5)
    pfpInner.AnchorPoint = Vector2.new(0.5, 0.5)
    pfpInner.BackgroundColor3 = Color3.fromRGB(15, 23, 42)
    pfpInner.ScaleType = Enum.ScaleType.Crop
    pfpInner.Image = ""
    pfpInner.ZIndex = 3
    pfpInner.Parent = ringFrame
    local pfpCorner = Instance.new("UICorner")
    pfpCorner.CornerRadius = UDim.new(1, 0)
    pfpCorner.Parent = pfpInner
    local pfpScale = Instance.new("UIScale")
    pfpScale.Scale = 1
    pfpScale.Parent = pfpInner

    -- Top-right status pill + dismiss button
    local modeBadge = Instance.new("Frame")
    modeBadge.Position = UDim2.new(1, -50, 0, 20)
    modeBadge.AnchorPoint = Vector2.new(1, 0)
    modeBadge.Size = UDim2.fromOffset(0, 22)
    modeBadge.AutomaticSize = Enum.AutomaticSize.X
    modeBadge.BackgroundColor3 = Color3.fromRGB(14, 116, 144)
    modeBadge.BackgroundTransparency = 0.25
    modeBadge.Parent = card
    local badgeCorner = Instance.new("UICorner")
    badgeCorner.CornerRadius = UDim.new(1, 0)
    badgeCorner.Parent = modeBadge
    local badgePad = Instance.new("UIPadding")
    badgePad.PaddingLeft = UDim.new(0, 9)
    badgePad.PaddingRight = UDim.new(0, 9)
    badgePad.Parent = modeBadge
    local badgeLbl = Instance.new("TextLabel")
    badgeLbl.Size = UDim2.fromScale(0, 1)
    badgeLbl.AutomaticSize = Enum.AutomaticSize.X
    badgeLbl.BackgroundTransparency = 1
    badgeLbl.Font = Enum.Font.BuilderSansBold
    badgeLbl.TextSize = 10
    badgeLbl.TextColor3 = Color3.fromRGB(224, 242, 254)
    badgeLbl.Text = if opts.RequireKey then "KEY GATE" else "KEYLESS"
    badgeLbl.Parent = modeBadge

    local dismissBtn = Instance.new("TextButton")
    dismissBtn.Size = UDim2.fromOffset(22, 22)
    dismissBtn.Position = UDim2.new(1, -20, 0, 20)
    dismissBtn.AnchorPoint = Vector2.new(1, 0)
    dismissBtn.BackgroundColor3 = Color3.fromRGB(26, 35, 54)
    dismissBtn.BackgroundTransparency = 0.2
    dismissBtn.Font = Enum.Font.BuilderSansBold
    dismissBtn.TextSize = 11
    dismissBtn.TextColor3 = Color3.fromRGB(148, 163, 184)
    dismissBtn.Text = "X"
    dismissBtn.AutoButtonColor = false
    dismissBtn.ZIndex = 6
    dismissBtn.Parent = card
    local disCorner = Instance.new("UICorner")
    disCorner.CornerRadius = UDim.new(0, 6)
    disCorner.Parent = dismissBtn

    -- Wordmark + subtitle
    local titleLbl = Instance.new("TextLabel")
    titleLbl.Position = UDim2.new(0, 106, 0, 26)
    titleLbl.Size = UDim2.new(1, -210, 0, 26)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.BuilderSansBold
    titleLbl.TextSize = 21
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.TextColor3 = Color3.fromRGB(241, 245, 249)
    titleLbl.Text = hubName
    titleLbl.Parent = card

    local subLbl = Instance.new("TextLabel")
    subLbl.Position = UDim2.new(0, 106, 0, 52)
    subLbl.Size = UDim2.new(1, -130, 0, 16)
    subLbl.BackgroundTransparency = 1
    subLbl.Font = Enum.Font.BuilderSansMedium
    subLbl.TextSize = 12
    subLbl.TextXAlignment = Enum.TextXAlignment.Left
    subLbl.TextColor3 = Color3.fromRGB(148, 163, 184)
    subLbl.Text = "Adaptive Script Architecture"
    subLbl.Parent = card

    -- Detected Experience Card Strip (with live Roblox GameIcon!)
    local expStrip = Instance.new("Frame")
    expStrip.Position = UDim2.new(0, 22, 0, 102)
    expStrip.Size = UDim2.new(1, -44, 0, 46)
    expStrip.BackgroundColor3 = Color3.fromRGB(17, 24, 39)
    expStrip.BackgroundTransparency = 0.12
    expStrip.Parent = card
    local expCorner = Instance.new("UICorner")
    expCorner.CornerRadius = UDim.new(0, 10)
    expCorner.Parent = expStrip
    local expStroke = Instance.new("UIStroke")
    expStroke.Color = Color3.fromRGB(43, 59, 89)
    expStroke.Thickness = 1
    expStroke.Transparency = 0.3
    expStroke.Parent = expStrip

    local gameIcon = Instance.new("ImageLabel")
    gameIcon.Size = UDim2.fromOffset(30, 30)
    gameIcon.Position = UDim2.new(0, 8, 0.5, 0)
    gameIcon.AnchorPoint = Vector2.new(0, 0.5)
    gameIcon.BackgroundColor3 = Color3.fromRGB(28, 38, 59)
    gameIcon.ScaleType = Enum.ScaleType.Crop
    gameIcon.Image = if Icons and type(Icons.ResolveGameIcon) == "function" then Icons.ResolveGameIcon() else ""
    gameIcon.Parent = expStrip
    local giCorner = Instance.new("UICorner")
    giCorner.CornerRadius = UDim.new(0, 7)
    giCorner.Parent = gameIcon

    local gameTitleLbl = Instance.new("TextLabel")
    gameTitleLbl.Position = UDim2.new(0, 48, 0, 6)
    gameTitleLbl.Size = UDim2.new(1, -148, 0, 18)
    gameTitleLbl.BackgroundTransparency = 1
    gameTitleLbl.Font = Enum.Font.BuilderSansBold
    gameTitleLbl.TextSize = 13
    gameTitleLbl.TextXAlignment = Enum.TextXAlignment.Left
    gameTitleLbl.TextTruncate = Enum.TextTruncate.AtEnd
    gameTitleLbl.TextColor3 = Color3.fromRGB(241, 245, 249)
    gameTitleLbl.Text = "Scanning current experience"
    gameTitleLbl.Parent = expStrip

    local gameSubLbl = Instance.new("TextLabel")
    gameSubLbl.Position = UDim2.new(0, 48, 0, 24)
    gameSubLbl.Size = UDim2.new(1, -148, 0, 15)
    gameSubLbl.BackgroundTransparency = 1
    gameSubLbl.Font = Enum.Font.BuilderSans
    gameSubLbl.TextSize = 11
    gameSubLbl.TextXAlignment = Enum.TextXAlignment.Left
    gameSubLbl.TextColor3 = Color3.fromRGB(148, 163, 184)
    gameSubLbl.Text = "Place " .. tostring(game.PlaceId)
    gameSubLbl.Parent = expStrip

    local routePill = Instance.new("Frame")
    routePill.Position = UDim2.new(1, -10, 0.5, 0)
    routePill.AnchorPoint = Vector2.new(1, 0.5)
    routePill.Size = UDim2.fromOffset(82, 22)
    routePill.BackgroundColor3 = Color3.fromRGB(24, 34, 54)
    routePill.Parent = expStrip
    local rpCorner = Instance.new("UICorner")
    rpCorner.CornerRadius = UDim.new(0, 6)
    rpCorner.Parent = routePill
    local routeLbl = Instance.new("TextLabel")
    routeLbl.Size = UDim2.fromScale(1, 1)
    routeLbl.BackgroundTransparency = 1
    routeLbl.Font = Enum.Font.BuilderSansBold
    routeLbl.TextSize = 10
    routeLbl.TextColor3 = Color3.fromRGB(148, 163, 184)
    routeLbl.Text = "SCANNING"
    routeLbl.Parent = routePill

    -- 4-Stage visual stepper chips
    local stepperRow = Instance.new("Frame")
    stepperRow.Position = UDim2.new(0, 22, 0, 158)
    stepperRow.Size = UDim2.new(1, -44, 0, 22)
    stepperRow.BackgroundTransparency = 1
    stepperRow.Parent = card
    local stepGrid = Instance.new("UIGridLayout")
    stepGrid.CellSize = UDim2.new(0.25, -5, 1, 0)
    stepGrid.CellPadding = UDim2.fromOffset(6, 0)
    stepGrid.SortOrder = Enum.SortOrder.LayoutOrder
    stepGrid.Parent = stepperRow

    local stageDefs = {
        { Name = "Router", Threshold = 0.14 },
        { Name = "Detect", Threshold = 0.34 },
        { Name = "UI Core", Threshold = 0.64 },
        { Name = "Launch", Threshold = 0.96 },
    }
    local stageNodes = {}
    for idx, stDef in ipairs(stageDefs) do
        local chip = Instance.new("Frame")
        chip.LayoutOrder = idx
        chip.BackgroundColor3 = Color3.fromRGB(20, 28, 44)
        chip.Parent = stepperRow
        local chC = Instance.new("UICorner")
        chC.CornerRadius = UDim.new(0, 6)
        chC.Parent = chip
        local chDot = Instance.new("Frame")
        chDot.Size = UDim2.fromOffset(6, 6)
        chDot.Position = UDim2.new(0, 8, 0.5, 0)
        chDot.AnchorPoint = Vector2.new(0, 0.5)
        chDot.BackgroundColor3 = Color3.fromRGB(71, 85, 105)
        chDot.Parent = chip
        local dotC = Instance.new("UICorner")
        dotC.CornerRadius = UDim.new(1, 0)
        dotC.Parent = chDot
        local chLbl = Instance.new("TextLabel")
        chLbl.Position = UDim2.new(0, 19, 0, 0)
        chLbl.Size = UDim2.new(1, -22, 1, 0)
        chLbl.BackgroundTransparency = 1
        chLbl.Font = Enum.Font.BuilderSansMedium
        chLbl.TextSize = 11
        chLbl.TextXAlignment = Enum.TextXAlignment.Left
        chLbl.TextColor3 = Color3.fromRGB(100, 116, 139)
        chLbl.Text = stDef.Name
        chLbl.Parent = chip
        stageNodes[idx] = { Chip = chip, Dot = chDot, Lbl = chLbl, Threshold = stDef.Threshold, Active = false }
    end

    -- Step message + percentage
    local stepLbl = Instance.new("TextLabel")
    stepLbl.Position = UDim2.new(0, 22, 0, 192)
    stepLbl.Size = UDim2.new(1, -96, 0, 16)
    stepLbl.BackgroundTransparency = 1
    stepLbl.Font = Enum.Font.BuilderSansMedium
    stepLbl.TextSize = 12
    stepLbl.TextXAlignment = Enum.TextXAlignment.Left
    stepLbl.TextTruncate = Enum.TextTruncate.AtEnd
    stepLbl.TextColor3 = Color3.fromRGB(148, 163, 184)
    stepLbl.Text = "Preparing runtime..."
    stepLbl.Parent = card

    local pctLbl = Instance.new("TextLabel")
    pctLbl.Position = UDim2.new(1, -22, 0, 192)
    pctLbl.AnchorPoint = Vector2.new(1, 0)
    pctLbl.Size = UDim2.fromOffset(52, 16)
    pctLbl.BackgroundTransparency = 1
    pctLbl.Font = Enum.Font.BuilderSansBold
    pctLbl.TextSize = 12
    pctLbl.TextXAlignment = Enum.TextXAlignment.Right
    pctLbl.TextColor3 = Color3.fromRGB(125, 211, 252)
    pctLbl.Text = "5%"
    pctLbl.Parent = card

    -- Progress bar
    local barTrack = Instance.new("Frame")
    barTrack.Position = UDim2.new(0, 22, 0, 216)
    barTrack.Size = UDim2.new(1, -44, 0, 8)
    barTrack.BackgroundColor3 = Color3.fromRGB(24, 34, 54)
    barTrack.BorderSizePixel = 0
    barTrack.ClipsDescendants = true
    barTrack.Parent = card
    local trackCorner = Instance.new("UICorner")
    trackCorner.CornerRadius = UDim.new(1, 0)
    trackCorner.Parent = barTrack

    local barFill = Instance.new("Frame")
    barFill.Size = UDim2.new(0.05, 0, 1, 0)
    barFill.BackgroundColor3 = Color3.new(1, 1, 1)
    barFill.BorderSizePixel = 0
    barFill.Parent = barTrack
    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(1, 0)
    fillCorner.Parent = barFill
    local fillGrad = Instance.new("UIGradient")
    fillGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(14, 165, 233)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(186, 230, 253)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(56, 189, 248)),
    })
    fillGrad.Offset = Vector2.new(-0.8, 0)
    fillGrad.Parent = barFill

    -- Action row (errors only)
    local actionRow = Instance.new("Frame")
    actionRow.Position = UDim2.new(0, 22, 1, -42)
    actionRow.Size = UDim2.new(1, -44, 0, 30)
    actionRow.BackgroundTransparency = 1
    actionRow.Visible = false
    actionRow.Parent = card

    local retryBtn = Instance.new("TextButton")
    retryBtn.Size = UDim2.fromOffset(112, 28)
    retryBtn.BackgroundColor3 = Color3.fromRGB(14, 116, 144)
    retryBtn.TextColor3 = Color3.fromRGB(241, 245, 249)
    retryBtn.Font = Enum.Font.BuilderSansBold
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
    closeBtn.BackgroundColor3 = Color3.fromRGB(30, 41, 59)
    closeBtn.TextColor3 = Color3.fromRGB(203, 213, 225)
    closeBtn.Font = Enum.Font.BuilderSansMedium
    closeBtn.TextSize = 12
    closeBtn.Text = "Close"
    closeBtn.AutoButtonColor = false
    closeBtn.Parent = actionRow
    local cc = Instance.new("UICorner")
    cc.CornerRadius = UDim.new(0, 7)
    cc.Parent = closeBtn

    -- Continuous kinetic orbital animation
    local dead = false
    local t0 = os.clock()
    local animConn = RunService.RenderStepped:Connect(function()
        if dead or not gui.Parent then
            return
        end
        local elapsed = os.clock() - t0
        ringGrad.Rotation = (elapsed * 195) % 360
        strokeGrad.Rotation = (elapsed * 65) % 360
        shimmerGrad.Offset = Vector2.new(-1 + ((elapsed * 1.55) % 2), 0)
        fillGrad.Offset = Vector2.new(-1 + ((elapsed * 2.0) % 2), 0)
        local wave = (math.sin(elapsed * 4.4) + 1) * 0.5
        auraScale.Scale = 0.96 + wave * 0.14
        auraStroke.Transparency = 0.32 + wave * 0.5
    end)

    -- Load custom anime PFP emblem async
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

    -- Entrance transitions
    safeTween(scrim, TweenInfo.new(if fastMode then 0.14 else 0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        BackgroundTransparency = 0.54,
    })
    safeTween(card, TweenInfo.new(if fastMode then 0.14 else 0.30, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        BackgroundTransparency = 0.06,
    })
    safeTween(stroke, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        Transparency = 0.16,
    })
    safeTween(scale, TweenInfo.new(if fastMode then 0.16 else 0.34, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Scale = 1,
    })

    local ctrl = {}

    dismissBtn.MouseEnter:Connect(function()
        safeTween(dismissBtn, TweenInfo.new(0.14), { BackgroundTransparency = 0, TextColor3 = Color3.fromRGB(244, 63, 94) })
    end)
    dismissBtn.MouseLeave:Connect(function()
        safeTween(dismissBtn, TweenInfo.new(0.14), { BackgroundTransparency = 0.2, TextColor3 = Color3.fromRGB(148, 163, 184) })
    end)
    dismissBtn.Activated:Connect(function()
        ctrl:Close(true)
    end)

    function ctrl:SetGameText(expName, routeKind)
        if dead or not expStrip.Parent then
            return
        end
        local nameTxt = tostring(expName or "Roblox Experience")
        local kindTxt = tostring(routeKind or "Dedicated")
        local isDed = string.lower(kindTxt) == "dedicated"
        gameTitleLbl.Text = nameTxt
        gameSubLbl.Text = if isDed then "Dedicated module matched" else "Universal module fallback"
        routeLbl.Text = string.upper(kindTxt)
        safeTween(routePill, TweenInfo.new(0.2), {
            BackgroundColor3 = if isDed then Color3.fromRGB(14, 116, 144) else Color3.fromRGB(51, 65, 85),
        })
        routeLbl.TextColor3 = Color3.fromRGB(241, 245, 249)
        safeTween(expStroke, TweenInfo.new(0.25), { Color = Color3.fromRGB(56, 189, 248), Transparency = 0.2 })
    end

    function ctrl:SetProgress(pct, statusText)
        if dead or not gui.Parent then
            return
        end
        local clamped = math.clamp(pct or 0, 0.04, 1)
        pctLbl.Text = tostring(math.round(clamped * 100)) .. "%"
        if statusText then
            stepLbl.Text = tostring(statusText)
        end
        for _, node in ipairs(stageNodes) do
            if not node.Active and clamped >= node.Threshold then
                node.Active = true
                safeTween(node.Chip, TweenInfo.new(0.20), { BackgroundColor3 = Color3.fromRGB(24, 39, 64) })
                safeTween(node.Dot, TweenInfo.new(0.20), { BackgroundColor3 = Color3.fromRGB(56, 189, 248) })
                node.Lbl.TextColor3 = Color3.fromRGB(224, 242, 254)
            end
        end
        safeTween(barFill, TweenInfo.new(if fastMode then 0.10 else 0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
            Size = UDim2.new(clamped, 0, 1, 0),
        })
    end

    function ctrl:ShowError(errMsg, onRetry)
        if dead or not gui.Parent then
            return
        end
        stroke.Color = Color3.fromRGB(244, 63, 94)
        strokeGrad.Color = ColorSequence.new(Color3.fromRGB(244, 63, 94))
        fillGrad.Color = ColorSequence.new(Color3.fromRGB(244, 63, 94))
        pctLbl.TextColor3 = Color3.fromRGB(251, 113, 133)
        gameTitleLbl.TextColor3 = Color3.fromRGB(251, 113, 133)
        gameTitleLbl.Text = "Loader interrupted"
        gameSubLbl.Text = tostring(errMsg or "Download failed")
        stepLbl.Text = "Check your connection or retry"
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
                stroke.Color = Color3.fromRGB(56, 189, 248)
                strokeGrad.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(56, 189, 248)),
                    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(186, 230, 253)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(30, 58, 138)),
                })
                fillGrad.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(14, 165, 233)),
                    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(186, 230, 253)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(56, 189, 248)),
                })
                pctLbl.TextColor3 = Color3.fromRGB(125, 211, 252)
                gameTitleLbl.TextColor3 = Color3.fromRGB(241, 245, 249)
                task.spawn(onRetry)
            end)
        end
    end

    function ctrl:Close(immediate)
        if dead then
            return
        end
        dead = true
        if animConn then
            animConn:Disconnect()
        end
        if immediate or fastMode then
            if gui.Parent then gui:Destroy() end
            return
        end
        safeTween(scrim, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.In), { BackgroundTransparency = 1 })
        safeTween(scale, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In), { Scale = 0.90 })
        safeTween(card, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In), { BackgroundTransparency = 1 })
        safeTween(stroke, TweenInfo.new(0.20), { Transparency = 1 })
        task.wait(0.24)
        if gui.Parent then
            gui:Destroy()
        end
    end

    return ctrl
end

return Intro
