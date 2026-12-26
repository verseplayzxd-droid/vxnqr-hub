--[[
    VXNQR HUB - Sleek Obsidian & Azure Animated Boot Splash
    Neutral dark charcoal glass with one clean Azure shimmer sweep, anime PFP showcase,
    detected game card with thumbnail, and instant error recovery / dismiss.
]]

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")

local Intro = {}

local FONT_DISPLAY = "rbxasset://fonts/families/TitilliumWeb.json"
local FONT_UI = "rbxasset://fonts/families/Montserrat.json"
local FONT_MONO = "rbxasset://fonts/families/RobotoMono.json"

local function applyFont(lbl, familyJson, weight, fallbackEnum)
    local ok = pcall(function()
        lbl.FontFace = Font.new(familyJson, weight)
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

    -- Neutral dark backdrop scrim
    local scrim = Instance.new("Frame")
    scrim.Size = UDim2.fromScale(1, 1)
    scrim.BackgroundColor3 = Color3.fromRGB(7, 8, 11)
    scrim.BackgroundTransparency = 1
    scrim.BorderSizePixel = 0
    scrim.Parent = gui

    local baseW, baseH = 442, 212
    local card = Instance.new("Frame")
    card.Name = "BootCard"
    card.Size = UDim2.fromOffset(baseW, baseH)
    card.Position = UDim2.fromScale(0.5, 0.5)
    card.AnchorPoint = Vector2.new(0.5, 0.5)
    card.BackgroundColor3 = Color3.fromRGB(15, 16, 20)
    card.BackgroundTransparency = 1
    card.Active = true
    card.ClipsDescendants = true
    card.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 14)
    corner.Parent = card

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(46, 49, 60)
    stroke.Thickness = 1.2
    stroke.Transparency = 1
    stroke.Parent = card

    local scale = Instance.new("UIScale")
    scale.Scale = 0.88
    scale.Parent = card

    -- Subtle clean Azure top shimmer line
    local shimmerBar = Instance.new("Frame")
    shimmerBar.Size = UDim2.new(1, 0, 0, 2)
    shimmerBar.BorderSizePixel = 0
    shimmerBar.BackgroundColor3 = Color3.new(1, 1, 1)
    shimmerBar.ZIndex = 5
    shimmerBar.Parent = card
    local shimmerGrad = Instance.new("UIGradient")
    shimmerGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(30, 58, 138)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(96, 165, 250)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(30, 58, 138)),
    })
    shimmerGrad.Offset = Vector2.new(-1, 0)
    shimmerGrad.Parent = shimmerBar

    -- Custom Anime PFP showcase with sleek single-hue Azure rotating arc
    local ringFrame = Instance.new("Frame")
    ringFrame.Size = UDim2.fromOffset(64, 64)
    ringFrame.Position = UDim2.new(0, 22, 0, 24)
    ringFrame.BackgroundColor3 = Color3.new(1, 1, 1)
    ringFrame.ZIndex = 2
    ringFrame.Parent = card
    local ringC = Instance.new("UICorner")
    ringC.CornerRadius = UDim.new(1, 0)
    ringC.Parent = ringFrame
    local ringGrad = Instance.new("UIGradient")
    ringGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(96, 165, 250)),
        ColorSequenceKeypoint.new(0.45, Color3.fromRGB(59, 130, 246)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(36, 39, 48)),
    })
    ringGrad.Parent = ringFrame

    local pfpInner = Instance.new("ImageLabel")
    pfpInner.Size = UDim2.fromOffset(58, 58)
    pfpInner.Position = UDim2.fromScale(0.5, 0.5)
    pfpInner.AnchorPoint = Vector2.new(0.5, 0.5)
    pfpInner.BackgroundColor3 = Color3.fromRGB(22, 24, 30)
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

    -- Top-right Keyless badge + Dismiss button
    local modeBadge = Instance.new("Frame")
    modeBadge.Position = UDim2.new(1, -48, 0, 20)
    modeBadge.AnchorPoint = Vector2.new(1, 0)
    modeBadge.Size = UDim2.fromOffset(0, 22)
    modeBadge.AutomaticSize = Enum.AutomaticSize.X
    modeBadge.BackgroundColor3 = Color3.fromRGB(28, 30, 38)
    modeBadge.Parent = card
    local mbC = Instance.new("UICorner")
    mbC.CornerRadius = UDim.new(0, 6)
    mbC.Parent = modeBadge
    local mbStroke = Instance.new("UIStroke")
    mbStroke.Thickness = 1
    mbStroke.Color = Color3.fromRGB(48, 52, 66)
    mbStroke.Parent = modeBadge
    local mbP = Instance.new("UIPadding")
    mbP.PaddingLeft = UDim.new(0, 8)
    mbP.PaddingRight = UDim.new(0, 8)
    mbP.Parent = modeBadge
    local badgeLbl = Instance.new("TextLabel")
    badgeLbl.Size = UDim2.fromScale(0, 1)
    badgeLbl.AutomaticSize = Enum.AutomaticSize.X
    badgeLbl.BackgroundTransparency = 1
    applyFont(badgeLbl, FONT_MONO, Enum.FontWeight.Medium, Enum.Font.BuilderSansMedium)
    badgeLbl.TextSize = 10
    badgeLbl.TextColor3 = Color3.fromRGB(156, 163, 175)
    badgeLbl.Text = if opts.RequireKey then "KEY GATE" else "KEYLESS"
    badgeLbl.Parent = modeBadge

    local dismissBtn = Instance.new("TextButton")
    dismissBtn.Size = UDim2.fromOffset(22, 22)
    dismissBtn.Position = UDim2.new(1, -18, 0, 20)
    dismissBtn.AnchorPoint = Vector2.new(1, 0)
    dismissBtn.BackgroundColor3 = Color3.fromRGB(28, 30, 38)
    applyFont(dismissBtn, FONT_UI, Enum.FontWeight.Bold, Enum.Font.BuilderSansBold)
    dismissBtn.TextSize = 11
    dismissBtn.TextColor3 = Color3.fromRGB(156, 163, 175)
    dismissBtn.Text = "X"
    dismissBtn.AutoButtonColor = false
    dismissBtn.ZIndex = 6
    dismissBtn.Parent = card
    local disC = Instance.new("UICorner")
    disC.CornerRadius = UDim.new(0, 6)
    disC.Parent = dismissBtn

    -- Wordmark + subtitle
    local titleLbl = Instance.new("TextLabel")
    titleLbl.Position = UDim2.new(0, 100, 0, 28)
    titleLbl.Size = UDim2.new(1, -196, 0, 26)
    titleLbl.BackgroundTransparency = 1
    applyFont(titleLbl, FONT_DISPLAY, Enum.FontWeight.Bold, Enum.Font.BuilderSansBold)
    titleLbl.TextSize = 22
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.TextColor3 = Color3.fromRGB(244, 244, 246)
    titleLbl.Text = hubName
    titleLbl.Parent = card

    local subLbl = Instance.new("TextLabel")
    subLbl.Position = UDim2.new(0, 100, 0, 56)
    subLbl.Size = UDim2.new(1, -120, 0, 16)
    subLbl.BackgroundTransparency = 1
    applyFont(subLbl, FONT_UI, Enum.FontWeight.Regular, Enum.Font.BuilderSans)
    subLbl.TextSize = 12
    subLbl.TextXAlignment = Enum.TextXAlignment.Left
    subLbl.TextColor3 = Color3.fromRGB(156, 163, 175)
    subLbl.Text = "Preparing environment"
    subLbl.Parent = card

    -- Detected Experience Card
    local expStrip = Instance.new("Frame")
    expStrip.Position = UDim2.new(0, 22, 0, 102)
    expStrip.Size = UDim2.new(1, -44, 0, 48)
    expStrip.BackgroundColor3 = Color3.fromRGB(22, 24, 30)
    expStrip.Parent = card
    local expC = Instance.new("UICorner")
    expC.CornerRadius = UDim.new(0, 10)
    expC.Parent = expStrip
    local expStroke = Instance.new("UIStroke")
    expStroke.Color = Color3.fromRGB(44, 47, 58)
    expStroke.Thickness = 1
    expStroke.Parent = expStrip

    local gameIcon = Instance.new("ImageLabel")
    gameIcon.Size = UDim2.fromOffset(32, 32)
    gameIcon.Position = UDim2.new(0, 8, 0.5, 0)
    gameIcon.AnchorPoint = Vector2.new(0, 0.5)
    gameIcon.BackgroundColor3 = Color3.fromRGB(30, 32, 40)
    gameIcon.ScaleType = Enum.ScaleType.Crop
    gameIcon.Image = if Icons and type(Icons.ResolveGameIcon) == "function" then Icons.ResolveGameIcon() else ""
    gameIcon.Parent = expStrip
    local giC = Instance.new("UICorner")
    giC.CornerRadius = UDim.new(0, 7)
    giC.Parent = gameIcon

    local gameTitleLbl = Instance.new("TextLabel")
    gameTitleLbl.Position = UDim2.new(0, 50, 0, 7)
    gameTitleLbl.Size = UDim2.new(1, -150, 0, 18)
    gameTitleLbl.BackgroundTransparency = 1
    applyFont(gameTitleLbl, FONT_DISPLAY, Enum.FontWeight.Bold, Enum.Font.BuilderSansBold)
    gameTitleLbl.TextSize = 14
    gameTitleLbl.TextXAlignment = Enum.TextXAlignment.Left
    gameTitleLbl.TextTruncate = Enum.TextTruncate.AtEnd
    gameTitleLbl.TextColor3 = Color3.fromRGB(244, 244, 246)
    gameTitleLbl.Text = "Scanning experience"
    gameTitleLbl.Parent = expStrip

    local gameSubLbl = Instance.new("TextLabel")
    gameSubLbl.Position = UDim2.new(0, 50, 0, 26)
    gameSubLbl.Size = UDim2.new(1, -150, 0, 14)
    gameSubLbl.BackgroundTransparency = 1
    applyFont(gameSubLbl, FONT_UI, Enum.FontWeight.Regular, Enum.Font.BuilderSans)
    gameSubLbl.TextSize = 11
    gameSubLbl.TextXAlignment = Enum.TextXAlignment.Left
    gameSubLbl.TextColor3 = Color3.fromRGB(156, 163, 175)
    gameSubLbl.Text = "Place " .. tostring(game.PlaceId)
    gameSubLbl.Parent = expStrip

    local routePill = Instance.new("Frame")
    routePill.Position = UDim2.new(1, -10, 0.5, 0)
    routePill.AnchorPoint = Vector2.new(1, 0.5)
    routePill.Size = UDim2.fromOffset(82, 22)
    routePill.BackgroundColor3 = Color3.fromRGB(32, 35, 44)
    routePill.Parent = expStrip
    local rpC = Instance.new("UICorner")
    rpC.CornerRadius = UDim.new(0, 6)
    rpC.Parent = routePill
    local routeLbl = Instance.new("TextLabel")
    routeLbl.Size = UDim2.fromScale(1, 1)
    routeLbl.BackgroundTransparency = 1
    applyFont(routeLbl, FONT_MONO, Enum.FontWeight.Bold, Enum.Font.BuilderSansBold)
    routeLbl.TextSize = 10
    routeLbl.TextColor3 = Color3.fromRGB(156, 163, 175)
    routeLbl.Text = "SCANNING"
    routeLbl.Parent = routePill

    -- Step text + percentage
    local stepLbl = Instance.new("TextLabel")
    stepLbl.Position = UDim2.new(0, 22, 0, 164)
    stepLbl.Size = UDim2.new(1, -96, 0, 16)
    stepLbl.BackgroundTransparency = 1
    applyFont(stepLbl, FONT_UI, Enum.FontWeight.Medium, Enum.Font.BuilderSansMedium)
    stepLbl.TextSize = 12
    stepLbl.TextXAlignment = Enum.TextXAlignment.Left
    stepLbl.TextTruncate = Enum.TextTruncate.AtEnd
    stepLbl.TextColor3 = Color3.fromRGB(156, 163, 175)
    stepLbl.Text = "Preparing runtime..."
    stepLbl.Parent = card

    local pctLbl = Instance.new("TextLabel")
    pctLbl.Position = UDim2.new(1, -22, 0, 164)
    pctLbl.AnchorPoint = Vector2.new(1, 0)
    pctLbl.Size = UDim2.fromOffset(54, 16)
    pctLbl.BackgroundTransparency = 1
    applyFont(pctLbl, FONT_MONO, Enum.FontWeight.Bold, Enum.Font.BuilderSansBold)
    pctLbl.TextSize = 12
    pctLbl.TextXAlignment = Enum.TextXAlignment.Right
    pctLbl.TextColor3 = Color3.fromRGB(96, 165, 250)
    pctLbl.Text = "5%"
    pctLbl.Parent = card

    -- Single-hue sleek progress rail
    local barTrack = Instance.new("Frame")
    barTrack.Position = UDim2.new(0, 22, 0, 186)
    barTrack.Size = UDim2.new(1, -44, 0, 6)
    barTrack.BackgroundColor3 = Color3.fromRGB(32, 35, 44)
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
        ColorSequenceKeypoint.new(0, Color3.fromRGB(37, 99, 235)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(96, 165, 250)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(59, 130, 246)),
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
    retryBtn.BackgroundColor3 = Color3.fromRGB(59, 130, 246)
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
    closeBtn.BackgroundColor3 = Color3.fromRGB(34, 37, 46)
    closeBtn.TextColor3 = Color3.fromRGB(209, 213, 219)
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
        ringGrad.Rotation = (elapsed * 165) % 360
        shimmerGrad.Offset = Vector2.new(-1 + ((elapsed * 1.35) % 2), 0)
        fillGrad.Offset = Vector2.new(-1 + ((elapsed * 1.75) % 2), 0)
    end)

    task.spawn(function()
        if Icons then
            local img, okLogo = if type(Icons.ResolveHubLogo) == "function"
                then Icons.ResolveHubLogo(opts.CustomPfp or "assets/vxnqr_pfp.png", repoBase)
                else Icons.ResolveAvatar(opts.CustomPfp or "assets/vxnqr_pfp.png", repoBase)
            if not dead and pfpInner.Parent and type(img) == "string" and img ~= "" then
                pfpInner.Image = img
                if okLogo then
                    pfpScale.Scale = 0.84
                    safeTween(pfpScale, TweenInfo.new(0.26, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
                end
            end
        end
    end)

    safeTween(scrim, TweenInfo.new(if fastMode then 0.14 else 0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { BackgroundTransparency = 0.52 })
    safeTween(card, TweenInfo.new(if fastMode then 0.14 else 0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { BackgroundTransparency = 0.03 })
    safeTween(stroke, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Transparency = 0.15 })
    safeTween(scale, TweenInfo.new(if fastMode then 0.14 else 0.30, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })

    local ctrl = {}

    dismissBtn.MouseEnter:Connect(function()
        safeTween(dismissBtn, TweenInfo.new(0.14), { BackgroundColor3 = Color3.fromRGB(48, 52, 66), TextColor3 = Color3.fromRGB(239, 68, 68) })
    end)
    dismissBtn.MouseLeave:Connect(function()
        safeTween(dismissBtn, TweenInfo.new(0.14), { BackgroundColor3 = Color3.fromRGB(28, 30, 38), TextColor3 = Color3.fromRGB(156, 163, 175) })
    end)
    dismissBtn.Activated:Connect(function() ctrl:Close(true) end)

    function ctrl:SetGameText(expName, routeKind)
        if dead or not expStrip.Parent then return end
        local nameTxt = tostring(expName or "Roblox Experience")
        local kindTxt = tostring(routeKind or "Dedicated")
        local isDed = string.lower(kindTxt) == "dedicated"
        gameTitleLbl.Text = nameTxt
        gameSubLbl.Text = if isDed then "Dedicated module matched" else "Universal fallback module"
        routeLbl.Text = string.upper(kindTxt)
        safeTween(routePill, TweenInfo.new(0.2), {
            BackgroundColor3 = if isDed then Color3.fromRGB(30, 58, 138) else Color3.fromRGB(46, 49, 60),
        })
        routeLbl.TextColor3 = if isDed then Color3.fromRGB(191, 219, 254) else Color3.fromRGB(229, 231, 235)
        safeTween(expStroke, TweenInfo.new(0.22), { Color = Color3.fromRGB(59, 130, 246) })
    end

    function ctrl:SetProgress(pct, statusText)
        if dead or not gui.Parent then return end
        local clamped = math.clamp(pct or 0, 0.04, 1)
        pctLbl.Text = tostring(math.round(clamped * 100)) .. "%"
        if statusText then stepLbl.Text = tostring(statusText) end
        safeTween(barFill, TweenInfo.new(if fastMode then 0.10 else 0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
            Size = UDim2.new(clamped, 0, 1, 0),
        })
    end

    function ctrl:ShowError(errMsg, onRetry)
        if dead or not gui.Parent then return end
        stroke.Color = Color3.fromRGB(239, 68, 68)
        fillGrad.Color = ColorSequence.new(Color3.fromRGB(239, 68, 68))
        pctLbl.TextColor3 = Color3.fromRGB(248, 113, 113)
        gameTitleLbl.TextColor3 = Color3.fromRGB(248, 113, 113)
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
                stroke.Color = Color3.fromRGB(46, 49, 60)
                fillGrad.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(37, 99, 235)),
                    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(96, 165, 250)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(59, 130, 246)),
                })
                pctLbl.TextColor3 = Color3.fromRGB(96, 165, 250)
                gameTitleLbl.TextColor3 = Color3.fromRGB(244, 244, 246)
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
        safeTween(scrim, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In), { BackgroundTransparency = 1 })
        safeTween(scale, TweenInfo.new(0.20, Enum.EasingStyle.Quint, Enum.EasingDirection.In), { Scale = 0.90 })
        safeTween(card, TweenInfo.new(0.20, Enum.EasingStyle.Quint, Enum.EasingDirection.In), { BackgroundTransparency = 1 })
        safeTween(stroke, TweenInfo.new(0.18), { Transparency = 1 })
        task.wait(0.22)
        if gui.Parent then gui:Destroy() end
    end

    return ctrl
end

return Intro
