--[[
    VXNQR HUB - Maclib UI Engine Adapter
    Adapts official biggaboy212/Maclib (pure Luau, macOS glass aesthetic, Inter typography,
    ShowUserInfo player avatar footer) to VXNQR HUB's game/universal API contract.
    Adds viewport clamping, step-snapped sliders, array/dict multi-select dropdown translation,
    live telemetry summary strips, subtle macOS dark tints, deferred splash crossfade,
    and a compact anime-PFP floating reopen pill when minimized.
]]

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")

local MACLIB_RELEASE_URL = "https://github.com/biggaboy212/Maclib/releases/latest/download/maclib.txt"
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

local THEME_PALETTES = {
    Obsidian = { Bg = Color3.fromRGB(15, 15, 15), Stroke = Color3.fromRGB(255, 255, 255), StrokeTrans = 0.90 },
    Graphite = { Bg = Color3.fromRGB(18, 19, 23), Stroke = Color3.fromRGB(220, 228, 245), StrokeTrans = 0.88 },
    ["Tokyo Night"] = { Bg = Color3.fromRGB(14, 17, 26), Stroke = Color3.fromRGB(122, 162, 247), StrokeTrans = 0.82 },
    Nord = { Bg = Color3.fromRGB(21, 25, 32), Stroke = Color3.fromRGB(136, 192, 208), StrokeTrans = 0.84 },
    Catppuccin = { Bg = Color3.fromRGB(20, 18, 29), Stroke = Color3.fromRGB(180, 190, 254), StrokeTrans = 0.83 },
    Dracula = { Bg = Color3.fromRGB(19, 17, 26), Stroke = Color3.fromRGB(189, 147, 249), StrokeTrans = 0.83 },
    Mint = { Bg = Color3.fromRGB(13, 21, 19), Stroke = Color3.fromRGB(74, 222, 128), StrokeTrans = 0.84 },
    Jester = { Bg = Color3.fromRGB(22, 14, 18), Stroke = Color3.fromRGB(244, 63, 94), StrokeTrans = 0.84 },
    Gruvbox = { Bg = Color3.fromRGB(23, 20, 17), Stroke = Color3.fromRGB(250, 189, 47), StrokeTrans = 0.85 },
}

local STAT_HEX = {
    Accent = "#60A5FA",
    Success = "#4ADE80",
    Warning = "#FBBF24",
    Danger = "#F87171",
    Muted = "#A1A7B8",
    Default = "#F3F4F6",
}

local VxnqrUI = {}

local function httpFetchText(url)
    local req = (type(request) == "function" and request)
        or (type(http_request) == "function" and http_request)
        or (syn and type(syn.request) == "function" and syn.request)
    if req then
        local ok, res = pcall(req, { Url = url, Method = "GET" })
        if ok and type(res) == "table" and res.StatusCode == 200 and type(res.Body) == "string" and #res.Body > 40 then
            return res.Body
        end
    end
    local ok2, body = pcall(game.HttpGet, game, url)
    if ok2 and type(body) == "string" and #body > 40 then
        return body
    end
    return nil
end

local function loadMacLibFallback()
    local src = httpFetchText(MACLIB_RELEASE_URL)
    if not src then
        error("[VXNQR UI] Unable to download Maclib from " .. MACLIB_RELEASE_URL)
    end
    local fn, err = loadstring(src, "=Maclib")
    if type(fn) ~= "function" then
        error("[VXNQR UI] Compile error in Maclib: " .. tostring(err))
    end
    local ok, mod = pcall(fn)
    if not ok then
        error("[VXNQR UI] Runtime error in Maclib: " .. tostring(mod))
    end
    return mod
end

local function getGuiParent()
    if RunService:IsStudio() then
        local lp = Players.LocalPlayer
        if lp then
            return lp:FindFirstChildOfClass("PlayerGui")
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

local function escapeRichText(str)
    local s = tostring(str or "")
    s = string.gsub(s, "&", "&amp;")
    s = string.gsub(s, "<", "&lt;")
    s = string.gsub(s, ">", "&gt;")
    return s
end

local function toStringArray(val)
    local arr = {}
    if type(val) ~= "table" then
        return arr
    end
    local seen = {}
    for k, v in pairs(val) do
        if type(k) == "number" and type(v) == "string" then
            if not seen[v] then
                seen[v] = true
                table.insert(arr, v)
            end
        elseif type(k) == "string" and v == true then
            if not seen[k] then
                seen[k] = true
                table.insert(arr, k)
            end
        end
    end
    table.sort(arr)
    return arr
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
    return nil
end

local function calcStepPrecision(step)
    local s = tonumber(step) or 1
    if s >= 1 then
        return 0
    end
    local txt = string.format("%.4f", s):gsub("0+$", ""):gsub("%.$", "")
    local dot = string.find(txt, "%.")
    if not dot then
        return 0
    end
    return math.min(3, #txt - dot)
end

local function snapSliderValue(raw, minV, maxV, step, precision)
    local n = tonumber(raw) or minV
    local clamped = math.clamp(n, minV, maxV)
    local s = tonumber(step) or 1
    if s > 0 then
        clamped = math.clamp(minV + math.floor((clamped - minV) / s + 0.5) * s, minV, maxV)
    end
    if precision <= 0 then
        return math.round(clamped)
    end
    local mul = 10 ^ precision
    return math.round(clamped * mul) / mul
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

local function createFloatingPill(opts)
    local Icons = opts.Icons
    local repoBase = opts.RepoBase or REPO_BASE_DEFAULT
    local parent = getGuiParent()

    local old = parent:FindFirstChild("VxnqrMaclibToggle")
    if old then
        pcall(function() old:Destroy() end)
    end

    local gui = Instance.new("ScreenGui")
    gui.Name = "VxnqrMaclibToggle"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.DisplayOrder = 2147483647
    gui:SetAttribute("VXNQR_UI", true)
    gui.Enabled = false
    gui.Parent = parent

    local pill = Instance.new("TextButton")
    pill.Name = "ReopenPill"
    pill.AutoButtonColor = false
    pill.Text = ""
    pill.AnchorPoint = Vector2.new(0.5, 0)
    pill.Position = UDim2.new(0.5, 0, 0, 14)
    pill.Size = UDim2.fromOffset(146, 38)
    pill.BackgroundColor3 = Color3.fromRGB(16, 17, 22)
    pill.BackgroundTransparency = 0.08
    pill.BorderSizePixel = 0
    pill.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = pill

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(59, 130, 246)
    stroke.Thickness = 1.15
    stroke.Transparency = 0.35
    stroke.Parent = pill

    local pfpFrame = Instance.new("Frame")
    pfpFrame.Size = UDim2.fromOffset(26, 26)
    pfpFrame.Position = UDim2.new(0, 7, 0.5, -13)
    pfpFrame.BackgroundColor3 = Color3.fromRGB(26, 28, 36)
    pfpFrame.BorderSizePixel = 0
    pfpFrame.Parent = pill
    local pfpCorner = Instance.new("UICorner")
    pfpCorner.CornerRadius = UDim.new(1, 0)
    pfpCorner.Parent = pfpFrame

    local pfpImg = Instance.new("ImageLabel")
    pfpImg.Size = UDim2.fromScale(1, 1)
    pfpImg.BackgroundTransparency = 1
    pfpImg.ScaleType = Enum.ScaleType.Crop
    pfpImg.Parent = pfpFrame
    local pfpImgCorner = Instance.new("UICorner")
    pfpImgCorner.CornerRadius = UDim.new(1, 0)
    pfpImgCorner.Parent = pfpImg

    task.spawn(function()
        if Icons and type(Icons.ResolveHubLogo) == "function" then
            local ok, img = pcall(Icons.ResolveHubLogo, opts.CustomPfp or "assets/vxnqr_pfp.png", repoBase)
            if ok and type(img) == "string" and img ~= "" then
                pfpImg.Image = img
                return
            end
        end
        pfpImg.Image = FALLBACK_ICON_IDS.vxnqr
    end)

    local lbl = Instance.new("TextLabel")
    lbl.BackgroundTransparency = 1
    lbl.Position = UDim2.fromOffset(40, 0)
    lbl.Size = UDim2.new(1, -58, 1, 0)
    lbl.Font = Enum.Font.GothamBold
    lbl.Text = tostring(opts.Title or "VXNQR HUB")
    lbl.TextColor3 = Color3.fromRGB(244, 246, 250)
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextTruncate = Enum.TextTruncate.AtEnd
    lbl.Parent = pill

    local dot = Instance.new("Frame")
    dot.Size = UDim2.fromOffset(7, 7)
    dot.AnchorPoint = Vector2.new(1, 0.5)
    dot.Position = UDim2.new(1, -12, 0.5, 0)
    dot.BackgroundColor3 = Color3.fromRGB(74, 222, 128)
    dot.BorderSizePixel = 0
    dot.Parent = pill
    local dotCorner = Instance.new("UICorner")
    dotCorner.CornerRadius = UDim.new(1, 0)
    dotCorner.Parent = dot

    -- Smooth drag vs tap distinction so mobile/desktop users can reposition or tap cleanly
    local dragging = false
    local dragged = false
    local dragStartPos, startGuiPos

    pill.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragged = false
            dragStartPos = inp.Position
            startGuiPos = pill.Position
        end
    end)

    UserInputService.InputChanged:Connect(function(inp)
        if not dragging then return end
        if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
            local delta = inp.Position - dragStartPos
            if delta.Magnitude > 5 then
                dragged = true
                pill.Position = UDim2.new(
                    startGuiPos.X.Scale, startGuiPos.X.Offset + delta.X,
                    startGuiPos.Y.Scale, startGuiPos.Y.Offset + delta.Y
                )
            end
        end
    end)

    UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            if dragging and not dragged and type(opts.OnRestore) == "function" then
                opts.OnRestore()
            end
            dragging = false
        end
    end)

    pill.MouseEnter:Connect(function()
        TweenService:Create(stroke, TweenInfo.new(0.15), { Transparency = 0.05 }):Play()
    end)
    pill.MouseLeave:Connect(function()
        TweenService:Create(stroke, TweenInfo.new(0.15), { Transparency = 0.35 }):Play()
    end)

    return gui
end

local function makeSectionWrapper(macSection)
    local secApi = {}

    function secApi:Paragraph(pOpts)
        pOpts = pOpts or {}
        local p = macSection:Paragraph({
            Header = tostring(pOpts.Title or ""),
            Body = tostring(pOpts.Desc or pOpts.Text or ""),
        })
        local pApi = {}
        function pApi:SetTitle(v)
            pcall(p.UpdateHeader, p, tostring(v or ""))
        end
        function pApi:SetDesc(v)
            pcall(p.UpdateBody, p, tostring(v or ""))
        end
        function pApi:Set(titleTxt, descTxt)
            pApi:SetTitle(titleTxt)
            pApi:SetDesc(descTxt)
        end
        return pApi
    end

    function secApi:Toggle(tOpts)
        tOpts = tOpts or {}
        local silentLock = false
        local currentVal = tOpts.Value == true

        local tgl = macSection:Toggle({
            Name = tostring(tOpts.Title or "Toggle"),
            Default = currentVal,
            Callback = function(v)
                currentVal = v == true
                if not silentLock and tOpts.Callback then
                    task.spawn(pcall, tOpts.Callback, currentVal)
                end
            end,
        })

        local tApi = {}
        function tApi:Set(nextVal, silent)
            local b = nextVal == true
            currentVal = b
            silentLock = (silent == true)
            pcall(tgl.UpdateState, tgl, b)
            silentLock = false
        end
        function tApi:Get()
            return currentVal
        end
        return tApi
    end

    function secApi:Button(bOpts)
        bOpts = bOpts or {}
        local btn = macSection:Button({
            Name = tostring(bOpts.Title or "Action"),
            Callback = function()
                if bOpts.Callback then
                    task.spawn(pcall, bOpts.Callback)
                end
            end,
        })
        local bApi = {}
        function bApi:SetTitle(txt)
            pcall(btn.UpdateName, btn, tostring(txt or ""))
        end
        return bApi
    end

    function secApi:Slider(sOpts)
        sOpts = sOpts or {}
        local valSpec = sOpts.Value or {}
        local minV = tonumber(valSpec.Min) or 0
        local maxV = tonumber(valSpec.Max) or 100
        local step = tonumber(sOpts.Step) or 1
        local precision = calcStepPrecision(step)
        local defV = snapSliderValue(valSpec.Default or minV, minV, maxV, step, precision)

        local silentLock = false
        local currentVal = defV
        local lastEmitted = defV
        local sl

        sl = macSection:Slider({
            Name = tostring(sOpts.Title or "Slider"),
            Default = defV,
            Minimum = minV,
            Maximum = maxV,
            DisplayMethod = "Value",
            Precision = precision,
            Suffix = sOpts.Suffix,
            Callback = function(rawVal)
                local snapped = snapSliderValue(rawVal, minV, maxV, step, precision)
                currentVal = snapped
                if silentLock or not sOpts.Callback then
                    return
                end
                if snapped ~= lastEmitted then
                    lastEmitted = snapped
                    task.spawn(pcall, sOpts.Callback, snapped)
                end
            end,
            onInputComplete = function(rawVal)
                local snapped = snapSliderValue(rawVal, minV, maxV, step, precision)
                currentVal = snapped
                if sl then
                    pcall(sl.UpdateValue, sl, snapped)
                end
            end,
        })

        local sApi = {}
        function sApi:Set(nextVal, silent)
            local snapped = snapSliderValue(nextVal, minV, maxV, step, precision)
            currentVal = snapped
            lastEmitted = snapped
            silentLock = (silent == true)
            -- Maclib UpdateValue calls SetValue(..., true) ignoring callback, so fire manually if needed
            pcall(sl.UpdateValue, sl, snapped)
            if not silentLock and sOpts.Callback then
                task.spawn(pcall, sOpts.Callback, snapped)
            end
            silentLock = false
        end
        function sApi:Get()
            return currentVal
        end
        return sApi
    end

    function secApi:Input(iOpts)
        iOpts = iOpts or {}
        local silentLock = false
        local currentTxt = tostring(iOpts.Value or "")

        local inp = macSection:Input({
            Name = tostring(iOpts.Title or "Input"),
            Default = currentTxt,
            Placeholder = tostring(iOpts.Placeholder or "Enter value..."),
            AcceptedCharacters = (iOpts.Numeric == true) and "Numeric" or "All",
            Callback = function(txt)
                local str = tostring(txt or "")
                currentTxt = str
                if not silentLock and iOpts.Callback then
                    task.spawn(pcall, iOpts.Callback, str)
                end
            end,
        })

        local iApi = {}
        function iApi:Set(txt, silent)
            local str = tostring(txt or "")
            currentTxt = str
            silentLock = (silent == true)
            pcall(inp.UpdateText, inp, str)
            silentLock = false
        end
        function iApi:Get()
            return currentTxt
        end
        return iApi
    end

    function secApi:Keybind(kOpts)
        kOpts = kOpts or {}
        local silentLock = false
        local currentKc = resolveKeyCode(kOpts.Value) or Enum.KeyCode.RightShift

        local kb = macSection:Keybind({
            Name = tostring(kOpts.Title or "Keybind"),
            Default = currentKc,
            Blacklist = false,
            onBinded = function(kc)
                if typeof(kc) == "EnumItem" then
                    currentKc = kc
                    if not silentLock and kOpts.Callback then
                        task.spawn(pcall, kOpts.Callback, kc.Name)
                    end
                end
            end,
        })

        local kApi = {}
        function kApi:Set(keyVal, silent)
            local kc = resolveKeyCode(keyVal)
            if not kc then return end
            currentKc = kc
            silentLock = (silent == true)
            pcall(kb.Bind, kb, kc)
            -- Ensure caller callback syncs when not silent (Maclib Bind doesn't always fire onBinded)
            if not silentLock and kOpts.Callback then
                task.spawn(pcall, kOpts.Callback, kc.Name)
            end
            silentLock = false
        end
        function kApi:Get()
            return currentKc.Name
        end
        return kApi
    end

    local function buildDropdown(dOpts, isSegmented)
        dOpts = dOpts or {}
        local multi = (not isSegmented) and (dOpts.Multi == true)
        local values = {}
        for _, v in ipairs(dOpts.Values or {}) do
            table.insert(values, tostring(v))
        end

        local silentLock = false
        local currentVal = if multi then toStringArray(dOpts.Value) else tostring(dOpts.Value or values[1] or "")

        local defaultArg
        if multi then
            defaultArg = toStringArray(dOpts.Value)
        else
            local idx = table.find(values, currentVal)
            if not idx and not dOpts.AllowNone and #values > 0 then
                idx = 1
                currentVal = values[1]
            end
            defaultArg = idx
        end

        local dd = macSection:Dropdown({
            Name = tostring(dOpts.Title or "Select"),
            Options = values,
            Multi = multi,
            Required = not (multi or dOpts.AllowNone == true),
            Search = #values > 6,
            Default = defaultArg,
            Callback = function(rawVal)
                if multi then
                    local arr = toStringArray(rawVal)
                    currentVal = arr
                    if not silentLock and dOpts.Callback then
                        task.spawn(pcall, dOpts.Callback, arr)
                    end
                else
                    local sel = if rawVal ~= nil then tostring(rawVal) else nil
                    currentVal = sel
                    if not silentLock and dOpts.Callback then
                        task.spawn(pcall, dOpts.Callback, sel)
                    end
                end
            end,
        })

        local dApi = {}
        function dApi:Select(valOrList, silent)
            silentLock = (silent == true)
            if multi then
                local arr = toStringArray(valOrList)
                currentVal = arr
                pcall(dd.UpdateSelection, dd, arr)
            else
                local sel = tostring(valOrList or "")
                currentVal = sel
                pcall(dd.UpdateSelection, dd, sel)
            end
            silentLock = false
        end
        dApi.Set = dApi.Select

        function dApi:Refresh(newValues, newDefault)
            local clean = {}
            for _, v in ipairs(newValues or {}) do
                table.insert(clean, tostring(v))
            end
            pcall(dd.ClearOptions, dd)
            pcall(dd.InsertOptions, dd, clean)
            if newDefault ~= nil then
                dApi:Select(newDefault, true)
            end
        end

        function dApi:Get()
            return currentVal
        end
        return dApi
    end

    function secApi:Segmented(sgOpts)
        return buildDropdown(sgOpts, true)
    end

    function secApi:Dropdown(dOpts)
        return buildDropdown(dOpts, false)
    end

    return secApi
end

function VxnqrUI.CreateWindow(opts)
    opts = opts or {}
    local MacLib = opts.MacLib or loadMacLibFallback()
    local Icons = opts.Icons
    local repoBase = opts.RepoBase or REPO_BASE_DEFAULT
    local toggleKc = resolveKeyCode(opts.ToggleKey or opts.Keybind) or Enum.KeyCode.RightControl
    local isTransparent = (opts.Transparent ~= false)
    local isRevealed = not (opts.DeferShow == true)
    local opacityPct = tonumber(opts.Opacity) or 92

    local cam = workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
    local winW = math.clamp(math.floor(vp.X - 36), 540, 820)
    local winH = math.clamp(math.floor(vp.Y - 64), 380, 560)

    local guiParent = getGuiParent()
    local existingSet = {}
    if guiParent then
        for _, child in ipairs(guiParent:GetChildren()) do
            existingSet[child] = true
        end
    end

    local rawWin = MacLib:Window({
        Title = tostring(opts.Title or "VXNQR HUB"),
        Subtitle = tostring(opts.SubTitle or opts.Subtitle or opts.TagText or opts.Author or ""),
        Size = UDim2.fromOffset(winW, winH),
        DragStyle = 1,
        DisabledWindowControls = {},
        ShowUserInfo = (opts.ShowUserInfo ~= false),
        Keybind = toggleKc,
        -- Disable camera-part AcrylicBlur by default to avoid Lighting/CurrentCamera anti-cheat triggers (BAC-4513)
        AcrylicBlur = false,
    })

    -- Locate the freshly created Maclib ScreenGui and root Base frame for reveal/tinting/cleanup
    local macGui, baseFrame, baseStroke
    if guiParent then
        for _, child in ipairs(guiParent:GetChildren()) do
            if not existingSet[child] and child:IsA("ScreenGui") then
                macGui = child
                macGui:SetAttribute("VXNQR_UI", true)
                baseFrame = macGui:FindFirstChild("Base")
                if baseFrame then
                    baseStroke = baseFrame:FindFirstChild("BaseUIStroke")
                end
                break
            end
        end
    end

    if vp.X < 620 or vp.Y < 450 then
        local autoScale = math.clamp(math.min((vp.X - 24) / winW, (vp.Y - 48) / winH), 0.72, 1)
        pcall(rawWin.SetScale, rawWin, autoScale)
    end

    if not isRevealed then
        pcall(rawWin.SetState, rawWin, false)
        if macGui then
            macGui.Enabled = false
        end
    end

    -- Maclib native top-right Settings gear menu controls
    pcall(rawWin.GlobalSetting, rawWin, {
        Name = "Acrylic Transparency",
        Default = isTransparent,
        Callback = function(v)
            isTransparent = v == true
            applySurfaceLook()
        end,
    })
    pcall(rawWin.GlobalSetting, rawWin, {
        Name = "Notifications",
        Default = true,
        Callback = function(v)
            pcall(rawWin.SetNotificationsState, rawWin, v == true)
        end,
    })
    pcall(rawWin.GlobalSetting, rawWin, {
        Name = "User Profile Footer",
        Default = (opts.ShowUserInfo ~= false),
        Callback = function(v)
            pcall(rawWin.SetUserInfoState, rawWin, v == true)
        end,
    })

    local isAlive = true
    local unloadCallbacks = {}
    local reopenPill = createFloatingPill({
        Title = "VXNQR HUB",
        CustomPfp = opts.CustomPfp or "assets/vxnqr_pfp.png",
        RepoBase = repoBase,
        Icons = Icons,
        OnRestore = function()
            if not isAlive then return end
            if macGui then macGui.Enabled = true end
            pcall(rawWin.SetState, rawWin, true)
        end,
    })

    rawWin.onUnloaded(function()
        isAlive = false
        if reopenPill then
            pcall(function() reopenPill:Destroy() end)
            reopenPill = nil
        end
        for _, fn in ipairs(unloadCallbacks) do
            task.spawn(pcall, fn)
        end
    end)

    -- Keep floating reopen pill synced cleanly with Maclib minimize state (and invisible during boot)
    task.spawn(function()
        while isAlive do
            if reopenPill then
                local okS, st = pcall(rawWin.GetState, rawWin)
                reopenPill.Enabled = isRevealed and okS and (st == false)
            end
            task.wait(0.15)
        end
    end)

    local tabGroups = {}
    local tabs = {}
    local firstTab = nil

    local function applySurfaceLook()
        if not baseFrame then return end
        if not isTransparent then
            baseFrame.BackgroundTransparency = 0
        else
            local alpha = math.clamp((tonumber(opacityPct) or 92) / 100, 0.50, 1)
            baseFrame.BackgroundTransparency = math.clamp(1 - alpha, 0.04, 0.34)
        end
    end

    local WindowApi = {}

    function WindowApi:Tab(tOpts)
        tOpts = tOpts or {}
        local cat = tostring(tOpts.Category or "General")
        local group = tabGroups[cat]
        if not group then
            group = rawWin:TabGroup()
            tabGroups[cat] = group
        end

        local imgAsset = resolveIconAsset(Icons, tOpts.Icon, repoBase)
        local macTab = group:Tab({
            Name = tostring(tOpts.Title or "Tab"),
            Image = imgAsset,
        })

        local tabObj = { _rawTab = macTab }
        table.insert(tabs, tabObj)
        if not firstTab then
            firstTab = tabObj
        end

        local nextBalancedSide = "Right"

        local function createSectionInSide(sOpts, sideName)
            sOpts = sOpts or {}
            local sec = macTab:Section({ Side = sideName })
            if type(sOpts.Title) == "string" and sOpts.Title ~= "" then
                sec:Header({ Text = sOpts.Title })
            end
            return makeSectionWrapper(sec)
        end

        function tabObj:Stats(items)
            local sec = macTab:Section({ Side = "Left" })
            sec:Header({ Text = "Live Status" })
            local entries = {}
            local byKey = {}

            for _, item in ipairs(items or {}) do
                local rec = {
                    Key = tostring(item.Key or item.Label or ("K" .. (#entries + 1))),
                    Label = tostring(item.Label or item.Key or ""),
                    Value = tostring(item.Value or "-"),
                    Sub = tostring(item.Sub or ""),
                    Color = tostring(item.Color or "Default"),
                }
                table.insert(entries, rec)
                byKey[rec.Key] = rec
            end

            local para = sec:Paragraph({ Header = "Telemetry", Body = "" })

            local function render()
                local lines = {}
                for _, rec in ipairs(entries) do
                    local hex = STAT_HEX[rec.Color] or STAT_HEX.Default
                    local line = string.format(
                        '<font color="#9CA3AF">%s</font>  <b><font color="%s">%s</font></b>',
                        escapeRichText(rec.Label),
                        hex,
                        escapeRichText(rec.Value)
                    )
                    if rec.Sub ~= "" then
                        line ..= string.format(' <font color="#6B7280">· %s</font>', escapeRichText(rec.Sub))
                    end
                    table.insert(lines, line)
                end
                pcall(para.UpdateBody, para, table.concat(lines, "\n"))
            end

            render()

            local statsApi = {}
            function statsApi:Set(key, val, sub, colorRole)
                local rec = byKey[tostring(key)]
                if not rec then return end
                if val ~= nil then rec.Value = tostring(val) end
                if sub ~= nil then rec.Sub = tostring(sub) end
                if colorRole ~= nil then rec.Color = tostring(colorRole) end
                render()
            end
            function statsApi:Update(mapOrArray)
                if type(mapOrArray) ~= "table" then return end
                for k, v in pairs(mapOrArray) do
                    if type(v) == "table" then
                        statsApi:Set(v.Key or k, v.Value, v.Sub, v.Color)
                    else
                        statsApi:Set(k, v)
                    end
                end
            end
            return statsApi
        end

        function tabObj:Columns(numCols)
            local colL = {
                Section = function(_, sOpts)
                    return createSectionInSide(sOpts, "Left")
                end,
            }
            local colR = {
                Section = function(_, sOpts)
                    return createSectionInSide(sOpts, "Right")
                end,
            }
            return colL, colR
        end

        function tabObj:Section(sOpts)
            local chosen = nextBalancedSide
            nextBalancedSide = (chosen == "Left") and "Right" or "Left"
            return createSectionInSide(sOpts, chosen)
        end

        return tabObj
    end

    function WindowApi:SelectTab(idx)
        local target = tabs[tonumber(idx) or 1] or firstTab
        if target and target._rawTab then
            pcall(target._rawTab.Select, target._rawTab)
        end
    end

    function WindowApi:Notify(nOpts)
        nOpts = nOpts or {}
        pcall(rawWin.Notify, rawWin, {
            Title = tostring(nOpts.Title or "VXNQR HUB"),
            Description = tostring(nOpts.Content or nOpts.Description or ""),
            Lifetime = tonumber(nOpts.Duration) or 3.5,
        })
    end

    function WindowApi:Dialog(dOpts)
        dOpts = dOpts or {}
        local buttons = {}
        table.insert(buttons, {
            Name = tostring(dOpts.ConfirmText or "Confirm"),
            Callback = function()
                if dOpts.OnConfirm then
                    task.spawn(pcall, dOpts.OnConfirm)
                end
            end,
        })
        if dOpts.CancelText ~= false then
            table.insert(buttons, {
                Name = tostring(dOpts.CancelText or "Cancel"),
                Callback = function()
                    if dOpts.OnCancel then
                        task.spawn(pcall, dOpts.OnCancel)
                    end
                end,
            })
        end
        pcall(rawWin.Dialog, rawWin, {
            Title = tostring(dOpts.Title or "Confirm"),
            Description = tostring(dOpts.Content or dOpts.Description or ""),
            Buttons = buttons,
        })
    end

    function WindowApi:SetTheme(themeName)
        local pal = THEME_PALETTES[tostring(themeName or "Obsidian")] or THEME_PALETTES.Obsidian
        if baseFrame then
            baseFrame.BackgroundColor3 = pal.Bg
        end
        if baseStroke then
            baseStroke.Color = pal.Stroke
            baseStroke.Transparency = pal.StrokeTrans
        end
        applySurfaceLook()
    end

    function WindowApi:ToggleTransparency(enabled)
        isTransparent = enabled == true
        applySurfaceLook()
    end

    function WindowApi:SetOpacity(pct)
        opacityPct = math.clamp(tonumber(pct) or 92, 40, 100)
        applySurfaceLook()
    end

    function WindowApi:SetToggleKey(kc)
        local resolved = resolveKeyCode(kc)
        if resolved then
            pcall(rawWin.SetKeybind, rawWin, resolved)
        end
    end

    function WindowApi:SetToTheCenter()
        if not baseFrame then return end
        local c = workspace.CurrentCamera
        local vps = c and c.ViewportSize or Vector2.new(1280, 720)
        local sz = baseFrame.AbsoluteSize
        if baseFrame.AnchorPoint.X > 0.4 then
            baseFrame.Position = UDim2.fromScale(0.5, 0.5)
        else
            baseFrame.Position = UDim2.fromOffset(
                math.max(8, math.floor((vps.X - sz.X) * 0.5)),
                math.max(8, math.floor((vps.Y - sz.Y) * 0.5))
            )
        end
    end

    function WindowApi:Reveal()
        isRevealed = true
        if firstTab then
            pcall(firstTab._rawTab.Select, firstTab._rawTab)
        end
        applySurfaceLook()
        if macGui then
            macGui.Enabled = true
        end
        pcall(rawWin.SetState, rawWin, true)
        WindowApi:SetToTheCenter()
    end

    function WindowApi:OnUnload(fn)
        if type(fn) == "function" then
            table.insert(unloadCallbacks, fn)
        end
    end

    function WindowApi:Destroy()
        if not isAlive then return end
        isAlive = false
        pcall(rawWin.Unload, rawWin)
        if macGui then
            pcall(function() macGui:Destroy() end)
        end
        if reopenPill then
            pcall(function() reopenPill:Destroy() end)
            reopenPill = nil
        end
    end

    -- Apply initial theme/opacity and auto-select Tab 1 when not deferred
    WindowApi:SetTheme(opts.Theme)
    if isRevealed then
        task.defer(function()
            if firstTab then
                pcall(firstTab._rawTab.Select, firstTab._rawTab)
            end
            applySurfaceLook()
        end)
    end

    return WindowApi
end

return VxnqrUI
