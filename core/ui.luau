--[[
    VXNQR UI - Minimalist Developer-Grade Obsidian Interface
    Features:
      - Unified Montserrat typography (Regular / Medium / Bold, locally bundled)
      - Clean grouped sections with borderless hover rows (zero nested card soup)
      - Slim unified horizontal telemetry bar replacing bulky multi-card grids
      - Atomic Window:Reveal(), global search, smooth accordions, frosted visibility
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")

local VxnqrUI = {}
VxnqrUI.__index = VxnqrUI

local FONT_MAIN = "rbxasset://fonts/families/Montserrat.json"

local function applyFont(lbl, weight, fallbackEnum)
    local ok = pcall(function()
        lbl.FontFace = Font.new(FONT_MAIN, weight)
    end)
    if not ok and fallbackEnum then
        lbl.Font = fallbackEnum
    end
end

VxnqrUI.Themes = {
    Obsidian = {
        Name = "Obsidian",
        Bg = Color3.fromRGB(12, 13, 17),
        Sidebar = Color3.fromRGB(9, 10, 14),
        HeaderTint = Color3.fromRGB(15, 17, 23),
        Card = Color3.fromRGB(19, 21, 27),
        Row = Color3.fromRGB(26, 29, 38),
        RowHover = Color3.fromRGB(34, 38, 50),
        Border = Color3.fromRGB(43, 47, 60),
        Accent = Color3.fromRGB(59, 130, 246),
        AccentLight = Color3.fromRGB(96, 165, 250),
        AccentSoft = Color3.fromRGB(30, 58, 138),
        Text = Color3.fromRGB(244, 245, 248),
        Muted = Color3.fromRGB(148, 163, 184),
        Success = Color3.fromRGB(34, 197, 94),
        Warning = Color3.fromRGB(245, 158, 11),
        Danger = Color3.fromRGB(239, 68, 68),
    },
    Crimson = {
        Name = "Crimson",
        Bg = Color3.fromRGB(14, 14, 17),
        Sidebar = Color3.fromRGB(11, 11, 14),
        HeaderTint = Color3.fromRGB(20, 17, 20),
        Card = Color3.fromRGB(22, 22, 27),
        Row = Color3.fromRGB(29, 29, 36),
        RowHover = Color3.fromRGB(39, 39, 48),
        Border = Color3.fromRGB(52, 49, 58),
        Accent = Color3.fromRGB(225, 29, 72),
        AccentLight = Color3.fromRGB(251, 113, 133),
        AccentSoft = Color3.fromRGB(136, 19, 55),
        Text = Color3.fromRGB(245, 245, 247),
        Muted = Color3.fromRGB(161, 161, 170),
        Success = Color3.fromRGB(34, 197, 94),
        Warning = Color3.fromRGB(245, 158, 11),
        Danger = Color3.fromRGB(239, 68, 68),
    },
    Gold = {
        Name = "Gold",
        Bg = Color3.fromRGB(15, 15, 17),
        Sidebar = Color3.fromRGB(12, 12, 14),
        HeaderTint = Color3.fromRGB(21, 20, 19),
        Card = Color3.fromRGB(23, 23, 27),
        Row = Color3.fromRGB(31, 31, 36),
        RowHover = Color3.fromRGB(41, 41, 48),
        Border = Color3.fromRGB(54, 52, 50),
        Accent = Color3.fromRGB(217, 119, 6),
        AccentLight = Color3.fromRGB(251, 191, 36),
        AccentSoft = Color3.fromRGB(120, 53, 15),
        Text = Color3.fromRGB(246, 245, 242),
        Muted = Color3.fromRGB(168, 162, 158),
        Success = Color3.fromRGB(34, 197, 94),
        Warning = Color3.fromRGB(245, 158, 11),
        Danger = Color3.fromRGB(239, 68, 68),
    },
    Emerald = {
        Name = "Emerald",
        Bg = Color3.fromRGB(12, 16, 15),
        Sidebar = Color3.fromRGB(9, 13, 12),
        HeaderTint = Color3.fromRGB(16, 22, 20),
        Card = Color3.fromRGB(20, 26, 24),
        Row = Color3.fromRGB(27, 35, 32),
        RowHover = Color3.fromRGB(35, 45, 41),
        Border = Color3.fromRGB(44, 58, 53),
        Accent = Color3.fromRGB(16, 185, 129),
        AccentLight = Color3.fromRGB(52, 211, 153),
        AccentSoft = Color3.fromRGB(6, 95, 70),
        Text = Color3.fromRGB(241, 247, 244),
        Muted = Color3.fromRGB(154, 174, 166),
        Success = Color3.fromRGB(34, 197, 94),
        Warning = Color3.fromRGB(245, 158, 11),
        Danger = Color3.fromRGB(239, 68, 68),
    },
    Violet = {
        Name = "Violet",
        Bg = Color3.fromRGB(14, 14, 18),
        Sidebar = Color3.fromRGB(11, 11, 15),
        HeaderTint = Color3.fromRGB(19, 18, 26),
        Card = Color3.fromRGB(22, 21, 29),
        Row = Color3.fromRGB(29, 28, 39),
        RowHover = Color3.fromRGB(38, 36, 50),
        Border = Color3.fromRGB(50, 48, 66),
        Accent = Color3.fromRGB(139, 92, 246),
        AccentLight = Color3.fromRGB(167, 139, 250),
        AccentSoft = Color3.fromRGB(76, 29, 149),
        Text = Color3.fromRGB(245, 244, 248),
        Muted = Color3.fromRGB(164, 162, 178),
        Success = Color3.fromRGB(34, 197, 94),
        Warning = Color3.fromRGB(245, 158, 11),
        Danger = Color3.fromRGB(239, 68, 68),
    },
}
-- Legacy aliases for saved user configs
VxnqrUI.Themes.Aurora = VxnqrUI.Themes.Obsidian
VxnqrUI.Themes.GlassCyan = VxnqrUI.Themes.Obsidian
VxnqrUI.Themes.Sky = VxnqrUI.Themes.Obsidian
VxnqrUI.Themes.CyberCobalt = VxnqrUI.Themes.Obsidian
VxnqrUI.Themes.Midnight = VxnqrUI.Themes.Obsidian
VxnqrUI.Themes.Dark = VxnqrUI.Themes.Obsidian
VxnqrUI.Themes.CrimsonNoir = VxnqrUI.Themes.Crimson
VxnqrUI.Themes.Carbon = VxnqrUI.Themes.Crimson
VxnqrUI.Themes.Rose = VxnqrUI.Themes.Crimson
VxnqrUI.Themes.SakuraPlum = VxnqrUI.Themes.Violet
VxnqrUI.Themes.AmethystDusk = VxnqrUI.Themes.Violet
VxnqrUI.Themes.JadeForest = VxnqrUI.Themes.Emerald

local MICRO_TWEEN = TweenInfo.new(0.10, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local FAST_TWEEN = TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local MED_TWEEN = TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local POP_TWEEN = TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

local function tween(obj, info, props)
    if not obj or not obj.Parent then return nil end
    local ok, tw = pcall(TweenService.Create, TweenService, obj, info, props)
    if ok and tw then
        tw:Play()
        return tw
    end
    return nil
end

local function make(className, props, children)
    local inst = Instance.new(className)
    if props then
        for k, v in pairs(props) do
            if k ~= "Parent" then inst[k] = v end
        end
    end
    if children then
        for _, c in ipairs(children) do
            if c then c.Parent = inst end
        end
    end
    if props and props.Parent then inst.Parent = props.Parent end
    return inst
end

local function round(parent, px)
    return make("UICorner", { CornerRadius = UDim.new(0, px or 8), Parent = parent })
end

local function pad(parent, l, r, t, b)
    return make("UIPadding", {
        PaddingLeft = UDim.new(0, l or 0),
        PaddingRight = UDim.new(0, r or l or 0),
        PaddingTop = UDim.new(0, t or 0),
        PaddingBottom = UDim.new(0, b or t or 0),
        Parent = parent,
    })
end

local function getGuiParent()
    if type(gethui) == "function" then
        local ok, root = pcall(gethui)
        if ok and typeof(root) == "Instance" then return root end
    end
    local okCg, cg = pcall(game.GetService, game, "CoreGui")
    if okCg and typeof(cg) == "Instance" then return cg end
    local lp = Players.LocalPlayer
    return lp and lp:FindFirstChildOfClass("PlayerGui")
end

local function applyIcon(iconsMod, imgLabel, iconName, repoBase, tintColor)
    if iconsMod and type(iconsMod.Apply) == "function" then
        iconsMod.Apply(imgLabel, iconName, repoBase, tintColor)
    else
        imgLabel.Visible = false
    end
end

local function createContainerBuilder(ctx, parentList, nextOrderFn, ownerMeta)
    local win = ctx.Win
    local Icons = ctx.Icons
    local repoBase = ctx.RepoBase
    local surfaceAlpha = ctx.SurfaceAlpha
    local bindTheme = ctx.BindTheme

    local function registerSearch(titleText, rowFrame)
        if type(titleText) ~= "string" or titleText == "" or not rowFrame then return end
        table.insert(win.SearchIndex, {
            Title = titleText,
            Lower = string.lower(titleText),
            TabTitle = (ownerMeta and ownerMeta.TabTitle) or "",
            SecTitle = (ownerMeta and ownerMeta.SecTitle) or "",
            TabObj = ownerMeta and ownerMeta.TabObj,
            OpenSection = ownerMeta and ownerMeta.OpenSection,
            RowFrame = rowFrame,
        })
    end

    local container = {}

    function container:Paragraph(pOpts)
        pOpts = pOpts or {}
        local card = make("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BorderSizePixel = 0,
            LayoutOrder = nextOrderFn(),
            Parent = parentList,
        })
        round(card, 6)
        pad(card, 8, 8, 7, 8)
        make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2), Parent = card })
        local pTitle = make("TextLabel", {
            Text = tostring(pOpts.Title or ""),
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            LayoutOrder = 1,
            Parent = card,
        })
        applyFont(pTitle, Enum.FontWeight.Bold, Enum.Font.BuilderSansBold)
        local pDesc = make("TextLabel", {
            Text = tostring(pOpts.Desc or ""),
            TextSize = 11,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            LayoutOrder = 2,
            Parent = card,
        })
        applyFont(pDesc, Enum.FontWeight.Regular, Enum.Font.BuilderSans)
        bindTheme(function(t)
            card.BackgroundColor3 = t.Bg
            card.BackgroundTransparency = surfaceAlpha(0.28)
            pTitle.TextColor3 = t.Text
            pDesc.TextColor3 = t.Muted
        end)
        registerSearch(pOpts.Title, card)
        local api = {}
        function api:SetTitle(v) pTitle.Text = tostring(v or "") end
        function api:SetDesc(v) pDesc.Text = tostring(v or "") end
        return api
    end

    function container:Toggle(gOpts)
        gOpts = gOpts or {}
        local val = gOpts.Value == true
        local hasDesc = type(gOpts.Desc) == "string" and gOpts.Desc ~= ""
        local row = make("TextButton", {
            Size = UDim2.new(1, 0, 0, if hasDesc then 0 else 32),
            AutomaticSize = if hasDesc then Enum.AutomaticSize.Y else Enum.AutomaticSize.None,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            LayoutOrder = nextOrderFn(),
            Parent = parentList,
        })
        round(row, 6)
        local rScale = make("UIScale", { Scale = 1, Parent = row })

        local textCol = make("Frame", {
            Size = if hasDesc then UDim2.new(1, -50, 0, 0) else UDim2.new(1, -50, 1, 0),
            AutomaticSize = if hasDesc then Enum.AutomaticSize.Y else Enum.AutomaticSize.None,
            Position = UDim2.fromOffset(0, 0),
            BackgroundTransparency = 1,
            Parent = row,
        })
        pad(textCol, 8, 4, if hasDesc then 6 else 0, if hasDesc then 6 else 0)
        make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 1), Parent = textCol })

        local lbl = make("TextLabel", {
            Text = tostring(gOpts.Title or "Toggle"),
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = hasDesc,
            TextTruncate = if hasDesc then Enum.TextTruncate.None else Enum.TextTruncate.AtEnd,
            Size = if hasDesc then UDim2.new(1, 0, 0, 0) else UDim2.fromScale(1, 1),
            AutomaticSize = if hasDesc then Enum.AutomaticSize.Y else Enum.AutomaticSize.None,
            BackgroundTransparency = 1,
            LayoutOrder = 1,
            Parent = textCol,
        })
        applyFont(lbl, Enum.FontWeight.Medium, Enum.Font.BuilderSansMedium)

        local descLbl
        if hasDesc then
            descLbl = make("TextLabel", {
                Text = gOpts.Desc,
                TextSize = 10,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextWrapped = true,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                LayoutOrder = 2,
                Parent = textCol,
            })
            applyFont(descLbl, Enum.FontWeight.Regular, Enum.Font.BuilderSans)
        end

        local trackFrame = make("Frame", {
            Size = UDim2.fromOffset(34, 18),
            Position = UDim2.new(1, -8, 0.5, 0),
            AnchorPoint = Vector2.new(1, 0.5),
            BorderSizePixel = 0,
            Parent = row,
        })
        round(trackFrame, 9)
        local thumb = make("Frame", {
            Size = UDim2.fromOffset(12, 12),
            Position = UDim2.new(0, if val then 19 else 3, 0.5, 0),
            AnchorPoint = Vector2.new(0, 0.5),
            BorderSizePixel = 0,
            Parent = trackFrame,
        })
        round(thumb, 6)

        local function paint(animated)
            local t = win.Theme
            row.BackgroundColor3 = t.RowHover
            lbl.TextColor3 = t.Text
            if descLbl then descLbl.TextColor3 = t.Muted end
            local trackCol = if val then t.Accent else t.Border
            local thumbPos = UDim2.new(0, if val then 19 else 3, 0.5, 0)
            thumb.BackgroundColor3 = t.Text
            if animated then
                tween(trackFrame, FAST_TWEEN, { BackgroundColor3 = trackCol })
                tween(thumb, MICRO_TWEEN, { Size = UDim2.fromOffset(15, 12) })
                tween(thumb, FAST_TWEEN, { Position = thumbPos })
                task.delay(0.10, function() tween(thumb, POP_TWEEN, { Size = UDim2.fromOffset(12, 12) }) end)
            else
                trackFrame.BackgroundColor3 = trackCol
                thumb.Position = thumbPos
                thumb.Size = UDim2.fromOffset(12, 12)
            end
        end
        bindTheme(function() paint(false) end)

        local api = {}
        function api:Set(nextVal, silent)
            local b = nextVal == true
            if b == val and silent ~= false then paint(false) return end
            val = b
            paint(true)
            if not silent and gOpts.Callback then task.spawn(pcall, gOpts.Callback, val) end
        end
        function api:Get() return val end

        row.MouseEnter:Connect(function()
            tween(row, FAST_TWEEN, { BackgroundColor3 = win.Theme.RowHover, BackgroundTransparency = surfaceAlpha(0.18) })
        end)
        row.MouseLeave:Connect(function()
            tween(row, FAST_TWEEN, { BackgroundTransparency = 1 })
        end)
        row.Activated:Connect(function()
            tween(rScale, MICRO_TWEEN, { Scale = 0.99 })
            task.delay(0.08, function() tween(rScale, POP_TWEEN, { Scale = 1 }) end)
            api:Set(not val, false)
        end)
        registerSearch(gOpts.Title, row)
        return api
    end

    function container:Button(bOpts)
        bOpts = bOpts or {}
        local isPrimary = bOpts.Primary == true
        local btn = make("TextButton", {
            Size = UDim2.new(1, 0, 0, 32),
            Text = "",
            AutoButtonColor = false,
            BorderSizePixel = 0,
            LayoutOrder = nextOrderFn(),
            Parent = parentList,
        })
        round(btn, 6)
        local bScale = make("UIScale", { Scale = 1, Parent = btn })
        local bLbl = make("TextLabel", {
            Text = tostring(bOpts.Title or "Action"),
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Position = UDim2.new(0, 8, 0, 0),
            Size = UDim2.new(1, -30, 1, 0),
            BackgroundTransparency = 1,
            Parent = btn,
        })
        applyFont(bLbl, if isPrimary then Enum.FontWeight.Bold else Enum.FontWeight.Medium, Enum.Font.BuilderSansMedium)
        local bIcon = make("ImageLabel", {
            Size = UDim2.fromOffset(13, 13),
            Position = UDim2.new(1, -8, 0.5, 0),
            AnchorPoint = Vector2.new(1, 0.5),
            BackgroundTransparency = 1,
            ScaleType = Enum.ScaleType.Fit,
            Parent = btn,
        })
        bindTheme(function(t)
            btn.BackgroundColor3 = if isPrimary then t.Accent else t.Row
            btn.BackgroundTransparency = if isPrimary then 0.04 else surfaceAlpha(0.24)
            bLbl.TextColor3 = t.Text
            bIcon.ImageColor3 = if isPrimary then t.Text else t.Muted
        end)
        applyIcon(Icons, bIcon, bOpts.Icon or "chevron-right", repoBase, win.Theme.Muted)
        btn.MouseEnter:Connect(function()
            tween(btn, FAST_TWEEN, {
                BackgroundColor3 = if isPrimary then win.Theme.AccentLight else win.Theme.RowHover,
                BackgroundTransparency = if isPrimary then 0.02 else surfaceAlpha(0.10),
            })
            tween(bIcon, FAST_TWEEN, { Position = UDim2.new(1, -6, 0.5, 0) })
        end)
        btn.MouseLeave:Connect(function()
            tween(btn, FAST_TWEEN, {
                BackgroundColor3 = if isPrimary then win.Theme.Accent else win.Theme.Row,
                BackgroundTransparency = if isPrimary then 0.04 else surfaceAlpha(0.24),
            })
            tween(bIcon, FAST_TWEEN, { Position = UDim2.new(1, -8, 0.5, 0) })
        end)
        btn.Activated:Connect(function()
            tween(bScale, MICRO_TWEEN, { Scale = 0.98 })
            task.delay(0.08, function() tween(bScale, POP_TWEEN, { Scale = 1 }) end)
            if bOpts.Callback then task.spawn(pcall, bOpts.Callback) end
        end)
        registerSearch(bOpts.Title, btn)
        return btn
    end

    function container:Slider(sOpts)
        sOpts = sOpts or {}
        local vCfg = sOpts.Value or {}
        local minV = vCfg.Min or 0
        local maxV = vCfg.Max or 100
        local step = sOpts.Step or 1
        local cur = math.clamp(vCfg.Default or minV, minV, maxV)

        local row = make("Frame", {
            Size = UDim2.new(1, 0, 0, 44),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            LayoutOrder = nextOrderFn(),
            Parent = parentList,
        })
        round(row, 6)
        local lbl = make("TextLabel", {
            Text = tostring(sOpts.Title or "Value"),
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Position = UDim2.new(0, 8, 0, 4),
            Size = UDim2.new(1, -68, 0, 18),
            BackgroundTransparency = 1,
            Parent = row,
        })
        applyFont(lbl, Enum.FontWeight.Medium, Enum.Font.BuilderSansMedium)

        local valBox = make("TextBox", {
            Text = tostring(cur),
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Center,
            Position = UDim2.new(1, -8, 0, 4),
            AnchorPoint = Vector2.new(1, 0),
            Size = UDim2.fromOffset(48, 18),
            ClearTextOnFocus = false,
            Parent = row,
        })
        applyFont(valBox, Enum.FontWeight.Bold, Enum.Font.BuilderSansBold)
        round(valBox, 5)
        local valStroke = make("UIStroke", { Thickness = 1, Transparency = 0.58, Parent = valBox })

        local hitArea = make("TextButton", {
            Size = UDim2.new(1, -16, 0, 16),
            Position = UDim2.new(0, 8, 0, 24),
            Text = "",
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            Parent = row,
        })
        local rail = make("Frame", {
            Size = UDim2.new(1, 0, 0, 4),
            Position = UDim2.fromScale(0, 0.5),
            AnchorPoint = Vector2.new(0, 0.5),
            BorderSizePixel = 0,
            Parent = hitArea,
        })
        round(rail, 2)
        local fill = make("Frame", { Size = UDim2.fromScale(0, 1), BorderSizePixel = 0, Parent = rail })
        round(fill, 2)
        local knob = make("Frame", {
            Size = UDim2.fromOffset(10, 10),
            Position = UDim2.fromScale(0, 0.5),
            AnchorPoint = Vector2.new(0.5, 0.5),
            BorderSizePixel = 0,
            Parent = rail,
        })
        round(knob, 6)
        local knobHalo = make("UIStroke", { Thickness = 2, Transparency = 1, Parent = knob })

        local function formatStep(v)
            if step >= 1 then return tostring(math.round(v)) end
            local decimals = math.max(1, math.ceil(-math.log10(step)))
            return string.format("%." .. decimals .. "f", v)
        end

        local api = { Value = cur, OnComplete = sOpts.OnComplete }
        local function applyVisual(v, animated)
            local frac = if maxV > minV then math.clamp((v - minV) / (maxV - minV), 0, 1) else 0
            valBox.Text = formatStep(v)
            if animated then
                tween(fill, FAST_TWEEN, { Size = UDim2.fromScale(frac, 1) })
                tween(knob, FAST_TWEEN, { Position = UDim2.fromScale(frac, 0.5) })
            else
                fill.Size = UDim2.fromScale(frac, 1)
                knob.Position = UDim2.fromScale(frac, 0.5)
            end
        end
        applyVisual(cur, false)

        function api._setKnobActive(on)
            tween(knob, FAST_TWEEN, { Size = UDim2.fromOffset(if on then 13 else 10, if on then 13 else 10) })
            tween(knobHalo, FAST_TWEEN, { Transparency = if on then 0.35 else 1 })
        end

        bindTheme(function(t)
            row.BackgroundColor3 = t.RowHover
            lbl.TextColor3 = t.Text
            valBox.BackgroundColor3 = t.Bg
            valBox.TextColor3 = t.AccentLight or t.Accent
            valStroke.Color = t.Border
            rail.BackgroundColor3 = t.Border
            fill.BackgroundColor3 = t.Accent
            knob.BackgroundColor3 = t.Text
            knobHalo.Color = t.Accent
        end)

        row.MouseEnter:Connect(function() tween(row, FAST_TWEEN, { BackgroundTransparency = surfaceAlpha(0.24) }) end)
        row.MouseLeave:Connect(function() tween(row, FAST_TWEEN, { BackgroundTransparency = 1 }) end)

        function api:Set(v, silent, instantDrag)
            local n = tonumber(v) or minV
            local stepped = minV + math.round((math.clamp(n, minV, maxV) - minV) / step) * step
            stepped = math.clamp(tonumber(string.format("%.4f", stepped)) or stepped, minV, maxV)
            if stepped == cur then applyVisual(cur, false) return end
            cur = stepped
            self.Value = cur
            applyVisual(cur, not instantDrag)
            if not silent and sOpts.Callback then task.spawn(pcall, sOpts.Callback, cur) end
        end
        function api:_updateFromInput(absX)
            local w = math.max(rail.AbsoluteSize.X, 1)
            local rel = math.clamp((absX - rail.AbsolutePosition.X) / w, 0, 1)
            api:Set(minV + rel * (maxV - minV), false, true)
        end
        function api:Get() return cur end

        valBox.Focused:Connect(function() tween(valStroke, FAST_TWEEN, { Color = win.Theme.Accent, Transparency = 0.05 }) end)
        valBox.FocusLost:Connect(function()
            tween(valStroke, FAST_TWEEN, { Color = win.Theme.Border, Transparency = 0.58 })
            local typed = tonumber(valBox.Text)
            if typed then api:Set(typed, false, false) else valBox.Text = formatStep(cur) end
        end)

        hitArea.MouseEnter:Connect(function() api._setKnobActive(true) end)
        hitArea.MouseLeave:Connect(function() if win.ActiveSlider ~= api then api._setKnobActive(false) end end)
        hitArea.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                win.ActiveSlider = api
                api._setKnobActive(true)
                api:_updateFromInput(input.Position.X)
            end
        end)
        registerSearch(sOpts.Title, row)
        return api
    end

    function container:Input(iOpts)
        iOpts = iOpts or {}
        local cur = tostring(iOpts.Value or "")
        local row = make("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = nextOrderFn(), Parent = parentList })
        round(row, 6)
        local lbl = make("TextLabel", {
            Text = tostring(iOpts.Title or "Input"),
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Position = UDim2.new(0, 8, 0, 0),
            Size = UDim2.new(0.46, -8, 1, 0),
            BackgroundTransparency = 1,
            Parent = row,
        })
        applyFont(lbl, Enum.FontWeight.Medium, Enum.Font.BuilderSansMedium)
        local boxWrap = make("Frame", {
            Size = UDim2.new(0.52, -10, 0, 24),
            Position = UDim2.new(1, -8, 0.5, 0),
            AnchorPoint = Vector2.new(1, 0.5),
            Parent = row,
        })
        round(boxWrap, 5)
        local boxStroke = make("UIStroke", { Thickness = 1, Transparency = 0.55, Parent = boxWrap })
        local box = make("TextBox", {
            Size = UDim2.new(1, -10, 1, 0),
            Position = UDim2.fromOffset(5, 0),
            BackgroundTransparency = 1,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ClearTextOnFocus = false,
            Text = cur,
            PlaceholderText = tostring(iOpts.Placeholder or ""),
            Parent = boxWrap,
        })
        applyFont(box, Enum.FontWeight.Regular, Enum.Font.BuilderSans)
        bindTheme(function(t)
            row.BackgroundColor3 = t.RowHover
            lbl.TextColor3 = t.Text
            boxWrap.BackgroundColor3 = t.Bg
            boxStroke.Color = t.Border
            box.TextColor3 = t.Text
            box.PlaceholderColor3 = t.Muted
        end)
        row.MouseEnter:Connect(function() tween(row, FAST_TWEEN, { BackgroundTransparency = surfaceAlpha(0.24) }) end)
        row.MouseLeave:Connect(function() tween(row, FAST_TWEEN, { BackgroundTransparency = 1 }) end)
        box.Focused:Connect(function() tween(boxStroke, FAST_TWEEN, { Color = win.Theme.Accent, Transparency = 0.05 }) end)
        box.FocusLost:Connect(function()
            tween(boxStroke, FAST_TWEEN, { Color = win.Theme.Border, Transparency = 0.55 })
            cur = box.Text
            if iOpts.Callback then task.spawn(pcall, iOpts.Callback, cur) end
        end)
        local api = {}
        function api:Set(txt, silent)
            cur = tostring(txt or "")
            box.Text = cur
            if not silent and iOpts.Callback then task.spawn(pcall, iOpts.Callback, cur) end
        end
        function api:Get() return cur end
        registerSearch(iOpts.Title, row)
        return api
    end

    function container:Keybind(kOpts)
        kOpts = kOpts or {}
        local curName = tostring(kOpts.Value or "RightShift")
        local row = make("Frame", { Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = nextOrderFn(), Parent = parentList })
        round(row, 6)
        local lbl = make("TextLabel", {
            Text = tostring(kOpts.Title or "Keybind"),
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Position = UDim2.new(0, 8, 0, 0),
            Size = UDim2.new(1, -96, 1, 0),
            BackgroundTransparency = 1,
            Parent = row,
        })
        applyFont(lbl, Enum.FontWeight.Medium, Enum.Font.BuilderSansMedium)
        local pill = make("TextButton", {
            Size = UDim2.fromOffset(78, 22),
            Position = UDim2.new(1, -8, 0.5, 0),
            AnchorPoint = Vector2.new(1, 0.5),
            Text = curName,
            TextSize = 10,
            AutoButtonColor = false,
            Parent = row,
        })
        applyFont(pill, Enum.FontWeight.Bold, Enum.Font.BuilderSansMedium)
        round(pill, 5)
        local pillStroke = make("UIStroke", { Thickness = 1, Transparency = 0.55, Parent = pill })
        bindTheme(function(t)
            row.BackgroundColor3 = t.RowHover
            lbl.TextColor3 = t.Text
            pill.BackgroundColor3 = t.Bg
            pill.TextColor3 = t.AccentLight or t.Accent
            pillStroke.Color = t.Border
        end)
        row.MouseEnter:Connect(function() tween(row, FAST_TWEEN, { BackgroundTransparency = surfaceAlpha(0.24) }) end)
        row.MouseLeave:Connect(function() tween(row, FAST_TWEEN, { BackgroundTransparency = 1 }) end)
        local api = { Value = curName, KeyCode = Enum.KeyCode[curName], OnPress = kOpts.OnPress }
        table.insert(win.Keybinds, api)
        function api:Set(keyName, silent)
            curName = tostring(keyName or "None")
            self.Value = curName
            self.KeyCode = Enum.KeyCode[curName]
            pill.Text = curName
            tween(pillStroke, FAST_TWEEN, { Color = win.Theme.Border, Transparency = 0.55 })
            if not silent and kOpts.Callback then task.spawn(pcall, kOpts.Callback, curName) end
        end
        pill.Activated:Connect(function()
            pill.Text = "Press key"
            tween(pillStroke, FAST_TWEEN, { Color = win.Theme.Accent, Transparency = 0.05 })
            win.BindingTarget = api
        end)
        registerSearch(kOpts.Title, row)
        return api
    end

    function container:Segmented(sgOpts)
        sgOpts = sgOpts or {}
        local values = sgOpts.Values or { "A", "B" }
        local nOpts = math.max(#values, 1)
        local selected = sgOpts.Value or values[1]
        local selectedIdx = 1
        for i, v in ipairs(values) do
            if tostring(v) == tostring(selected) then selectedIdx = i break end
        end

        local row = make("Frame", { Size = UDim2.new(1, 0, 0, 54), BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = nextOrderFn(), Parent = parentList })
        round(row, 6)
        local lbl = make("TextLabel", {
            Text = tostring(sgOpts.Title or "Mode"),
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            Position = UDim2.new(0, 8, 0, 4),
            Size = UDim2.new(1, -16, 0, 16),
            BackgroundTransparency = 1,
            Parent = row,
        })
        applyFont(lbl, Enum.FontWeight.Medium, Enum.Font.BuilderSansMedium)
        local track = make("Frame", { Size = UDim2.new(1, -16, 0, 26), Position = UDim2.new(0, 8, 0, 23), Parent = row })
        round(track, 6)
        local trackStroke = make("UIStroke", { Thickness = 1, Transparency = 0.58, Parent = track })

        local activePill = make("Frame", {
            Size = UDim2.new(1 / nOpts, -4, 1, -4),
            Position = UDim2.new((selectedIdx - 1) / nOpts, 2, 0, 2),
            ZIndex = 1,
            Parent = track,
        })
        round(activePill, 4)

        local segBtns = {}
        local function paintSeg(animated)
            local t = win.Theme
            row.BackgroundColor3 = t.RowHover
            lbl.TextColor3 = t.Text
            track.BackgroundColor3 = t.Bg
            trackStroke.Color = t.Border
            activePill.BackgroundColor3 = t.Accent
            local targetPos = UDim2.new((selectedIdx - 1) / nOpts, 2, 0, 2)
            if animated then tween(activePill, FAST_TWEEN, { Position = targetPos }) else activePill.Position = targetPos end
            for i, btn in ipairs(segBtns) do
                btn.TextColor3 = if i == selectedIdx then t.Text else t.Muted
            end
        end

        local api = {}
        for i, val in ipairs(values) do
            local sVal = tostring(val)
            local b = make("TextButton", {
                Size = UDim2.new(1 / nOpts, 0, 1, 0),
                Position = UDim2.new((i - 1) / nOpts, 0, 0, 0),
                BackgroundTransparency = 1,
                TextSize = 11,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Text = sVal,
                AutoButtonColor = false,
                ZIndex = 2,
                Parent = track,
            })
            applyFont(b, Enum.FontWeight.Medium, Enum.Font.BuilderSansMedium)
            segBtns[i] = b
            b.Activated:Connect(function() api:Select(sVal, false) end)
        end

        function api:Select(nextVal, silent)
            local nextStr = tostring(nextVal or values[1])
            for i, v in ipairs(values) do
                if tostring(v) == nextStr then selectedIdx = i selected = v break end
            end
            paintSeg(true)
            if not silent and sgOpts.Callback then task.spawn(pcall, sgOpts.Callback, selected) end
        end
        api.Set = api.Select
        function api:Get() return selected end

        bindTheme(function() paintSeg(false) end)
        registerSearch(sgOpts.Title, row)
        return api
    end

    function container:Dropdown(dOpts)
        dOpts = dOpts or {}
        local multi = dOpts.Multi == true
        local values = dOpts.Values or {}
        local selectedSet = {}
        local selectedSingle = nil
        if multi then
            if type(dOpts.Value) == "table" then
                for _, v in ipairs(dOpts.Value) do selectedSet[tostring(v)] = true end
            end
        else
            selectedSingle = dOpts.Value or values[1]
        end

        local wrap = make("Frame", { Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, ClipsDescendants = true, LayoutOrder = nextOrderFn(), Parent = parentList })
        round(wrap, 6)
        local wrapStroke = make("UIStroke", { Thickness = 1, Transparency = 1, Parent = wrap })
        local header = make("TextButton", { Size = UDim2.new(1, 0, 0, 32), Text = "", BackgroundTransparency = 1, AutoButtonColor = false, Parent = wrap })
        local lbl = make("TextLabel", {
            Text = tostring(dOpts.Title or "Select"),
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Position = UDim2.new(0, 8, 0, 0),
            Size = UDim2.new(0.48, -8, 1, 0),
            BackgroundTransparency = 1,
            Parent = header,
        })
        applyFont(lbl, Enum.FontWeight.Medium, Enum.Font.BuilderSansMedium)
        local curLbl = make("TextLabel", {
            Text = "",
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Right,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Position = UDim2.new(1, -24, 0, 0),
            AnchorPoint = Vector2.new(1, 0),
            Size = UDim2.new(0.5, -20, 1, 0),
            BackgroundTransparency = 1,
            Parent = header,
        })
        applyFont(curLbl, Enum.FontWeight.Medium, Enum.Font.BuilderSans)
        local chev = make("ImageLabel", {
            Size = UDim2.fromOffset(12, 12),
            Position = UDim2.new(1, -8, 0.5, 0),
            AnchorPoint = Vector2.new(1, 0.5),
            BackgroundTransparency = 1,
            ScaleType = Enum.ScaleType.Fit,
            Parent = header,
        })
        local bodySep = make("Frame", {
            Size = UDim2.new(1, -12, 0, 1),
            Position = UDim2.fromOffset(6, 32),
            BorderSizePixel = 0,
            BackgroundTransparency = 0.65,
            Visible = false,
            Parent = wrap,
        })
        local bodyList = make("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Position = UDim2.fromOffset(0, 34),
            BackgroundTransparency = 1,
            Parent = wrap,
        })
        pad(bodyList, 6, 6, 2, 6)
        make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3), Parent = bodyList })

        local optListH = math.max(28, math.min(#values * 26, 124))
        local optScroll = make("ScrollingFrame", {
            Size = UDim2.new(1, 0, 0, optListH),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 2,
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            LayoutOrder = 2,
            Parent = bodyList,
        })
        make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2), Parent = optScroll })

        local isOpen, builtRows = false, false
        local rowButtons = {}
        local searchBox = nil

        local function summaryText()
            if not multi then return tostring(selectedSingle or "None") end
            local list = {}
            for _, v in ipairs(values) do
                if selectedSet[tostring(v)] then table.insert(list, tostring(v)) end
            end
            if #list == 0 then return "None" end
            if #list <= 2 then return table.concat(list, ", ") end
            return #list .. " selected"
        end

        local function paintRows(animated)
            curLbl.Text = summaryText()
            local t = win.Theme
            local idleText = t.Text:Lerp(t.Muted, 0.42)
            for vKey, info in pairs(rowButtons) do
                local on = if multi then selectedSet[vKey] == true else (selectedSingle == vKey)
                local targetBg = if on then t.AccentSoft else t.Bg
                local targetAlpha = if on then 0.25 else 0.15
                info.Bar.BackgroundColor3 = t.Accent
                if animated then
                    tween(info.Btn, FAST_TWEEN, { BackgroundColor3 = targetBg, BackgroundTransparency = targetAlpha })
                    tween(info.Bar, FAST_TWEEN, { BackgroundTransparency = if on then 0 else 1 })
                else
                    info.Btn.BackgroundColor3 = targetBg
                    info.Btn.BackgroundTransparency = targetAlpha
                    info.Bar.BackgroundTransparency = if on then 0 else 1
                end
                info.Lbl.TextColor3 = if on then t.Text else idleText
            end
        end

        bindTheme(function(t)
            wrap.BackgroundColor3 = if isOpen then t.Bg else t.RowHover
            wrap.BackgroundTransparency = if isOpen then surfaceAlpha(0.04) else 1
            wrapStroke.Color = if isOpen then t.Accent else t.Border
            bodySep.BackgroundColor3 = t.Border
            lbl.TextColor3 = t.Text
            curLbl.TextColor3 = t.AccentLight or t.Accent
            chev.ImageColor3 = t.Muted
            optScroll.ScrollBarImageColor3 = t.Border
            if searchBox and searchBox.Parent then
                searchBox.BackgroundColor3 = t.Row
                searchBox.TextColor3 = t.Text
                searchBox.PlaceholderColor3 = t.Muted
            end
            paintRows(false)
        end)
        applyIcon(Icons, chev, "chevron-down", repoBase, win.Theme.Muted)
        curLbl.Text = summaryText()

        local api = {}
        table.insert(win.OpenDropdowns, api)

        local function buildRowsLazy()
            if builtRows then return end
            builtRows = true
            if #values > 8 then
                searchBox = make("TextBox", {
                    Size = UDim2.new(1, 0, 0, 24),
                    BackgroundColor3 = win.Theme.Row,
                    TextColor3 = win.Theme.Text,
                    PlaceholderColor3 = win.Theme.Muted,
                    PlaceholderText = "Filter",
                    TextSize = 11,
                    ClearTextOnFocus = false,
                    Text = "",
                    LayoutOrder = 1,
                    Parent = bodyList,
                })
                applyFont(searchBox, Enum.FontWeight.Regular, Enum.Font.BuilderSans)
                round(searchBox, 5)
                pad(searchBox, 7, 7, 0, 0)
                searchBox:GetPropertyChangedSignal("Text"):Connect(function()
                    local q = string.lower(searchBox.Text or "")
                    for _, info in pairs(rowButtons) do
                        info.Btn.Visible = (q == "" or string.find(info.Lower, q, 1, true) ~= nil)
                    end
                end)
            end
            for idx, val in ipairs(values) do
                local sVal = tostring(val)
                local ob = make("TextButton", { Size = UDim2.new(1, 0, 0, 24), Text = "", AutoButtonColor = false, LayoutOrder = idx, Parent = optScroll })
                round(ob, 5)
                local obBar = make("Frame", {
                    Size = UDim2.fromOffset(3, 12),
                    Position = UDim2.new(0, 4, 0.5, 0),
                    AnchorPoint = Vector2.new(0, 0.5),
                    BorderSizePixel = 0,
                    BackgroundTransparency = 1,
                    Parent = ob,
                })
                round(obBar, 2)
                local ol = make("TextLabel", {
                    Text = sVal,
                    TextSize = 11,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Position = UDim2.fromOffset(11, 0),
                    Size = UDim2.new(1, -18, 1, 0),
                    BackgroundTransparency = 1,
                    Parent = ob,
                })
                applyFont(ol, Enum.FontWeight.Regular, Enum.Font.BuilderSans)
                rowButtons[sVal] = { Btn = ob, Lbl = ol, Bar = obBar, Lower = string.lower(sVal) }
                ob.MouseEnter:Connect(function()
                    local on = if multi then selectedSet[sVal] == true else (selectedSingle == sVal)
                    if not on then tween(ob, FAST_TWEEN, { BackgroundColor3 = win.Theme.RowHover, BackgroundTransparency = 0 }) end
                end)
                ob.MouseLeave:Connect(function()
                    local on = if multi then selectedSet[sVal] == true else (selectedSingle == sVal)
                    tween(ob, FAST_TWEEN, {
                        BackgroundColor3 = if on then win.Theme.AccentSoft else win.Theme.Bg,
                        BackgroundTransparency = if on then 0.25 else 0.15,
                    })
                end)
                ob.Activated:Connect(function()
                    if multi then
                        selectedSet[sVal] = not selectedSet[sVal] or nil
                        local arr = {}
                        for k, flag in pairs(selectedSet) do if flag then table.insert(arr, k) end end
                        paintRows(true)
                        if dOpts.Callback then task.spawn(pcall, dOpts.Callback, arr) end
                    else
                        selectedSingle = sVal
                        paintRows(true)
                        api:Close()
                        if dOpts.Callback then task.spawn(pcall, dOpts.Callback, sVal) end
                    end
                end)
            end
            paintRows(false)
        end

        function api:Close()
            if not isOpen then return end
            isOpen = false
            bodySep.Visible = false
            tween(wrap, FAST_TWEEN, { Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1 })
            tween(chev, FAST_TWEEN, { Rotation = 0 })
            tween(wrapStroke, FAST_TWEEN, { Color = win.Theme.Border, Transparency = 1 })
        end

        function api:Select(valOrList, silent)
            if multi then
                table.clear(selectedSet)
                if type(valOrList) == "table" then
                    for k, v in pairs(valOrList) do
                        if type(k) == "number" and type(v) == "string" then selectedSet[v] = true
                        elseif type(k) == "string" and v == true then selectedSet[k] = true end
                    end
                end
                paintRows(false)
                if not silent and dOpts.Callback then
                    local arr = {}
                    for k in pairs(selectedSet) do table.insert(arr, k) end
                    task.spawn(pcall, dOpts.Callback, arr)
                end
            else
                selectedSingle = valOrList
                paintRows(false)
                if not silent and dOpts.Callback then task.spawn(pcall, dOpts.Callback, selectedSingle) end
            end
        end
        api.Set = api.Select

        header.MouseEnter:Connect(function() if not isOpen then tween(wrap, FAST_TWEEN, { BackgroundColor3 = win.Theme.RowHover, BackgroundTransparency = surfaceAlpha(0.18) }) end end)
        header.MouseLeave:Connect(function() if not isOpen then tween(wrap, FAST_TWEEN, { BackgroundTransparency = 1 }) end end)
        header.Activated:Connect(function()
            if isOpen then
                api:Close()
            else
                for _, other in ipairs(win.OpenDropdowns) do if other ~= api then pcall(other.Close, other) end end
                buildRowsLazy()
                isOpen = true
                bodySep.Visible = true
                local extra = optListH + 12 + (if searchBox then 28 else 0)
                wrap.BackgroundColor3 = win.Theme.Bg
                tween(wrap, MED_TWEEN, { Size = UDim2.new(1, 0, 0, 32 + extra), BackgroundTransparency = surfaceAlpha(0.04) })
                tween(chev, FAST_TWEEN, { Rotation = 180 })
                tween(wrapStroke, FAST_TWEEN, { Color = win.Theme.Accent, Transparency = 0.45 })
            end
        end)
        registerSearch(dOpts.Title, wrap)
        return api
    end

    return container
end

local function createSectionInHost(ctx, hostList, nextOrderFn, tabObj, tabTitle, sOpts)
    sOpts = sOpts or {}
    local win = ctx.Win
    local Icons = ctx.Icons
    local repoBase = ctx.RepoBase
    local surfaceAlpha = ctx.SurfaceAlpha
    local bindTheme = ctx.BindTheme

    local opened = sOpts.Opened ~= false
    local card = make("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        ClipsDescendants = true,
        LayoutOrder = nextOrderFn(),
        Parent = hostList,
    })
    round(card, 9)
    local cardStroke = make("UIStroke", { Thickness = 1, Transparency = 0.48, Parent = card })
    make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Parent = card })

    local hdr = make("TextButton", {
        Size = UDim2.new(1, 0, 0, 32),
        Text = "",
        BackgroundTransparency = 1,
        AutoButtonColor = false,
        LayoutOrder = 1,
        Parent = card,
    })
    local hTitle = make("TextLabel", {
        Text = tostring(sOpts.Title or "Section"),
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Position = UDim2.new(0, 12, 0, 0),
        Size = UDim2.new(1, -36, 1, 0),
        BackgroundTransparency = 1,
        Parent = hdr,
    })
    applyFont(hTitle, Enum.FontWeight.Bold, Enum.Font.BuilderSansBold)

    local hChev = make("ImageLabel", {
        Size = UDim2.fromOffset(12, 12),
        Position = UDim2.new(1, -12, 0.5, 0),
        AnchorPoint = Vector2.new(1, 0.5),
        BackgroundTransparency = 1,
        ScaleType = Enum.ScaleType.Fit,
        Rotation = if opened then 180 else 0,
        Parent = hdr,
    })
    local hdrDivider = make("Frame", {
        Size = UDim2.new(1, 0, 0, 1),
        Position = UDim2.new(0, 0, 1, -1),
        BorderSizePixel = 0,
        BackgroundTransparency = 0.65,
        Visible = opened,
        Parent = hdr,
    })

    local secBody = make("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = if opened then Enum.AutomaticSize.Y else Enum.AutomaticSize.None,
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Visible = opened,
        LayoutOrder = 2,
        Parent = card,
    })
    pad(secBody, 6, 6, 4, 6)
    local bodyLayout = make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2), Parent = secBody })

    bindTheme(function(t)
        card.BackgroundColor3 = t.Card
        card.BackgroundTransparency = surfaceAlpha(0.02)
        cardStroke.Color = t.Border
        hdrDivider.BackgroundColor3 = t.Border
        hTitle.TextColor3 = t.Text
        hChev.ImageColor3 = t.Muted
    end)
    applyIcon(Icons, hChev, "chevron-down", repoBase, win.Theme.Muted)

    local animSeq = 0
    local function setOpened(flag, instant)
        if flag == opened then return end
        opened = flag
        animSeq += 1
        local seq = animSeq
        local s = math.max(ctx.MainScale.Scale, 0.25)
        hdrDivider.Visible = opened
        if instant then
            secBody.AutomaticSize = if opened then Enum.AutomaticSize.Y else Enum.AutomaticSize.None
            secBody.Size = UDim2.new(1, 0, 0, 0)
            secBody.Visible = opened
            hChev.Rotation = if opened then 180 else 0
            return
        end
        tween(hChev, FAST_TWEEN, { Rotation = if opened then 180 else 0 })
        if opened then
            secBody.AutomaticSize = Enum.AutomaticSize.None
            secBody.Size = UDim2.new(1, 0, 0, 0)
            secBody.Visible = true
            local targetH = math.max(20, bodyLayout.AbsoluteContentSize.Y / s + 10)
            tween(secBody, FAST_TWEEN, { Size = UDim2.new(1, 0, 0, targetH) })
            task.delay(0.19, function()
                if animSeq == seq and opened and secBody.Parent then
                    secBody.Size = UDim2.new(1, 0, 0, 0)
                    secBody.AutomaticSize = Enum.AutomaticSize.Y
                end
            end)
        else
            local curH = math.max(secBody.AbsoluteSize.Y / s, bodyLayout.AbsoluteContentSize.Y / s + 10)
            secBody.AutomaticSize = Enum.AutomaticSize.None
            secBody.Size = UDim2.new(1, 0, 0, curH)
            tween(secBody, FAST_TWEEN, { Size = UDim2.new(1, 0, 0, 0) })
            task.delay(0.19, function()
                if animSeq == seq and not opened and secBody.Parent then secBody.Visible = false end
            end)
        end
    end

    hdr.MouseEnter:Connect(function() tween(cardStroke, FAST_TWEEN, { Transparency = 0.22 }) end)
    hdr.MouseLeave:Connect(function() tween(cardStroke, FAST_TWEEN, { Transparency = 0.48 }) end)
    hdr.Activated:Connect(function() setOpened(not opened, false) end)

    local childOrder = 0
    return createContainerBuilder(ctx, secBody, function()
        childOrder += 1
        return childOrder
    end, {
        TabObj = tabObj,
        TabTitle = tabTitle,
        SecTitle = sOpts.Title or "Section",
        OpenSection = function() if not opened then setOpened(true, true) end end,
    })
end

function VxnqrUI.CreateWindow(opts)
    opts = opts or {}
    local Icons = opts.Icons
    local repoBase = opts.RepoBase or ""
    local theme = VxnqrUI.Themes[opts.Theme or "Obsidian"] or VxnqrUI.Themes.Obsidian
    local opacity = math.clamp(opts.Opacity or 96, 40, 100)
    local transparent = opts.Transparent ~= false
    local deferShow = opts.DeferShow == true

    local win = {
        Title = opts.Title or "VXNQR HUB",
        Author = opts.Author or "Roblox",
        Theme = theme,
        Transparent = transparent,
        Opacity = opacity,
        ToggleKey = opts.ToggleKey or Enum.KeyCode.RightShift,
        Tabs = {},
        CurrentTab = nil,
        Closed = false,
        Destroyed = false,
        Revealed = not deferShow,
        Connections = {},
        ThemeListeners = {},
        Keybinds = {},
        OpenDropdowns = {},
        SearchIndex = {},
        ActiveSlider = nil,
        ActiveDialog = nil,
        Notifications = {},
        TweenSeq = 0,
        LastCategory = nil,
        PfpPath = opts.CustomPfp or "assets/vxnqr_pfp.png",
        RepoBase = repoBase,
    }

    local function track(conn)
        if conn then table.insert(win.Connections, conn) end
        return conn
    end
    win.Track = track

    local function surfaceAlpha(offset)
        if not win.Transparent then return 0 end
        local base = math.clamp((100 - win.Opacity) / 100, 0.01, 0.55)
        return math.clamp(base + (offset or 0), 0.01, 0.65)
    end

    local function bindTheme(fn)
        table.insert(win.ThemeListeners, fn)
        fn(win.Theme)
    end

    local rootParent = getGuiParent()
    if rootParent then
        for _, oldName in ipairs({ "VxnqrHubUI", "VxnqrHubNotifications" }) do
            local existing = rootParent:FindFirstChild(oldName)
            if existing then pcall(existing.Destroy, existing) end
        end
    end

    local gui = make("ScreenGui", {
        Name = "VxnqrHubUI",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 100,
        Parent = rootParent,
    })
    local notifGui = make("ScreenGui", {
        Name = "VxnqrHubNotifications",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 140,
        Parent = rootParent,
    })
    win.ScreenGui = gui
    win.NotificationGui = notifGui

    local cam = workspace.CurrentCamera
    local vp = (cam and cam.ViewportSize) or Vector2.new(1280, 720)
    local isNarrow = vp.X < 740
    local winW = math.clamp(vp.X - 24, 440, 840)
    local winH = math.clamp(vp.Y - 72, 370, 560)
    local sideW = if isNarrow then 144 else 176

    local main = make("Frame", {
        Name = "Main",
        Size = UDim2.fromOffset(winW, winH),
        Position = UDim2.fromScale(0.5, 0.5),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Visible = not deferShow,
        Active = true,
        ClipsDescendants = true,
        Parent = gui,
    })
    round(main, 14)
    local mainStroke = make("UIStroke", { Thickness = 1.2, Transparency = 0.20, Parent = main })
    local mainScale = make("UIScale", { Scale = if deferShow then 0.90 else 0.88, Parent = main })
    win.MainFrame = main

    bindTheme(function(t)
        main.BackgroundColor3 = t.Bg
        main.BackgroundTransparency = surfaceAlpha(0)
        mainStroke.Color = t.Border
    end)

    -- Clean single-hue top hairline shimmer
    local topGloss = make("Frame", {
        Name = "TopGloss",
        Size = UDim2.new(1, 0, 0, 2),
        BorderSizePixel = 0,
        BackgroundColor3 = Color3.new(1, 1, 1),
        ZIndex = 8,
        Parent = main,
    })
    local glossGrad = make("UIGradient", { Offset = Vector2.new(-0.8, 0), Parent = topGloss })
    bindTheme(function(t)
        glossGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, t.Border),
            ColorSequenceKeypoint.new(0.5, t.AccentLight or t.Accent),
            ColorSequenceKeypoint.new(1, t.Border),
        })
    end)

    -- Topbar
    local topbarH = 46
    local topbar = make("Frame", {
        Name = "Topbar",
        Size = UDim2.new(1, 0, 0, topbarH),
        Active = true,
        ZIndex = 6,
        Parent = main,
    })
    local topSep = make("Frame", {
        Size = UDim2.new(1, 0, 0, 1),
        Position = UDim2.new(0, 0, 1, -1),
        BorderSizePixel = 0,
        BackgroundTransparency = 0.45,
        Parent = topbar,
    })
    bindTheme(function(t)
        topbar.BackgroundColor3 = t.HeaderTint
        topbar.BackgroundTransparency = surfaceAlpha(0.10)
        topSep.BackgroundColor3 = t.Border
    end)

    local searchW = if isNarrow then 120 else 208
    local brandRow = make("Frame", {
        Size = UDim2.new(1, -(searchW + 150), 1, 0),
        ClipsDescendants = true,
        BackgroundTransparency = 1,
        Parent = topbar,
    })
    pad(brandRow, 12, 6, 0, 0)
    make("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = brandRow,
    })

    -- Sharp geometric Hub Emblem
    local logoWrap = make("Frame", { Size = UDim2.fromOffset(24, 24), LayoutOrder = 1, Parent = brandRow })
    round(logoWrap, 7)
    local logoStroke = make("UIStroke", { Thickness = 1, Transparency = 0.35, Parent = logoWrap })
    local logoIcon = make("ImageLabel", {
        Size = UDim2.fromOffset(13, 13),
        Position = UDim2.fromScale(0.5, 0.5),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        ScaleType = Enum.ScaleType.Fit,
        Parent = logoWrap,
    })
    bindTheme(function(t)
        logoWrap.BackgroundColor3 = t.AccentSoft
        logoStroke.Color = t.Accent
        logoIcon.ImageColor3 = t.Text
    end)
    applyIcon(Icons, logoIcon, opts.Icon or "vxnqr", repoBase, theme.Text)

    local titleLbl = make("TextLabel", {
        Text = win.Title,
        TextSize = 14,
        AutomaticSize = Enum.AutomaticSize.XY,
        BackgroundTransparency = 1,
        LayoutOrder = 2,
        Parent = brandRow,
    })
    applyFont(titleLbl, Enum.FontWeight.Bold, Enum.Font.BuilderSansBold)
    bindTheme(function(t) titleLbl.TextColor3 = t.Text end)

    local tagPill = make("Frame", {
        Size = UDim2.fromOffset(0, 20),
        AutomaticSize = Enum.AutomaticSize.X,
        Visible = winW >= 560,
        LayoutOrder = 3,
        Parent = brandRow,
    })
    round(tagPill, 5)
    pad(tagPill, 7, 7, 0, 0)
    local tagStroke = make("UIStroke", { Thickness = 1, Transparency = 0.55, Parent = tagPill })
    local tagLbl = make("TextLabel", {
        Text = opts.TagText or win.Author,
        TextSize = 10,
        AutomaticSize = Enum.AutomaticSize.XY,
        Size = UDim2.fromScale(0, 1),
        BackgroundTransparency = 1,
        Parent = tagPill,
    })
    applyFont(tagLbl, Enum.FontWeight.Medium, Enum.Font.BuilderSansMedium)
    bindTheme(function(t)
        tagPill.BackgroundColor3 = t.Bg
        tagPill.BackgroundTransparency = surfaceAlpha(0.08)
        tagStroke.Color = t.Border
        tagLbl.TextColor3 = t.Muted
    end)

    -- Center Global Search Input
    local searchWrap = make("Frame", {
        Size = UDim2.fromOffset(searchW, 28),
        Position = UDim2.new(1, -138, 0.5, 0),
        AnchorPoint = Vector2.new(1, 0.5),
        Parent = topbar,
    })
    round(searchWrap, 6)
    local searchStroke = make("UIStroke", { Thickness = 1, Transparency = 0.50, Parent = searchWrap })
    local searchIc = make("ImageLabel", {
        Size = UDim2.fromOffset(12, 12),
        Position = UDim2.new(0, 8, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundTransparency = 1,
        ScaleType = Enum.ScaleType.Fit,
        Parent = searchWrap,
    })
    local searchBox = make("TextBox", {
        Size = UDim2.new(1, -44, 1, 0),
        Position = UDim2.fromOffset(25, 0),
        BackgroundTransparency = 1,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        Text = "",
        PlaceholderText = "Search features",
        Parent = searchWrap,
    })
    applyFont(searchBox, Enum.FontWeight.Regular, Enum.Font.BuilderSans)
    local searchClear = make("TextButton", {
        Size = UDim2.fromOffset(18, 18),
        Position = UDim2.new(1, -5, 0.5, 0),
        AnchorPoint = Vector2.new(1, 0.5),
        BackgroundTransparency = 1,
        TextSize = 10,
        Text = "X",
        Visible = false,
        Parent = searchWrap,
    })
    applyFont(searchClear, Enum.FontWeight.Bold, Enum.Font.BuilderSansBold)
    bindTheme(function(t)
        searchWrap.BackgroundColor3 = t.Card
        searchWrap.BackgroundTransparency = surfaceAlpha(0)
        searchStroke.Color = t.Border
        searchIc.ImageColor3 = t.Muted
        searchBox.TextColor3 = t.Text
        searchBox.PlaceholderColor3 = t.Muted
        searchClear.TextColor3 = t.Muted
    end)
    applyIcon(Icons, searchIc, "search", repoBase, theme.Muted)

    -- Right Topbar Controls
    local ctrlRow = make("Frame", {
        Size = UDim2.fromOffset(124, topbarH),
        Position = UDim2.new(1, -10, 0, 0),
        AnchorPoint = Vector2.new(1, 0),
        BackgroundTransparency = 1,
        Parent = topbar,
    })
    make("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = ctrlRow,
    })

    local function makeTopBtn(iconName, order, hoverColorFn, tipCallback)
        local btn = make("TextButton", {
            Size = UDim2.fromOffset(26, 26),
            Text = "",
            AutoButtonColor = false,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            LayoutOrder = order,
            Parent = ctrlRow,
        })
        round(btn, 6)
        local bScale = make("UIScale", { Scale = 1, Parent = btn })
        local ic = make("ImageLabel", {
            Size = UDim2.fromOffset(13, 13),
            Position = UDim2.fromScale(0.5, 0.5),
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundTransparency = 1,
            ScaleType = Enum.ScaleType.Fit,
            Parent = btn,
        })
        bindTheme(function(t)
            btn.BackgroundColor3 = t.RowHover
            ic.ImageColor3 = t.Muted
        end)
        applyIcon(Icons, ic, iconName, repoBase, win.Theme.Muted)
        btn.MouseEnter:Connect(function()
            local hc = if hoverColorFn then hoverColorFn(win.Theme) else win.Theme.RowHover
            tween(btn, FAST_TWEEN, { BackgroundColor3 = hc, BackgroundTransparency = 0.10 })
            tween(ic, FAST_TWEEN, { ImageColor3 = win.Theme.Text })
            tween(bScale, FAST_TWEEN, { Scale = 1.06 })
        end)
        btn.MouseLeave:Connect(function()
            tween(btn, FAST_TWEEN, { BackgroundTransparency = 1 })
            tween(ic, FAST_TWEEN, { ImageColor3 = win.Theme.Muted })
            tween(bScale, FAST_TWEEN, { Scale = 1 })
        end)
        btn.Activated:Connect(function()
            tween(bScale, MICRO_TWEEN, { Scale = 0.90 })
            task.delay(0.10, function() tween(bScale, POP_TWEEN, { Scale = 1 }) end)
            if tipCallback then tipCallback() end
        end)
        return btn
    end

    makeTopBtn("layers", 1, function(t) return t.AccentSoft end, function() win:ToggleTransparency(not win.Transparent) end)
    makeTopBtn("minus", 2, nil, function() win:Close() end)
    makeTopBtn("x", 3, function(t) return t.Danger end, function()
        win:Dialog({
            Title = "Unload hub",
            Content = "Stop active automation loops and remove VXNQR HUB?",
            ConfirmText = "Unload",
            CancelText = "Keep open",
            Danger = true,
            OnConfirm = function() win:Destroy() end,
        })
    end)

    -- Search Command Popover Overlay
    local searchOverlay = make("Frame", {
        Size = UDim2.fromOffset(math.max(264, searchW + 70), 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Position = UDim2.new(1, -142, 0, topbarH + 4),
        AnchorPoint = Vector2.new(1, 0),
        Visible = false,
        ClipsDescendants = true,
        ZIndex = 42,
        Parent = main,
    })
    round(searchOverlay, 9)
    local sOvStroke = make("UIStroke", { Thickness = 1.1, Transparency = 0.2, Parent = searchOverlay })
    pad(searchOverlay, 6, 6, 6, 6)
    make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4), Parent = searchOverlay })
    bindTheme(function(t)
        searchOverlay.BackgroundColor3 = t.Card
        searchOverlay.BackgroundTransparency = 0.02
        sOvStroke.Color = t.Border
    end)

    -- Body Container
    local body = make("Frame", {
        Name = "Body",
        Size = UDim2.new(1, 0, 1, -topbarH),
        Position = UDim2.new(0, 0, 0, topbarH),
        BackgroundTransparency = 1,
        Parent = main,
    })

    -- Sidebar
    local sidebar = make("Frame", {
        Name = "Sidebar",
        Size = UDim2.new(0, sideW, 1, 0),
        BorderSizePixel = 0,
        Parent = body,
    })
    local sideSep = make("Frame", {
        Size = UDim2.new(0, 1, 1, 0),
        Position = UDim2.new(1, -1, 0, 0),
        BorderSizePixel = 0,
        BackgroundTransparency = 0.35,
        Parent = sidebar,
    })
    bindTheme(function(t)
        sidebar.BackgroundColor3 = t.Sidebar
        sidebar.BackgroundTransparency = surfaceAlpha(0)
        sideSep.BackgroundColor3 = t.Border
    end)

    local profileH = 62
    local tabScroll = make("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, -profileH - 8),
        Position = UDim2.new(0, 0, 0, 6),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        Parent = sidebar,
    })
    pad(tabScroll, 8, 8, 4, 4)
    make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4), Parent = tabScroll })

    local function syncTabIndicator()
    end

    -- Bottom-Left User Profile Card (Roblox Player Avatar ONLY)
    local profileCard = make("Frame", {
        Name = "ProfileCard",
        Size = UDim2.new(1, -16, 0, profileH - 8),
        Position = UDim2.new(0, 8, 1, -8),
        AnchorPoint = Vector2.new(0, 1),
        Parent = sidebar,
    })
    round(profileCard, 9)
    local profileStroke = make("UIStroke", { Thickness = 1, Transparency = 0.45, Parent = profileCard })

    local avatarImg = make("ImageLabel", {
        Size = UDim2.fromOffset(34, 34),
        Position = UDim2.new(0, 8, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundTransparency = 0,
        ScaleType = Enum.ScaleType.Crop,
        Image = if Icons and type(Icons.InstantAvatarFallback) == "function" then Icons.InstantAvatarFallback() else "",
        Parent = profileCard,
    })
    round(avatarImg, 17)
    local avatarStroke = make("UIStroke", { Thickness = 1, Transparency = 0.35, Parent = avatarImg })

    local statusDot = make("Frame", {
        Size = UDim2.fromOffset(8, 8),
        Position = UDim2.new(0, 34, 0.5, 11),
        AnchorPoint = Vector2.new(0.5, 0.5),
        ZIndex = 3,
        Parent = profileCard,
    })
    round(statusDot, 4)
    local statusDotStroke = make("UIStroke", { Thickness = 1.5, Parent = statusDot })

    local lp = Players.LocalPlayer
    local dispLbl = make("TextLabel", {
        Size = UDim2.new(1, -50, 0, 16),
        Position = UDim2.new(0, 48, 0, 9),
        BackgroundTransparency = 1,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = if lp then lp.DisplayName else "Player",
        Parent = profileCard,
    })
    applyFont(dispLbl, Enum.FontWeight.Medium, Enum.Font.BuilderSansMedium)
    local userLbl = make("TextLabel", {
        Size = UDim2.new(1, -50, 0, 14),
        Position = UDim2.new(0, 48, 0, 26),
        BackgroundTransparency = 1,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = if lp then ("@" .. lp.Name) else "@player",
        Parent = profileCard,
    })
    applyFont(userLbl, Enum.FontWeight.Regular, Enum.Font.BuilderSans)
    bindTheme(function(t)
        profileCard.BackgroundColor3 = t.Card
        profileCard.BackgroundTransparency = surfaceAlpha(0.04)
        profileStroke.Color = t.Border
        avatarImg.BackgroundColor3 = t.Row
        avatarStroke.Color = t.Border
        statusDot.BackgroundColor3 = t.Success
        statusDotStroke.Color = t.Card
        dispLbl.TextColor3 = t.Text
        userLbl.TextColor3 = t.Muted
    end)

    local pageContainer = make("Frame", {
        Name = "Pages",
        Size = UDim2.new(1, -sideW, 1, 0),
        Position = UDim2.new(0, sideW, 0, 0),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Parent = body,
    })

    -- Floating Reopen Pill (Displays VXNQR Anime PFP when minimized, clear of chat/leaderboard/candy HUD)
    local openBtn = make("TextButton", {
        Name = "VxnqrOpenPill",
        Size = UDim2.fromOffset(146, 36),
        Position = UDim2.new(0.5, 0, 1, -16),
        AnchorPoint = Vector2.new(0.5, 1),
        Text = "",
        AutoButtonColor = false,
        Visible = false,
        Active = true,
        ZIndex = 20,
        Parent = gui,
    })
    round(openBtn, 18)
    local openScale = make("UIScale", { Scale = 1, Parent = openBtn })
    local openStroke = make("UIStroke", { Thickness = 1.2, Transparency = 0.25, Parent = openBtn })
    local openPfp = make("ImageLabel", {
        Size = UDim2.fromOffset(24, 24),
        Position = UDim2.new(0, 6, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        ScaleType = Enum.ScaleType.Crop,
        BackgroundTransparency = 0,
        Parent = openBtn,
    })
    round(openPfp, 12)
    local openFallbackIc = make("ImageLabel", {
        Size = UDim2.fromOffset(14, 14),
        Position = UDim2.fromScale(0.5, 0.5),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        ScaleType = Enum.ScaleType.Fit,
        Visible = true,
        Parent = openPfp,
    })
    local openDot = make("Frame", {
        Size = UDim2.fromOffset(7, 7),
        Position = UDim2.new(0, 24, 0.5, 8),
        AnchorPoint = Vector2.new(0.5, 0.5),
        ZIndex = 4,
        Parent = openBtn,
    })
    round(openDot, 4)
    local openDotStroke = make("UIStroke", { Thickness = 1.4, Parent = openDot })
    local openText = make("TextLabel", {
        Size = UDim2.new(1, -42, 1, 0),
        Position = UDim2.new(0, 36, 0, 0),
        BackgroundTransparency = 1,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = win.Title,
        Parent = openBtn,
    })
    applyFont(openText, Enum.FontWeight.Bold, Enum.Font.BuilderSansBold)
    bindTheme(function(t)
        openBtn.BackgroundColor3 = t.Bg
        openBtn.BackgroundTransparency = surfaceAlpha(0.02)
        openStroke.Color = t.Border
        openPfp.BackgroundColor3 = t.AccentSoft
        openFallbackIc.ImageColor3 = t.Text
        openDot.BackgroundColor3 = t.Success
        openDotStroke.Color = t.Bg
        openText.TextColor3 = t.Text
    end)
    applyIcon(Icons, openFallbackIc, "vxnqr", repoBase, win.Theme.Text)

    openBtn.MouseEnter:Connect(function()
        tween(openScale, FAST_TWEEN, { Scale = 1.04 })
        tween(openStroke, FAST_TWEEN, { Color = win.Theme.Accent })
    end)
    openBtn.MouseLeave:Connect(function()
        tween(openScale, FAST_TWEEN, { Scale = 1 })
        tween(openStroke, FAST_TWEEN, { Color = win.Theme.Border })
    end)

    local tStart = os.clock()
    track(RunService.RenderStepped:Connect(function()
        if win.Destroyed or not gui.Parent then return end
        if main.Visible then
            glossGrad.Offset = Vector2.new(-1 + (((os.clock() - tStart) * 0.42) % 2), 0)
        end
    end))

    local function syncOpenPillImage()
        if not Icons then return end
        local logoId, okLogo = if type(Icons.ResolveHubLogo) == "function"
            then Icons.ResolveHubLogo(win.PfpPath, win.RepoBase)
            else Icons.ResolveAvatar(win.PfpPath, win.RepoBase)
        if okLogo and type(logoId) == "string" and logoId ~= "" and openPfp.Parent then
            openPfp.Image = logoId
            openPfp.BackgroundColor3 = win.Theme.Row
            openFallbackIc.Visible = false
        end
    end

    task.spawn(function()
        if not Icons then return end
        syncOpenPillImage()
        local playerId = if type(Icons.ResolvePlayerAvatar) == "function"
            then Icons.ResolvePlayerAvatar()
            else Icons.InstantAvatarFallback()
        if type(playerId) == "string" and playerId ~= "" and avatarImg.Parent then
            avatarImg.Image = playerId
        end
    end)

    -- Search Popover
    local searchRowBtns = {}
    local function refreshSearchOverlay()
        for _, child in ipairs(searchRowBtns) do
            if child and child.Parent then child:Destroy() end
        end
        table.clear(searchRowBtns)
        local q = string.lower(string.match(searchBox.Text or "", "^%s*(.-)%s*$") or "")
        searchClear.Visible = q ~= ""
        if q == "" then searchOverlay.Visible = false return end
        local hits = 0
        local t = win.Theme
        for _, item in ipairs(win.SearchIndex) do
            if string.find(item.Lower, q, 1, true) then
                hits += 1
                local rb = make("TextButton", {
                    Size = UDim2.new(1, 0, 0, 34),
                    BackgroundColor3 = t.Row,
                    Text = "",
                    AutoButtonColor = false,
                    LayoutOrder = hits,
                    ZIndex = 43,
                    Parent = searchOverlay,
                })
                round(rb, 7)
                local rt = make("TextLabel", {
                    Text = item.Title,
                    TextSize = 12,
                    TextColor3 = t.Text,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Position = UDim2.fromOffset(10, 3),
                    Size = UDim2.new(1, -20, 0, 15),
                    BackgroundTransparency = 1,
                    ZIndex = 44,
                    Parent = rb,
                })
                applyFont(rt, Enum.FontWeight.Medium, Enum.Font.BuilderSansMedium)
                local rs = make("TextLabel", {
                    Text = item.TabTitle .. (if item.SecTitle ~= "" then ("  >  " .. item.SecTitle) else ""),
                    TextSize = 10,
                    TextColor3 = t.AccentLight or t.Accent,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Position = UDim2.fromOffset(10, 18),
                    Size = UDim2.new(1, -20, 0, 13),
                    BackgroundTransparency = 1,
                    ZIndex = 44,
                    Parent = rb,
                })
                applyFont(rs, Enum.FontWeight.Regular, Enum.Font.BuilderSans)
                rb.MouseEnter:Connect(function() rb.BackgroundColor3 = win.Theme.RowHover end)
                rb.MouseLeave:Connect(function() rb.BackgroundColor3 = win.Theme.Row end)
                rb.Activated:Connect(function()
                    searchBox.Text = ""
                    searchOverlay.Visible = false
                    if item.TabObj then win:SelectTab(item.TabObj) end
                    if item.OpenSection then pcall(item.OpenSection) end
                    task.defer(function()
                        if item.TabObj and item.RowFrame and item.RowFrame.Parent then
                            local page = item.TabObj.Page
                            local s = math.max(mainScale.Scale, 0.25)
                            local rel = (item.RowFrame.AbsolutePosition.Y - page.AbsolutePosition.Y) / s + page.CanvasPosition.Y - 40
                            page.CanvasPosition = Vector2.new(0, math.max(0, math.floor(rel)))
                            local hl = make("UIStroke", { Thickness = 1.5, Color = win.Theme.Accent, Transparency = 0, Parent = item.RowFrame })
                            task.delay(1.1, function()
                                if hl and hl.Parent then
                                    tween(hl, FAST_TWEEN, { Transparency = 1 })
                                    task.delay(0.2, function() if hl.Parent then hl:Destroy() end end)
                                end
                            end)
                        end
                    end)
                end)
                table.insert(searchRowBtns, rb)
                if hits >= 7 then break end
            end
        end
        if hits == 0 then
            local emptyLbl = make("TextLabel", {
                Text = "No matching controls",
                TextSize = 12,
                TextColor3 = t.Muted,
                Size = UDim2.new(1, 0, 0, 28),
                BackgroundTransparency = 1,
                ZIndex = 43,
                Parent = searchOverlay,
            })
            applyFont(emptyLbl, Enum.FontWeight.Regular, Enum.Font.BuilderSans)
            table.insert(searchRowBtns, emptyLbl)
        end
        searchOverlay.Visible = true
    end

    searchBox.Focused:Connect(function()
        tween(searchStroke, FAST_TWEEN, { Color = win.Theme.Accent, Transparency = 0.05 })
        refreshSearchOverlay()
    end)
    searchBox.FocusLost:Connect(function()
        tween(searchStroke, FAST_TWEEN, { Color = win.Theme.Border, Transparency = 0.35 })
        task.delay(0.16, function()
            if not searchBox:IsFocused() and searchBox.Text == "" then searchOverlay.Visible = false end
        end)
    end)
    searchBox:GetPropertyChangedSignal("Text"):Connect(refreshSearchOverlay)
    searchClear.Activated:Connect(function() searchBox.Text = "" searchOverlay.Visible = false end)

    local function makeDraggable(handleFrame, targetFrame)
        local dragging, movedDist = false, 0
        local dragStart, startPos
        handleFrame.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                movedDist = 0
                dragStart = input.Position
                startPos = targetFrame.Position
            end
        end)
        track(UserInputService.InputChanged:Connect(function(input)
            if not dragging then return end
            if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                local delta = input.Position - dragStart
                movedDist = math.max(movedDist, delta.Magnitude)
                targetFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            end
        end))
        track(UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
        end))
        return function() return movedDist < 6 end
    end
    makeDraggable(topbar, main)
    local isOpenPillClick = makeDraggable(openBtn, openBtn)

    track(UserInputService.InputChanged:Connect(function(input)
        local s = win.ActiveSlider
        if s and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            s:_updateFromInput(input.Position.X)
        end
    end))
    track(UserInputService.InputEnded:Connect(function(input)
        local s = win.ActiveSlider
        if s and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
            win.ActiveSlider = nil
            if s._setKnobActive then s._setKnobActive(false) end
            if s.OnComplete then task.spawn(s.OnComplete, s.Value) end
        end
    end))
    track(UserInputService.InputBegan:Connect(function(input, gpe)
        if win.Destroyed or gpe then return end
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
        if win.BindingTarget then
            local target = win.BindingTarget
            win.BindingTarget = nil
            if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.Backspace then
                target:Set(target.Value, true)
            else
                target:Set(input.KeyCode.Name)
            end
            return
        end
        if input.KeyCode == win.ToggleKey then
            if win.Closed then win:Open() else win:Close() end
            return
        end
        for _, kb in ipairs(win.Keybinds) do
            if kb.KeyCode and input.KeyCode == kb.KeyCode and kb.OnPress then task.spawn(pcall, kb.OnPress) end
        end
    end))

    -- Notifications
    local notifHolder = make("Frame", {
        Size = UDim2.new(0, 300, 1, -28),
        Position = UDim2.new(1, -14, 1, -14),
        AnchorPoint = Vector2.new(1, 1),
        BackgroundTransparency = 1,
        Parent = notifGui,
    })
    make("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        VerticalAlignment = Enum.VerticalAlignment.Bottom,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        Padding = UDim.new(0, 8),
        Parent = notifHolder,
    })

    function win:Notify(nOpts)
        if win.Destroyed then return end
        nOpts = nOpts or {}
        if #win.Notifications >= 4 then
            local oldest = table.remove(win.Notifications, 1)
            if oldest and oldest.Parent then pcall(oldest.Destroy, oldest) end
        end
        local dur = math.clamp(nOpts.Duration or 3.5, 1.5, 10)
        local t = win.Theme
        local card = make("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = t.Card,
            BackgroundTransparency = surfaceAlpha(0),
            ClipsDescendants = true,
            Parent = notifHolder,
        })
        round(card, 9)
        local nScale = make("UIScale", { Scale = 0.90, Parent = card })
        local nStroke = make("UIStroke", { Color = t.Border, Thickness = 1, Transparency = 0.25, Parent = card })
        local leftAccent = make("Frame", {
            Size = UDim2.new(0, 3, 1, -10),
            Position = UDim2.fromOffset(6, 5),
            BorderSizePixel = 0,
            BackgroundColor3 = t.Accent,
            Parent = card,
        })
        round(leftAccent, 2)
        local inner = make("Frame", {
            Size = UDim2.fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Position = UDim2.fromOffset(42, 0),
            BackgroundTransparency = 1,
            Parent = card,
        })
        pad(inner, 18, 12, 10, 12)
        make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2), Parent = inner })
        local nTitle = make("TextLabel", {
            Text = tostring(nOpts.Title or "Notice"),
            TextSize = 13,
            TextColor3 = t.Text,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            LayoutOrder = 1,
            Parent = inner,
        })
        applyFont(nTitle, Enum.FontWeight.Bold, Enum.Font.BuilderSansBold)
        if nOpts.Content and tostring(nOpts.Content) ~= "" then
            local nCont = make("TextLabel", {
                Text = tostring(nOpts.Content),
                TextSize = 11,
                TextColor3 = t.Muted,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextWrapped = true,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                LayoutOrder = 2,
                Parent = inner,
            })
            applyFont(nCont, Enum.FontWeight.Regular, Enum.Font.BuilderSans)
        end
        local bar = make("Frame", {
            Size = UDim2.new(1, 0, 0, 2),
            Position = UDim2.new(0, 0, 1, -2),
            BorderSizePixel = 0,
            BackgroundColor3 = t.Accent,
            Parent = card,
        })
        table.insert(win.Notifications, card)
        tween(nScale, POP_TWEEN, { Scale = 1 })
        tween(inner, MED_TWEEN, { Position = UDim2.fromOffset(0, 0) })
        local barTw = tween(bar, TweenInfo.new(dur, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 0, 2) })
        local hovered = false
        card.MouseEnter:Connect(function() hovered = true if barTw then barTw:Pause() end tween(nStroke, FAST_TWEEN, { Color = win.Theme.Accent }) end)
        card.MouseLeave:Connect(function() hovered = false if barTw then barTw:Play() end tween(nStroke, FAST_TWEEN, { Color = win.Theme.Border }) end)
        task.spawn(function()
            local left = dur
            while left > 0 and card.Parent and not win.Destroyed do
                local dt = task.wait(0.1)
                if not hovered then left -= dt end
            end
            if card.Parent then
                tween(nScale, FAST_TWEEN, { Scale = 0.92 })
                tween(card, FAST_TWEEN, { BackgroundTransparency = 1 })
                tween(nStroke, FAST_TWEEN, { Transparency = 1 })
                task.wait(0.18)
                for i, v in ipairs(win.Notifications) do
                    if v == card then table.remove(win.Notifications, i) break end
                end
                if card.Parent then card:Destroy() end
            end
        end)
    end

    function win:Dialog(dOpts)
        if win.Destroyed or win.ActiveDialog then return end
        dOpts = dOpts or {}
        local t = win.Theme
        local overlay = make("TextButton", {
            Size = UDim2.fromScale(1, 1),
            Text = "",
            AutoButtonColor = false,
            BackgroundColor3 = Color3.new(0, 0, 0),
            BackgroundTransparency = 1,
            ZIndex = 50,
            Active = true,
            Parent = main,
        })
        round(overlay, 14)
        win.ActiveDialog = overlay
        local modal = make("Frame", {
            Size = UDim2.fromOffset(324, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Position = UDim2.fromScale(0.5, 0.5),
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = t.Card,
            BackgroundTransparency = 0.02,
            ZIndex = 51,
            Parent = overlay,
        })
        round(modal, 11)
        make("UIStroke", { Color = t.Border, Thickness = 1.1, Parent = modal })
        local mScale = make("UIScale", { Scale = 0.86, Parent = modal })
        pad(modal, 16, 16, 14, 14)
        make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8), Parent = modal })
        local dTitle = make("TextLabel", {
            Text = tostring(dOpts.Title or "Confirm"),
            TextSize = 15,
            TextColor3 = t.Text,
            TextXAlignment = Enum.TextXAlignment.Left,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            LayoutOrder = 1,
            Parent = modal,
        })
        applyFont(dTitle, Enum.FontWeight.Bold, Enum.Font.BuilderSansBold)
        local dBody = make("TextLabel", {
            Text = tostring(dOpts.Content or ""),
            TextSize = 12,
            TextColor3 = t.Muted,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            LayoutOrder = 2,
            Parent = modal,
        })
        applyFont(dBody, Enum.FontWeight.Regular, Enum.Font.BuilderSans)
        local btnRow = make("Frame", { Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, LayoutOrder = 3, Parent = modal })
        make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, Padding = UDim.new(0, 8), Parent = btnRow })
        local closingModal = false
        local function closeModal()
            if closingModal then return end
            closingModal = true
            tween(mScale, FAST_TWEEN, { Scale = 0.88 })
            tween(overlay, FAST_TWEEN, { BackgroundTransparency = 1 })
            task.delay(0.16, function()
                if win.ActiveDialog == overlay then win.ActiveDialog = nil end
                if overlay.Parent then overlay:Destroy() end
            end)
        end
        local cancelBtn = make("TextButton", {
            Size = UDim2.fromOffset(92, 30),
            Text = tostring(dOpts.CancelText or "Cancel"),
            TextSize = 12,
            TextColor3 = t.Text,
            BackgroundColor3 = t.Row,
            AutoButtonColor = false,
            Parent = btnRow,
        })
        applyFont(cancelBtn, Enum.FontWeight.Medium, Enum.Font.BuilderSansMedium)
        round(cancelBtn, 7)
        cancelBtn.Activated:Connect(closeModal)

        local okBtn = make("TextButton", {
            Size = UDim2.fromOffset(96, 30),
            Text = tostring(dOpts.ConfirmText or "Confirm"),
            TextSize = 12,
            TextColor3 = t.Text,
            BackgroundColor3 = if dOpts.Danger then t.Danger else t.Accent,
            AutoButtonColor = false,
            Parent = btnRow,
        })
        applyFont(okBtn, Enum.FontWeight.Bold, Enum.Font.BuilderSansBold)
        round(okBtn, 7)
        okBtn.Activated:Connect(function()
            closeModal()
            if dOpts.OnConfirm then task.spawn(pcall, dOpts.OnConfirm) end
        end)
        tween(overlay, FAST_TWEEN, { BackgroundTransparency = 0.48 })
        tween(mScale, POP_TWEEN, { Scale = 1 })
    end

    function win:SetTheme(themeName)
        local nextT = VxnqrUI.Themes[themeName]
        if not nextT then return end
        win.Theme = nextT
        for _, fn in ipairs(win.ThemeListeners) do pcall(fn, nextT) end
    end

    function win:ToggleTransparency(flag)
        win.Transparent = flag == true
        for _, fn in ipairs(win.ThemeListeners) do pcall(fn, win.Theme) end
    end

    function win:SetOpacity(pct)
        win.Opacity = math.clamp(tonumber(pct) or 96, 40, 100)
        for _, fn in ipairs(win.ThemeListeners) do pcall(fn, win.Theme) end
    end

    function win:SetToggleKey(kc) if typeof(kc) == "EnumItem" then win.ToggleKey = kc end end
    function win:SetTagText(txt) tagLbl.Text = tostring(txt or "") end
    function win:SetToTheCenter() main.Position = UDim2.fromScale(0.5, 0.5) end

    function win:Reveal()
        if win.Destroyed or win.Revealed then return end
        win.Revealed = true
        mainScale.Scale = 0.90
        main.Visible = true
        tween(mainScale, POP_TWEEN, { Scale = 1 })
        task.defer(function() if not win.Destroyed then syncTabIndicator(false) end end)
        task.delay(0.30, function() if not win.Destroyed then syncTabIndicator(false) end end)
    end

    function win:Open()
        if win.Destroyed then return end
        win.TweenSeq += 1
        win.Closed = false
        win.Revealed = true
        openBtn.Visible = false
        main.Visible = true
        mainScale.Scale = 0.90
        tween(mainScale, POP_TWEEN, { Scale = 1 })
        task.delay(0.18, function() if not win.Destroyed and not win.Closed then syncTabIndicator(false) end end)
    end

    function win:Close()
        if win.Destroyed or win.Closed then return end
        win.TweenSeq += 1
        local seq = win.TweenSeq
        win.Closed = true
        searchOverlay.Visible = false
        for _, dd in ipairs(win.OpenDropdowns) do pcall(function() dd:Close() end) end
        tween(mainScale, FAST_TWEEN, { Scale = 0.90 })
        task.delay(0.17, function()
            if not win.Destroyed and win.Closed and win.TweenSeq == seq then
                main.Visible = false
                task.spawn(syncOpenPillImage)
                openScale.Scale = 0.84
                openBtn.Visible = true
                tween(openScale, POP_TWEEN, { Scale = 1 })
            end
        end)
    end

    openBtn.Activated:Connect(function() if isOpenPillClick() then win:Open() end end)

    function win:SelectTab(idxOrTab)
        local target = if type(idxOrTab) == "number" then win.Tabs[idxOrTab] else idxOrTab
        if not target or win.CurrentTab == target then return end
        if win.CurrentTab then
            win.CurrentTab.Page.Visible = false
            win.CurrentTab:_setActive(false)
        end
        win.CurrentTab = target
        target.Page.Visible = true
        target.Page.Position = UDim2.fromOffset(0, 12)
        tween(target.Page, MED_TWEEN, { Position = UDim2.fromOffset(0, 0) })
        target:_setActive(true)
        if win.Revealed then task.defer(function() syncTabIndicator(true) end) end
    end

    function win:Destroy()
        if win.Destroyed then return end
        win.Destroyed = true
        for _, conn in ipairs(win.Connections) do pcall(function() conn:Disconnect() end) end
        table.clear(win.Connections)
        if gui.Parent then gui:Destroy() end
        if notifGui.Parent then notifGui:Destroy() end
    end

    if not deferShow then
        task.defer(function()
            if not win.Destroyed then
                tween(mainScale, POP_TWEEN, { Scale = 1 })
                task.delay(0.30, function() if not win.Destroyed then syncTabIndicator(false) end end)
            end
        end)
    else
        task.delay(2.5, function()
            if not win.Destroyed and not win.Revealed and not win.Closed then win:Reveal() end
        end)
    end

    local builderCtx = {
        Win = win,
        Icons = Icons,
        RepoBase = repoBase,
        SurfaceAlpha = surfaceAlpha,
        BindTheme = bindTheme,
        MainScale = mainScale,
    }

    local navLayoutOrder = 0

    function win:Tab(tOpts)
        tOpts = tOpts or {}
        if type(tOpts.Category) == "string" and tOpts.Category ~= "" and tOpts.Category ~= win.LastCategory then
            win.LastCategory = tOpts.Category
            navLayoutOrder += 1
            local catRow = make("Frame", { Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, LayoutOrder = navLayoutOrder, Parent = tabScroll })
            local catLbl = make("TextLabel", {
                Text = string.upper(tostring(tOpts.Category)),
                TextSize = 10,
                TextTransparency = 0.28,
                TextXAlignment = Enum.TextXAlignment.Left,
                Position = UDim2.fromOffset(8, 2),
                Size = UDim2.new(1, -12, 1, -2),
                BackgroundTransparency = 1,
                Parent = catRow,
            })
            applyFont(catLbl, Enum.FontWeight.Medium, Enum.Font.BuilderSansMedium)
            bindTheme(function(t) catLbl.TextColor3 = t.Muted end)
        end

        navLayoutOrder += 1
        local idx = #win.Tabs + 1
        local tabTitle = tostring(tOpts.Title or ("Tab " .. idx))
        local tabBtn = make("TextButton", {
            Size = UDim2.new(1, 0, 0, 30),
            Text = "",
            AutoButtonColor = false,
            BorderSizePixel = 0,
            LayoutOrder = navLayoutOrder,
            Parent = tabScroll,
        })
        round(tabBtn, 6)
        local tPillBar = make("Frame", {
            Size = UDim2.fromOffset(3, 16),
            Position = UDim2.new(0, 3, 0.5, 0),
            AnchorPoint = Vector2.new(0, 0.5),
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            Parent = tabBtn,
        })
        round(tPillBar, 2)
        local tIcon = make("ImageLabel", {
            Size = UDim2.fromOffset(14, 14),
            Position = UDim2.new(0, 12, 0.5, 0),
            AnchorPoint = Vector2.new(0, 0.5),
            BackgroundTransparency = 1,
            ScaleType = Enum.ScaleType.Fit,
            Parent = tabBtn,
        })
        local tIconScale = make("UIScale", { Scale = 1, Parent = tIcon })
        local tTitle = make("TextLabel", {
            Size = UDim2.new(1, -38, 1, 0),
            Position = UDim2.new(0, 32, 0, 0),
            BackgroundTransparency = 1,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Text = tabTitle,
            Parent = tabBtn,
        })
        applyFont(tTitle, Enum.FontWeight.Medium, Enum.Font.BuilderSansMedium)

        local page = make("ScrollingFrame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 2,
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            Visible = false,
            Parent = pageContainer,
        })
        pad(page, 10, 12, 10, 12)
        make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8), Parent = page })

        local tabObj = { Btn = tabBtn, Page = page, Active = false, OrderCounter = 0 }

        function tabObj:_setActive(on)
            self.Active = on
            local t = win.Theme
            tPillBar.BackgroundColor3 = t.Accent
            if on then
                tween(tabBtn, FAST_TWEEN, { BackgroundColor3 = t.Card, BackgroundTransparency = surfaceAlpha(0) })
                tween(tPillBar, FAST_TWEEN, { BackgroundTransparency = 0 })
                tween(tIcon, FAST_TWEEN, { Position = UDim2.new(0, 14, 0.5, 0) })
                tween(tTitle, FAST_TWEEN, { Position = UDim2.new(0, 34, 0, 0) })
                tIconScale.Scale = 1.12
                tween(tIconScale, POP_TWEEN, { Scale = 1 })
                tTitle.TextColor3 = t.Text
                tIcon.ImageColor3 = t.AccentLight or t.Accent
            else
                tween(tabBtn, FAST_TWEEN, { BackgroundColor3 = t.Row, BackgroundTransparency = 1 })
                tween(tPillBar, FAST_TWEEN, { BackgroundTransparency = 1 })
                tween(tIcon, FAST_TWEEN, { Position = UDim2.new(0, 12, 0.5, 0) })
                tween(tTitle, FAST_TWEEN, { Position = UDim2.new(0, 32, 0, 0) })
                tTitle.TextColor3 = t.Muted
                tIcon.ImageColor3 = t.Muted
            end
        end

        bindTheme(function(t)
            tabScroll.ScrollBarImageColor3 = t.Border
            page.ScrollBarImageColor3 = t.Border
            tabObj:_setActive(tabObj.Active)
        end)
        applyIcon(Icons, tIcon, tOpts.Icon, repoBase, win.Theme.Muted)

        tabBtn.MouseEnter:Connect(function()
            if not tabObj.Active then
                tween(tabBtn, FAST_TWEEN, { BackgroundColor3 = win.Theme.RowHover, BackgroundTransparency = surfaceAlpha(0.18) })
                tween(tIcon, FAST_TWEEN, { Position = UDim2.new(0, 14, 0.5, 0) })
                tween(tTitle, FAST_TWEEN, { Position = UDim2.new(0, 34, 0, 0) })
            end
        end)
        tabBtn.MouseLeave:Connect(function()
            if not tabObj.Active then
                tween(tabBtn, FAST_TWEEN, { BackgroundTransparency = 1 })
                tween(tIcon, FAST_TWEEN, { Position = UDim2.new(0, 12, 0.5, 0) })
                tween(tTitle, FAST_TWEEN, { Position = UDim2.new(0, 32, 0, 0) })
            end
        end)
        tabBtn.Activated:Connect(function() win:SelectTab(tabObj) end)

        table.insert(win.Tabs, tabObj)
        if #win.Tabs == 1 then win:SelectTab(tabObj) end

        -- Slim Unified Horizontal Telemetry Bar (zero multi-box clutter)
        function tabObj:Stats(statList)
            statList = statList or {}
            tabObj.OrderCounter += 1
            local n = math.max(#statList, 1)
            local cols = if isNarrow then math.min(n, 2) else n
            local rows = math.ceil(n / cols)
            local barWrap = make("Frame", {
                Size = UDim2.new(1, 0, 0, rows * 38),
                ClipsDescendants = true,
                LayoutOrder = tabObj.OrderCounter,
                Parent = page,
            })
            round(barWrap, 8)
            local barStroke = make("UIStroke", { Thickness = 1, Transparency = 0.50, Parent = barWrap })
            local grid = make("UIGridLayout", {
                CellSize = UDim2.new(1 / cols, 0, 1 / rows, 0),
                CellPadding = UDim2.fromOffset(0, 0),
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = barWrap,
            })

            local tilesByKey = {}
            local dividers = {}
            for i, st in ipairs(statList) do
                local key = tostring(st.Key or st.Label or i)
                local cell = make("Frame", { BackgroundTransparency = 1, LayoutOrder = i, ClipsDescendants = true, Parent = barWrap })
                if i > 1 and ((i - 1) % cols ~= 0) then
                    local div = make("Frame", {
                        Size = UDim2.new(0, 1, 1, -14),
                        Position = UDim2.new(0, 0, 0.5, 0),
                        AnchorPoint = Vector2.new(0, 0.5),
                        BorderSizePixel = 0,
                        BackgroundTransparency = 0.58,
                        Parent = cell,
                    })
                    table.insert(dividers, div)
                end

                local lbl = make("TextLabel", {
                    Text = string.upper(tostring(st.Label or key)),
                    TextSize = 9,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Position = UDim2.fromOffset(12, 5),
                    Size = UDim2.new(0.55, -12, 0, 12),
                    BackgroundTransparency = 1,
                    Parent = cell,
                })
                applyFont(lbl, Enum.FontWeight.Medium, Enum.Font.BuilderSansMedium)

                local subLbl = make("TextLabel", {
                    Text = tostring(st.Sub or ""),
                    TextSize = 9,
                    TextTransparency = 0.22,
                    TextXAlignment = Enum.TextXAlignment.Right,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Position = UDim2.new(1, -12, 0, 5),
                    AnchorPoint = Vector2.new(1, 0),
                    Size = UDim2.new(0.45, -12, 0, 12),
                    BackgroundTransparency = 1,
                    Parent = cell,
                })
                applyFont(subLbl, Enum.FontWeight.Regular, Enum.Font.BuilderSans)

                local valLbl = make("TextLabel", {
                    Text = tostring(st.Value or "0"),
                    TextSize = 12,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Position = UDim2.fromOffset(12, 18),
                    Size = UDim2.new(1, -24, 0, 16),
                    BackgroundTransparency = 1,
                    Parent = cell,
                })
                applyFont(valLbl, Enum.FontWeight.Bold, Enum.Font.BuilderSansBold)

                local entry = { Cell = cell, ValLbl = valLbl, SubLbl = subLbl, ColorRole = st.Color }
                tilesByKey[key] = entry
                local function valueColor(t, role)
                    return if role == "Accent" then (t.AccentLight or t.Accent)
                        elseif role == "Success" then t.Success
                        elseif role == "Warning" then t.Warning
                        elseif role == "Danger" then t.Danger
                        else t.Text
                end
                bindTheme(function(t)
                    barWrap.BackgroundColor3 = t.Card
                    barWrap.BackgroundTransparency = surfaceAlpha(0.02)
                    barStroke.Color = t.Border
                    for _, d in ipairs(dividers) do d.BackgroundColor3 = t.Border end
                    lbl.TextColor3 = t.Muted
                    subLbl.TextColor3 = t.Muted
                    valLbl.TextColor3 = valueColor(t, entry.ColorRole)
                end)
            end

            local statsApi = {}
            function statsApi:Set(key, val, sub, colorRole)
                local entry = tilesByKey[tostring(key)]
                if not entry then return end
                if val ~= nil then entry.ValLbl.Text = tostring(val) end
                if sub ~= nil then entry.SubLbl.Text = tostring(sub) end
                if colorRole ~= nil then
                    entry.ColorRole = colorRole
                    local t = win.Theme
                    entry.ValLbl.TextColor3 = if colorRole == "Accent" then (t.AccentLight or t.Accent)
                        elseif colorRole == "Success" then t.Success
                        elseif colorRole == "Warning" then t.Warning
                        elseif colorRole == "Danger" then t.Danger
                        else t.Text
                end
            end
            return statsApi
        end

        function tabObj:Columns(count)
            local nCols = if isNarrow then 1 else math.clamp(count or 2, 1, 2)
            tabObj.OrderCounter += 1
            local band = make("Frame", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                LayoutOrder = tabObj.OrderCounter,
                Parent = page,
            })
            make("UIListLayout", {
                FillDirection = if nCols == 2 then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical,
                VerticalAlignment = Enum.VerticalAlignment.Top,
                Padding = UDim.new(0, 10),
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = band,
            })

            local colHosts = {}
            local realCount = math.clamp(count or 2, 1, 2)
            for cIdx = 1, realCount do
                local colFrame = make("Frame", {
                    Size = if nCols == 2 then UDim2.new(0.5, -5, 0, 0) else UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    LayoutOrder = cIdx,
                    Parent = band,
                })
                make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 10), Parent = colFrame })
                local cOrder = 0
                local colObj = {}
                function colObj:Section(sOpts)
                    return createSectionInHost(builderCtx, colFrame, function()
                        cOrder += 1
                        return cOrder
                    end, tabObj, tabTitle, sOpts)
                end
                function colObj:Paragraph(pOpts)
                    return createContainerBuilder(builderCtx, colFrame, function()
                        cOrder += 1
                        return cOrder
                    end, { TabObj = tabObj, TabTitle = tabTitle, SecTitle = "" }):Paragraph(pOpts)
                end
                colHosts[cIdx] = colObj
            end
            return table.unpack(colHosts)
        end

        function tabObj:Paragraph(pOpts)
            return createContainerBuilder(builderCtx, page, function()
                tabObj.OrderCounter += 1
                return tabObj.OrderCounter
            end, { TabObj = tabObj, TabTitle = tabTitle, SecTitle = "" }):Paragraph(pOpts)
        end

        function tabObj:Section(sOpts)
            return createSectionInHost(builderCtx, page, function()
                tabObj.OrderCounter += 1
                return tabObj.OrderCounter
            end, tabObj, tabTitle, sOpts)
        end

        return tabObj
    end

    return win
end

return VxnqrUI
