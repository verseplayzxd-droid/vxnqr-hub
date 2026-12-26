--[[
    VXNQR UI V2 - Native Bento Frosted-Glass Framework
    100% native Roblox Instances (zero external 9-slice Squircle dependencies).
    Features:
      - Separate Hub Brand Anime PFP (Topbar & Open Pill) vs User Avatar (Profile Card)
      - Global Command Search palette jumping cleanly across tabs & highlighting rows
      - Live Bento KPI Stats strip + Responsive 2-column Bento bands (stacks cleanly on mobile)
      - Animated sliding Segmented control, smooth height-interpolated Section accordions,
        tactile Sliders with inline editable value boxes, liquid-pill Toggles, smart Dropdowns
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")

local VxnqrUI = {}
VxnqrUI.__index = VxnqrUI

VxnqrUI.Themes = {
    GlassCyan = {
        Name = "GlassCyan",
        Bg = Color3.fromRGB(8, 12, 21),
        Sidebar = Color3.fromRGB(11, 16, 28),
        Card = Color3.fromRGB(16, 23, 38),
        Row = Color3.fromRGB(22, 32, 52),
        RowHover = Color3.fromRGB(30, 44, 70),
        Border = Color3.fromRGB(45, 64, 96),
        Accent = Color3.fromRGB(56, 189, 248),
        AccentSoft = Color3.fromRGB(14, 116, 144),
        Text = Color3.fromRGB(241, 245, 249),
        Muted = Color3.fromRGB(148, 163, 184),
        Success = Color3.fromRGB(34, 197, 94),
        Warning = Color3.fromRGB(251, 191, 36),
        Danger = Color3.fromRGB(244, 63, 94),
    },
    Carbon = {
        Name = "Carbon",
        Bg = Color3.fromRGB(10, 10, 14),
        Sidebar = Color3.fromRGB(14, 14, 20),
        Card = Color3.fromRGB(20, 21, 28),
        Row = Color3.fromRGB(28, 29, 38),
        RowHover = Color3.fromRGB(39, 41, 54),
        Border = Color3.fromRGB(62, 65, 82),
        Accent = Color3.fromRGB(244, 63, 94),
        AccentSoft = Color3.fromRGB(159, 18, 57),
        Text = Color3.fromRGB(244, 244, 245),
        Muted = Color3.fromRGB(161, 161, 170),
        Success = Color3.fromRGB(34, 197, 94),
        Warning = Color3.fromRGB(251, 191, 36),
        Danger = Color3.fromRGB(239, 68, 68),
    },
    Midnight = {
        Name = "Midnight",
        Bg = Color3.fromRGB(9, 13, 28),
        Sidebar = Color3.fromRGB(12, 17, 36),
        Card = Color3.fromRGB(17, 24, 48),
        Row = Color3.fromRGB(24, 33, 64),
        RowHover = Color3.fromRGB(34, 46, 86),
        Border = Color3.fromRGB(62, 84, 138),
        Accent = Color3.fromRGB(96, 165, 250),
        AccentSoft = Color3.fromRGB(37, 99, 235),
        Text = Color3.fromRGB(239, 246, 255),
        Muted = Color3.fromRGB(147, 197, 253),
        Success = Color3.fromRGB(34, 197, 94),
        Warning = Color3.fromRGB(251, 191, 36),
        Danger = Color3.fromRGB(244, 63, 94),
    },
    Violet = {
        Name = "Violet",
        Bg = Color3.fromRGB(15, 11, 26),
        Sidebar = Color3.fromRGB(19, 14, 33),
        Card = Color3.fromRGB(26, 19, 44),
        Row = Color3.fromRGB(34, 26, 56),
        RowHover = Color3.fromRGB(48, 37, 78),
        Border = Color3.fromRGB(88, 68, 132),
        Accent = Color3.fromRGB(167, 139, 250),
        AccentSoft = Color3.fromRGB(109, 40, 217),
        Text = Color3.fromRGB(245, 243, 255),
        Muted = Color3.fromRGB(196, 181, 253),
        Success = Color3.fromRGB(34, 197, 94),
        Warning = Color3.fromRGB(251, 191, 36),
        Danger = Color3.fromRGB(244, 63, 94),
    },
    Rose = {
        Name = "Rose",
        Bg = Color3.fromRGB(22, 10, 17),
        Sidebar = Color3.fromRGB(28, 13, 21),
        Card = Color3.fromRGB(36, 17, 27),
        Row = Color3.fromRGB(48, 23, 35),
        RowHover = Color3.fromRGB(64, 31, 48),
        Border = Color3.fromRGB(116, 54, 82),
        Accent = Color3.fromRGB(251, 113, 133),
        AccentSoft = Color3.fromRGB(190, 18, 60),
        Text = Color3.fromRGB(255, 241, 242),
        Muted = Color3.fromRGB(253, 164, 175),
        Success = Color3.fromRGB(34, 197, 94),
        Warning = Color3.fromRGB(251, 191, 36),
        Danger = Color3.fromRGB(244, 63, 94),
    },
    Emerald = {
        Name = "Emerald",
        Bg = Color3.fromRGB(8, 19, 17),
        Sidebar = Color3.fromRGB(10, 24, 21),
        Card = Color3.fromRGB(14, 32, 28),
        Row = Color3.fromRGB(20, 44, 39),
        RowHover = Color3.fromRGB(28, 60, 53),
        Border = Color3.fromRGB(52, 106, 92),
        Accent = Color3.fromRGB(52, 211, 153),
        AccentSoft = Color3.fromRGB(5, 150, 105),
        Text = Color3.fromRGB(236, 253, 245),
        Muted = Color3.fromRGB(167, 243, 208),
        Success = Color3.fromRGB(52, 211, 153),
        Warning = Color3.fromRGB(251, 191, 36),
        Danger = Color3.fromRGB(244, 63, 94),
    },
}
VxnqrUI.Themes.Sky = VxnqrUI.Themes.GlassCyan
VxnqrUI.Themes.Dark = VxnqrUI.Themes.Midnight

local MICRO_TWEEN = TweenInfo.new(0.10, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local FAST_TWEEN = TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local MED_TWEEN = TweenInfo.new(0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local POP_TWEEN = TweenInfo.new(0.30, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

local function tween(obj, info, props)
    if not obj or not obj.Parent then
        return nil
    end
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
            if k ~= "Parent" then
                inst[k] = v
            end
        end
    end
    if children then
        for _, c in ipairs(children) do
            if c then
                c.Parent = inst
            end
        end
    end
    if props and props.Parent then
        inst.Parent = props.Parent
    end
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

local function applyIcon(iconsMod, imgLabel, iconName, repoBase, tintColor)
    if iconsMod and type(iconsMod.Apply) == "function" then
        iconsMod.Apply(imgLabel, iconName, repoBase, tintColor)
    else
        imgLabel.Visible = false
    end
end

-- Helper: Element factory shared across Tab pages, Columns, and Sections
local function createContainerBuilder(ctx, parentList, nextOrderFn, ownerMeta)
    local win = ctx.Win
    local Icons = ctx.Icons
    local repoBase = ctx.RepoBase
    local surfaceAlpha = ctx.SurfaceAlpha
    local bindTheme = ctx.BindTheme

    local function registerSearch(titleText, rowFrame)
        if type(titleText) ~= "string" or titleText == "" or not rowFrame then
            return
        end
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
            LayoutOrder = nextOrderFn(),
            Parent = parentList,
        })
        round(card, 9)
        local st = make("UIStroke", { Thickness = 1, Transparency = 0.55, Parent = card })
        pad(card, 12, 12, 9, 10)
        make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3), Parent = card })
        local pTitle = make("TextLabel", {
            Text = tostring(pOpts.Title or ""),
            Font = Enum.Font.BuilderSansMedium,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            LayoutOrder = 1,
            Parent = card,
        })
        local pDesc = make("TextLabel", {
            Text = tostring(pOpts.Desc or ""),
            Font = Enum.Font.BuilderSans,
            TextSize = 12,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            LayoutOrder = 2,
            Parent = card,
        })
        bindTheme(function(t)
            card.BackgroundColor3 = t.Row
            card.BackgroundTransparency = surfaceAlpha(0.12)
            st.Color = t.Border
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
            Size = UDim2.new(1, 0, 0, if hasDesc then 52 else 38),
            Text = "",
            AutoButtonColor = false,
            LayoutOrder = nextOrderFn(),
            Parent = parentList,
        })
        round(row, 8)
        local rScale = make("UIScale", { Scale = 1, Parent = row })
        local rStroke = make("UIStroke", { Thickness = 1, Transparency = 0.85, Parent = row })
        local lbl = make("TextLabel", {
            Text = tostring(gOpts.Title or "Toggle"),
            Font = Enum.Font.BuilderSansMedium,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Position = UDim2.new(0, 10, 0, if hasDesc then 7 else 0),
            Size = UDim2.new(1, -64, 0, if hasDesc then 18 else 38),
            BackgroundTransparency = 1,
            Parent = row,
        })
        local descLbl
        if hasDesc then
            descLbl = make("TextLabel", {
                Text = gOpts.Desc,
                Font = Enum.Font.BuilderSans,
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Position = UDim2.new(0, 10, 0, 27),
                Size = UDim2.new(1, -64, 0, 16),
                BackgroundTransparency = 1,
                Parent = row,
            })
        end
        local trackFrame = make("Frame", {
            Size = UDim2.fromOffset(38, 20),
            Position = UDim2.new(1, -10, 0.5, 0),
            AnchorPoint = Vector2.new(1, 0.5),
            Parent = row,
        })
        round(trackFrame, 10)
        local thumb = make("Frame", {
            Size = UDim2.fromOffset(14, 14),
            Position = UDim2.new(0, if val then 21 else 3, 0.5, 0),
            AnchorPoint = Vector2.new(0, 0.5),
            Parent = trackFrame,
        })
        round(thumb, 7)

        local function paint(animated)
            local t = win.Theme
            row.BackgroundColor3 = t.Row
            row.BackgroundTransparency = surfaceAlpha(0.10)
            rStroke.Color = if val then t.Accent else t.Border
            lbl.TextColor3 = t.Text
            if descLbl then descLbl.TextColor3 = t.Muted end
            local trackCol = if val then t.Accent else t.Border
            local thumbPos = UDim2.new(0, if val then 21 else 3, 0.5, 0)
            thumb.BackgroundColor3 = t.Text
            if animated then
                tween(rStroke, FAST_TWEEN, { Transparency = if val then 0.52 else 0.85 })
                tween(trackFrame, FAST_TWEEN, { BackgroundColor3 = trackCol })
                tween(thumb, MICRO_TWEEN, { Size = UDim2.fromOffset(18, 14) })
                tween(thumb, FAST_TWEEN, { Position = thumbPos })
                task.delay(0.10, function()
                    tween(thumb, POP_TWEEN, { Size = UDim2.fromOffset(14, 14) })
                end)
            else
                rStroke.Transparency = if val then 0.52 else 0.85
                trackFrame.BackgroundColor3 = trackCol
                thumb.Position = thumbPos
                thumb.Size = UDim2.fromOffset(14, 14)
            end
        end
        bindTheme(function() paint(false) end)

        local api = {}
        function api:Set(nextVal, silent)
            local b = nextVal == true
            if b == val and silent ~= false then
                paint(false)
                return
            end
            val = b
            paint(true)
            if not silent and gOpts.Callback then
                task.spawn(pcall, gOpts.Callback, val)
            end
        end
        function api:Get() return val end

        row.MouseEnter:Connect(function()
            tween(row, FAST_TWEEN, { BackgroundColor3 = win.Theme.RowHover, BackgroundTransparency = surfaceAlpha(0.02) })
            tween(rStroke, FAST_TWEEN, { Transparency = 0.3, Color = win.Theme.Accent })
        end)
        row.MouseLeave:Connect(function()
            tween(row, FAST_TWEEN, { BackgroundColor3 = win.Theme.Row, BackgroundTransparency = surfaceAlpha(0.10) })
            tween(rStroke, FAST_TWEEN, {
                Transparency = if val then 0.52 else 0.85,
                Color = if val then win.Theme.Accent else win.Theme.Border,
            })
        end)
        row.Activated:Connect(function()
            tween(rScale, MICRO_TWEEN, { Scale = 0.985 })
            task.delay(0.09, function() tween(rScale, POP_TWEEN, { Scale = 1 }) end)
            api:Set(not val, false)
        end)
        registerSearch(gOpts.Title, row)
        return api
    end

    function container:Button(bOpts)
        bOpts = bOpts or {}
        local isPrimary = bOpts.Primary == true
        local btn = make("TextButton", {
            Size = UDim2.new(1, 0, 0, 36),
            Text = "",
            AutoButtonColor = false,
            LayoutOrder = nextOrderFn(),
            Parent = parentList,
        })
        round(btn, 8)
        local bScale = make("UIScale", { Scale = 1, Parent = btn })
        local bStroke = make("UIStroke", { Thickness = 1, Transparency = if isPrimary then 0.32 else 0.85, Parent = btn })
        local bLbl = make("TextLabel", {
            Text = tostring(bOpts.Title or "Action"),
            Font = Enum.Font.BuilderSansMedium,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Position = UDim2.new(0, 10, 0, 0),
            Size = UDim2.new(1, -36, 1, 0),
            BackgroundTransparency = 1,
            Parent = btn,
        })
        local bIcon = make("ImageLabel", {
            Size = UDim2.fromOffset(14, 14),
            Position = UDim2.new(1, -12, 0.5, 0),
            AnchorPoint = Vector2.new(1, 0.5),
            BackgroundTransparency = 1,
            ScaleType = Enum.ScaleType.Fit,
            Parent = btn,
        })
        bindTheme(function(t)
            btn.BackgroundColor3 = if isPrimary then t.AccentSoft else t.Row
            btn.BackgroundTransparency = if isPrimary then surfaceAlpha(0) else surfaceAlpha(0.10)
            bStroke.Color = if isPrimary then t.Accent else t.Border
            bLbl.TextColor3 = t.Text
            bIcon.ImageColor3 = if isPrimary then t.Text else t.Muted
        end)
        applyIcon(Icons, bIcon, bOpts.Icon or "chevron-right", repoBase, win.Theme.Muted)
        btn.MouseEnter:Connect(function()
            tween(btn, FAST_TWEEN, {
                BackgroundColor3 = if isPrimary then win.Theme.Accent else win.Theme.RowHover,
                BackgroundTransparency = surfaceAlpha(0),
            })
            tween(bStroke, FAST_TWEEN, { Transparency = 0.2, Color = win.Theme.Accent })
            tween(bIcon, FAST_TWEEN, { Position = UDim2.new(1, -8, 0.5, 0) })
        end)
        btn.MouseLeave:Connect(function()
            tween(btn, FAST_TWEEN, {
                BackgroundColor3 = if isPrimary then win.Theme.AccentSoft else win.Theme.Row,
                BackgroundTransparency = if isPrimary then surfaceAlpha(0) else surfaceAlpha(0.10),
            })
            tween(bStroke, FAST_TWEEN, {
                Transparency = if isPrimary then 0.32 else 0.85,
                Color = if isPrimary then win.Theme.Accent else win.Theme.Border,
            })
            tween(bIcon, FAST_TWEEN, { Position = UDim2.new(1, -12, 0.5, 0) })
        end)
        btn.Activated:Connect(function()
            tween(bScale, MICRO_TWEEN, { Scale = 0.975 })
            task.delay(0.09, function() tween(bScale, POP_TWEEN, { Scale = 1 }) end)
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
            Size = UDim2.new(1, 0, 0, 50),
            LayoutOrder = nextOrderFn(),
            Parent = parentList,
        })
        round(row, 8)
        local lbl = make("TextLabel", {
            Text = tostring(sOpts.Title or "Value"),
            Font = Enum.Font.BuilderSansMedium,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Position = UDim2.new(0, 10, 0, 6),
            Size = UDim2.new(1, -78, 0, 18),
            BackgroundTransparency = 1,
            Parent = row,
        })
        local valBox = make("TextBox", {
            Text = tostring(cur),
            Font = Enum.Font.BuilderSansBold,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Center,
            Position = UDim2.new(1, -10, 0, 5),
            AnchorPoint = Vector2.new(1, 0),
            Size = UDim2.fromOffset(56, 20),
            ClearTextOnFocus = false,
            Parent = row,
        })
        round(valBox, 5)
        local valStroke = make("UIStroke", { Thickness = 1, Transparency = 0.6, Parent = valBox })

        local hitArea = make("TextButton", {
            Size = UDim2.new(1, -20, 0, 18),
            Position = UDim2.new(0, 10, 0, 28),
            Text = "",
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            Parent = row,
        })
        local rail = make("Frame", {
            Size = UDim2.new(1, 0, 0, 5),
            Position = UDim2.fromScale(0, 0.5),
            AnchorPoint = Vector2.new(0, 0.5),
            Parent = hitArea,
        })
        round(rail, 3)
        local fill = make("Frame", { Size = UDim2.fromScale(0, 1), Parent = rail })
        round(fill, 3)
        local knob = make("Frame", {
            Size = UDim2.fromOffset(12, 12),
            Position = UDim2.fromScale(0, 0.5),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Parent = rail,
        })
        round(knob, 8)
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
            tween(knob, FAST_TWEEN, { Size = UDim2.fromOffset(if on then 16 else 12, if on then 16 else 12) })
            tween(knobHalo, FAST_TWEEN, { Transparency = if on then 0.32 else 1 })
        end

        bindTheme(function(t)
            row.BackgroundColor3 = t.Row
            row.BackgroundTransparency = surfaceAlpha(0.10)
            lbl.TextColor3 = t.Text
            valBox.BackgroundColor3 = t.Card
            valBox.TextColor3 = t.Accent
            valStroke.Color = t.Border
            rail.BackgroundColor3 = t.Border
            fill.BackgroundColor3 = t.Accent
            knob.BackgroundColor3 = t.Text
            knobHalo.Color = t.Accent
        end)

        function api:Set(v, silent, instantDrag)
            local n = tonumber(v) or minV
            local stepped = minV + math.round((math.clamp(n, minV, maxV) - minV) / step) * step
            stepped = math.clamp(tonumber(string.format("%.4f", stepped)) or stepped, minV, maxV)
            if stepped == cur then
                applyVisual(cur, false)
                return
            end
            cur = stepped
            self.Value = cur
            applyVisual(cur, not instantDrag)
            if not silent and sOpts.Callback then
                task.spawn(pcall, sOpts.Callback, cur)
            end
        end
        function api:_updateFromInput(absX)
            local w = math.max(rail.AbsoluteSize.X, 1)
            local rel = math.clamp((absX - rail.AbsolutePosition.X) / w, 0, 1)
            api:Set(minV + rel * (maxV - minV), false, true)
        end
        function api:Get() return cur end

        valBox.Focused:Connect(function()
            tween(valStroke, FAST_TWEEN, { Color = win.Theme.Accent, Transparency = 0.05 })
        end)
        valBox.FocusLost:Connect(function()
            tween(valStroke, FAST_TWEEN, { Color = win.Theme.Border, Transparency = 0.6 })
            local typed = tonumber(valBox.Text)
            if typed then
                api:Set(typed, false, false)
            else
                valBox.Text = formatStep(cur)
            end
        end)

        hitArea.MouseEnter:Connect(function() api._setKnobActive(true) end)
        hitArea.MouseLeave:Connect(function()
            if win.ActiveSlider ~= api then api._setKnobActive(false) end
        end)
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
        local row = make("Frame", {
            Size = UDim2.new(1, 0, 0, 40),
            LayoutOrder = nextOrderFn(),
            Parent = parentList,
        })
        round(row, 8)
        local lbl = make("TextLabel", {
            Text = tostring(iOpts.Title or "Input"),
            Font = Enum.Font.BuilderSansMedium,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Position = UDim2.new(0, 10, 0, 0),
            Size = UDim2.new(0.46, -10, 1, 0),
            BackgroundTransparency = 1,
            Parent = row,
        })
        local boxWrap = make("Frame", {
            Size = UDim2.new(0.52, -14, 0, 26),
            Position = UDim2.new(1, -10, 0.5, 0),
            AnchorPoint = Vector2.new(1, 0.5),
            Parent = row,
        })
        round(boxWrap, 6)
        local boxStroke = make("UIStroke", { Thickness = 1, Transparency = 0.45, Parent = boxWrap })
        local box = make("TextBox", {
            Size = UDim2.new(1, -12, 1, 0),
            Position = UDim2.fromOffset(6, 0),
            BackgroundTransparency = 1,
            Font = Enum.Font.BuilderSans,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ClearTextOnFocus = false,
            Text = cur,
            PlaceholderText = tostring(iOpts.Placeholder or ""),
            Parent = boxWrap,
        })
        bindTheme(function(t)
            row.BackgroundColor3 = t.Row
            row.BackgroundTransparency = surfaceAlpha(0.10)
            lbl.TextColor3 = t.Text
            boxWrap.BackgroundColor3 = t.Card
            boxStroke.Color = t.Border
            box.TextColor3 = t.Text
            box.PlaceholderColor3 = t.Muted
        end)
        box.Focused:Connect(function()
            tween(boxStroke, FAST_TWEEN, { Color = win.Theme.Accent, Transparency = 0.05 })
        end)
        box.FocusLost:Connect(function()
            tween(boxStroke, FAST_TWEEN, { Color = win.Theme.Border, Transparency = 0.45 })
            cur = box.Text
            if iOpts.Callback then
                task.spawn(pcall, iOpts.Callback, cur)
            end
        end)
        local api = {}
        function api:Set(txt, silent)
            cur = tostring(txt or "")
            box.Text = cur
            if not silent and iOpts.Callback then
                task.spawn(pcall, iOpts.Callback, cur)
            end
        end
        function api:Get() return cur end
        registerSearch(iOpts.Title, row)
        return api
    end

    function container:Keybind(kOpts)
        kOpts = kOpts or {}
        local curName = tostring(kOpts.Value or "RightShift")
        local row = make("Frame", {
            Size = UDim2.new(1, 0, 0, 38),
            LayoutOrder = nextOrderFn(),
            Parent = parentList,
        })
        round(row, 8)
        local lbl = make("TextLabel", {
            Text = tostring(kOpts.Title or "Keybind"),
            Font = Enum.Font.BuilderSansMedium,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Position = UDim2.new(0, 10, 0, 0),
            Size = UDim2.new(1, -108, 1, 0),
            BackgroundTransparency = 1,
            Parent = row,
        })
        local pill = make("TextButton", {
            Size = UDim2.fromOffset(88, 24),
            Position = UDim2.new(1, -10, 0.5, 0),
            AnchorPoint = Vector2.new(1, 0.5),
            Text = curName,
            Font = Enum.Font.BuilderSansMedium,
            TextSize = 11,
            AutoButtonColor = false,
            Parent = row,
        })
        round(pill, 6)
        local pillStroke = make("UIStroke", { Thickness = 1, Transparency = 0.5, Parent = pill })
        bindTheme(function(t)
            row.BackgroundColor3 = t.Row
            row.BackgroundTransparency = surfaceAlpha(0.10)
            lbl.TextColor3 = t.Text
            pill.BackgroundColor3 = t.Card
            pill.TextColor3 = t.Accent
            pillStroke.Color = t.Border
        end)
        local api = { Value = curName, KeyCode = Enum.KeyCode[curName], OnPress = kOpts.OnPress }
        table.insert(win.Keybinds, api)
        function api:Set(keyName, silent)
            curName = tostring(keyName or "None")
            self.Value = curName
            self.KeyCode = Enum.KeyCode[curName]
            pill.Text = curName
            tween(pillStroke, FAST_TWEEN, { Color = win.Theme.Border, Transparency = 0.5 })
            if not silent and kOpts.Callback then
                task.spawn(pcall, kOpts.Callback, curName)
            end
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
            if tostring(v) == tostring(selected) then
                selectedIdx = i
                break
            end
        end

        local row = make("Frame", {
            Size = UDim2.new(1, 0, 0, 62),
            LayoutOrder = nextOrderFn(),
            Parent = parentList,
        })
        round(row, 8)
        local lbl = make("TextLabel", {
            Text = tostring(sgOpts.Title or "Mode"),
            Font = Enum.Font.BuilderSansMedium,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            Position = UDim2.new(0, 10, 0, 6),
            Size = UDim2.new(1, -20, 0, 16),
            BackgroundTransparency = 1,
            Parent = row,
        })
        local track = make("Frame", {
            Size = UDim2.new(1, -16, 0, 28),
            Position = UDim2.new(0, 8, 0, 27),
            Parent = row,
        })
        round(track, 7)
        local trackStroke = make("UIStroke", { Thickness = 1, Transparency = 0.65, Parent = track })

        local activePill = make("Frame", {
            Size = UDim2.new(1 / nOpts, -4, 1, -4),
            Position = UDim2.new((selectedIdx - 1) / nOpts, 2, 0, 2),
            ZIndex = 1,
            Parent = track,
        })
        round(activePill, 5)

        local segBtns = {}
        local function paintSeg(animated)
            local t = win.Theme
            row.BackgroundColor3 = t.Row
            row.BackgroundTransparency = surfaceAlpha(0.10)
            lbl.TextColor3 = t.Text
            track.BackgroundColor3 = t.Card
            trackStroke.Color = t.Border
            activePill.BackgroundColor3 = t.AccentSoft
            local targetPos = UDim2.new((selectedIdx - 1) / nOpts, 2, 0, 2)
            if animated then
                tween(activePill, FAST_TWEEN, { Position = targetPos })
            else
                activePill.Position = targetPos
            end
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
                Font = Enum.Font.BuilderSansMedium,
                TextSize = 11,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Text = sVal,
                AutoButtonColor = false,
                ZIndex = 2,
                Parent = track,
            })
            segBtns[i] = b
            b.Activated:Connect(function()
                api:Select(sVal, false)
            end)
        end

        function api:Select(nextVal, silent)
            local nextStr = tostring(nextVal or values[1])
            for i, v in ipairs(values) do
                if tostring(v) == nextStr then
                    selectedIdx = i
                    selected = v
                    break
                end
            end
            paintSeg(true)
            if not silent and sgOpts.Callback then
                task.spawn(pcall, sgOpts.Callback, selected)
            end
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

        local wrap = make("Frame", {
            Size = UDim2.new(1, 0, 0, 38),
            ClipsDescendants = true,
            LayoutOrder = nextOrderFn(),
            Parent = parentList,
        })
        round(wrap, 8)
        local wrapStroke = make("UIStroke", { Thickness = 1, Transparency = 0.85, Parent = wrap })
        local header = make("TextButton", {
            Size = UDim2.new(1, 0, 0, 38),
            Text = "",
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            Parent = wrap,
        })
        local lbl = make("TextLabel", {
            Text = tostring(dOpts.Title or "Select"),
            Font = Enum.Font.BuilderSansMedium,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Position = UDim2.new(0, 10, 0, 0),
            Size = UDim2.new(0.48, -10, 1, 0),
            BackgroundTransparency = 1,
            Parent = header,
        })
        local curLbl = make("TextLabel", {
            Text = "",
            Font = Enum.Font.BuilderSans,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Right,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Position = UDim2.new(1, -28, 0, 0),
            AnchorPoint = Vector2.new(1, 0),
            Size = UDim2.new(0.5, -24, 1, 0),
            BackgroundTransparency = 1,
            Parent = header,
        })
        local chev = make("ImageLabel", {
            Size = UDim2.fromOffset(14, 14),
            Position = UDim2.new(1, -10, 0.5, 0),
            AnchorPoint = Vector2.new(1, 0.5),
            BackgroundTransparency = 1,
            ScaleType = Enum.ScaleType.Fit,
            Parent = header,
        })
        local bodyList = make("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Position = UDim2.fromOffset(0, 38),
            BackgroundTransparency = 1,
            Parent = wrap,
        })
        pad(bodyList, 8, 8, 2, 8)
        make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4), Parent = bodyList })

        local optListH = math.max(30, math.min(#values * 29, 132))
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
        make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3), Parent = optScroll })

        local isOpen = false
        local builtRows = false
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
            for vKey, info in pairs(rowButtons) do
                local on = if multi then selectedSet[vKey] == true else (selectedSingle == vKey)
                local targetBg = if on then t.AccentSoft else t.Card
                info.Bar.BackgroundColor3 = t.Accent
                if animated then
                    tween(info.Btn, FAST_TWEEN, { BackgroundColor3 = targetBg })
                    tween(info.Bar, FAST_TWEEN, { BackgroundTransparency = if on then 0 else 1 })
                else
                    info.Btn.BackgroundColor3 = targetBg
                    info.Bar.BackgroundTransparency = if on then 0 else 1
                end
                info.Lbl.TextColor3 = if on then t.Text else t.Muted
            end
        end

        bindTheme(function(t)
            wrap.BackgroundColor3 = t.Row
            wrap.BackgroundTransparency = surfaceAlpha(0.10)
            wrapStroke.Color = if isOpen then t.Accent else t.Border
            lbl.TextColor3 = t.Text
            curLbl.TextColor3 = t.Accent
            chev.ImageColor3 = t.Muted
            optScroll.ScrollBarImageColor3 = t.Border
            if searchBox and searchBox.Parent then
                searchBox.BackgroundColor3 = t.Card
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
                    Size = UDim2.new(1, 0, 0, 26),
                    BackgroundColor3 = win.Theme.Card,
                    TextColor3 = win.Theme.Text,
                    PlaceholderColor3 = win.Theme.Muted,
                    PlaceholderText = "Filter options",
                    Font = Enum.Font.BuilderSans,
                    TextSize = 12,
                    ClearTextOnFocus = false,
                    Text = "",
                    LayoutOrder = 1,
                    Parent = bodyList,
                })
                round(searchBox, 6)
                pad(searchBox, 8, 8, 0, 0)
                searchBox:GetPropertyChangedSignal("Text"):Connect(function()
                    local q = string.lower(searchBox.Text or "")
                    for _, info in pairs(rowButtons) do
                        info.Btn.Visible = (q == "" or string.find(info.Lower, q, 1, true) ~= nil)
                    end
                end)
            end
            for idx, val in ipairs(values) do
                local sVal = tostring(val)
                local ob = make("TextButton", {
                    Size = UDim2.new(1, 0, 0, 26),
                    Text = "",
                    AutoButtonColor = false,
                    LayoutOrder = idx,
                    Parent = optScroll,
                })
                round(ob, 6)
                local obBar = make("Frame", {
                    Size = UDim2.fromOffset(3, 14),
                    Position = UDim2.new(0, 4, 0.5, 0),
                    AnchorPoint = Vector2.new(0, 0.5),
                    BorderSizePixel = 0,
                    BackgroundTransparency = 1,
                    Parent = ob,
                })
                round(obBar, 2)
                local ol = make("TextLabel", {
                    Text = sVal,
                    Font = Enum.Font.BuilderSans,
                    TextSize = 12,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Position = UDim2.fromOffset(12, 0),
                    Size = UDim2.new(1, -20, 1, 0),
                    BackgroundTransparency = 1,
                    Parent = ob,
                })
                rowButtons[sVal] = { Btn = ob, Lbl = ol, Bar = obBar, Lower = string.lower(sVal) }
                ob.MouseEnter:Connect(function()
                    local on = if multi then selectedSet[sVal] == true else (selectedSingle == sVal)
                    if not on then tween(ob, FAST_TWEEN, { BackgroundColor3 = win.Theme.RowHover }) end
                end)
                ob.MouseLeave:Connect(function()
                    local on = if multi then selectedSet[sVal] == true else (selectedSingle == sVal)
                    tween(ob, FAST_TWEEN, { BackgroundColor3 = if on then win.Theme.AccentSoft else win.Theme.Card })
                end)
                ob.Activated:Connect(function()
                    if multi then
                        selectedSet[sVal] = not selectedSet[sVal] or nil
                        local arr = {}
                        for k, flag in pairs(selectedSet) do
                            if flag then table.insert(arr, k) end
                        end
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
            tween(wrap, FAST_TWEEN, { Size = UDim2.new(1, 0, 0, 38) })
            tween(chev, FAST_TWEEN, { Rotation = 0 })
            tween(wrapStroke, FAST_TWEEN, { Color = win.Theme.Border, Transparency = 0.85 })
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
                if not silent and dOpts.Callback then
                    task.spawn(pcall, dOpts.Callback, selectedSingle)
                end
            end
        end
        api.Set = api.Select

        header.MouseEnter:Connect(function()
            if not isOpen then tween(wrapStroke, FAST_TWEEN, { Transparency = 0.45 }) end
        end)
        header.MouseLeave:Connect(function()
            if not isOpen then tween(wrapStroke, FAST_TWEEN, { Transparency = 0.85 }) end
        end)
        header.Activated:Connect(function()
            if isOpen then
                api:Close()
            else
                for _, other in ipairs(win.OpenDropdowns) do
                    if other ~= api then pcall(other.Close, other) end
                end
                buildRowsLazy()
                isOpen = true
                local extra = optListH + 12 + (if searchBox then 32 else 0)
                tween(wrap, MED_TWEEN, { Size = UDim2.new(1, 0, 0, 38 + extra) })
                tween(chev, FAST_TWEEN, { Rotation = 180 })
                tween(wrapStroke, FAST_TWEEN, { Color = win.Theme.Accent, Transparency = 0.32 })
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
    round(card, 11)
    local cardStroke = make("UIStroke", { Thickness = 1, Transparency = 0.48, Parent = card })
    make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Parent = card })

    local hdr = make("TextButton", {
        Size = UDim2.new(1, 0, 0, 36),
        Text = "",
        BackgroundTransparency = 1,
        AutoButtonColor = false,
        LayoutOrder = 1,
        Parent = card,
    })
    local hdrAccentDot = make("Frame", {
        Size = UDim2.fromOffset(6, 6),
        Position = UDim2.new(0, 12, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        Parent = hdr,
    })
    round(hdrAccentDot, 3)
    local hTitle = make("TextLabel", {
        Text = tostring(sOpts.Title or "Section"),
        Font = Enum.Font.BuilderSansBold,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Position = UDim2.new(0, 25, 0, 0),
        Size = UDim2.new(1, -52, 1, 0),
        BackgroundTransparency = 1,
        Parent = hdr,
    })
    local hChev = make("ImageLabel", {
        Size = UDim2.fromOffset(14, 14),
        Position = UDim2.new(1, -12, 0.5, 0),
        AnchorPoint = Vector2.new(1, 0.5),
        BackgroundTransparency = 1,
        ScaleType = Enum.ScaleType.Fit,
        Rotation = if opened then 180 else 0,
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
    pad(secBody, 10, 10, 2, 10)
    local bodyLayout = make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6), Parent = secBody })

    bindTheme(function(t)
        card.BackgroundColor3 = t.Card
        card.BackgroundTransparency = surfaceAlpha(0.06)
        cardStroke.Color = t.Border
        hdrAccentDot.BackgroundColor3 = t.Accent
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
            local targetH = math.max(24, bodyLayout.AbsoluteContentSize.Y / s + 12)
            tween(secBody, FAST_TWEEN, { Size = UDim2.new(1, 0, 0, targetH) })
            task.delay(0.19, function()
                if animSeq == seq and opened and secBody.Parent then
                    secBody.Size = UDim2.new(1, 0, 0, 0)
                    secBody.AutomaticSize = Enum.AutomaticSize.Y
                end
            end)
        else
            local curH = math.max(secBody.AbsoluteSize.Y / s, bodyLayout.AbsoluteContentSize.Y / s + 12)
            secBody.AutomaticSize = Enum.AutomaticSize.None
            secBody.Size = UDim2.new(1, 0, 0, curH)
            tween(secBody, FAST_TWEEN, { Size = UDim2.new(1, 0, 0, 0) })
            task.delay(0.19, function()
                if animSeq == seq and not opened and secBody.Parent then
                    secBody.Visible = false
                end
            end)
        end
    end

    hdr.MouseEnter:Connect(function()
        tween(cardStroke, FAST_TWEEN, { Transparency = 0.22, Color = win.Theme.Accent })
    end)
    hdr.MouseLeave:Connect(function()
        tween(cardStroke, FAST_TWEEN, { Transparency = 0.48, Color = win.Theme.Border })
    end)
    hdr.Activated:Connect(function()
        setOpened(not opened, false)
    end)

    local childOrder = 0
    return createContainerBuilder(ctx, secBody, function()
        childOrder += 1
        return childOrder
    end, {
        TabObj = tabObj,
        TabTitle = tabTitle,
        SecTitle = sOpts.Title or "Section",
        OpenSection = function()
            if not opened then setOpened(true, true) end
        end,
    })
end

function VxnqrUI.CreateWindow(opts)
    opts = opts or {}
    local Icons = opts.Icons
    local repoBase = opts.RepoBase or ""
    local theme = VxnqrUI.Themes[opts.Theme or "GlassCyan"] or VxnqrUI.Themes.GlassCyan
    local opacity = math.clamp(opts.Opacity or 88, 40, 100)
    local transparent = opts.Transparent ~= false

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
        if not win.Transparent then return 0.02 end
        local base = math.clamp((100 - win.Opacity) / 100, 0.03, 0.55)
        return math.clamp(base + (offset or 0), 0.04, 0.72)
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
    local winW = math.clamp(vp.X - 28, 440, 790)
    local winH = math.clamp(vp.Y - 78, 370, 548)
    local sideW = if isNarrow then 148 else 192

    local main = make("Frame", {
        Name = "Main",
        Size = UDim2.fromOffset(winW, winH),
        Position = UDim2.fromScale(0.5, 0.5),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Active = true,
        ClipsDescendants = true,
        Parent = gui,
    })
    round(main, 15)
    local mainStroke = make("UIStroke", { Thickness = 1.25, Transparency = 0.25, Parent = main })
    local strokeGrad = make("UIGradient", { Parent = mainStroke })
    local mainScale = make("UIScale", { Scale = 0.88, Parent = main })
    win.MainFrame = main

    bindTheme(function(t)
        main.BackgroundColor3 = t.Bg
        main.BackgroundTransparency = surfaceAlpha(0.02)
        mainStroke.Color = t.Border
        strokeGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, t.Border),
            ColorSequenceKeypoint.new(0.5, t.Accent),
            ColorSequenceKeypoint.new(1, t.Border),
        })
    end)

    -- Sweeping top accent line
    local topGloss = make("Frame", {
        Name = "TopGloss",
        Size = UDim2.new(1, 0, 0, 2),
        BorderSizePixel = 0,
        BackgroundColor3 = Color3.new(1, 1, 1),
        ZIndex = 8,
        Parent = main,
    })
    local glossGrad = make("UIGradient", {
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.85),
            NumberSequenceKeypoint.new(0.5, 0.05),
            NumberSequenceKeypoint.new(1, 0.85),
        }),
        Offset = Vector2.new(-0.8, 0),
        Parent = topGloss,
    })
    bindTheme(function(t)
        glossGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, t.AccentSoft),
            ColorSequenceKeypoint.new(0.5, t.Accent),
            ColorSequenceKeypoint.new(1, t.AccentSoft),
        })
    end)

    -- Topbar (clean 3-zone header: Brand+Pill | Command Search | Quick Actions)
    local topbarH = 52
    local topbar = make("Frame", {
        Name = "Topbar",
        Size = UDim2.new(1, 0, 0, topbarH),
        BackgroundTransparency = 1,
        Active = true,
        ZIndex = 6,
        Parent = main,
    })
    local topSep = make("Frame", {
        Size = UDim2.new(1, 0, 0, 1),
        Position = UDim2.new(0, 0, 1, -1),
        BorderSizePixel = 0,
        BackgroundTransparency = 0.5,
        Parent = topbar,
    })
    bindTheme(function(t) topSep.BackgroundColor3 = t.Border end)

    local searchW = if isNarrow then 120 else 210
    local brandRow = make("Frame", {
        Size = UDim2.new(1, -(searchW + 154), 1, 0),
        ClipsDescendants = true,
        BackgroundTransparency = 1,
        Parent = topbar,
    })
    pad(brandRow, 12, 6, 0, 0)
    make("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 9),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = brandRow,
    })

    -- Brand Emblem shows VXNQR Anime PFP Logo (fallback to icon if unavailable)
    local logoWrap = make("Frame", {
        Size = UDim2.fromOffset(30, 30),
        LayoutOrder = 1,
        Parent = brandRow,
    })
    round(logoWrap, 15)
    local logoRing = make("UIStroke", { Thickness = 1.4, Transparency = 0.15, Parent = logoWrap })
    local logoImg = make("ImageLabel", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        ScaleType = Enum.ScaleType.Crop,
        Parent = logoWrap,
    })
    round(logoImg, 15)
    local logoFallbackIcon = make("ImageLabel", {
        Size = UDim2.fromOffset(16, 16),
        Position = UDim2.fromScale(0.5, 0.5),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        ScaleType = Enum.ScaleType.Fit,
        Parent = logoWrap,
    })
    bindTheme(function(t)
        logoWrap.BackgroundColor3 = t.AccentSoft
        logoRing.Color = t.Accent
        logoFallbackIcon.ImageColor3 = t.Text
    end)
    applyIcon(Icons, logoFallbackIcon, opts.Icon or "crosshair", repoBase, theme.Text)

    local titleLbl = make("TextLabel", {
        Text = win.Title,
        Font = Enum.Font.BuilderSansBold,
        TextSize = 15,
        AutomaticSize = Enum.AutomaticSize.XY,
        BackgroundTransparency = 1,
        LayoutOrder = 2,
        Parent = brandRow,
    })
    bindTheme(function(t) titleLbl.TextColor3 = t.Text end)

    local tagPill = make("Frame", {
        Size = UDim2.fromOffset(0, 22),
        AutomaticSize = Enum.AutomaticSize.X,
        Visible = winW >= 560,
        LayoutOrder = 3,
        Parent = brandRow,
    })
    round(tagPill, 11)
    pad(tagPill, 9, 9, 0, 0)
    local tagStroke = make("UIStroke", { Thickness = 1, Transparency = 0.45, Parent = tagPill })
    local tagLbl = make("TextLabel", {
        Text = opts.TagText or win.Author,
        Font = Enum.Font.BuilderSansMedium,
        TextSize = 11,
        AutomaticSize = Enum.AutomaticSize.XY,
        Size = UDim2.fromScale(0, 1),
        BackgroundTransparency = 1,
        Parent = tagPill,
    })
    bindTheme(function(t)
        tagPill.BackgroundColor3 = t.Row
        tagPill.BackgroundTransparency = surfaceAlpha(0.08)
        tagStroke.Color = t.Accent
        tagLbl.TextColor3 = t.Accent
    end)

    -- Center Global Search Input
    local searchWrap = make("Frame", {
        Size = UDim2.fromOffset(searchW, 30),
        Position = UDim2.new(1, -142, 0.5, 0),
        AnchorPoint = Vector2.new(1, 0.5),
        Parent = topbar,
    })
    round(searchWrap, 8)
    local searchStroke = make("UIStroke", { Thickness = 1, Transparency = 0.48, Parent = searchWrap })
    local searchIc = make("ImageLabel", {
        Size = UDim2.fromOffset(13, 13),
        Position = UDim2.new(0, 9, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundTransparency = 1,
        ScaleType = Enum.ScaleType.Fit,
        Parent = searchWrap,
    })
    local searchBox = make("TextBox", {
        Size = UDim2.new(1, -46, 1, 0),
        Position = UDim2.fromOffset(27, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.BuilderSans,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        Text = "",
        PlaceholderText = "Search features",
        Parent = searchWrap,
    })
    local searchClear = make("TextButton", {
        Size = UDim2.fromOffset(18, 18),
        Position = UDim2.new(1, -6, 0.5, 0),
        AnchorPoint = Vector2.new(1, 0.5),
        BackgroundTransparency = 1,
        Font = Enum.Font.BuilderSansBold,
        TextSize = 11,
        Text = "X",
        Visible = false,
        Parent = searchWrap,
    })
    bindTheme(function(t)
        searchWrap.BackgroundColor3 = t.Card
        searchWrap.BackgroundTransparency = surfaceAlpha(0.05)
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
            Size = UDim2.fromOffset(28, 28),
            Text = "",
            AutoButtonColor = false,
            LayoutOrder = order,
            Parent = ctrlRow,
        })
        round(btn, 8)
        local bScale = make("UIScale", { Scale = 1, Parent = btn })
        local bStroke = make("UIStroke", { Thickness = 1, Transparency = 0.85, Parent = btn })
        local ic = make("ImageLabel", {
            Size = UDim2.fromOffset(14, 14),
            Position = UDim2.fromScale(0.5, 0.5),
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundTransparency = 1,
            ScaleType = Enum.ScaleType.Fit,
            Parent = btn,
        })
        bindTheme(function(t)
            btn.BackgroundColor3 = t.Row
            btn.BackgroundTransparency = surfaceAlpha(0.14)
            bStroke.Color = if hoverColorFn then hoverColorFn(t) else t.Accent
            ic.ImageColor3 = t.Text
        end)
        applyIcon(Icons, ic, iconName, repoBase, win.Theme.Text)
        btn.MouseEnter:Connect(function()
            local hc = if hoverColorFn then hoverColorFn(win.Theme) else win.Theme.RowHover
            tween(btn, FAST_TWEEN, { BackgroundColor3 = hc, BackgroundTransparency = surfaceAlpha(0) })
            tween(bStroke, FAST_TWEEN, { Transparency = 0.25 })
            tween(bScale, FAST_TWEEN, { Scale = 1.06 })
        end)
        btn.MouseLeave:Connect(function()
            tween(btn, FAST_TWEEN, { BackgroundColor3 = win.Theme.Row, BackgroundTransparency = surfaceAlpha(0.14) })
            tween(bStroke, FAST_TWEEN, { Transparency = 0.85 })
            tween(bScale, FAST_TWEEN, { Scale = 1 })
        end)
        btn.Activated:Connect(function()
            tween(bScale, MICRO_TWEEN, { Scale = 0.90 })
            task.delay(0.10, function() tween(bScale, POP_TWEEN, { Scale = 1 }) end)
            if tipCallback then tipCallback() end
        end)
        return btn
    end

    makeTopBtn("sparkles", 1, function(t) return t.AccentSoft end, function() win:ToggleTransparency(not win.Transparent) end)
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
        Size = UDim2.fromOffset(math.max(260, searchW + 70), 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Position = UDim2.new(1, -142, 0, topbarH + 4),
        AnchorPoint = Vector2.new(1, 0),
        Visible = false,
        ClipsDescendants = true,
        ZIndex = 42,
        Parent = main,
    })
    round(searchOverlay, 10)
    local sOvStroke = make("UIStroke", { Thickness = 1.2, Transparency = 0.25, Parent = searchOverlay })
    pad(searchOverlay, 6, 6, 6, 6)
    make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4), Parent = searchOverlay })
    bindTheme(function(t)
        searchOverlay.BackgroundColor3 = t.Card
        searchOverlay.BackgroundTransparency = 0.03
        sOvStroke.Color = t.Accent
    end)

    -- Body Container
    local body = make("Frame", {
        Name = "Body",
        Size = UDim2.new(1, 0, 1, -topbarH),
        Position = UDim2.new(0, 0, 0, topbarH),
        BackgroundTransparency = 1,
        Parent = main,
    })

    -- Categorized Sidebar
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
        BackgroundTransparency = 0.5,
        Parent = sidebar,
    })
    bindTheme(function(t)
        sidebar.BackgroundColor3 = t.Sidebar
        sidebar.BackgroundTransparency = surfaceAlpha(0.06)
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

    local tabIndicator = make("Frame", {
        Name = "TabIndicator",
        Size = UDim2.fromOffset(3, 20),
        Position = UDim2.fromOffset(6, 14),
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 6,
        Parent = sidebar,
    })
    round(tabIndicator, 2)
    bindTheme(function(t) tabIndicator.BackgroundColor3 = t.Accent end)

    local function syncTabIndicator(animated)
        local target = win.CurrentTab
        if not (target and target.Btn.Parent and sidebar.Parent) then return end
        local s = math.max(mainScale.Scale, 0.25)
        local relY = (target.Btn.AbsolutePosition.Y - sidebar.AbsolutePosition.Y) / s + (target.Btn.AbsoluteSize.Y / s - 20) / 2
        local clampedY = math.clamp(math.floor(relY), 6, math.max(6, sidebar.AbsoluteSize.Y / s - profileH - 22))
        tabIndicator.Visible = true
        if animated then
            tween(tabIndicator, FAST_TWEEN, { Size = UDim2.fromOffset(4, 26), Position = UDim2.fromOffset(6, clampedY - 3) })
            task.delay(0.14, function()
                if not win.Destroyed and win.CurrentTab == target then
                    tween(tabIndicator, FAST_TWEEN, { Size = UDim2.fromOffset(3, 20), Position = UDim2.fromOffset(6, clampedY) })
                end
            end)
        else
            tabIndicator.Size = UDim2.fromOffset(3, 20)
            tabIndicator.Position = UDim2.fromOffset(6, clampedY)
        end
    end
    track(tabScroll:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
        syncTabIndicator(false)
    end))

    -- Bottom-Left User Profile Card (Always displays the Roblox Player's Avatar, NOT Hub Logo!)
    local profileCard = make("Frame", {
        Name = "ProfileCard",
        Size = UDim2.new(1, -16, 0, profileH - 8),
        Position = UDim2.new(0, 8, 1, -8),
        AnchorPoint = Vector2.new(0, 1),
        Parent = sidebar,
    })
    round(profileCard, 10)
    local profileStroke = make("UIStroke", { Thickness = 1, Transparency = 0.55, Parent = profileCard })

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
    local avatarStroke = make("UIStroke", { Thickness = 1.2, Transparency = 0.25, Parent = avatarImg })

    local statusDot = make("Frame", {
        Size = UDim2.fromOffset(9, 9),
        Position = UDim2.new(0, 34, 0.5, 11),
        AnchorPoint = Vector2.new(0.5, 0.5),
        ZIndex = 3,
        Parent = profileCard,
    })
    round(statusDot, 5)
    local statusDotStroke = make("UIStroke", { Thickness = 1.5, Parent = statusDot })

    local lp = Players.LocalPlayer
    local dispLbl = make("TextLabel", {
        Size = UDim2.new(1, -50, 0, 16),
        Position = UDim2.new(0, 48, 0, 9),
        BackgroundTransparency = 1,
        Font = Enum.Font.BuilderSansMedium,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = if lp then lp.DisplayName else "Player",
        Parent = profileCard,
    })
    local userLbl = make("TextLabel", {
        Size = UDim2.new(1, -50, 0, 14),
        Position = UDim2.new(0, 48, 0, 26),
        BackgroundTransparency = 1,
        Font = Enum.Font.BuilderSans,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = if lp then ("@" .. lp.Name) else "@player",
        Parent = profileCard,
    })
    bindTheme(function(t)
        profileCard.BackgroundColor3 = t.Card
        profileCard.BackgroundTransparency = surfaceAlpha(0.10)
        profileStroke.Color = t.Border
        avatarImg.BackgroundColor3 = t.Row
        avatarStroke.Color = t.Accent
        statusDot.BackgroundColor3 = t.Success
        statusDotStroke.Color = t.Card
        dispLbl.TextColor3 = t.Text
        userLbl.TextColor3 = t.Muted
    end)

    -- Page Container
    local pageContainer = make("Frame", {
        Name = "Pages",
        Size = UDim2.new(1, -sideW, 1, 0),
        Position = UDim2.new(0, sideW, 0, 0),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Parent = body,
    })

    -- Floating Reopen Pill (Displays VXNQR Anime PFP Logo)
    local insetY = GuiService:GetGuiInset().Y
    local openBtn = make("TextButton", {
        Name = "VxnqrOpenPill",
        Size = UDim2.fromOffset(156, 38),
        Position = if vp.X >= 900 then UDim2.new(0, 392, 0, insetY + 10) else UDim2.new(1, -166, 0, insetY + 10),
        Text = "",
        AutoButtonColor = false,
        Visible = false,
        Active = true,
        ZIndex = 20,
        Parent = gui,
    })
    round(openBtn, 19)
    local openScale = make("UIScale", { Scale = 1, Parent = openBtn })
    local openStroke = make("UIStroke", { Thickness = 1.4, Transparency = 0.22, Parent = openBtn })
    local openPfpRing = make("Frame", {
        Size = UDim2.fromOffset(26, 26),
        Position = UDim2.new(0, 6, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundColor3 = Color3.new(1, 1, 1),
        Parent = openBtn,
    })
    round(openPfpRing, 13)
    local openRingGrad = make("UIGradient", { Parent = openPfpRing })
    local openPfp = make("ImageLabel", {
        Size = UDim2.fromOffset(22, 22),
        Position = UDim2.fromScale(0.5, 0.5),
        AnchorPoint = Vector2.new(0.5, 0.5),
        ScaleType = Enum.ScaleType.Crop,
        BackgroundTransparency = 1,
        Parent = openPfpRing,
    })
    round(openPfp, 11)
    local openText = make("TextLabel", {
        Size = UDim2.new(1, -44, 1, 0),
        Position = UDim2.new(0, 39, 0, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.BuilderSansBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = win.Title,
        Parent = openBtn,
    })
    bindTheme(function(t)
        openBtn.BackgroundColor3 = t.Bg
        openBtn.BackgroundTransparency = surfaceAlpha(0.06)
        openStroke.Color = t.Accent
        openPfpRing.BackgroundColor3 = t.Row
        openText.TextColor3 = t.Text
        openRingGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, t.Accent),
            ColorSequenceKeypoint.new(1, t.AccentSoft),
        })
    end)

    openBtn.MouseEnter:Connect(function()
        tween(openScale, FAST_TWEEN, { Scale = 1.05 })
        tween(openBtn, FAST_TWEEN, { BackgroundTransparency = surfaceAlpha(0) })
    end)
    openBtn.MouseLeave:Connect(function()
        tween(openScale, FAST_TWEEN, { Scale = 1 })
        tween(openBtn, FAST_TWEEN, { BackgroundTransparency = surfaceAlpha(0.06) })
    end)

    -- Shared single RenderStepped loop for ambient shimmer/ring rotation
    local tStart = os.clock()
    track(RunService.RenderStepped:Connect(function()
        if win.Destroyed or not gui.Parent then return end
        local elapsed = os.clock() - tStart
        if main.Visible then
            glossGrad.Offset = Vector2.new(-1 + ((elapsed * 0.48) % 2), 0)
            strokeGrad.Rotation = (elapsed * 32) % 360
        end
        if openBtn.Visible then
            openRingGrad.Rotation = (elapsed * 140) % 360
        end
    end))

    -- Load Hub Anime Logo (Topbar + Open Pill) & Player Roblox Avatar (ProfileCard) separately!
    task.spawn(function()
        if not Icons then return end
        local logoId, okLogo = if type(Icons.ResolveHubLogo) == "function"
            then Icons.ResolveHubLogo(win.PfpPath, win.RepoBase)
            else Icons.ResolveAvatar(win.PfpPath, win.RepoBase)
        if okLogo and type(logoId) == "string" and logoId ~= "" then
            logoImg.Image = logoId
            logoFallbackIcon.Visible = false
            openPfp.Image = logoId
        end
        local playerId = if type(Icons.ResolvePlayerAvatar) == "function"
            then Icons.ResolvePlayerAvatar()
            else Icons.InstantAvatarFallback()
        if type(playerId) == "string" and playerId ~= "" and avatarImg.Parent then
            avatarImg.Image = playerId
        end
    end)

    -- Command Search Wiring
    local searchRowBtns = {}
    local function refreshSearchOverlay()
        for _, child in ipairs(searchRowBtns) do
            if child and child.Parent then child:Destroy() end
        end
        table.clear(searchRowBtns)
        local q = string.lower(string.match(searchBox.Text or "", "^%s*(.-)%s*$") or "")
        searchClear.Visible = q ~= ""
        if q == "" then
            searchOverlay.Visible = false
            return
        end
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
                make("TextLabel", {
                    Text = item.Title,
                    Font = Enum.Font.BuilderSansMedium,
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
                make("TextLabel", {
                    Text = item.TabTitle .. (if item.SecTitle ~= "" then ("  >  " .. item.SecTitle) else ""),
                    Font = Enum.Font.BuilderSans,
                    TextSize = 10,
                    TextColor3 = t.Accent,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Position = UDim2.fromOffset(10, 18),
                    Size = UDim2.new(1, -20, 0, 13),
                    BackgroundTransparency = 1,
                    ZIndex = 44,
                    Parent = rb,
                })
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
                            local hl = make("UIStroke", { Thickness = 1.6, Color = win.Theme.Accent, Transparency = 0, Parent = item.RowFrame })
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
                Font = Enum.Font.BuilderSans,
                TextSize = 12,
                TextColor3 = t.Muted,
                Size = UDim2.new(1, 0, 0, 28),
                BackgroundTransparency = 1,
                ZIndex = 43,
                Parent = searchOverlay,
            })
            table.insert(searchRowBtns, emptyLbl)
        end
        searchOverlay.Visible = true
    end

    searchBox.Focused:Connect(function()
        tween(searchStroke, FAST_TWEEN, { Color = win.Theme.Accent, Transparency = 0.05 })
        refreshSearchOverlay()
    end)
    searchBox.FocusLost:Connect(function()
        tween(searchStroke, FAST_TWEEN, { Color = win.Theme.Border, Transparency = 0.48 })
        task.delay(0.16, function()
            if not searchBox:IsFocused() and searchBox.Text == "" then
                searchOverlay.Visible = false
            end
        end)
    end)
    searchBox:GetPropertyChangedSignal("Text"):Connect(refreshSearchOverlay)
    searchClear.Activated:Connect(function()
        searchBox.Text = ""
        searchOverlay.Visible = false
    end)

    -- Dragging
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
                targetFrame.Position = UDim2.new(
                    startPos.X.Scale, startPos.X.Offset + delta.X,
                    startPos.Y.Scale, startPos.Y.Offset + delta.Y
                )
            end
        end))
        track(UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end))
        return function() return movedDist < 6 end
    end
    makeDraggable(topbar, main)
    local isOpenPillClick = makeDraggable(openBtn, openBtn)

    -- Shared Input handlers for sliders + keybinds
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
            if kb.KeyCode and input.KeyCode == kb.KeyCode and kb.OnPress then
                task.spawn(pcall, kb.OnPress)
            end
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
        round(card, 10)
        local nScale = make("UIScale", { Scale = 0.90, Parent = card })
        local nStroke = make("UIStroke", { Color = t.Accent, Thickness = 1.1, Transparency = 0.35, Parent = card })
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
        make("TextLabel", {
            Text = tostring(nOpts.Title or "Notice"),
            Font = Enum.Font.BuilderSansMedium,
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
        if nOpts.Content and tostring(nOpts.Content) ~= "" then
            make("TextLabel", {
                Text = tostring(nOpts.Content),
                Font = Enum.Font.BuilderSans,
                TextSize = 12,
                TextColor3 = t.Muted,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextWrapped = true,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                LayoutOrder = 2,
                Parent = inner,
            })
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
        card.MouseEnter:Connect(function() hovered = true if barTw then barTw:Pause() end tween(nStroke, FAST_TWEEN, { Transparency = 0.05 }) end)
        card.MouseLeave:Connect(function() hovered = false if barTw then barTw:Play() end tween(nStroke, FAST_TWEEN, { Transparency = 0.35 }) end)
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
        round(overlay, 15)
        win.ActiveDialog = overlay
        local modal = make("Frame", {
            Size = UDim2.fromOffset(320, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Position = UDim2.fromScale(0.5, 0.5),
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = t.Card,
            BackgroundTransparency = 0.03,
            ZIndex = 51,
            Parent = overlay,
        })
        round(modal, 12)
        make("UIStroke", { Color = t.Border, Thickness = 1.2, Parent = modal })
        local mScale = make("UIScale", { Scale = 0.86, Parent = modal })
        pad(modal, 16, 16, 14, 14)
        make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8), Parent = modal })
        make("TextLabel", {
            Text = tostring(dOpts.Title or "Confirm"),
            Font = Enum.Font.BuilderSansBold,
            TextSize = 15,
            TextColor3 = t.Text,
            TextXAlignment = Enum.TextXAlignment.Left,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            LayoutOrder = 1,
            Parent = modal,
        })
        make("TextLabel", {
            Text = tostring(dOpts.Content or ""),
            Font = Enum.Font.BuilderSans,
            TextSize = 13,
            TextColor3 = t.Muted,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            LayoutOrder = 2,
            Parent = modal,
        })
        local btnRow = make("Frame", {
            Size = UDim2.new(1, 0, 0, 32),
            BackgroundTransparency = 1,
            LayoutOrder = 3,
            Parent = modal,
        })
        make("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            Padding = UDim.new(0, 8),
            Parent = btnRow,
        })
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
            Font = Enum.Font.BuilderSansMedium,
            TextSize = 12,
            TextColor3 = t.Text,
            BackgroundColor3 = t.Row,
            AutoButtonColor = false,
            Parent = btnRow,
        })
        round(cancelBtn, 7)
        cancelBtn.Activated:Connect(closeModal)

        local okBtn = make("TextButton", {
            Size = UDim2.fromOffset(96, 30),
            Text = tostring(dOpts.ConfirmText or "Confirm"),
            Font = Enum.Font.BuilderSansBold,
            TextSize = 12,
            TextColor3 = t.Text,
            BackgroundColor3 = if dOpts.Danger then t.Danger else t.AccentSoft,
            AutoButtonColor = false,
            Parent = btnRow,
        })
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
        win.Opacity = math.clamp(tonumber(pct) or 88, 40, 100)
        for _, fn in ipairs(win.ThemeListeners) do pcall(fn, win.Theme) end
    end

    function win:SetToggleKey(kc)
        if typeof(kc) == "EnumItem" then win.ToggleKey = kc end
    end

    function win:SetTagText(txt)
        tagLbl.Text = tostring(txt or "")
    end

    function win:SetToTheCenter()
        main.Position = UDim2.fromScale(0.5, 0.5)
    end

    function win:Open()
        if win.Destroyed then return end
        win.TweenSeq += 1
        win.Closed = false
        openBtn.Visible = false
        main.Visible = true
        mainScale.Scale = 0.90
        tween(mainScale, POP_TWEEN, { Scale = 1 })
        task.delay(0.18, function()
            if not win.Destroyed and not win.Closed then syncTabIndicator(false) end
        end)
    end

    function win:Close()
        if win.Destroyed or win.Closed then return end
        win.TweenSeq += 1
        local seq = win.TweenSeq
        win.Closed = true
        searchOverlay.Visible = false
        for _, dd in ipairs(win.OpenDropdowns) do
            pcall(function() dd:Close() end)
        end
        tween(mainScale, FAST_TWEEN, { Scale = 0.90 })
        task.delay(0.17, function()
            if not win.Destroyed and win.Closed and win.TweenSeq == seq then
                main.Visible = false
                openScale.Scale = 0.84
                openBtn.Visible = true
                tween(openScale, POP_TWEEN, { Scale = 1 })
            end
        end)
    end

    openBtn.Activated:Connect(function()
        if isOpenPillClick() then win:Open() end
    end)

    function win:SelectTab(idxOrTab)
        local target = if type(idxOrTab) == "number" then win.Tabs[idxOrTab] else idxOrTab
        if not target or win.CurrentTab == target then return end
        if win.CurrentTab then
            win.CurrentTab.Page.Visible = false
            win.CurrentTab:_setActive(false)
        end
        win.CurrentTab = target
        target.Page.Visible = true
        target.Page.Position = UDim2.fromOffset(0, 14)
        tween(target.Page, MED_TWEEN, { Position = UDim2.fromOffset(0, 0) })
        target:_setActive(true)
        task.defer(function() syncTabIndicator(true) end)
    end

    function win:Destroy()
        if win.Destroyed then return end
        win.Destroyed = true
        for _, conn in ipairs(win.Connections) do
            pcall(function() conn:Disconnect() end)
        end
        table.clear(win.Connections)
        if gui.Parent then gui:Destroy() end
        if notifGui.Parent then notifGui:Destroy() end
    end

    task.defer(function()
        if not win.Destroyed then
            tween(mainScale, POP_TWEEN, { Scale = 1 })
            task.delay(0.32, function()
                if not win.Destroyed then syncTabIndicator(false) end
            end)
        end
    end)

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
            local catLbl = make("TextLabel", {
                Text = string.upper(tOpts.Category),
                Font = Enum.Font.BuilderSansBold,
                TextSize = 10,
                TextXAlignment = Enum.TextXAlignment.Left,
                Size = UDim2.new(1, 0, 0, 18),
                BackgroundTransparency = 1,
                LayoutOrder = navLayoutOrder,
                Parent = tabScroll,
            })
            pad(catLbl, 10, 0, 4, 0)
            bindTheme(function(t) catLbl.TextColor3 = t.Muted end)
        end

        navLayoutOrder += 1
        local idx = #win.Tabs + 1
        local tabTitle = tostring(tOpts.Title or ("Tab " .. idx))
        local tabBtn = make("TextButton", {
            Size = UDim2.new(1, 0, 0, 34),
            Text = "",
            AutoButtonColor = false,
            LayoutOrder = navLayoutOrder,
            Parent = tabScroll,
        })
        round(tabBtn, 8)
        local tabStroke = make("UIStroke", { Thickness = 1, Transparency = 1, Parent = tabBtn })
        local tIcon = make("ImageLabel", {
            Size = UDim2.fromOffset(16, 16),
            Position = UDim2.new(0, 12, 0.5, 0),
            AnchorPoint = Vector2.new(0, 0.5),
            BackgroundTransparency = 1,
            ScaleType = Enum.ScaleType.Fit,
            Parent = tabBtn,
        })
        local tIconScale = make("UIScale", { Scale = 1, Parent = tIcon })
        local tTitle = make("TextLabel", {
            Size = UDim2.new(1, -42, 1, 0),
            Position = UDim2.new(0, 34, 0, 0),
            BackgroundTransparency = 1,
            Font = Enum.Font.BuilderSansMedium,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Text = tabTitle,
            Parent = tabBtn,
        })

        local page = make("ScrollingFrame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            Visible = false,
            Parent = pageContainer,
        })
        pad(page, 12, 14, 12, 14)
        make("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 10),
            Parent = page,
        })

        local tabObj = {
            Btn = tabBtn,
            Page = page,
            Active = false,
            OrderCounter = 0,
        }

        function tabObj:_setActive(on)
            self.Active = on
            local t = win.Theme
            tabStroke.Color = t.Border
            if on then
                tween(tabBtn, FAST_TWEEN, { BackgroundColor3 = t.Row, BackgroundTransparency = surfaceAlpha(0) })
                tween(tabStroke, FAST_TWEEN, { Transparency = 0.52 })
                tween(tIcon, FAST_TWEEN, { Position = UDim2.new(0, 15, 0.5, 0) })
                tween(tTitle, FAST_TWEEN, { Position = UDim2.new(0, 37, 0, 0) })
                tIconScale.Scale = 1.18
                tween(tIconScale, POP_TWEEN, { Scale = 1 })
                tTitle.TextColor3 = t.Text
                tIcon.ImageColor3 = t.Accent
            else
                tween(tabBtn, FAST_TWEEN, { BackgroundColor3 = t.Row, BackgroundTransparency = 1 })
                tween(tabStroke, FAST_TWEEN, { Transparency = 1 })
                tween(tIcon, FAST_TWEEN, { Position = UDim2.new(0, 12, 0.5, 0) })
                tween(tTitle, FAST_TWEEN, { Position = UDim2.new(0, 34, 0, 0) })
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
                tween(tabBtn, FAST_TWEEN, { BackgroundColor3 = win.Theme.RowHover, BackgroundTransparency = surfaceAlpha(0.16) })
                tween(tIcon, FAST_TWEEN, { Position = UDim2.new(0, 15, 0.5, 0) })
                tween(tTitle, FAST_TWEEN, { Position = UDim2.new(0, 37, 0, 0) })
            end
        end)
        tabBtn.MouseLeave:Connect(function()
            if not tabObj.Active then
                tween(tabBtn, FAST_TWEEN, { BackgroundTransparency = 1 })
                tween(tIcon, FAST_TWEEN, { Position = UDim2.new(0, 12, 0.5, 0) })
                tween(tTitle, FAST_TWEEN, { Position = UDim2.new(0, 34, 0, 0) })
            end
        end)
        tabBtn.Activated:Connect(function() win:SelectTab(tabObj) end)

        table.insert(win.Tabs, tabObj)
        if #win.Tabs == 1 then win:SelectTab(tabObj) end

        -- Bento KPI Stat Tiles row
        function tabObj:Stats(statList)
            statList = statList or {}
            tabObj.OrderCounter += 1
            local n = math.max(#statList, 1)
            local cols = if isNarrow then math.min(n, 2) else math.min(n, 4)
            local wrap = make("Frame", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                LayoutOrder = tabObj.OrderCounter,
                Parent = page,
            })
            make("UIGridLayout", {
                CellSize = UDim2.new(1 / cols, -math.floor(8 * (cols - 1) / cols), 0, 58),
                CellPadding = UDim2.fromOffset(8, 8),
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = wrap,
            })

            local tilesByKey = {}
            for i, st in ipairs(statList) do
                local key = tostring(st.Key or st.Label or i)
                local tile = make("Frame", { LayoutOrder = i, Parent = wrap })
                round(tile, 10)
                local stStroke = make("UIStroke", { Thickness = 1, Transparency = 0.52, Parent = tile })
                local lbl = make("TextLabel", {
                    Text = string.upper(tostring(st.Label or key)),
                    Font = Enum.Font.BuilderSansBold,
                    TextSize = 10,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Position = UDim2.fromOffset(10, 7),
                    Size = UDim2.new(1, -20, 0, 13),
                    BackgroundTransparency = 1,
                    Parent = tile,
                })
                local valLbl = make("TextLabel", {
                    Text = tostring(st.Value or "0"),
                    Font = Enum.Font.BuilderSansBold,
                    TextSize = 15,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Position = UDim2.fromOffset(10, 21),
                    Size = UDim2.new(1, -20, 0, 19),
                    BackgroundTransparency = 1,
                    Parent = tile,
                })
                local subLbl = make("TextLabel", {
                    Text = tostring(st.Sub or ""),
                    Font = Enum.Font.BuilderSans,
                    TextSize = 10,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Position = UDim2.fromOffset(10, 40),
                    Size = UDim2.new(1, -20, 0, 13),
                    BackgroundTransparency = 1,
                    Parent = tile,
                })
                local entry = { Tile = tile, ValLbl = valLbl, SubLbl = subLbl, ColorRole = st.Color }
                tilesByKey[key] = entry
                bindTheme(function(t)
                    tile.BackgroundColor3 = t.Card
                    tile.BackgroundTransparency = surfaceAlpha(0.05)
                    stStroke.Color = t.Border
                    lbl.TextColor3 = t.Muted
                    subLbl.TextColor3 = t.Muted
                    local role = entry.ColorRole
                    valLbl.TextColor3 = if role == "Accent" then t.Accent
                        elseif role == "Success" then t.Success
                        elseif role == "Warning" then t.Warning
                        elseif role == "Danger" then t.Danger
                        else t.Text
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
                    entry.ValLbl.TextColor3 = if colorRole == "Accent" then t.Accent
                        elseif colorRole == "Success" then t.Success
                        elseif colorRole == "Warning" then t.Warning
                        elseif colorRole == "Danger" then t.Danger
                        else t.Text
                end
            end
            return statsApi
        end

        -- Responsive 2-column Bento band (stacks automatically to 1 column on narrow screens)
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
