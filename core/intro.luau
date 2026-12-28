--[[
    VXNQR HUB - Storyboard-Matched Animated Boot Loader
    Sleek dark navy-obsidian split-card design (#0B0E18 + #3B82F6 electric blue):
      1. Boot / Game Detect: Left-side Anime PFP hero with gradient fade + VXNQR title + live game pill
      2. Executing...: Smoothly transitions into rotating neon-blue ring spinner + slim progress rail
      3. Success: Crisp green checkmark ("Script Executed! Enjoy your script.") -> crossfade reveal
      4. Error Recovery: Clean Retry / Close controls on network/module failure
    Parented strictly to gethui() (with safe fallback) — zero Lighting/Camera/CoreGui injections.
]]

local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")

local Intro = {}

local function getSafeRoot()
    if RunService:IsStudio() then
        local lp = Players.LocalPlayer
        if lp then
            local pg = lp:FindFirstChildOfClass("PlayerGui")
            if pg then return pg end
        end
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

function Intro.Start(opts)
    opts = opts or {}
    local Icons = opts.Icons
    local repoBase = opts.RepoBase or ""
    local hubName = opts.HubName or "VXNQR"
    local fastMode = opts.FastMode == true

    local root = getSafeRoot()
    local old = root:FindFirstChild("VxnqrBootLoader")
    if old then
        pcall(function() old:Destroy() end)
    end

    local gui = Instance.new("ScreenGui")
    gui.Name = "VxnqrBootLoader"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.DisplayOrder = 2147483647
    gui:SetAttribute("VXNQR_UI", true)
    gui.Parent = root

    -- Main sleek dark-navy glass card (432x204)
    local card = Instance.new("Frame")
    card.Name = "LoaderCard"
    card.AnchorPoint = Vector2.new(0.5, 0.5)
    card.Position = UDim2.fromScale(0.5, 0.48)
    card.Size = UDim2.fromOffset(432, 204)
    card.BackgroundColor3 = Color3.fromRGB(11, 14, 24)
    card.BackgroundTransparency = 1
    card.BorderSizePixel = 0
    card.ClipsDescendants = true
    card.Parent = gui

    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 14)

    local cardStroke = Instance.new("UIStroke")
    cardStroke.Color = Color3.fromRGB(59, 130, 246)
    cardStroke.Thickness = 1.35
    cardStroke.Transparency = 1
    cardStroke.Parent = card

    local bgGrad = Instance.new("UIGradient")
    bgGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(14, 19, 34)),
        ColorSequenceKeypoint.new(0.55, Color3.fromRGB(10, 13, 22)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(13, 18, 32)),
    })
    bgGrad.Rotation = 25
    bgGrad.Parent = card

    -- Close button top-right
    local closeTop = Instance.new("TextButton")
    closeTop.AutoButtonColor = false
    closeTop.AnchorPoint = Vector2.new(1, 0)
    closeTop.Position = UDim2.new(1, -12, 0, 10)
    closeTop.Size = UDim2.fromOffset(22, 22)
    closeTop.BackgroundTransparency = 1
    closeTop.Font = Enum.Font.GothamBold
    closeTop.Text = "×"
    closeTop.TextColor3 = Color3.fromRGB(148, 163, 184)
    closeTop.TextSize = 18
    closeTop.ZIndex = 10
    closeTop.Parent = card

    -- =========================================================================
    -- VIEW 1: SPLIT HERO + EXECUTING VIEW
    -- =========================================================================
    local mainView = Instance.new("Frame")
    mainView.Name = "MainView"
    mainView.Size = UDim2.fromScale(1, 1)
    mainView.BackgroundTransparency = 1
    mainView.Parent = card

    -- Left Anime Hero Artwork with smooth edge fade
    local heroFrame = Instance.new("Frame")
    heroFrame.Size = UDim2.new(0, 176, 1, 0)
    heroFrame.BackgroundColor3 = Color3.fromRGB(16, 22, 38)
    heroFrame.BorderSizePixel = 0
    heroFrame.ClipsDescendants = true
    heroFrame.Parent = mainView

    local heroImg = Instance.new("ImageLabel")
    heroImg.Size = UDim2.fromScale(1, 1)
    heroImg.BackgroundTransparency = 1
    heroImg.ScaleType = Enum.ScaleType.Crop
    heroImg.ImageTransparency = 0.08
    heroImg.Parent = heroFrame

    -- Right-edge fade overlay blending artwork into card background
    local fadeMask = Instance.new("Frame")
    fadeMask.Size = UDim2.fromScale(1, 1)
    fadeMask.BackgroundColor3 = Color3.fromRGB(11, 14, 24)
    fadeMask.BorderSizePixel = 0
    fadeMask.Parent = heroFrame
    local fadeGrad = Instance.new("UIGradient")
    fadeGrad.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.85),
        NumberSequenceKeypoint.new(0.62, 0.55),
        NumberSequenceKeypoint.new(1, 0),
    })
    fadeGrad.Parent = fadeMask

    local verTag = Instance.new("TextLabel")
    verTag.BackgroundTransparency = 1
    verTag.Position = UDim2.new(0, 12, 1, -24)
    verTag.Size = UDim2.fromOffset(120, 16)
    verTag.Font = Enum.Font.GothamMedium
    verTag.Text = "v2.0 · KEYLESS"
    verTag.TextColor3 = Color3.fromRGB(148, 163, 184)
    verTag.TextSize = 10
    verTag.TextXAlignment = Enum.TextXAlignment.Left
    verTag.ZIndex = 3
    verTag.Parent = heroFrame

    if Icons and type(Icons.ResolveHubLogo) == "function" then
        task.spawn(function()
            local ok, img = pcall(Icons.ResolveHubLogo, opts.CustomPfp or "assets/vxnqr_pfp.png", repoBase)
            if ok and type(img) == "string" and img ~= "" then
                heroImg.Image = img
            end
        end)
    end

    -- Right column content
    local rightCol = Instance.new("Frame")
    rightCol.Position = UDim2.fromOffset(178, 0)
    rightCol.Size = UDim2.new(1, -178, 1, 0)
    rightCol.BackgroundTransparency = 1
    rightCol.Parent = mainView

    local brandTitle = Instance.new("TextLabel")
    brandTitle.BackgroundTransparency = 1
    brandTitle.Position = UDim2.fromOffset(8, 20)
    brandTitle.Size = UDim2.new(1, -36, 0, 26)
    brandTitle.Font = Enum.Font.GothamBlack
    brandTitle.Text = hubName
    brandTitle.TextColor3 = Color3.fromRGB(248, 250, 252)
    brandTitle.TextSize = 22
    brandTitle.TextXAlignment = Enum.TextXAlignment.Left
    brandTitle.Parent = rightCol

    local subTag = Instance.new("TextLabel")
    subTag.BackgroundTransparency = 1
    subTag.Position = UDim2.fromOffset(8, 46)
    subTag.Size = UDim2.new(1, -24, 0, 16)
    subTag.Font = Enum.Font.GothamMedium
    subTag.Text = "Load. Execute. Enjoy."
    subTag.TextColor3 = Color3.fromRGB(148, 163, 184)
    subTag.TextSize = 11
    subTag.TextXAlignment = Enum.TextXAlignment.Left
    subTag.Parent = rightCol

    -- Live Experience Detection capsule
    local gameBox = Instance.new("Frame")
    gameBox.Position = UDim2.fromOffset(8, 72)
    gameBox.Size = UDim2.new(1, -24, 0, 42)
    gameBox.BackgroundColor3 = Color3.fromRGB(17, 23, 40)
    gameBox.BackgroundTransparency = 0.15
    gameBox.BorderSizePixel = 0
    gameBox.Parent = rightCol
    Instance.new("UICorner", gameBox).CornerRadius = UDim.new(0, 9)
    local gbStroke = Instance.new("UIStroke")
    gbStroke.Color = Color3.fromRGB(59, 130, 246)
    gbStroke.Transparency = 0.65
    gbStroke.Thickness = 1
    gbStroke.Parent = gameBox

    local gameNameLbl = Instance.new("TextLabel")
    gameNameLbl.BackgroundTransparency = 1
    gameNameLbl.Position = UDim2.fromOffset(10, 4)
    gameNameLbl.Size = UDim2.new(1, -92, 0, 18)
    gameNameLbl.Font = Enum.Font.GothamBold
    gameNameLbl.Text = "Detecting game..."
    gameNameLbl.TextColor3 = Color3.fromRGB(241, 245, 249)
    gameNameLbl.TextSize = 12
    gameNameLbl.TextXAlignment = Enum.TextXAlignment.Left
    gameNameLbl.TextTruncate = Enum.TextTruncate.AtEnd
    gameNameLbl.Parent = gameBox

    local routeSubLbl = Instance.new("TextLabel")
    routeSubLbl.BackgroundTransparency = 1
    routeSubLbl.Position = UDim2.fromOffset(10, 21)
    routeSubLbl.Size = UDim2.new(1, -92, 0, 14)
    routeSubLbl.Font = Enum.Font.Gotham
    routeSubLbl.Text = "Auto-Router"
    routeSubLbl.TextColor3 = Color3.fromRGB(148, 163, 184)
    routeSubLbl.TextSize = 10
    routeSubLbl.TextXAlignment = Enum.TextXAlignment.Left
    routeSubLbl.Parent = gameBox

    local routeBadge = Instance.new("TextLabel")
    routeBadge.AnchorPoint = Vector2.new(1, 0.5)
    routeBadge.Position = UDim2.new(1, -8, 0.5, 0)
    routeBadge.Size = UDim2.fromOffset(74, 20)
    routeBadge.BackgroundColor3 = Color3.fromRGB(30, 58, 138)
    routeBadge.BackgroundTransparency = 0.25
    routeBadge.Font = Enum.Font.GothamBold
    routeBadge.Text = "SCAN"
    routeBadge.TextColor3 = Color3.fromRGB(96, 165, 250)
    routeBadge.TextSize = 9
    routeBadge.Parent = gameBox
    Instance.new("UICorner", routeBadge).CornerRadius = UDim.new(1, 0)

    -- Executing spinner ring + status row
    local execRow = Instance.new("Frame")
    execRow.Position = UDim2.fromOffset(8, 126)
    execRow.Size = UDim2.new(1, -24, 0, 32)
    execRow.BackgroundTransparency = 1
    execRow.Parent = rightCol

    local spinnerRing = Instance.new("Frame")
    spinnerRing.Size = UDim2.fromOffset(22, 22)
    spinnerRing.Position = UDim2.new(0, 0, 0.5, -11)
    spinnerRing.BackgroundTransparency = 1
    spinnerRing.Parent = execRow
    Instance.new("UICorner", spinnerRing).CornerRadius = UDim.new(1, 0)
    local ringStroke = Instance.new("UIStroke")
    ringStroke.Color = Color3.fromRGB(59, 130, 246)
    ringStroke.Thickness = 2.4
    ringStroke.Parent = spinnerRing
    local ringGrad = Instance.new("UIGradient")
    ringGrad.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0),
        NumberSequenceKeypoint.new(0.65, 0.85),
        NumberSequenceKeypoint.new(1, 1),
    })
    ringGrad.Parent = ringStroke

    local statusLbl = Instance.new("TextLabel")
    statusLbl.BackgroundTransparency = 1
    statusLbl.Position = UDim2.fromOffset(30, 0)
    statusLbl.Size = UDim2.new(1, -72, 1, 0)
    statusLbl.Font = Enum.Font.GothamMedium
    statusLbl.Text = "Executing Script..."
    statusLbl.TextColor3 = Color3.fromRGB(203, 213, 225)
    statusLbl.TextSize = 12
    statusLbl.TextXAlignment = Enum.TextXAlignment.Left
    statusLbl.TextTruncate = Enum.TextTruncate.AtEnd
    statusLbl.Parent = execRow

    local pctLbl = Instance.new("TextLabel")
    pctLbl.BackgroundTransparency = 1
    pctLbl.AnchorPoint = Vector2.new(1, 0.5)
    pctLbl.Position = UDim2.new(1, 0, 0.5, 0)
    pctLbl.Size = UDim2.fromOffset(38, 20)
    pctLbl.Font = Enum.Font.GothamBold
    pctLbl.Text = "0%"
    pctLbl.TextColor3 = Color3.fromRGB(96, 165, 250)
    pctLbl.TextSize = 12
    pctLbl.TextXAlignment = Enum.TextXAlignment.Right
    pctLbl.Parent = execRow

    -- Slim glowing progress rail
    local track = Instance.new("Frame")
    track.Position = UDim2.new(0, 8, 1, -24)
    track.Size = UDim2.new(1, -24, 0, 5)
    track.BackgroundColor3 = Color3.fromRGB(24, 31, 52)
    track.BorderSizePixel = 0
    track.Parent = rightCol
    Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.fromScale(0.06, 1)
    fill.BackgroundColor3 = Color3.fromRGB(59, 130, 246)
    fill.BorderSizePixel = 0
    fill.Parent = track
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
    local fillGrad = Instance.new("UIGradient")
    fillGrad.Color = ColorSequence.new(Color3.fromRGB(59, 130, 246), Color3.fromRGB(56, 189, 248))
    fillGrad.Parent = fill

    -- =========================================================================
    -- VIEW 2: GREEN CHECKMARK SUCCESS STATE (shown briefly before crossfade)
    -- =========================================================================
    local successView = Instance.new("Frame")
    successView.Name = "SuccessView"
    successView.Visible = false
    successView.Size = UDim2.fromScale(1, 1)
    successView.BackgroundTransparency = 1
    successView.Parent = card

    local checkCircle = Instance.new("Frame")
    checkCircle.AnchorPoint = Vector2.new(0.5, 0.5)
    checkCircle.Position = UDim2.fromScale(0.5, 0.36)
    checkCircle.Size = UDim2.fromOffset(54, 54)
    checkCircle.BackgroundColor3 = Color3.fromRGB(20, 83, 45)
    checkCircle.BackgroundTransparency = 0.4
    checkCircle.BorderSizePixel = 0
    checkCircle.Parent = successView
    Instance.new("UICorner", checkCircle).CornerRadius = UDim.new(1, 0)
    local checkStroke = Instance.new("UIStroke")
    checkStroke.Color = Color3.fromRGB(74, 222, 128)
    checkStroke.Thickness = 2.2
    checkStroke.Parent = checkCircle

    local checkGlyph = Instance.new("TextLabel")
    checkGlyph.Size = UDim2.fromScale(1, 1)
    checkGlyph.BackgroundTransparency = 1
    checkGlyph.Font = Enum.Font.GothamBlack
    checkGlyph.Text = "✓"
    checkGlyph.TextColor3 = Color3.fromRGB(74, 222, 128)
    checkGlyph.TextSize = 26
    checkGlyph.Parent = checkCircle

    local okTitle = Instance.new("TextLabel")
    okTitle.BackgroundTransparency = 1
    okTitle.AnchorPoint = Vector2.new(0.5, 0)
    okTitle.Position = UDim2.new(0.5, 0, 0.58, 0)
    okTitle.Size = UDim2.new(1, -40, 0, 24)
    okTitle.Font = Enum.Font.GothamBold
    okTitle.Text = "Script Executed!"
    okTitle.TextColor3 = Color3.fromRGB(74, 222, 128)
    okTitle.TextSize = 18
    okTitle.Parent = successView

    local okSub = Instance.new("TextLabel")
    okSub.BackgroundTransparency = 1
    okSub.AnchorPoint = Vector2.new(0.5, 0)
    okSub.Position = UDim2.new(0.5, 0, 0.72, 0)
    okSub.Size = UDim2.new(1, -40, 0, 18)
    okSub.Font = Enum.Font.GothamMedium
    okSub.Text = "Enjoy your script."
    okSub.TextColor3 = Color3.fromRGB(203, 213, 225)
    okSub.TextSize = 12
    okSub.Parent = successView

    -- =========================================================================
    -- ERROR RECOVERY BAR (hidden unless failed)
    -- =========================================================================
    local errBar = Instance.new("Frame")
    errBar.Visible = false
    errBar.BackgroundTransparency = 1
    errBar.Position = UDim2.new(0, 8, 1, -40)
    errBar.Size = UDim2.new(1, -24, 0, 28)
    errBar.Parent = rightCol

    local retryBtn = Instance.new("TextButton")
    retryBtn.Size = UDim2.new(0.48, 0, 1, 0)
    retryBtn.BackgroundColor3 = Color3.fromRGB(59, 130, 246)
    retryBtn.Font = Enum.Font.GothamBold
    retryBtn.Text = "Retry"
    retryBtn.TextColor3 = Color3.new(1, 1, 1)
    retryBtn.TextSize = 12
    retryBtn.Parent = errBar
    Instance.new("UICorner", retryBtn).CornerRadius = UDim.new(0, 7)

    local closeErrBtn = Instance.new("TextButton")
    closeErrBtn.Position = UDim2.new(0.52, 0, 0, 0)
    closeErrBtn.Size = UDim2.new(0.48, 0, 1, 0)
    closeErrBtn.BackgroundColor3 = Color3.fromRGB(36, 44, 68)
    closeErrBtn.Font = Enum.Font.GothamMedium
    closeErrBtn.Text = "Close"
    closeErrBtn.TextColor3 = Color3.fromRGB(226, 232, 240)
    closeErrBtn.TextSize = 12
    closeErrBtn.Parent = errBar
    Instance.new("UICorner", closeErrBtn).CornerRadius = UDim.new(0, 7)

    -- Animate entrance + continuous neon spinner rotation
    local inDur = if fastMode then 0.14 else 0.28
    tw(card, inDur, { Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 0.04 })
    tw(cardStroke, inDur, { Transparency = 0.22 })

    local closed = false
    local retryHandler = nil

    local spinConn = RunService.RenderStepped:Connect(function(dt)
        if closed or not ringGrad.Parent then return end
        ringGrad.Rotation = (ringGrad.Rotation + dt * 360) % 360
    end)

    local function destroyLoader()
        if spinConn then pcall(function() spinConn:Disconnect() end) spinConn = nil end
        pcall(function() gui:Destroy() end)
    end

    closeTop.MouseButton1Click:Connect(function()
        closed = true
        destroyLoader()
    end)

    closeErrBtn.MouseButton1Click:Connect(function()
        closed = true
        destroyLoader()
    end)

    retryBtn.MouseButton1Click:Connect(function()
        if closed or type(retryHandler) ~= "function" then return end
        errBar.Visible = false
        track.Visible = true
        execRow.Visible = true
        cardStroke.Color = Color3.fromRGB(59, 130, 246)
        statusLbl.TextColor3 = Color3.fromRGB(203, 213, 225)
        task.spawn(retryHandler)
    end)

    local ctrl = {}

    function ctrl:SetGameText(expName, routeKind)
        if closed then return end
        gameNameLbl.Text = tostring(expName or "Roblox Experience")
        if routeKind == "Dedicated" then
            routeSubLbl.Text = "Dedicated module matched"
            routeBadge.Text = "DEDICATED"
            routeBadge.BackgroundColor3 = Color3.fromRGB(20, 83, 45)
            routeBadge.TextColor3 = Color3.fromRGB(74, 222, 128)
        else
            routeSubLbl.Text = "Universal fallback"
            routeBadge.Text = "UNIVERSAL"
            routeBadge.BackgroundColor3 = Color3.fromRGB(30, 58, 138)
            routeBadge.TextColor3 = Color3.fromRGB(96, 165, 250)
        end
    end

    function ctrl:SetProgress(pct, statusText)
        if closed then return end
        local clamped = math.clamp(tonumber(pct) or 0, 0.05, 1)
        tw(fill, 0.22, { Size = UDim2.fromScale(clamped, 1) })
        pctLbl.Text = tostring(math.round(clamped * 100)) .. "%"
        if type(statusText) == "string" and statusText ~= "" then
            statusLbl.Text = statusText
        end
    end

    function ctrl:ShowSuccess(subText)
        if closed then return end
        if type(subText) == "string" and subText ~= "" then
            okSub.Text = subText
        end
        mainView.Visible = false
        successView.Visible = true
        cardStroke.Color = Color3.fromRGB(74, 222, 128)
        checkCircle.Size = UDim2.fromOffset(36, 36)
        tw(checkCircle, 0.28, { Size = UDim2.fromOffset(54, 54) }, Enum.EasingStyle.Back)
    end

    function ctrl:ShowError(errMsg, onRetry)
        if closed then return end
        retryHandler = onRetry
        cardStroke.Color = Color3.fromRGB(248, 113, 113)
        statusLbl.TextColor3 = Color3.fromRGB(252, 165, 165)
        statusLbl.Text = tostring(errMsg or "Load error")
        track.Visible = false
        errBar.Visible = true
    end

    function ctrl:Close(immediate)
        if closed then return end
        closed = true
        if immediate then
            destroyLoader()
            return
        end
        tw(card, 0.22, { Position = UDim2.fromScale(0.5, 0.47), BackgroundTransparency = 1 })
        tw(cardStroke, 0.18, { Transparency = 1 })
        task.delay(0.24, destroyLoader)
    end

    return ctrl
end

return Intro
