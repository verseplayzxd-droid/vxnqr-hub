--[[
    VXNQR HUB - Non-Blocking Animated Boot Intro & Error Card
    Displays custom anime PFP inside an animated cyan gradient ring,
    live game-detection steps, and an automatic Retry / Close state on failures.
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

function Intro.Start(opts)
    opts = opts or {}
    local Icons = opts.Icons
    local repoBase = opts.RepoBase or ""
    local hubName = opts.HubName or "VXNQR HUB"
    local fastMode = opts.FastMode == true

    local gui = Instance.new("ScreenGui")
    gui.Name = "VxnqrBootLoader"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 180
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = getGuiParent()

    local card = Instance.new("Frame")
    card.Size = UDim2.fromOffset(390, 178)
    card.Position = UDim2.fromScale(0.5, 0.5)
    card.AnchorPoint = Vector2.new(0.5, 0.5)
    card.BackgroundColor3 = Color3.fromRGB(10, 14, 24)
    card.BackgroundTransparency = 1
    card.Active = true
    card.ClipsDescendants = true
    card.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 14)
    corner.Parent = card

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(56, 189, 248)
    stroke.Thickness = 1.25
    stroke.Transparency = 1
    stroke.Parent = card

    local scale = Instance.new("UIScale")
    scale.Scale = 0.88
    scale.Parent = card

    -- Sweeping top accent bar
    local shimmerBar = Instance.new("Frame")
    shimmerBar.Size = UDim2.new(1, 0, 0, 3)
    shimmerBar.BorderSizePixel = 0
    shimmerBar.BackgroundColor3 = Color3.new(1, 1, 1)
    shimmerBar.Parent = card
    local shimmerGrad = Instance.new("UIGradient")
    shimmerGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(14, 116, 144)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(56, 189, 248)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 116, 144)),
    })
    shimmerGrad.Offset = Vector2.new(-1, 0)
    shimmerGrad.Parent = shimmerBar

    -- Custom PFP badge with animated gradient ring
    local ringFrame = Instance.new("Frame")
    ringFrame.Size = UDim2.fromOffset(62, 62)
    ringFrame.Position = UDim2.new(0, 20, 0, 26)
    ringFrame.BackgroundColor3 = Color3.new(1, 1, 1)
    ringFrame.Parent = card
    local ringCorner = Instance.new("UICorner")
    ringCorner.CornerRadius = UDim.new(1, 0)
    ringCorner.Parent = ringFrame
    local ringGrad = Instance.new("UIGradient")
    ringGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(56, 189, 248)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(14, 165, 233)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(30, 41, 59)),
    })
    ringGrad.Parent = ringFrame

    local pfpInner = Instance.new("ImageLabel")
    pfpInner.Size = UDim2.fromOffset(56, 56)
    pfpInner.Position = UDim2.fromScale(0.5, 0.5)
    pfpInner.AnchorPoint = Vector2.new(0.5, 0.5)
    pfpInner.BackgroundColor3 = Color3.fromRGB(15, 23, 42)
    pfpInner.ScaleType = Enum.ScaleType.Crop
    pfpInner.Parent = ringFrame
    local pfpCorner = Instance.new("UICorner")
    pfpCorner.CornerRadius = UDim.new(1, 0)
    pfpCorner.Parent = pfpInner

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Position = UDim2.new(0, 96, 0, 28)
    titleLbl.Size = UDim2.new(1, -112, 0, 24)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.BuilderSansBold
    titleLbl.TextSize = 18
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.TextColor3 = Color3.fromRGB(241, 245, 249)
    titleLbl.Text = hubName
    titleLbl.Parent = card

    local gameLbl = Instance.new("TextLabel")
    gameLbl.Position = UDim2.new(0, 96, 0, 52)
    gameLbl.Size = UDim2.new(1, -112, 0, 18)
    gameLbl.BackgroundTransparency = 1
    gameLbl.Font = Enum.Font.BuilderSansSemiBold
    gameLbl.TextSize = 12
    gameLbl.TextXAlignment = Enum.TextXAlignment.Left
    gameLbl.TextTruncate = Enum.TextTruncate.AtEnd
    gameLbl.TextColor3 = Color3.fromRGB(56, 189, 248)
    gameLbl.Text = "Scanning current game..."
    gameLbl.Parent = card

    local stepLbl = Instance.new("TextLabel")
    stepLbl.Position = UDim2.new(0, 20, 0, 108)
    stepLbl.Size = UDim2.new(1, -40, 0, 18)
    stepLbl.BackgroundTransparency = 1
    stepLbl.Font = Enum.Font.BuilderSansMedium
    stepLbl.TextSize = 12
    stepLbl.TextXAlignment = Enum.TextXAlignment.Left
    stepLbl.TextColor3 = Color3.fromRGB(148, 163, 184)
    stepLbl.Text = "Preparing runtime..."
    stepLbl.Parent = card

    -- Progress bar
    local barTrack = Instance.new("Frame")
    barTrack.Position = UDim2.new(0, 20, 0, 132)
    barTrack.Size = UDim2.new(1, -40, 0, 7)
    barTrack.BackgroundColor3 = Color3.fromRGB(30, 41, 59)
    barTrack.BorderSizePixel = 0
    barTrack.Parent = card
    local trackCorner = Instance.new("UICorner")
    trackCorner.CornerRadius = UDim.new(1, 0)
    trackCorner.Parent = barTrack

    local barFill = Instance.new("Frame")
    barFill.Size = UDim2.new(0.05, 0, 1, 0)
    barFill.BackgroundColor3 = Color3.fromRGB(56, 189, 248)
    barFill.BorderSizePixel = 0
    barFill.Parent = barTrack
    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(1, 0)
    fillCorner.Parent = barFill

    -- Action row (hidden unless an error occurs)
    local actionRow = Instance.new("Frame")
    actionRow.Position = UDim2.new(0, 20, 1, -42)
    actionRow.Size = UDim2.new(1, -40, 0, 30)
    actionRow.BackgroundTransparency = 1
    actionRow.Visible = false
    actionRow.Parent = card

    local retryBtn = Instance.new("TextButton")
    retryBtn.Size = UDim2.fromOffset(110, 28)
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
    closeBtn.Size = UDim2.fromOffset(90, 28)
    closeBtn.Position = UDim2.fromOffset(118, 0)
    closeBtn.BackgroundColor3 = Color3.fromRGB(30, 41, 59)
    closeBtn.TextColor3 = Color3.fromRGB(203, 213, 225)
    closeBtn.Font = Enum.Font.BuilderSansSemiBold
    closeBtn.TextSize = 12
    closeBtn.Text = "Close"
    closeBtn.AutoButtonColor = false
    closeBtn.Parent = actionRow
    local cc = Instance.new("UICorner")
    cc.CornerRadius = UDim.new(0, 7)
    cc.Parent = closeBtn

    -- Ring rotation + top shimmer animation
    local dead = false
    local t0 = os.clock()
    local animConn = RunService.RenderStepped:Connect(function()
        if dead or not gui.Parent then
            return
        end
        local elapsed = os.clock() - t0
        ringGrad.Rotation = (elapsed * 140) % 360
        shimmerGrad.Offset = Vector2.new(-1 + ((elapsed * 1.4) % 2), 0)
    end)

    -- Load custom anime PFP asynchronously
    task.spawn(function()
        if Icons and type(Icons.ResolveAvatar) == "function" then
            local img = Icons.ResolveAvatar(opts.CustomPfp or "assets/vxnqr_pfp.png", repoBase)
            if not dead and pfpInner.Parent and type(img) == "string" and img ~= "" then
                pfpInner.Image = img
            end
        end
    end)

    -- Entrance animation
    TweenService:Create(card, TweenInfo.new(if fastMode then 0.14 else 0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        BackgroundTransparency = 0.12,
    }):Play()
    TweenService:Create(stroke, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        Transparency = 0.25,
    }):Play()
    TweenService:Create(scale, TweenInfo.new(if fastMode then 0.14 else 0.30, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Scale = 1,
    }):Play()

    local ctrl = {}

    function ctrl:SetGameText(txt)
        if not dead and gameLbl.Parent then
            gameLbl.Text = tostring(txt or "")
        end
    end

    function ctrl:SetProgress(pct, statusText)
        if dead or not gui.Parent then
            return
        end
        local clamped = math.clamp(pct or 0, 0.04, 1)
        if statusText then
            stepLbl.Text = tostring(statusText)
        end
        TweenService:Create(barFill, TweenInfo.new(if fastMode then 0.10 else 0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
            Size = UDim2.new(clamped, 0, 1, 0),
        }):Play()
    end

    function ctrl:ShowError(errMsg, onRetry)
        if dead or not gui.Parent then
            return
        end
        stroke.Color = Color3.fromRGB(244, 63, 94)
        barFill.BackgroundColor3 = Color3.fromRGB(244, 63, 94)
        gameLbl.TextColor3 = Color3.fromRGB(251, 113, 133)
        gameLbl.Text = "Loader interrupted"
        stepLbl.Text = tostring(errMsg or "Download failed")
        card.Size = UDim2.fromOffset(390, 206)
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
                card.Size = UDim2.fromOffset(390, 178)
                stroke.Color = Color3.fromRGB(56, 189, 248)
                barFill.BackgroundColor3 = Color3.fromRGB(56, 189, 248)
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
        TweenService:Create(scale, TweenInfo.new(0.20, Enum.EasingStyle.Quint, Enum.EasingDirection.In), { Scale = 0.90 }):Play()
        TweenService:Create(card, TweenInfo.new(0.20, Enum.EasingStyle.Quint, Enum.EasingDirection.In), { BackgroundTransparency = 1 }):Play()
        TweenService:Create(stroke, TweenInfo.new(0.18), { Transparency = 1 }):Play()
        task.wait(0.21)
        if gui.Parent then
            gui:Destroy()
        end
    end

    return ctrl
end

return Intro
