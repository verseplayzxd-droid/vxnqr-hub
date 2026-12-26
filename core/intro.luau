--[[
    VXNQR HUB - Non-Blocking Pro Animated Boot Intro & Error Card
    Features:
      - Multi-ring animated cyan aura & spinning gradient halo around custom PFP
      - Sweeping top light beam + ambient frosted gradient backdrop
      - Smooth animated progress fill with moving highlight streak & live % readout
      - Fail-safe dismiss button + automatic Retry / Close state on fetch errors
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

    local baseW, baseH = 414, 194
    local card = Instance.new("Frame")
    card.Name = "BootCard"
    card.Size = UDim2.fromOffset(baseW, baseH)
    card.Position = UDim2.fromScale(0.5, 0.5)
    card.AnchorPoint = Vector2.new(0.5, 0.5)
    card.BackgroundColor3 = Color3.fromRGB(11, 16, 28)
    card.BackgroundTransparency = 1
    card.Active = true
    card.ClipsDescendants = true
    card.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 16)
    corner.Parent = card

    local cardBgGrad = Instance.new("UIGradient")
    cardBgGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(16, 24, 42)),
        ColorSequenceKeypoint.new(0.55, Color3.fromRGB(10, 14, 24)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 22, 38)),
    })
    cardBgGrad.Rotation = 35
    cardBgGrad.Parent = card

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(56, 189, 248)
    stroke.Thickness = 1.4
    stroke.Transparency = 1
    stroke.Parent = card

    local strokeGrad = Instance.new("UIGradient")
    strokeGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(56, 189, 248)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(125, 211, 252)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(30, 58, 138)),
    })
    strokeGrad.Parent = stroke

    local scale = Instance.new("UIScale")
    scale.Scale = 0.84
    scale.Parent = card

    -- Sweeping top accent laser beam
    local shimmerBar = Instance.new("Frame")
    shimmerBar.Size = UDim2.new(1, 0, 0, 3)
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

    -- Pulsing outer aura ring behind PFP
    local auraRing = Instance.new("Frame")
    auraRing.Size = UDim2.fromOffset(74, 74)
    auraRing.Position = UDim2.new(0, 54, 0, 62)
    auraRing.AnchorPoint = Vector2.new(0.5, 0.5)
    auraRing.BackgroundTransparency = 1
    auraRing.Parent = card
    local auraCorner = Instance.new("UICorner")
    auraCorner.CornerRadius = UDim.new(1, 0)
    auraCorner.Parent = auraRing
    local auraStroke = Instance.new("UIStroke")
    auraStroke.Color = Color3.fromRGB(56, 189, 248)
    auraStroke.Thickness = 2
    auraStroke.Transparency = 0.55
    auraStroke.Parent = auraRing
    local auraScale = Instance.new("UIScale")
    auraScale.Scale = 1
    auraScale.Parent = auraRing

    -- Spinning gradient ring + custom anime PFP
    local ringFrame = Instance.new("Frame")
    ringFrame.Size = UDim2.fromOffset(64, 64)
    ringFrame.Position = UDim2.new(0, 54, 0, 62)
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
    pfpInner.Size = UDim2.fromOffset(58, 58)
    pfpInner.Position = UDim2.fromScale(0.5, 0.5)
    pfpInner.AnchorPoint = Vector2.new(0.5, 0.5)
    pfpInner.BackgroundColor3 = Color3.fromRGB(15, 23, 42)
    pfpInner.ScaleType = Enum.ScaleType.Crop
    pfpInner.Image = if Icons and type(Icons.InstantAvatarFallback) == "function" then Icons.InstantAvatarFallback() else ""
    pfpInner.ZIndex = 3
    pfpInner.Parent = ringFrame
    local pfpCorner = Instance.new("UICorner")
    pfpCorner.CornerRadius = UDim.new(1, 0)
    pfpCorner.Parent = pfpInner
    local pfpScale = Instance.new("UIScale")
    pfpScale.Scale = 1
    pfpScale.Parent = pfpInner

    -- Top-right status pill + fail-safe dismiss X button
    local modeBadge = Instance.new("Frame")
    modeBadge.Position = UDim2.new(1, -48, 0, 18)
    modeBadge.AnchorPoint = Vector2.new(1, 0)
    modeBadge.Size = UDim2.fromOffset(0, 20)
    modeBadge.AutomaticSize = Enum.AutomaticSize.X
    modeBadge.BackgroundColor3 = Color3.fromRGB(14, 116, 144)
    modeBadge.BackgroundTransparency = 0.35
    modeBadge.Parent = card
    local badgeCorner = Instance.new("UICorner")
    badgeCorner.CornerRadius = UDim.new(1, 0)
    badgeCorner.Parent = modeBadge
    local badgePad = Instance.new("UIPadding")
    badgePad.PaddingLeft = UDim.new(0, 8)
    badgePad.PaddingRight = UDim.new(0, 8)
    badgePad.Parent = modeBadge
    local badgeLbl = Instance.new("TextLabel")
    badgeLbl.Size = UDim2.fromScale(0, 1)
    badgeLbl.AutomaticSize = Enum.AutomaticSize.X
    badgeLbl.BackgroundTransparency = 1
    badgeLbl.Font = Enum.Font.BuilderSansBold
    badgeLbl.TextSize = 10
    badgeLbl.TextColor3 = Color3.fromRGB(224, 242, 254)
    badgeLbl.Text = if opts.RequireKey then "KEY CHECK" else "KEYLESS"
    badgeLbl.Parent = modeBadge

    local dismissBtn = Instance.new("TextButton")
    dismissBtn.Size = UDim2.fromOffset(22, 22)
    dismissBtn.Position = UDim2.new(1, -16, 0, 17)
    dismissBtn.AnchorPoint = Vector2.new(1, 0)
    dismissBtn.BackgroundColor3 = Color3.fromRGB(30, 41, 59)
    dismissBtn.BackgroundTransparency = 0.25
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

    -- Title & detected experience badge
    local titleLbl = Instance.new("TextLabel")
    titleLbl.Position = UDim2.new(0, 102, 0, 28)
    titleLbl.Size = UDim2.new(1, -196, 0, 24)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.BuilderSansBold
    titleLbl.TextSize = 19
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.TextColor3 = Color3.fromRGB(241, 245, 249)
    titleLbl.Text = hubName
    titleLbl.Parent = card

    local gamePill = Instance.new("Frame")
    gamePill.Position = UDim2.new(0, 102, 0, 56)
    gamePill.Size = UDim2.new(1, -122, 0, 24)
    gamePill.BackgroundColor3 = Color3.fromRGB(20, 29, 48)
    gamePill.BackgroundTransparency = 0.22
    gamePill.Parent = card
    local gpCorner = Instance.new("UICorner")
    gpCorner.CornerRadius = UDim.new(0, 7)
    gpCorner.Parent = gamePill
    local gpStroke = Instance.new("UIStroke")
    gpStroke.Color = Color3.fromRGB(56, 189, 248)
    gpStroke.Thickness = 1
    gpStroke.Transparency = 0.62
    gpStroke.Parent = gamePill

    local gameLbl = Instance.new("TextLabel")
    gameLbl.Position = UDim2.new(0, 9, 0, 0)
    gameLbl.Size = UDim2.new(1, -18, 1, 0)
    gameLbl.BackgroundTransparency = 1
    gameLbl.Font = Enum.Font.BuilderSansMedium
    gameLbl.TextSize = 12
    gameLbl.TextXAlignment = Enum.TextXAlignment.Left
    gameLbl.TextTruncate = Enum.TextTruncate.AtEnd
    gameLbl.TextColor3 = Color3.fromRGB(56, 189, 248)
    gameLbl.Text = "Detecting experience..."
    gameLbl.Parent = gamePill

    -- Live step label + percentage readout
    local stepLbl = Instance.new("TextLabel")
    stepLbl.Position = UDim2.new(0, 22, 0, 114)
    stepLbl.Size = UDim2.new(1, -96, 0, 18)
    stepLbl.BackgroundTransparency = 1
    stepLbl.Font = Enum.Font.BuilderSansMedium
    stepLbl.TextSize = 12
    stepLbl.TextXAlignment = Enum.TextXAlignment.Left
    stepLbl.TextTruncate = Enum.TextTruncate.AtEnd
    stepLbl.TextColor3 = Color3.fromRGB(148, 163, 184)
    stepLbl.Text = "Preparing runtime..."
    stepLbl.Parent = card

    local pctLbl = Instance.new("TextLabel")
    pctLbl.Position = UDim2.new(1, -22, 0, 114)
    pctLbl.AnchorPoint = Vector2.new(1, 0)
    pctLbl.Size = UDim2.fromOffset(52, 18)
    pctLbl.BackgroundTransparency = 1
    pctLbl.Font = Enum.Font.BuilderSansBold
    pctLbl.TextSize = 12
    pctLbl.TextXAlignment = Enum.TextXAlignment.Right
    pctLbl.TextColor3 = Color3.fromRGB(125, 211, 252)
    pctLbl.Text = "5%"
    pctLbl.Parent = card

    -- Progress bar with moving specular gradient
    local barTrack = Instance.new("Frame")
    barTrack.Position = UDim2.new(0, 22, 0, 138)
    barTrack.Size = UDim2.new(1, -44, 0, 8)
    barTrack.BackgroundColor3 = Color3.fromRGB(26, 36, 56)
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
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(125, 211, 252)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(56, 189, 248)),
    })
    fillGrad.Offset = Vector2.new(-0.8, 0)
    fillGrad.Parent = barFill

    local subFooter = Instance.new("TextLabel")
    subFooter.Position = UDim2.new(0, 22, 0, 155)
    subFooter.Size = UDim2.new(1, -44, 0, 16)
    subFooter.BackgroundTransparency = 1
    subFooter.Font = Enum.Font.BuilderSans
    subFooter.TextSize = 11
    subFooter.TextXAlignment = Enum.TextXAlignment.Left
    subFooter.TextColor3 = Color3.fromRGB(100, 116, 139)
    subFooter.Text = "Custom Frosted Glass Engine • Auto Router"
    subFooter.Parent = card

    -- Action row (hidden unless an error occurs)
    local actionRow = Instance.new("Frame")
    actionRow.Position = UDim2.new(0, 22, 1, -44)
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

    -- Continuous 60fps ring spin, pulse halo, shimmer sweep & card stroke orbit
    local dead = false
    local t0 = os.clock()
    local animConn = RunService.RenderStepped:Connect(function()
        if dead or not gui.Parent then
            return
        end
        local elapsed = os.clock() - t0
        ringGrad.Rotation = (elapsed * 185) % 360
        strokeGrad.Rotation = (elapsed * 65) % 360
        shimmerGrad.Offset = Vector2.new(-1 + ((elapsed * 1.55) % 2), 0)
        fillGrad.Offset = Vector2.new(-1 + ((elapsed * 1.9) % 2), 0)
        local wave = (math.sin(elapsed * 4.2) + 1) * 0.5
        auraScale.Scale = 0.96 + wave * 0.14
        auraStroke.Transparency = 0.35 + wave * 0.48
    end)

    -- Resolve custom anime PFP asynchronously with pop-in bounce
    task.spawn(function()
        if Icons and type(Icons.ResolveAvatar) == "function" then
            local img = Icons.ResolveAvatar(opts.CustomPfp or "assets/vxnqr_pfp.png", repoBase)
            if not dead and pfpInner.Parent and type(img) == "string" and img ~= "" then
                pfpInner.Image = img
                pfpScale.Scale = 0.85
                safeTween(pfpScale, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
            end
        end
    end)

    -- Entrance animation
    safeTween(card, TweenInfo.new(if fastMode then 0.14 else 0.30, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        BackgroundTransparency = 0.08,
    })
    safeTween(stroke, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        Transparency = 0.18,
    })
    safeTween(scale, TweenInfo.new(if fastMode then 0.16 else 0.34, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Scale = 1,
    })

    local ctrl = {}

    dismissBtn.MouseEnter:Connect(function()
        safeTween(dismissBtn, TweenInfo.new(0.14), { BackgroundTransparency = 0, TextColor3 = Color3.fromRGB(244, 63, 94) })
    end)
    dismissBtn.MouseLeave:Connect(function()
        safeTween(dismissBtn, TweenInfo.new(0.14), { BackgroundTransparency = 0.25, TextColor3 = Color3.fromRGB(148, 163, 184) })
    end)
    dismissBtn.Activated:Connect(function()
        ctrl:Close(true)
    end)

    function ctrl:SetGameText(txt)
        if not dead and gameLbl.Parent then
            gameLbl.Text = tostring(txt or "")
            gamePill.Position = UDim2.new(0, 110, 0, 56)
            safeTween(gamePill, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                Position = UDim2.new(0, 102, 0, 56),
            })
        end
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
        gameLbl.TextColor3 = Color3.fromRGB(251, 113, 133)
        gameLbl.Text = "Loader interrupted"
        stepLbl.Text = tostring(errMsg or "Download failed")
        subFooter.Visible = false
        card.Size = UDim2.fromOffset(baseW, baseH + 30)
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
                subFooter.Visible = true
                card.Size = UDim2.fromOffset(baseW, baseH)
                stroke.Color = Color3.fromRGB(56, 189, 248)
                strokeGrad.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(56, 189, 248)),
                    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(125, 211, 252)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(30, 58, 138)),
                })
                fillGrad.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(14, 165, 233)),
                    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(125, 211, 252)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(56, 189, 248)),
                })
                pctLbl.TextColor3 = Color3.fromRGB(125, 211, 252)
                gameLbl.TextColor3 = Color3.fromRGB(56, 189, 248)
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
        safeTween(scale, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In), { Scale = 0.88 })
        safeTween(card, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In), { BackgroundTransparency = 1 })
        safeTween(stroke, TweenInfo.new(0.20), { Transparency = 1 })
        task.wait(0.23)
        if gui.Parent then
            gui:Destroy()
        end
    end

    return ctrl
end

return Intro
