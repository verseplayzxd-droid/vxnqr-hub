--[[
    VXNQR UI - Official Obsidian Library Adapter
    Wraps deividcomsono/Obsidian (Library.lua + ThemeManager.lua + SaveManager.lua)
    with clean Lucide icons, Montserrat typography, and backward-compatible widget methods.
]]

local Players = game:GetService("Players")

local VxnqrUI = {}
VxnqrUI.__index = VxnqrUI

local OBSIDIAN_REPO = "https://raw.githubusercontent.com/deividcomsono/Obsidian/main"
local MONTSERRAT_FONT = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Medium)

local LUCIDE_MAP = {
    crosshair = "crosshair",
    snipe = "crosshair",
    warehouse = "package",
    farm = "package",
    zap = "zap",
    train = "zap",
    sparkles = "sparkles",
    events = "sparkles",
    eye = "eye",
    visuals = "eye",
    settings = "sliders-horizontal",
    sliders = "sliders-horizontal",
    compass = "compass",
    universal = "compass",
    user = "users",
    players = "users",
    vxnqr = "shield-check",
    brand = "shield-check",
    shield = "shield",
    server = "server",
    key = "key",
    activity = "activity",
}

local SECTION_ICONS = {
    ["Auto Snipe"] = "crosshair",
    ["Auto-Cycle"] = "repeat",
    ["Filters"] = "filter",
    ["Scope & Vision"] = "focus",
    ["Target Radar"] = "radar",
    ["Farm & Eggs"] = "package",
    ["Auto Sell"] = "coins",
    ["Rewards & Dice"] = "gift",
    ["AFK Training"] = "zap",
    ["Guns & Trails"] = "shopping-bag",
    ["Codes & Sign"] = "ticket",
    ["Christmas Pass"] = "sparkles",
    ["Gold Mine & Altar"] = "pickaxe",
    ["Bosses & Portals"] = "crown",
    ["ESP Overlays"] = "scan-eye",
    ["Teleports"] = "map-pin",
    ["Spawn Alerts"] = "bell-ring",
    ["Webhook"] = "send",
    ["Movement & FPS"] = "gauge",
    ["Interface & Server"] = "sliders-horizontal",
    ["Config"] = "save",
    ["Player ESP"] = "scan-eye",
    ["Camera & World"] = "eye",
    ["Walk & Jump"] = "footprints",
    ["Flight & Phase"] = "wind",
    ["Player Target"] = "users",
    ["Protection & Server"] = "shield",
    ["Interface"] = "sliders-horizontal",
}

local THEME_ALIASES = {
    Obsidian = "VxnqrObsidian",
    Aurora = "VxnqrObsidian",
    GlassCyan = "VxnqrObsidian",
    Sky = "VxnqrObsidian",
    CyberCobalt = "VxnqrObsidian",
    Midnight = "VxnqrObsidian",
    Dark = "VxnqrObsidian",
    Crimson = "Jester",
    CrimsonNoir = "Jester",
    Carbon = "Jester",
    Rose = "Jester",
    Gold = "Gruvbox",
    Emerald = "Mint",
    JadeForest = "Mint",
    Violet = "Tokyo Night",
    SakuraPlum = "Tokyo Night",
    AmethystDusk = "Tokyo Night",
}

local function httpGetText(url)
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

local function loadObsidianLib(url, name)
    local raw = httpGetText(url)
    if not raw then return nil end
    local fn = loadstring(raw, "=" .. name)
    if type(fn) ~= "function" then return nil end
    local ok, mod = pcall(fn)
    return if ok then mod else nil
end

local function mapIcon(name)
    if type(name) ~= "string" or name == "" then
        return "circle-dot"
    end
    if string.match(name, "^rbxthumb://") or string.match(name, "^rbxassetid://") or string.match(name, "^rbxasset://") or tonumber(name) then
        return name
    end
    return LUCIDE_MAP[string.lower(name)] or name
end

local function applyVxnqrScheme(Library, ThemeManager, themeName)
    if not Library then return end
    local resolved = THEME_ALIASES[themeName or "Obsidian"] or themeName or "VxnqrObsidian"
    if resolved == "VxnqrObsidian" or not (ThemeManager and ThemeManager.BuiltInThemes and ThemeManager.BuiltInThemes[resolved]) then
        Library.Scheme.BackgroundColor = Color3.fromRGB(13, 14, 19)
        Library.Scheme.MainColor = Color3.fromRGB(22, 24, 31)
        Library.Scheme.AccentColor = Color3.fromRGB(59, 130, 246)
        Library.Scheme.OutlineColor = Color3.fromRGB(43, 47, 60)
        Library.Scheme.FontColor = Color3.fromRGB(244, 245, 248)
        pcall(Library.UpdateColorsUsingRegistry, Library)
    elseif ThemeManager and type(ThemeManager.ApplyTheme) == "function" then
        pcall(ThemeManager.ApplyTheme, ThemeManager, resolved)
    end
    pcall(Library.SetFont, Library, MONTSERRAT_FONT)
end

local function buildGroupboxAdapter(win, groupbox, nextIdFn)
    local Library = win.ObsidianLib
    local apiBox = {}

    function apiBox:Paragraph(pOpts)
        pOpts = pOpts or {}
        local id = nextIdFn("lbl")
        local curTitle = tostring(pOpts.Title or "")
        local curDesc = tostring(pOpts.Desc or "")
        local function formatRich()
            if curTitle ~= "" and curDesc ~= "" then
                return string.format('<b>%s</b>\n<font transparency="0.28">%s</font>', curTitle, curDesc)
            elseif curTitle ~= "" then
                return string.format("<b>%s</b>", curTitle)
            end
            return curDesc
        end
        local lbl = groupbox:AddLabel(id, {
            Text = formatRich(),
            DoesWrap = true,
        })
        local pApi = {}
        function pApi:SetTitle(v)
            curTitle = tostring(v or "")
            pcall(lbl.SetText, lbl, formatRich())
        end
        function pApi:SetDesc(v)
            curDesc = tostring(v or "")
            pcall(lbl.SetText, lbl, formatRich())
        end
        return pApi
    end

    function apiBox:Toggle(gOpts)
        gOpts = gOpts or {}
        local id = nextIdFn("tog")
        local silentLock = false
        local tog = groupbox:AddToggle(id, {
            Text = tostring(gOpts.Title or "Toggle"),
            Default = gOpts.Value == true,
            Tooltip = if type(gOpts.Desc) == "string" and gOpts.Desc ~= "" then gOpts.Desc else nil,
            Callback = function(v)
                if not silentLock and gOpts.Callback then
                    task.spawn(pcall, gOpts.Callback, v)
                end
            end,
        })
        local tApi = {}
        function tApi:Set(nextVal, silent)
            local b = nextVal == true
            if tog.Value == b then return end
            silentLock = (silent == true)
            pcall(tog.SetValue, tog, b)
            silentLock = false
        end
        function tApi:Get()
            return tog.Value == true
        end
        return tApi
    end

    function apiBox:Button(bOpts)
        bOpts = bOpts or {}
        local btn = groupbox:AddButton({
            Text = tostring(bOpts.Title or "Action"),
            Func = function()
                if bOpts.Callback then
                    task.spawn(pcall, bOpts.Callback)
                end
            end,
            DoubleClick = false,
            Tooltip = bOpts.Desc,
        })
        return btn
    end

    function apiBox:Slider(sOpts)
        sOpts = sOpts or {}
        local vCfg = sOpts.Value or {}
        local minV = vCfg.Min or 0
        local maxV = vCfg.Max or 100
        local step = sOpts.Step or 1
        local defV = math.clamp(vCfg.Default or minV, minV, maxV)
        local rounding = if step >= 1 then 0 else math.max(1, math.ceil(-math.log10(step)))
        local id = nextIdFn("sld")
        local silentLock = false
        local sld = groupbox:AddSlider(id, {
            Text = tostring(sOpts.Title or "Value"),
            Default = defV,
            Min = minV,
            Max = maxV,
            Rounding = rounding,
            HideMax = true,
            Compact = false,
            Callback = function(v)
                if not silentLock and sOpts.Callback then
                    task.spawn(pcall, sOpts.Callback, v)
                end
            end,
        })
        local sApi = { Value = defV }
        function sApi:Set(v, silent)
            local num = tonumber(v) or minV
            local snapped = minV + math.round((math.clamp(num, minV, maxV) - minV) / step) * step
            snapped = math.clamp(tonumber(string.format("%." .. rounding .. "f", snapped)) or snapped, minV, maxV)
            sApi.Value = snapped
            if sld.Value == snapped then return end
            silentLock = (silent == true)
            pcall(sld.SetValue, sld, snapped)
            silentLock = false
        end
        function sApi:Get()
            return sld.Value
        end
        return sApi
    end

    function apiBox:Input(iOpts)
        iOpts = iOpts or {}
        local id = nextIdFn("inp")
        local silentLock = false
        local inp = groupbox:AddInput(id, {
            Text = tostring(iOpts.Title or "Input"),
            Default = tostring(iOpts.Value or ""),
            Placeholder = tostring(iOpts.Placeholder or ""),
            Finished = true,
            ClearTextOnFocus = false,
            ClearTextOnBlur = false,
            Callback = function(txt)
                if not silentLock and iOpts.Callback then
                    task.spawn(pcall, iOpts.Callback, tostring(txt or ""))
                end
            end,
        })
        local iApi = {}
        function iApi:Set(txt, silent)
            silentLock = (silent == true)
            pcall(inp.SetValue, inp, tostring(txt or ""))
            silentLock = false
        end
        function iApi:Get()
            return tostring(inp.Value or "")
        end
        return iApi
    end

    function apiBox:Keybind(kOpts)
        kOpts = kOpts or {}
        local id = nextIdFn("key")
        local titleStr = tostring(kOpts.Title or "Keybind")
        local curKey = tostring(kOpts.Value or "RightShift")
        local silentLock = false
        local lbl = groupbox:AddLabel(titleStr)
        local picker = lbl:AddKeyPicker(id, {
            Default = curKey,
            Mode = "Press",
            Text = titleStr,
            NoUI = false,
            Callback = function()
                if kOpts.OnPress then
                    task.spawn(pcall, kOpts.OnPress)
                end
            end,
            ChangedCallback = function(newKey)
                local name = if typeof(newKey) == "EnumItem" then newKey.Name else tostring(newKey or "RightShift")
                curKey = name
                if not silentLock and kOpts.Callback then
                    task.spawn(pcall, kOpts.Callback, name)
                end
            end,
        })
        if string.find(string.lower(titleStr), "toggle", 1, true) or string.find(string.lower(titleStr), "keybind", 1, true) then
            Library.ToggleKeybind = picker
        end
        local kApi = {}
        function kApi:Set(keyName, silent)
            curKey = tostring(keyName or "RightShift")
            silentLock = (silent == true)
            pcall(picker.SetValue, picker, { curKey, "Press" })
            silentLock = false
        end
        function kApi:Get()
            return curKey
        end
        return kApi
    end

    local function buildDropdown(dOpts, isSegmented)
        dOpts = dOpts or {}
        local multi = (not isSegmented) and (dOpts.Multi == true)
        local values = dOpts.Values or {}
        local id = nextIdFn(if isSegmented then "seg" else "drp")
        local silentLock = false

        local defVal
        if multi then
            local dict = {}
            if type(dOpts.Value) == "table" then
                for k, v in pairs(dOpts.Value) do
                    if type(k) == "number" and type(v) == "string" then dict[v] = true
                    elseif type(k) == "string" and v == true then dict[k] = true end
                end
            end
            defVal = dict
        else
            defVal = dOpts.Value or values[1]
        end

        local dd = groupbox:AddDropdown(id, {
            Values = values,
            Default = defVal,
            Multi = multi,
            AllowNull = multi or (dOpts.AllowNone == true),
            Searchable = #values > 8,
            Text = tostring(dOpts.Title or "Select"),
            Callback = function(val)
                if silentLock or not dOpts.Callback then return end
                if multi then
                    local arr = {}
                    if type(val) == "table" then
                        for k, active in pairs(val) do
                            if active == true then table.insert(arr, tostring(k)) end
                        end
                    end
                    table.sort(arr)
                    task.spawn(pcall, dOpts.Callback, arr)
                else
                    task.spawn(pcall, dOpts.Callback, val)
                end
            end,
        })

        local dApi = {}
        function dApi:Select(valOrList, silent)
            silentLock = (silent == true)
            if multi then
                local dict = {}
                if type(valOrList) == "table" then
                    for k, v in pairs(valOrList) do
                        if type(k) == "number" and type(v) == "string" then dict[v] = true
                        elseif type(k) == "string" and v == true then dict[k] = true end
                    end
                end
                pcall(dd.SetValue, dd, dict)
            else
                pcall(dd.SetValue, dd, valOrList)
            end
            silentLock = false
        end
        dApi.Set = dApi.Select
        return dApi
    end

    function apiBox:Segmented(sgOpts)
        return buildDropdown(sgOpts, true)
    end

    function apiBox:Dropdown(dOpts)
        return buildDropdown(dOpts, false)
    end

    return apiBox
end

function VxnqrUI.CreateWindow(opts)
    opts = opts or {}
    local Library = opts.ObsidianLib or (type(getgenv) == "function" and getgenv().Library) or loadObsidianLib(OBSIDIAN_REPO .. "/Library.lua", "Obsidian/Library")
    local ThemeManager = opts.ObsidianTheme or loadObsidianLib(OBSIDIAN_REPO .. "/addons/ThemeManager.lua", "Obsidian/ThemeManager")
    local SaveManager = opts.ObsidianSave or loadObsidianLib(OBSIDIAN_REPO .. "/addons/SaveManager.lua", "Obsidian/SaveManager")

    assert(Library, "[VXNQR UI] Could not initialize Obsidian Library")

    if ThemeManager and type(ThemeManager.SetLibrary) == "function" then
        pcall(ThemeManager.SetLibrary, ThemeManager, Library)
    end
    if SaveManager and type(SaveManager.SetLibrary) == "function" then
        pcall(SaveManager.SetLibrary, SaveManager, Library)
    end

    Library.ForceCheckbox = false
    Library.ShowToggleFrameInKeybinds = false

    applyVxnqrScheme(Library, ThemeManager, opts.Theme or "Obsidian")

    -- Show Roblox User Avatar inside game windows when Icons provides InstantAvatarFallback
    local winIcon = opts.Icon
    if opts.Icons and type(opts.Icons.InstantAvatarFallback) == "function" then
        local avatar = opts.Icons.InstantAvatarFallback()
        if type(avatar) == "string" and avatar ~= "" then
            winIcon = avatar
        end
    end
    winIcon = mapIcon(winIcon or "vxnqr")

    local hasActiveLoading = Library.ActiveLoading ~= nil and not Library.ActiveLoading.Destroyed
    local obsWin = Library:CreateWindow({
        Title = opts.Title or "VXNQR HUB",
        Footer = opts.TagText or opts.Author or "VXNQR",
        Icon = winIcon,
        IconSize = UDim2.fromOffset(24, 24),
        Center = true,
        AutoShow = not hasActiveLoading,
        Resizable = true,
        GlobalSearch = true,
        CornerRadius = 8,
        NotifySide = "Right",
        ShowCustomCursor = false,
        ShowMobileButtons = true,
        MobileButtonsSide = "Left",
        UnlockMouseWhileOpen = true,
        Font = MONTSERRAT_FONT,
        ToggleKeybind = opts.ToggleKey or Enum.KeyCode.RightShift,
        TabButtonsStyle = {
            Gap = 4,
            Padding = 6,
            CornerRadius = 6,
            Indicator = true,
            IndicatorWidth = 3,
            IndicatorHeight = 16,
        },
        Animations = {
            ToggleWindow = true,
            TabSwitch = true,
            Groupbox = true,
            Dropdown = true,
            KeyPicker = true,
            ColorPicker = true,
        },
    })

    local idCounter = 0
    local function nextId(prefix)
        idCounter += 1
        return string.format("vxnqr_%s_%d", tostring(prefix or "el"), idCounter)
    end

    local win = {
        ObsidianLib = Library,
        ObsidianWindow = obsWin,
        ThemeManager = ThemeManager,
        SaveManager = SaveManager,
        Title = opts.Title or "VXNQR HUB",
        ThemeName = opts.Theme or "Obsidian",
        Transparent = opts.Transparent == true,
        Opacity = math.clamp(opts.Opacity or 96, 40, 100),
        OpenDropdowns = {},
        Destroyed = false,
    }

    local function syncTransparency()
        if not Library.ScreenGui then return end
        local mf = Library.ScreenGui:FindFirstChild("Main")
        if mf and mf:IsA("GuiObject") then
            mf.BackgroundTransparency = if win.Transparent then math.clamp((100 - win.Opacity) / 140, 0, 0.35) else 0
        end
    end

    function win:Notify(nOpts)
        nOpts = nOpts or {}
        if Library.Unloaded then return end
        pcall(Library.Notify, Library, {
            Title = tostring(nOpts.Title or "Notice"),
            Description = tostring(nOpts.Content or ""),
            Time = math.clamp(nOpts.Duration or 3.5, 1.5, 10),
        })
    end

    function win:Dialog(dOpts)
        dOpts = dOpts or {}
        if Library.Unloaded or not obsWin or not obsWin.AddDialog then return end
        obsWin:AddDialog(nextId("dlg"), {
            Title = tostring(dOpts.Title or "Confirm"),
            Description = tostring(dOpts.Content or ""),
            AutoDismiss = true,
            OutsideClickDismiss = true,
            FooterButtons = {
                Cancel = {
                    Title = tostring(dOpts.CancelText or "Cancel"),
                    Variant = "Secondary",
                },
                Confirm = {
                    Title = tostring(dOpts.ConfirmText or "Confirm"),
                    Variant = if dOpts.Danger then "Destructive" else "Primary",
                    Callback = function()
                        if dOpts.OnConfirm then
                            task.spawn(pcall, dOpts.OnConfirm)
                        end
                    end,
                },
            },
        })
    end

    function win:SetTheme(themeName)
        win.ThemeName = tostring(themeName or "Obsidian")
        applyVxnqrScheme(Library, ThemeManager, win.ThemeName)
    end

    function win:ToggleTransparency(flag)
        win.Transparent = flag == true
        syncTransparency()
    end

    function win:SetOpacity(pct)
        win.Opacity = math.clamp(tonumber(pct) or 96, 40, 100)
        syncTransparency()
    end

    function win:SetToggleKey(kc)
        if typeof(kc) == "EnumItem" and Library.ToggleKeybind and type(Library.ToggleKeybind.SetValue) == "function" then
            pcall(Library.ToggleKeybind.SetValue, Library.ToggleKeybind, { kc.Name, "Press" })
        end
    end

    function win:SetToTheCenter()
    end

    function win:OnUnload(cb)
        if type(cb) == "function" and type(Library.OnUnload) == "function" then
            pcall(Library.OnUnload, Library, cb)
        end
    end

    function win:Reveal()
        if Library.ActiveLoading and not Library.ActiveLoading.Destroyed then
            pcall(Library.ActiveLoading.Continue, Library.ActiveLoading)
        elseif obsWin and type(obsWin.Toggle) == "function" and not Library.Toggled then
            pcall(obsWin.Toggle, obsWin, true)
        end
        syncTransparency()
    end

    function win:Open()
        win:Reveal()
    end

    function win:Close()
        if obsWin and type(obsWin.Toggle) == "function" and Library.Toggled then
            pcall(obsWin.Toggle, obsWin, false)
        end
    end

    function win:SelectTab(idxOrTab)
        if type(idxOrTab) == "table" and idxOrTab._obsTab and type(idxOrTab._obsTab.Show) == "function" then
            pcall(idxOrTab._obsTab.Show, idxOrTab._obsTab)
        end
    end

    function win:Destroy()
        if win.Destroyed then return end
        win.Destroyed = true
        if not Library.Unloaded then
            pcall(Library.Unload, Library)
        end
    end

    function win:Tab(tOpts)
        tOpts = tOpts or {}
        local tabTitle = tostring(tOpts.Title or "Tab")
        local tabIcon = mapIcon(tOpts.Icon)
        local obsTab = obsWin:AddTab(tabTitle, tabIcon)

        local tabObj = { _obsTab = obsTab, SoloCount = 0 }

        local function createSec(sideIdx, sOpts)
            sOpts = sOpts or {}
            local secTitle = tostring(sOpts.Title or "Section")
            local secIcon = SECTION_ICONS[secTitle] or mapIcon(sOpts.Icon)
            local gb = obsTab:AddGroupbox({
                Side = sideIdx,
                Name = secTitle,
                IconName = secIcon,
                Collapsed = sOpts.Opened == false,
                DisableCollapsing = false,
            })
            return buildGroupboxAdapter(win, gb, nextId)
        end

        function tabObj:Stats(statList)
            statList = statList or {}
            local gb = obsTab:AddGroupbox({
                Side = 1,
                Name = "Live Telemetry",
                IconName = "activity",
                Collapsed = false,
            })
            local entries = {}
            local function formatStat(st)
                local colHex = if st.Color == "Success" then "#22c55e"
                    elseif st.Color == "Warning" then "#f59e0b"
                    elseif st.Color == "Danger" then "#ef4444"
                    elseif st.Color == "Accent" then "#60a5fa"
                    else "#f4f5f8"
                local subPart = if st.Sub and st.Sub ~= "" then string.format('  <font transparency="0.45">(%s)</font>', tostring(st.Sub)) else ""
                return string.format('<font transparency="0.35">%s:</font> <font color="%s"><b>%s</b></font>%s', tostring(st.Label), colHex, tostring(st.Value), subPart)
            end
            for i, st in ipairs(statList) do
                local key = tostring(st.Key or st.Label or i)
                local state = { Label = st.Label or key, Value = st.Value or "0", Sub = st.Sub or "", Color = st.Color }
                local lbl = gb:AddLabel(nextId("kpi"), {
                    Text = formatStat(state),
                    DoesWrap = true,
                })
                entries[key] = { State = state, Lbl = lbl }
            end
            local statsApi = {}
            function statsApi:Set(key, val, sub, colorRole)
                local item = entries[tostring(key)]
                if not item then return end
                if val ~= nil then item.State.Value = tostring(val) end
                if sub ~= nil then item.State.Sub = tostring(sub) end
                if colorRole ~= nil then item.State.Color = colorRole end
                pcall(item.Lbl.SetText, item.Lbl, formatStat(item.State))
            end
            return statsApi
        end

        function tabObj:Columns()
            local colL, colR = {}, {}
            function colL:Section(sOpts) return createSec(1, sOpts) end
            function colR:Section(sOpts) return createSec(2, sOpts) end
            function colL:Paragraph(pOpts) return createSec(1, { Title = "Info" }):Paragraph(pOpts) end
            function colR:Paragraph(pOpts) return createSec(2, { Title = "Info" }):Paragraph(pOpts) end
            return colL, colR
        end

        function tabObj:Section(sOpts)
            tabObj.SoloCount += 1
            local side = if (tabObj.SoloCount % 2) == 1 then 2 else 1
            return createSec(side, sOpts)
        end

        function tabObj:Paragraph(pOpts)
            return createSec(2, { Title = "Overview" }):Paragraph(pOpts)
        end

        return tabObj
    end

    return win
end

return VxnqrUI
