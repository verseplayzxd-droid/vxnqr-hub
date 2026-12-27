--[[
    VXNQR HUB - Compact Fluent-Matched Animated Loader
    Parented strictly to gethui() (with safe fallback) — zero Lighting/Camera/CoreGui injections.
    Clean 348x94 dark Fluent capsule with Anime PFP, live experience pill, and smooth progress rail.
]]

local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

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

local function tw(inst, dur, props, style)
    local t = TweenService:Create(
        inst,
        TweenInfo.new(dur, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
        props
    )
    t:Play()
    return t
end

function Intro.Start(opts)
    opts = opts or {}
    local Icons = opts.Icons
    local repoBase = opts.RepoBase or ""
    local hubName = opts.HubName or "VXNQR HUB"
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

    local card = Instance.new("Frame")
    card.Name = "LoaderCard"
    card.AnchorPoint = Vector2.new(0.5, 0.5)
    card.Position = UDim2.fromScale(0.5, 0.48)
    card.Size = UDim2.fromOffset(352, 96)
    card.BackgroundColor3 = Color3.fromRGB(19, 20, 25)
    card.BackgroundTransparency = 1
    card.BorderSizePixel = 0
    card.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 12)
    corner.Parent = card

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(56, 189, 248)
    stroke.Thickness = 1.15
    stroke.Transparency = 1
    stroke.Parent = card

    -- Anime PFP avatar
    local pfpFrame = Instance.new("Frame")
    pfpFrame.Size = UDim2.fromOffset(48, 48)
    pfpFrame.Position = UDim2.new(0, 16, 0, 16)
    pfpFrame.BackgroundColor3 = Color3.fromRGB(28, 30, 38)
    pfpFrame.BorderSizePixel = 0
    pfpFrame.Parent = card
    local pfpCorner = Instance.new("UICorner")
    pfpCorner.CornerRadius = UDim.new(1, 0)
    pfpCorner.Parent = pfpFrame
    local pfpStroke = Instance.new("UIStroke")
    pfpStroke.Color = Color3.fromRGB(56, 189, 248)
    pfpStroke.Thickness = 1.3
    pfpStroke.Transparency = 0.25
    pfpStroke.Parent = pfpFrame

    local pfpImg = Instance.new("ImageLabel")
    pfpImg.Size = UDim2.fromScale(1, 1)
    pfpImg.BackgroundTransparency = 1
    pfpImg.ScaleType = Enum.ScaleType.Crop
    pfpImg.Parent = pfpFrame
    local pfpImgCorner = Instance.new("UICorner")
    pfpImgCorner.CornerRadius = UDim.new(1, 0)
    pfpImgCorner.Parent = pfpImg

    if Icons and type(Icons.ResolveHubLogo) == "function" then
        task.spawn(function()
            local ok, img = pcall(Icons.ResolveHubLogo, opts.CustomPfp or "assets/vxnqr_pfp.png", repoBase)
            if ok and type(img) == "string" and img ~= "" then
                pfpImg.Image = img
            end
        end)
    end

    local titleLbl = Instance.new("TextLabel")
    titleLbl.BackgroundTransparency = 1
    titleLbl.Position = UDim2.fromOffset(76, 15)
    titleLbl.Size = UDim2.fromOffset(150, 20)
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.Text = hubName
    titleLbl.TextColor3 = Color3.fromRGB(244, 246, 250)
    titleLbl.TextSize = 15
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Parent = card

    local badge = Instance.new("TextLabel")
    badge.BackgroundColor3 = Color3.fromRGB(30, 41, 59)
    badge.BackgroundTransparency = 0.1
    badge.AnchorPoint = Vector2.new(1, 0)
    badge.Position = UDim2.new(1, -16, 0, 15)
    badge.Size = UDim2.fromOffset(106, 20)
    badge.Font = Enum.Font.GothamBold
    badge.Text = "DETECTING..."
    badge.TextColor3 = Color3.fromRGB(56, 189, 248)
    badge.TextSize = 10
    badge.TextTruncate = Enum.TextTruncate.AtEnd
    badge.Parent = card
    local badgeCorner = Instance.new("UICorner")
    badgeCorner.CornerRadius = UDim.new(1, 0)
    badgeCorner.Parent = badge

    local stepLbl = Instance.new("TextLabel")
    stepLbl.BackgroundTransparency = 1
    stepLbl.Position = UDim2.fromOffset(76, 38)
    stepLbl.Size = UDim2.new(1, -132, 0, 18)
    stepLbl.Font = Enum.Font.GothamMedium
    stepLbl.Text = "Initializing..."
    stepLbl.TextColor3 = Color3.fromRGB(165, 174, 192)
    stepLbl.TextSize = 12
    stepLbl.TextXAlignment = Enum.TextXAlignment.Left
    stepLbl.TextTruncate = Enum.TextTruncate.AtEnd
    stepLbl.Parent = card

    local pctLbl = Instance.new("TextLabel")
    pctLbl.BackgroundTransparency = 1
    pctLbl.AnchorPoint = Vector2.new(1, 0)
    pctLbl.Position = UDim2.new(1, -16, 0, 38)
    pctLbl.Size = UDim2.fromOffset(42, 18)
    pctLbl.Font = Enum.Font.GothamBold
    pctLbl.Text = "0%"
    pctLbl.TextColor3 = Color3.fromRGB(226, 232, 240)
    pctLbl.TextSize = 12
    pctLbl.TextXAlignment = Enum.TextXAlignment.Right
    pctLbl.Parent = card

    local track = Instance.new("Frame")
    track.Position = UDim2.new(0, 16, 1, -16)
    track.Size = UDim2.new(1, -32, 0, 4)
    track.BackgroundColor3 = Color3.fromRGB(36, 39, 50)
    track.BorderSizePixel = 0
    track.Parent = card
    local trackCorner = Instance.new("UICorner")
    trackCorner.CornerRadius = UDim.new(1, 0)
    trackCorner.Parent = track

    local fill = Instance.new("Frame")
    fill.Size = UDim2.fromScale(0.05, 1)
    fill.BackgroundColor3 = Color3.fromRGB(56, 189, 248)
    fill.BorderSizePixel = 0
    fill.Parent = track
    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(1, 0)
    fillCorner.Parent = fill
    local fillGrad = Instance.new("UIGradient")
    fillGrad.Color = ColorSequence.new(Color3.fromRGB(59, 130, 246), Color3.fromRGB(34, 211, 238))
    fillGrad.Parent = fill

    -- Compact error row (hidden unless a step fails)
    local errBox = Instance.new("Frame")
    errBox.Visible = false
    errBox.BackgroundTransparency = 1
    errBox.Position = UDim2.new(0, 16, 0, 68)
    errBox.Size = UDim2.new(1, -32, 0, 32)
    errBox.Parent = card

    local retryBtn = Instance.new("TextButton")
    retryBtn.Size = UDim2.new(0.48, 0, 1, 0)
    retryBtn.BackgroundColor3 = Color3.fromRGB(59, 130, 246)
    retryBtn.Font = Enum.Font.GothamBold
    retryBtn.Text = "Retry"
    retryBtn.TextColor3 = Color3.new(1, 1, 1)
    retryBtn.TextSize = 12
    retryBtn.Parent = errBox
    Instance.new("UICorner", retryBtn).CornerRadius = UDim.new(0, 8)

    local closeBtn = Instance.new("TextButton")
    closeBtn.Position = UDim2.new(0.52, 0, 0, 0)
    closeBtn.Size = UDim2.new(0.48, 0, 1, 0)
    closeBtn.BackgroundColor3 = Color3.fromRGB(45, 48, 60)
    closeBtn.Font = Enum.Font.GothamMedium
    closeBtn.Text = "Close"
    closeBtn.TextColor3 = Color3.fromRGB(226, 232, 240)
    closeBtn.TextSize = 12
    closeBtn.Parent = errBox
    Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 8)

    -- Smooth entrance
    local inDur = if fastMode then 0.12 else 0.25
    tw(card, inDur, { Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 0.04 })
    tw(stroke, inDur, { Transparency = 0.35 })

    local closed = false
    local retryHandler = nil

    retryBtn.MouseButton1Click:Connect(function()
        if closed or type(retryHandler) ~= "function" then return end
        errBox.Visible = false
        tw(card, 0.2, { Size = UDim2.fromOffset(352, 96) })
        stroke.Color = Color3.fromRGB(56, 189, 248)
        stepLbl.TextColor3 = Color3.fromRGB(165, 174, 192)
        task.spawn(retryHandler)
    end)

    closeBtn.MouseButton1Click:Connect(function()
        closed = true
        pcall(function() gui:Destroy() end)
    end)

    local ctrl = {}

    function ctrl:SetGameText(expName, routeKind)
        if closed then return end
        badge.Text = string.upper(tostring(expName or routeKind or "READY"))
        if routeKind == "Dedicated" then
            badge.TextColor3 = Color3.fromRGB(74, 222, 128)
        else
            badge.TextColor3 = Color3.fromRGB(56, 189, 248)
        end
    end

    function ctrl:SetProgress(pct, statusText)
        if closed then return end
        local clamped = math.clamp(tonumber(pct) or 0, 0.04, 1)
        tw(fill, 0.22, { Size = UDim2.fromScale(clamped, 1) })
        pctLbl.Text = tostring(math.round(clamped * 100)) .. "%"
        if type(statusText) == "string" and statusText ~= "" then
            stepLbl.Text = statusText
        end
    end

    function ctrl:ShowError(errMsg, onRetry)
        if closed then return end
        retryHandler = onRetry
        stroke.Color = Color3.fromRGB(248, 113, 113)
        stepLbl.TextColor3 = Color3.fromRGB(252, 165, 165)
        stepLbl.Text = tostring(errMsg or "Load error")
        errBox.Visible = true
        tw(card, 0.2, { Size = UDim2.fromOffset(352, 116) })
    end

    function ctrl:Close(immediate)
        if closed then return end
        closed = true
        if immediate then
            pcall(function() gui:Destroy() end)
            return
        end
        tw(card, 0.2, { Position = UDim2.fromScale(0.5, 0.47), BackgroundTransparency = 1 })
        tw(stroke, 0.16, { Transparency = 1 })
        task.delay(0.22, function()
            pcall(function() gui:Destroy() end)
        end)
    end

    return ctrl
end

return Intro
