--[[
    VXNQR HUB - Sleek Animated Obsidian Boot Loader
    Layered depth glass card with orbiting Azure edge highlight, anime PFP pulse ring,
    live game-detection capsule, 4-stage milestone track, and seamless crossfade reveal.
]]

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")

local Intro = {}

local FONT_MAIN = "rbxasset://fonts/families/Montserrat.json"

local function applyFont(lbl, weight, fallbackEnum)
    local ok = pcall(function()
        lbl.FontFace = Font.new(FONT_MAIN, weight)
    end)
    if not ok and fallbackEnum then
        lbl.Font = fallbackEnum
    end
end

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

    local scrim = Instance.new("Frame")
    scrim.Size = UDim2.fromScale(1, 1)
    scrim.BackgroundColor3 = Color3.fromRGB(6, 7, 10)
    scrim.BackgroundTransparency = 1
    scrim.BorderSizePixel = 0
    scrim.Parent = gui

    local baseW, baseH = 432, 224
    local card = Instance.new("Frame")
    card.Name = "BootCard"
    card.Size = UDim2.fromOffset(baseW, baseH)
    card.Position = UDim2.new(0.5, 0, 0.5, 14)
    card.AnchorPoint = Vector2.new(0.5, 0.5)
    card.BackgroundColor3 = Color3.fromRGB(13, 14, 19)
    card.BackgroundTransparency = 1
    card.Active = true
    card.ClipsDescendants = true
    card.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 15)
    corner.Parent = card

    -- Rotating subtle OLED Azure specular edge gradient on border
    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.new(1, 1, 1)
    stroke.Thickness = 1.25
    stroke.Transparency = 1
    stroke.Parent = card

    local edgeGrad = Instance.new("UIGradient")
    edgeGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(36, 40, 52)),
        ColorSequenceKeypoint.new(0.35, Color3.fromRGB(36, 40, 52)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(96, 165, 250)),
        ColorSequenceKeypoint.new(0.65, Color3.fromRGB(36, 40, 52)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(36, 40, 52)),
    })
    edgeGrad.Parent = stroke

    local scale = Instance.new("UIScale")
    scale.Scale = 0.92
    scale.Parent = card

    -- Soft radial accent ambient wash behind PFP (subtle, zero rainbow)
    local ambientWash = Instance.new("Frame")
    ambientWash.Size = UDim2.fromOffset(190, 190)
    ambientWash.Position = UDim2.fromOffset(-42, -52)
    ambientWash.BackgroundColor3 = Color3.fromRGB(59, 130, 246)
    ambientWash.BackgroundTransparency = 0.92
    ambientWash.BorderSizePixel = 0
    ambientWash.ZIndex = 1
    ambientWash.Parent = card
    local awC = Instance.new("UICorner")
    awC.CornerRadius = UDim.new(1, 0)
    awC.Parent = ambientWash

    -- Expanding soft ripple ring behind PFP
    local pulseRing = Instance.new("Frame")
    pulseRing.Size = UDim2.fromOffset(64, 64)
    pulseRing.Position = UDim2.fromOffset(22, 22)
    pulseRing.BackgroundTransparency = 1
    pulseRing.ZIndex = 2
    pulseRing.Parent = card
    local prC = Instance.new("UICorner")
    prC.CornerRadius = UDim.new(1, 0)
    prC.Parent = pulseRing
    local prStroke = Instance.new("UIStroke")
    prStroke.Color = Color3.fromRGB(96, 165, 250)
    prStroke.Thickness = 1.2
    prStroke.Transparency = 0.55
    prStroke.Parent = pulseRing
    local prScale = Instance.new("UIScale")
    prScale.Scale = 1
    prScale.Parent = pulseRing

    -- Rotating Azure halo ring around PFP
    local ringFrame = Instance.new("Frame")
    ringFrame.Size = UDim2.fromOffset(64, 64)
    ringFrame.Position = UDim2.fromOffset(22, 22)
    ringFrame.BackgroundColor3 = Color3.new(1, 1, 1)
    ringFrame.ZIndex = 3
    ringFrame.Parent = card
    local ringC = Instance.new("UICorner")
    ringC.CornerRadius = UDim.new(1, 0)
    ringC.Parent = ringFrame
    local ringGrad = Instance.new("UIGradient")
    ringGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(147, 197, 253)),
        ColorSequenceKeypoint.new(0.4, Color3.fromRGB(59, 130, 246)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(30, 34, 44)),
    })
    ringGrad.Parent = ringFrame

    local pfpInner = Instance.new("ImageLabel")
    pfpInner.Size = UDim2.fromOffset(58, 58)
    pfpInner.Position = UDim2.fromScale(0.5, 0.5)
    pfpInner.AnchorPoint = Vector2.new(0.5, 0.5)
    pfpInner.BackgroundColor3 = Color3.fromRGB(19, 21, 28)
    pfpInner.ScaleType = Enum.ScaleType.Crop
    pfpInner.Image = ""
    pfpInner.ZIndex = 4
    pfpInner.Parent = ringFrame
    local pfpC = Instance.new("UICorner")
    pfpC.CornerRadius = UDim.new(1, 0)
    pfpC.Parent = pfpInner
    local pfpScale = Instance.new("UIScale")
    pfpScale.Scale = 1
    pfpScale.Parent = pfpInner

    -- Brand Wordmark + Tagline
    local titleLbl = Instance.new("TextLabel")
    titleLbl.Position = UDim2.fromOffset(100, 25)
    titleLbl.Size = UDim2.new(1, -184, 0, 24)
    titleLbl.BackgroundTransparency = 1
    applyFont(titleLbl, Enum.FontWeight.Bold, Enum.Font.BuilderSansBold)
    titleLbl.TextSize = 20
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.TextColor3 = Color3.fromRGB(246, 247, 250)
    titleLbl.Text = hubName
    titleLbl.ZIndex = 3
    titleLbl.Parent = card

    local subRow = Instance.new("Frame")
    subRow.Position = UDim2.fromOffset(100, 52)
    subRow.Size = UDim2.new(1, -122, 0, 18)
    subRow.BackgroundTransparency = 1
    subRow.ZIndex = 3
    subRow.Parent = card
    local subLayout = Instance.new("UIListLayout")
    subLayout.FillDirection = Enum.FillDirection.Horizontal
    subLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    subLayout.Padding = UDim.new(0, 7)
    subLayout.Parent = subRow

    local modePill = Instance.new("Frame")
    modePill.Size = UDim2.fromOffset(0, 18)
    modePill.AutomaticSize = Enum.AutomaticSize.X
    modePill.BackgroundColor3 = Color3.fromRGB(22, 26, 36)
    modePill.LayoutOrder = 1
    modePill.Parent = subRow
    local mpC = Instance.new("UICorner")
    mpC.CornerRadius = UDim.new(0, 5)
    mpC.Parent = modePill
    local mpS = Instance.new("UIStroke")
    mpS.Color = Color3.fromRGB(46, 52, 68)
    mpS.Thickness = 1
    mpS.Parent = modePill
    local mpPad = Instance.new("UIPadding")
    mpPad.PaddingLeft = UDim.new(0, 7)
    mpPad.PaddingRight = UDim.new(0, 7)
    mpPad.Parent = modePill
    local badgeLbl = Instance.new("TextLabel")
    badgeLbl.Size = UDim2.fromScale(0, 1)
    badgeLbl.AutomaticSize = Enum.AutomaticSize.X
    badgeLbl.BackgroundTransparency = 1
    applyFont(badgeLbl, Enum.FontWeight.Bold, Enum.Font.BuilderSansBold)
    badgeLbl.TextSize = 9
    badgeLbl.TextColor3 = Color3.fromRGB(96, 165, 250)
    badgeLbl.Text = if opts.RequireKey then "KEY GATE" else "KEYLESS"
    badgeLbl.Parent = modePill

    local subLbl = Instance.new("TextLabel")
    subLbl.Size = UDim2.fromOffset(0, 18)
    subLbl.AutomaticSize = Enum.AutomaticSize.X
    subLbl.BackgroundTransparency = 1
    applyFont(subLbl, Enum.FontWeight.Medium, Enum.Font.BuilderSansMedium)
    subLbl.TextSize = 11
    subLbl.TextColor3 = Color3.fromRGB(148, 163, 184)
    subLbl.Text = "Auto-Router · v4"
    subLbl.LayoutOrder = 2
    subLbl.Parent = subRow

    -- Top-right ghost dismiss button
    local dismissBtn = Instance.new("TextButton")
    dismissBtn.Size = UDim2.fromOffset(24, 24)
    dismissBtn.Position = UDim2.new(1, -18, 0, 20)
    dismissBtn.AnchorPoint = Vector2.new(1, 0)
    dismissBtn.BackgroundColor3 = Color3.fromRGB(30, 34, 44)
    dismissBtn.BackgroundTransparency = 1
    dismissBtn.Text = ""
    dismissBtn.AutoButtonColor = false
    dismissBtn.ZIndex = 6
    dismissBtn.Parent = card
    local disC = Instance.new("UICorner")
    disC.CornerRadius = UDim.new(0, 6)
    disC.Parent = dismissBtn
    local dismissIc = Instance.new("ImageLabel")
    dismissIc.Size = UDim2.fromOffset(12, 12)
    dismissIc.Position = UDim2.fromScale(0.5, 0.5)
    dismissIc.AnchorPoint = Vector2.new(0.5, 0.5)
    dismissIc.BackgroundTransparency = 1
    dismissIc.ScaleType = Enum.ScaleType.Fit
    dismissIc.ImageColor3 = Color3.fromRGB(148, 163, 184)
    dismissIc.Parent = dismissBtn
    if Icons and type(Icons.Apply) == "function" then
        Icons.Apply(dismissIc, "x", repoBase, Color3.fromRGB(148, 163, 184))
    else
        dismissBtn.Text = "X"
        dismissBtn.TextColor3 = Color3.fromRGB(148, 163, 184)
        applyFont(dismissBtn, Enum.FontWeight.Bold, Enum.Font.BuilderSansBold)
        dismissBtn.TextSize = 11
    end

    -- Detected Experience Capsule
    local expStrip = Instance.new("Frame")
    expStrip.Position = UDim2.fromOffset(22, 98)
    expStrip.Size = UDim2.new(1, -44, 0, 50)
    expStrip.BackgroundColor3 = Color3.fromRGB(19, 21, 28)
    expStrip.ZIndex = 3
    expStrip.Parent = card
    local expC = Instance.new("UICorner")
    expC.CornerRadius = UDim.new(0, 10)
    expC.Parent = expStrip
    local expStroke = Instance.new("UIStroke")
    expStroke.Color = Color3.fromRGB(40, 44, 56)
    expStroke.Thickness = 1
    expStroke.Parent = expStrip
    local expScale = Instance.new("UIScale")
    expScale.Scale = 1
    expScale.Parent = expStrip

    local gameIcon = Instance.new("ImageLabel")
    gameIcon.Size = UDim2.fromOffset(34, 34)
    gameIcon.Position = UDim2.new(0, 8, 0.5, 0)
    gameIcon.AnchorPoint = Vector2.new(0, 0.5)
    gameIcon.BackgroundColor3 = Color3.fromRGB(28, 31, 40)
    gameIcon.ScaleType = Enum.ScaleType.Crop
    gameIcon.Image = if Icons and type(Icons.ResolveGameIcon) == "function" then Icons.ResolveGameIcon() else ""
    gameIcon.Parent = expStrip
    local giC = Instance.new("UICorner")
    giC.CornerRadius = UDim.new(0, 7)
    giC.Parent = gameIcon

    local gameTitleLbl = Instance.new("TextLabel")
    gameTitleLbl.Position = UDim2.fromOffset(52, 8)
    gameTitleLbl.Size = UDim2.new(1, -152, 0, 18)
    gameTitleLbl.BackgroundTransparency = 1
    applyFont(gameTitleLbl, Enum.FontWeight.Bold, Enum.Font.BuilderSansBold)
    gameTitleLbl.TextSize = 13
    gameTitleLbl.TextXAlignment = Enum.TextXAlignment.Left
    gameTitleLbl.TextTruncate = Enum.TextTruncate.AtEnd
    gameTitleLbl.TextColor3 = Color3.fromRGB(244, 245, 248)
    gameTitleLbl.Text = "Scanning experience..."
    gameTitleLbl.Parent = expStrip

    local gameSubLbl = Instance.new("TextLabel")
    gameSubLbl.Position = UDim2.fromOffset(52, 27)
    gameSubLbl.Size = UDim2.new(1, -152, 0, 14)
    gameSubLbl.BackgroundTransparency = 1
    applyFont(gameSubLbl, Enum.FontWeight.Regular, Enum.Font.BuilderSans)
    gameSubLbl.TextSize = 10
    gameSubLbl.TextXAlignment = Enum.TextXAlignment.Left
    gameSubLbl.TextColor3 = Color3.fromRGB(148, 163, 184)
    gameSubLbl.Text = "Place " .. tostring(game.PlaceId)
    gameSubLbl.Parent = expStrip

    local routePill = Instance.new("Frame")
    routePill.Position = UDim2.new(1, -10, 0.5, 0)
    routePill.AnchorPoint = Vector2.new(1, 0.5)
    routePill.Size = UDim2.fromOffset(88, 22)
    routePill.BackgroundColor3 = Color3.fromRGB(28, 32, 42)
    routePill.Parent = expStrip
    local rpC = Instance.new("UICorner")
    rpC.CornerRadius = UDim.new(0, 6)
    rpC.Parent = routePill
    local routeDot = Instance.new("Frame")
    routeDot.Size = UDim2.fromOffset(6, 6)
    routeDot.Position = UDim2.new(0, 8, 0.5, 0)
    routeDot.AnchorPoint = Vector2.new(0, 0.5)
    routeDot.BackgroundColor3 = Color3.fromRGB(148, 163, 184)
    routeDot.BorderSizePixel = 0
    routeDot.Parent = routePill
    local rdC = Instance.new("UICorner")
    rdC.CornerRadius = UDim.new(1, 0)
    rdC.Parent = routeDot
    local routeLbl = Instance.new("TextLabel")
    routeLbl.Position = UDim2.fromOffset(17, 0)
    routeLbl.Size = UDim2.new(1, -21, 1, 0)
    routeLbl.BackgroundTransparency = 1
    applyFont(routeLbl, Enum.FontWeight.Bold, Enum.Font.BuilderSansBold)
    routeLbl.TextSize = 9
    routeLbl.TextColor3 = Color3.fromRGB(148, 163, 184)
    routeLbl.Text = "DETECTING"
    routeLbl.Parent = routePill

    -- 4 Minimalist Milestone Nodes (Init -> Detect -> Assets -> Mount)
    local stageNames = { "Init", "Detect", "Assets", "Mount" }
    local stageNodes = {}
    local railWrap = Instance.new("Frame")
    railWrap.Position = UDim2.fromOffset(22, 162)
    railWrap.Size = UDim2.new(1, -44, 0, 14)
    railWrap.BackgroundTransparency = 1
    railWrap.ZIndex = 3
    railWrap.Parent = card

    for i, sName in ipairs(stageNames) do
        local frac = (i - 1) / (#stageNames - 1)
        local anchorX = if i == 1 then 0 elseif i == #stageNames then 1 else 0.5
        local node = Instance.new("Frame")
        node.Position = UDim2.fromScale(frac, 0.5)
        node.AnchorPoint = Vector2.new(anchorX, 0.5)
        node.Size = UDim2.fromOffset(0, 14)
        node.AutomaticSize = Enum.AutomaticSize.X
        node.BackgroundTransparency = 1
        node.Parent = railWrap
        local nL = Instance.new("UIListLayout")
        nL.FillDirection = Enum.FillDirection.Horizontal
        nL.VerticalAlignment = Enum.VerticalAlignment.Center
        nL.Padding = UDim.new(0, 5)
        nL.Parent = node
        local dot = Instance.new("Frame")
        dot.Size = UDim2.fromOffset(6, 6)
        dot.BackgroundColor3 = Color3.fromRGB(52, 58, 74)
        dot.BorderSizePixel = 0
        dot.Parent = node
        local dc = Instance.new("UICorner")
        dc.CornerRadius = UDim.new(1, 0)
        dc.Parent = dot
        local nl = Instance.new("TextLabel")
        nl.Size = UDim2.fromOffset(0, 14)
        nl.AutomaticSize = Enum.AutomaticSize.X
        nl.BackgroundTransparency = 1
        applyFont(nl, Enum.FontWeight.Medium, Enum.Font.BuilderSansMedium)
        nl.TextSize = 10
        nl.TextColor3 = Color3.fromRGB(100, 112, 134)
        nl.Text = sName
        nl.Parent = node
        stageNodes[i] = { Dot = dot, Label = nl }
    end

    -- Status line + Percentage + Fluid Progress Rail
    local stepLbl = Instance.new("TextLabel")
    stepLbl.Position = UDim2.fromOffset(22, 184)
    stepLbl.Size = UDim2.new(1, -96, 0, 15)
    stepLbl.BackgroundTransparency = 1
    applyFont(stepLbl, Enum.FontWeight.Medium, Enum.Font.BuilderSansMedium)
    stepLbl.TextSize = 11
    stepLbl.TextXAlignment = Enum.TextXAlignment.Left
    stepLbl.TextTruncate = Enum.TextTruncate.AtEnd
    stepLbl.TextColor3 = Color3.fromRGB(165, 176, 196)
    stepLbl.Text = "Starting runtime..."
    stepLbl.ZIndex = 3
    stepLbl.Parent = card

    local pctLbl = Instance.new("TextLabel")
    pctLbl.Position = UDim2.new(1, -22, 0, 184)
    pctLbl.AnchorPoint = Vector2.new(1, 0)
    pctLbl.Size = UDim2.fromOffset(52, 15)
    pctLbl.BackgroundTransparency = 1
    applyFont(pctLbl, Enum.FontWeight.Bold, Enum.Font.BuilderSansBold)
    pctLbl.TextSize = 11
    pctLbl.TextXAlignment = Enum.TextXAlignment.Right
    pctLbl.TextColor3 = Color3.fromRGB(96, 165, 250)
    pctLbl.Text = "4%"
    pctLbl.ZIndex = 3
    pctLbl.Parent = card

    local barTrack = Instance.new("Frame")
    barTrack.Position = UDim2.fromOffset(22, 204)
    barTrack.Size = UDim2.new(1, -44, 0, 4)
    barTrack.BackgroundColor3 = Color3.fromRGB(28, 32, 42)
    barTrack.BorderSizePixel = 0
    barTrack.ClipsDescendants = true
    barTrack.ZIndex = 3
    barTrack.Parent = card
    local trC = Instance.new("UICorner")
    trC.CornerRadius = UDim.new(1, 0)
    trC.Parent = barTrack

    local barFill = Instance.new("Frame")
    barFill.Size = UDim2.new(0.04, 0, 1, 0)
    barFill.BackgroundColor3 = Color3.new(1, 1, 1)
    barFill.BorderSizePixel = 0
    barFill.Parent = barTrack
    local flC = Instance.new("UICorner")
    flC.CornerRadius = UDim.new(1, 0)
    flC.Parent = barFill
    local fillGrad = Instance.new("UIGradient")
    fillGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(37, 99, 235)),
        ColorSequenceKeypoint.new(0.65, Color3.fromRGB(59, 130, 246)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(147, 197, 253)),
    })
    fillGrad.Offset = Vector2.new(-0.8, 0)
    fillGrad.Parent = barFill

    -- Action row (errors only)
    local actionRow = Instance.new("Frame")
    actionRow.Position = UDim2.new(0, 22, 1, -38)
    actionRow.Size = UDim2.new(1, -44, 0, 28)
    actionRow.BackgroundTransparency = 1
    actionRow.Visible = false
    actionRow.ZIndex = 4
    actionRow.Parent = card

    local retryBtn = Instance.new("TextButton")
    retryBtn.Size = UDim2.fromOffset(108, 28)
    retryBtn.BackgroundColor3 = Color3.fromRGB(59, 130, 246)
    retryBtn.TextColor3 = Color3.fromRGB(248, 250, 252)
    applyFont(retryBtn, Enum.FontWeight.Bold, Enum.Font.BuilderSansBold)
    retryBtn.TextSize = 11
    retryBtn.Text = "Retry"
    retryBtn.AutoButtonColor = false
    retryBtn.Parent = actionRow
    local rc = Instance.new("UICorner")
    rc.CornerRadius = UDim.new(0, 7)
    rc.Parent = retryBtn

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.fromOffset(88, 28)
    closeBtn.Position = UDim2.fromOffset(116, 0)
    closeBtn.BackgroundColor3 = Color3.fromRGB(30, 34, 44)
    closeBtn.TextColor3 = Color3.fromRGB(209, 213, 219)
    applyFont(closeBtn, Enum.FontWeight.Medium, Enum.Font.BuilderSansMedium)
    closeBtn.TextSize = 11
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
        ringGrad.Rotation = (elapsed * 155) % 360
        edgeGrad.Rotation = (elapsed * 48) % 360
        fillGrad.Offset = Vector2.new(-0.9 + ((elapsed * 1.45) % 1.8), 0)
        local pPhase = (elapsed * 0.55) % 1
        prScale.Scale = 1 + pPhase * 0.34
        prStroke.Transparency = 0.52 + pPhase * 0.48
        local pulseAlpha = 0.5 + 0.5 * math.sin(elapsed * 4.5)
        routeDot.BackgroundTransparency = 0.1 + pulseAlpha * 0.45
    end)

    task.spawn(function()
        if Icons then
            local img, okLogo = if type(Icons.ResolveHubLogo) == "function"
                then Icons.ResolveHubLogo(opts.CustomPfp or "assets/vxnqr_pfp.png", repoBase)
                else Icons.ResolveAvatar(opts.CustomPfp or "assets/vxnqr_pfp.png", repoBase)
            if not dead and pfpInner.Parent and type(img) == "string" and img ~= "" then
                pfpInner.Image = img
                if okLogo then
                    pfpScale.Scale = 0.85
                    safeTween(pfpScale, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
                end
            end
        end
    end)

    safeTween(scrim, TweenInfo.new(if fastMode then 0.12 else 0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { BackgroundTransparency = 0.56 })
    safeTween(card, TweenInfo.new(if fastMode then 0.12 else 0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        BackgroundTransparency = 0.02,
        Position = UDim2.new(0.5, 0, 0.5, 0),
    })
    safeTween(stroke, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Transparency = 0.18 })
    safeTween(scale, TweenInfo.new(if fastMode then 0.12 else 0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })

    local ctrl = {}
    local curStage = 0

    local function highlightStage(stageIdx)
        if stageIdx <= curStage then return end
        curStage = stageIdx
        for i, n in ipairs(stageNodes) do
            if i < stageIdx then
                safeTween(n.Dot, TweenInfo.new(0.2), { BackgroundColor3 = Color3.fromRGB(34, 197, 94) })
                safeTween(n.Label, TweenInfo.new(0.2), { TextColor3 = Color3.fromRGB(203, 213, 225) })
            elseif i == stageIdx then
                safeTween(n.Dot, TweenInfo.new(0.2), { BackgroundColor3 = Color3.fromRGB(96, 165, 250) })
                safeTween(n.Label, TweenInfo.new(0.2), { TextColor3 = Color3.fromRGB(244, 245, 248) })
            else
                safeTween(n.Dot, TweenInfo.new(0.2), { BackgroundColor3 = Color3.fromRGB(52, 58, 74) })
                safeTween(n.Label, TweenInfo.new(0.2), { TextColor3 = Color3.fromRGB(100, 112, 134) })
            end
        end
    end
    highlightStage(1)

    dismissBtn.MouseEnter:Connect(function()
        safeTween(dismissBtn, TweenInfo.new(0.14), { BackgroundTransparency = 0.1 })
        safeTween(dismissIc, TweenInfo.new(0.14), { ImageColor3 = Color3.fromRGB(239, 68, 68) })
    end)
    dismissBtn.MouseLeave:Connect(function()
        safeTween(dismissBtn, TweenInfo.new(0.14), { BackgroundTransparency = 1 })
        safeTween(dismissIc, TweenInfo.new(0.14), { ImageColor3 = Color3.fromRGB(148, 163, 184) })
    end)
    dismissBtn.Activated:Connect(function() ctrl:Close(true) end)

    function ctrl:SetGameText(expName, routeKind)
        if dead or not expStrip.Parent then return end
        local nameTxt = tostring(expName or "Roblox Experience")
        local kindTxt = tostring(routeKind or "Dedicated")
        local isDed = string.lower(kindTxt) == "dedicated"
        gameTitleLbl.Text = nameTxt
        gameSubLbl.Text = if isDed then ("Dedicated module · Place " .. tostring(game.PlaceId)) else ("Universal mode · Place " .. tostring(game.PlaceId))
        routeLbl.Text = string.upper(kindTxt)
        routeDot.BackgroundColor3 = if isDed then Color3.fromRGB(34, 197, 94) else Color3.fromRGB(96, 165, 250)
        safeTween(routePill, TweenInfo.new(0.2), {
            BackgroundColor3 = if isDed then Color3.fromRGB(20, 44, 92) else Color3.fromRGB(36, 40, 52),
        })
        routeLbl.TextColor3 = if isDed then Color3.fromRGB(191, 219, 254) else Color3.fromRGB(226, 232, 240)
        expScale.Scale = 0.965
        safeTween(expScale, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
        safeTween(expStroke, TweenInfo.new(0.22), { Color = Color3.fromRGB(59, 130, 246) })
    end

    function ctrl:SetProgress(pct, statusText, explicitStage)
        if dead or not gui.Parent then return end
        local clamped = math.clamp(pct or 0, 0.04, 1)
        pctLbl.Text = tostring(math.round(clamped * 100)) .. "%"
        if statusText then stepLbl.Text = tostring(statusText) end
        local inferred = explicitStage or (if clamped >= 0.99 then 5 elseif clamped >= 0.72 then 4 elseif clamped >= 0.48 then 3 elseif clamped >= 0.25 then 2 else 1)
        highlightStage(inferred)
        safeTween(barFill, TweenInfo.new(if fastMode then 0.09 else 0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
            Size = UDim2.new(clamped, 0, 1, 0),
        })
    end

    function ctrl:ShowError(errMsg, onRetry)
        if dead or not gui.Parent then return end
        edgeGrad.Color = ColorSequence.new(Color3.fromRGB(239, 68, 68))
        fillGrad.Color = ColorSequence.new(Color3.fromRGB(239, 68, 68))
        pctLbl.TextColor3 = Color3.fromRGB(248, 113, 113)
        gameTitleLbl.TextColor3 = Color3.fromRGB(248, 113, 113)
        gameTitleLbl.Text = "Loader interrupted"
        gameSubLbl.Text = tostring(errMsg or "Download failed")
        stepLbl.Text = "Check connection or retry"
        card.Size = UDim2.fromOffset(baseW, baseH + 40)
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
                edgeGrad.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(36, 40, 52)),
                    ColorSequenceKeypoint.new(0.35, Color3.fromRGB(36, 40, 52)),
                    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(96, 165, 250)),
                    ColorSequenceKeypoint.new(0.65, Color3.fromRGB(36, 40, 52)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(36, 40, 52)),
                })
                fillGrad.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(37, 99, 235)),
                    ColorSequenceKeypoint.new(0.65, Color3.fromRGB(59, 130, 246)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(147, 197, 253)),
                })
                pctLbl.TextColor3 = Color3.fromRGB(96, 165, 250)
                gameTitleLbl.TextColor3 = Color3.fromRGB(244, 245, 248)
                curStage = 0
                highlightStage(1)
                task.spawn(onRetry)
            end)
        end
    end

    function ctrl:Close(immediate)
        if dead then return end
        dead = true
        if animConn then animConn:Disconnect() end
        if immediate then
            if gui.Parent then gui:Destroy() end
            return
        end
        safeTween(scrim, TweenInfo.new(0.20, Enum.EasingStyle.Quint, Enum.EasingDirection.In), { BackgroundTransparency = 1 })
        safeTween(scale, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.In), { Scale = 0.93 })
        safeTween(card, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
            BackgroundTransparency = 1,
            Position = UDim2.new(0.5, 0, 0.5, -10),
        })
        safeTween(stroke, TweenInfo.new(0.16), { Transparency = 1 })
        task.wait(0.20)
        if gui.Parent then gui:Destroy() end
    end

    return ctrl
end

return Intro
