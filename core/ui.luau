--[[
    VXNQR HUB - Fluent Renewed UI Adapter
    Powered by ActualMasterOogway/Fluent-Renewed (pure Luau, GetObjects = 0, gethui native).
    Acrylic = false by default (clean dark Fluent surfaces, zero Lighting/CurrentCamera hooks).
    Preserves full VXNQR HUB API compatibility (Stats, Columns, Section, Toggle, Button,
    Slider, Input, Keybind, Segmented, Dropdown, Paragraph, Notify, Dialog, Themes, Pill).
]]

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")

local FLUENT_URL = "https://github.com/ActualMasterOogway/Fluent-Renewed/releases/latest/download/Fluent.luau"
local REPO_BASE_DEFAULT = "https://raw.githubusercontent.com/verseplayzxd-droid/vxnqr-hub/main"

local LUCIDE_MAP = {
    crosshair = "crosshair",
    farm = "package",
    zap = "zap",
    sparkles = "flame",
    eye = "eye",
    settings = "sliders-horizontal",
    compass = "compass",
    user = "user",
    vxnqr = "shield",
}

local THEME_MAP = {
    Obsidian = "Darker",
    Graphite = "Dark",
    ["Tokyo Night"] = "Tomorrow Night Blue",
    Nord = "Abyss",
    Catppuccin = "Amethyst Dark",
    Dracula = "Amethyst",
    Mint = "Aqua",
    Jester = "Rose",
    Gruvbox = "Darker",
    Dark = "Dark",
    Darker = "Darker",
    Abyss = "Abyss",
    Aqua = "Aqua",
    Amethyst = "Amethyst",
    Rose = "Rose",
    Light = "Light",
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

local function loadFluentFallback()
    local src = httpFetchText(FLUENT_URL)
    assert(src, "[VXNQR UI] Unable to download Fluent Renewed")
    local fn, err = loadstring(src, "=FluentRenewed")
    assert(type(fn) == "function", "[VXNQR UI] Compile error in Fluent Renewed: " .. tostring(err))
    local ok, mod = pcall(fn)
    assert(ok and mod, "[VXNQR UI] Runtime error in Fluent Renewed: " .. tostring(mod))
    return mod
end

local function getSafeUiParent()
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

local function toMultiDict(val)
    local dict = {}
    if type(val) ~= "table" then return dict end
    for k, v in pairs(val) do
        if type(k) == "number" and type(v) == "string" then
            dict[v] = true
        elseif type(k) == "string" and v == true then
            dict[k] = true
        end
    end
    return dict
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

local function calcRounding(step)
    local s = tonumber(step) or 1
    if s >= 1 then return 0 end
    local txt = string.format("%.4f", s):gsub("0+$", ""):gsub("%.$", "")
    local dot = string.find(txt, "%.")
    return if dot then math.min(3, #txt - dot) else 0
end

local function createFloatingPill(opts)
    local Icons = opts.Icons
    local repoBase = opts.RepoBase or REPO_BASE_DEFAULT
    local parent = getSafeUiParent()

    local old = parent:FindFirstChild("VxnqrFluentToggle")
    if old then pcall(function() old:Destroy() end) end

    local gui = Instance.new("ScreenGui")
    gui.Name = "VxnqrFluentToggle"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.DisplayOrder = 2147483647
    gui:SetAttribute("VXNQR_UI", true)
    gui.Enabled = false
    gui.Parent = parent

    local pill = Instance.new("TextButton")
    pill.AutoButtonColor = false
    pill.Text = ""
    pill.AnchorPoint = Vector2.new(0.5, 0)
    pill.Position = UDim2.new(0.5, 0, 0, 14)
    pill.Size = UDim2.fromOffset(146, 38)
    pill.BackgroundColor3 = Color3.fromRGB(18, 19, 25)
    pill.BackgroundTransparency = 0.06
    pill.BorderSizePixel = 0
    pill.Parent = gui
    Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(56, 189, 248)
    stroke.Thickness = 1.15
    stroke.Transparency = 0.35
    stroke.Parent = pill

    local pfpFrame = Instance.new("Frame")
    pfpFrame.Size = UDim2.fromOffset(26, 26)
    pfpFrame.Position = UDim2.new(0, 7, 0.5, -13)
    pfpFrame.BackgroundColor3 = Color3.fromRGB(26, 28, 36)
    pfpFrame.BorderSizePixel = 0
    pfpFrame.Parent = pill
    Instance.new("UICorner", pfpFrame).CornerRadius = UDim.new(1, 0)

    local pfpImg = Instance.new("ImageLabel")
    pfpImg.Size = UDim2.fromScale(1, 1)
    pfpImg.BackgroundTransparency = 1
    pfpImg.ScaleType = Enum.ScaleType.Crop
    pfpImg.Parent = pfpFrame
    Instance.new("UICorner", pfpImg).CornerRadius = UDim.new(1, 0)

    if Icons and type(Icons.ResolveHubLogo) == "function" then
        task.spawn(function()
            local ok, img = pcall(Icons.ResolveHubLogo, opts.CustomPfp or "assets/vxnqr_pfp.png", repoBase)
            if ok and type(img) == "string" and img ~= "" then
                pfpImg.Image = img
            end
        end)
    end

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
    Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

    local dragging, dragged = false, false
    local dragStart, startPos
    pill.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging, dragged = true, false
            dragStart, startPos = inp.Position, pill.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(inp)
        if not dragging then return end
        if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
            local d = inp.Position - dragStart
            if d.Magnitude > 5 then
                dragged = true
                pill.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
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

local function makeContainerApi(container, nextIdFn)
    local api = {}

    function api:Paragraph(pOpts)
        pOpts = pOpts or {}
        local p = container:AddParagraph(nextIdFn("para"), {
            Title = tostring(pOpts.Title or ""),
            Content = tostring(pOpts.Desc or pOpts.Text or ""),
        })
        local pApi = {}
        function pApi:SetTitle(v) pcall(p.SetTitle, p, tostring(v or "")) end
        function pApi:SetDesc(v) pcall(p.SetValue, p, tostring(v or "")) end
        function pApi:Set(t, d) pApi:SetTitle(t) pApi:SetDesc(d) end
        return pApi
    end

    function api:Toggle(tOpts)
        tOpts = tOpts or {}
        local silentLock = false
        local t = container:AddToggle(nextIdFn("tgl"), {
            Title = tostring(tOpts.Title or "Toggle"),
            Description = tOpts.Desc,
            Default = (tOpts.Value == true),
            Callback = function(v)
                if not silentLock and tOpts.Callback then
                    task.spawn(pcall, tOpts.Callback, v == true)
                end
            end,
        })
        local tApi = {}
        function tApi:Set(v, silent)
            silentLock = (silent == true)
            pcall(t.SetValue, t, v == true)
            silentLock = false
        end
        function tApi:Get() return t.Value == true end
        return tApi
    end

    function api:Button(bOpts)
        bOpts = bOpts or {}
        local b = container:AddButton({
            Title = tostring(bOpts.Title or "Action"),
            Description = bOpts.Desc,
            Callback = function()
                if bOpts.Callback then task.spawn(pcall, bOpts.Callback) end
            end,
        })
        local bApi = {}
        function bApi:SetTitle(v)
            if b and b.SetTitle then pcall(b.SetTitle, b, tostring(v or "")) end
        end
        return bApi
    end

    function api:Slider(sOpts)
        sOpts = sOpts or {}
        local vs = sOpts.Value or {}
        local minV = tonumber(vs.Min) or 0
        local maxV = tonumber(vs.Max) or 100
        local step = tonumber(sOpts.Step) or 1
        local rounding = calcRounding(step)
        local defV = math.clamp(tonumber(vs.Default) or minV, minV, maxV)
        local silentLock = false

        local s = container:AddSlider(nextIdFn("sld"), {
            Title = tostring(sOpts.Title or "Slider"),
            Description = sOpts.Desc,
            Default = defV,
            Min = minV,
            Max = maxV,
            Rounding = rounding,
            Callback = function(v)
                if not silentLock and sOpts.Callback then
                    task.spawn(pcall, sOpts.Callback, tonumber(v) or defV)
                end
            end,
        })
        local sApi = {}
        function sApi:Set(v, silent)
            local clamped = math.clamp(tonumber(v) or minV, minV, maxV)
            silentLock = (silent == true)
            pcall(s.SetValue, s, clamped)
            silentLock = false
        end
        function sApi:Get() return tonumber(s.Value) or defV end
        return sApi
    end

    function api:Input(iOpts)
        iOpts = iOpts or {}
        local silentLock = false
        local inp = container:AddInput(nextIdFn("inp"), {
            Title = tostring(iOpts.Title or "Input"),
            Description = iOpts.Desc,
            Default = tostring(iOpts.Value or ""),
            Placeholder = tostring(iOpts.Placeholder or "Enter value..."),
            Numeric = (iOpts.Numeric == true),
            Finished = (iOpts.Finished == true),
            Callback = function(v)
                if not silentLock and iOpts.Callback then
                    task.spawn(pcall, iOpts.Callback, tostring(v or ""))
                end
            end,
        })
        local iApi = {}
        function iApi:Set(v, silent)
            silentLock = (silent == true)
            pcall(inp.SetValue, inp, tostring(v or ""))
            silentLock = false
        end
        function iApi:Get() return tostring(inp.Value or "") end
        return iApi
    end

    function api:Keybind(kOpts)
        kOpts = kOpts or {}
        local silentLock = false
        local defKc = resolveKeyCode(kOpts.Value)
        local kb = container:AddKeybind(nextIdFn("key"), {
            Title = tostring(kOpts.Title or "Keybind"),
            Mode = "Toggle",
            Default = defKc.Name,
            ChangedCallback = function(newKey)
                if not silentLock and kOpts.Callback then
                    local name = typeof(newKey) == "EnumItem" and newKey.Name or tostring(newKey)
                    task.spawn(pcall, kOpts.Callback, name)
                end
            end,
        })
        local kApi = {}
        function kApi:Set(keyVal, silent)
            local kc = resolveKeyCode(keyVal)
            silentLock = (silent == true)
            pcall(kb.SetValue, kb, kc.Name, "Toggle")
            silentLock = false
        end
        function kApi:Get() return tostring(kb.Value or defKc.Name) end
        return kApi
    end

    local function buildDropdown(dOpts, isSegmented)
        dOpts = dOpts or {}
        local multi = (not isSegmented) and (dOpts.Multi == true)
        local values = {}
        for _, v in ipairs(dOpts.Values or {}) do table.insert(values, tostring(v)) end
        local silentLock = false

        local defVal = if multi then toMultiDict(dOpts.Value) else (dOpts.Value or values[1])
        local dd = container:AddDropdown(nextIdFn(if isSegmented then "seg" else "drp"), {
            Title = tostring(dOpts.Title or "Select"),
            Description = dOpts.Desc,
            Values = values,
            Multi = multi,
            Default = defVal,
            Searchable = (#values > 6),
            Callback = function(val)
                if silentLock or not dOpts.Callback then return end
                if multi then
                    task.spawn(pcall, dOpts.Callback, toStringArray(val))
                else
                    task.spawn(pcall, dOpts.Callback, val)
                end
            end,
        })

        local dApi = {}
        function dApi:Select(valOrList, silent)
            silentLock = (silent == true)
            if multi then
                pcall(dd.SetValue, dd, toMultiDict(valOrList))
            else
                pcall(dd.SetValue, dd, valOrList)
            end
            silentLock = false
        end
        dApi.Set = dApi.Select
        function dApi:Refresh(newValues, newDefault)
            local clean = {}
            for _, v in ipairs(newValues or {}) do table.insert(clean, tostring(v)) end
            pcall(dd.SetValues, dd, clean)
            if newDefault ~= nil then dApi:Select(newDefault, true) end
        end
        function dApi:Get()
            return if multi then toStringArray(dd.Value) else dd.Value
        end
        return dApi
    end

    function api:Segmented(sgOpts) return buildDropdown(sgOpts, true) end
    function api:Dropdown(dOpts) return buildDropdown(dOpts, false) end

    return api
end

function VxnqrUI.CreateWindow(opts)
    opts = opts or {}
    local Fluent = opts.Fluent or opts.FluentLib or loadFluentFallback()
    local Icons = opts.Icons
    local repoBase = opts.RepoBase or REPO_BASE_DEFAULT
    local toggleKc = resolveKeyCode(opts.ToggleKey or opts.Keybind)
    local isRevealed = not (opts.DeferShow == true)

    local cam = workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
    local winW = math.clamp(math.floor(vp.X - 40), 480, 700)
    local winH = math.clamp(math.floor(vp.Y - 72), 360, 490)

    local initialTheme = THEME_MAP[tostring(opts.Theme or "Darker")] or "Darker"

    local rawWin = Fluent:CreateWindow({
        Title = tostring(opts.Title or "VXNQR HUB"),
        SubTitle = tostring(opts.SubTitle or opts.Subtitle or opts.TagText or opts.Author or ""),
        TabWidth = 148,
        Size = UDim2.fromOffset(winW, winH),
        Resize = false,
        Acrylic = false,
        Theme = initialTheme,
        MinimizeKey = toggleKc,
    })

    if Fluent.GUI then
        pcall(function() Fluent.GUI:SetAttribute("VXNQR_UI", true) end)
    end

    if not isRevealed and rawWin.Root then
        rawWin.Root.Visible = false
    end

    local isAlive = true
    local unloadCallbacks = {}
    local idCounter = 0
    local function nextId(prefix)
        idCounter += 1
        return prefix .. "_" .. tostring(idCounter)
    end

    local reopenPill = createFloatingPill({
        Title = "VXNQR HUB",
        CustomPfp = opts.CustomPfp or "assets/vxnqr_pfp.png",
        RepoBase = repoBase,
        Icons = Icons,
        OnRestore = function()
            if not isAlive or not rawWin then return end
            if rawWin.Minimized then
                pcall(rawWin.Minimize, rawWin)
            elseif rawWin.Root then
                rawWin.Root.Visible = true
            end
        end,
    })

    if Fluent.OnUnload then
        Fluent.OnUnload:Connect(function()
            isAlive = false
            if reopenPill then pcall(function() reopenPill:Destroy() end) reopenPill = nil end
            for _, fn in ipairs(unloadCallbacks) do task.spawn(pcall, fn) end
        end)
    end

    if rawWin.OnMinimized then
        rawWin.OnMinimized:Connect(function(_, rootVisible)
            if reopenPill and isAlive then
                reopenPill.Enabled = isRevealed and (not rootVisible)
            end
        end)
    end

    local tabs = {}
    local WindowApi = {}

    function WindowApi:Tab(tOpts)
        tOpts = tOpts or {}
        local iconName = LUCIDE_MAP[tostring(tOpts.Icon or "")] or tostring(tOpts.Icon or "circle")
        local fTab = rawWin:AddTab({
            Title = tostring(tOpts.Title or "Tab"),
            Icon = iconName,
        })
        table.insert(tabs, fTab)

        local tabObj = { _rawTab = fTab }

        function tabObj:Stats(items)
            local sec = fTab:AddSection("Live Status")
            local entries = {}
            local byKey = {}
            for _, item in ipairs(items or {}) do
                local rec = {
                    Key = tostring(item.Key or item.Label or ("K" .. (#entries + 1))),
                    Label = tostring(item.Label or item.Key or ""),
                    Value = tostring(item.Value or "-"),
                    Sub = tostring(item.Sub or ""),
                }
                table.insert(entries, rec)
                byKey[rec.Key] = rec
            end

            local p = sec:AddParagraph(nextId("kpi"), { Title = "Telemetry", Content = "" })
            local function render()
                local lines = {}
                for _, rec in ipairs(entries) do
                    local line = rec.Label .. ": " .. rec.Value
                    if rec.Sub ~= "" then line ..= " (" .. rec.Sub .. ")" end
                    table.insert(lines, line)
                end
                pcall(p.SetValue, p, table.concat(lines, "  |  "))
            end
            render()

            local statsApi = {}
            function statsApi:Set(key, val, sub)
                local rec = byKey[tostring(key)]
                if not rec then return end
                if val ~= nil then rec.Value = tostring(val) end
                if sub ~= nil then rec.Sub = tostring(sub) end
                render()
            end
            function statsApi:Update(map)
                if type(map) ~= "table" then return end
                for k, v in pairs(map) do
                    if type(v) == "table" then statsApi:Set(v.Key or k, v.Value, v.Sub)
                    else statsApi:Set(k, v) end
                end
            end
            return statsApi
        end

        function tabObj:Section(sOpts)
            sOpts = sOpts or {}
            local sec = fTab:AddSection(tostring(sOpts.Title or "Controls"))
            return makeContainerApi(sec, nextId)
        end

        function tabObj:Columns()
            local colObj = {
                Section = function(_, sOpts)
                    return tabObj:Section(sOpts)
                end,
            }
            return colObj, colObj
        end

        return tabObj
    end

    function WindowApi:SelectTab(idx)
        pcall(rawWin.SelectTab, rawWin, tonumber(idx) or 1)
    end

    function WindowApi:Notify(nOpts)
        nOpts = nOpts or {}
        pcall(Fluent.Notify, Fluent, {
            Title = tostring(nOpts.Title or "VXNQR HUB"),
            Content = tostring(nOpts.Content or nOpts.Description or ""),
            Duration = tonumber(nOpts.Duration) or 3.5,
        })
    end

    function WindowApi:Dialog(dOpts)
        dOpts = dOpts or {}
        local btns = {
            {
                Title = tostring(dOpts.ConfirmText or "Confirm"),
                Callback = function()
                    if dOpts.OnConfirm then task.spawn(pcall, dOpts.OnConfirm) end
                end,
            },
        }
        if dOpts.CancelText ~= false then
            table.insert(btns, {
                Title = tostring(dOpts.CancelText or "Cancel"),
                Callback = function()
                    if dOpts.OnCancel then task.spawn(pcall, dOpts.OnCancel) end
                end,
            })
        end
        pcall(rawWin.Dialog, rawWin, {
            Title = tostring(dOpts.Title or "Confirm"),
            Content = tostring(dOpts.Content or dOpts.Description or ""),
            Buttons = btns,
        })
    end

    function WindowApi:SetTheme(themeName)
        local mapped = THEME_MAP[tostring(themeName or "Darker")] or "Darker"
        pcall(Fluent.SetTheme, Fluent, mapped)
    end

    function WindowApi:ToggleTransparency(enabled)
        pcall(Fluent.ToggleTransparency, Fluent, enabled == true)
    end

    function WindowApi:SetOpacity(pct)
        if rawWin and rawWin.AcrylicPaint and rawWin.AcrylicPaint.Frame and rawWin.AcrylicPaint.Frame.Background then
            local alpha = math.clamp((tonumber(pct) or 92) / 100, 0.45, 1)
            rawWin.AcrylicPaint.Frame.Background.BackgroundTransparency = math.clamp(1 - alpha, 0, 0.45)
        end
    end

    function WindowApi:SetToggleKey(kc)
        local resolved = resolveKeyCode(kc)
        Fluent.MinimizeKey = resolved
    end

    local function getCenteredPosition(yOffset)
        local c = workspace.CurrentCamera
        local vps = c and c.ViewportSize or Vector2.new(1280, 720)
        local sz = (rawWin and rawWin.Root and rawWin.Root.AbsoluteSize) or Vector2.new(winW, winH)
        local w = if sz.X > 10 then sz.X else winW
        local h = if sz.Y > 10 then sz.Y else winH
        local ap = (rawWin and rawWin.Root and rawWin.Root.AnchorPoint) or Vector2.zero
        if ap.X > 0.4 then
            return UDim2.new(0.5, 0, 0.5, yOffset or 0)
        end
        return UDim2.fromOffset(
            math.max(8, math.floor((vps.X - w) * 0.5)),
            math.max(8, math.floor((vps.Y - h) * 0.5) + (yOffset or 0))
        )
    end

    function WindowApi:SetToTheCenter()
        if rawWin and rawWin.Root then
            rawWin.Root.Position = getCenteredPosition(0)
        end
    end

    function WindowApi:Reveal()
        isRevealed = true
        pcall(rawWin.SelectTab, rawWin, 1)
        if rawWin and rawWin.Root then
            local rootFrame = rawWin.Root
            rootFrame.Position = getCenteredPosition(18)
            rootFrame.Visible = true
            local sc = rootFrame:FindFirstChild("_VxnqrPopScale") or Instance.new("UIScale")
            sc.Name = "_VxnqrPopScale"
            sc.Scale = 0.90
            sc.Parent = rootFrame
            TweenService:Create(
                rootFrame,
                TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                { Position = getCenteredPosition(0) }
            ):Play()
            local sTw = TweenService:Create(
                sc,
                TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
                { Scale = 1 }
            )
            sTw:Play()
            sTw.Completed:Once(function()
                pcall(function() sc:Destroy() end)
            end)
        end
    end

    function WindowApi:OnUnload(fn)
        if type(fn) == "function" then table.insert(unloadCallbacks, fn) end
    end

    function WindowApi:Destroy()
        if not isAlive then return end
        isAlive = false
        pcall(Fluent.Destroy, Fluent)
        if reopenPill then pcall(function() reopenPill:Destroy() end) reopenPill = nil end
    end

    if isRevealed then
        pcall(rawWin.SelectTab, rawWin, 1)
    end

    return WindowApi
end

return VxnqrUI
