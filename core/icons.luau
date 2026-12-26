--[[
    VXNQR HUB - Custom Icon, Logo, Player Avatar & Game Icon Resolver
    Priority order:
      1) Validated local / repo custom PNG/JPG via getcustomasset (cached under VXNQRHub/assets)
      2) Separate Player Avatar (Roblox HeadShot) vs Hub Brand Logo (Anime PFP)
      3) Live Game Icon thumbnail via rbxthumb://
      4) Lucide vector spritesheet (in-memory only, never written to disk)
]]

local Players = game:GetService("Players")

local Icons = {}
local _lucidePack = nil
local _lucideAttempted = false
local _assetCache = {}

local LUCIDE_URL = "https://raw.githubusercontent.com/Footagesus/Icons/main/Main-v2.lua"
local SAFE_PLACEHOLDER_GLYPHS = {
    crosshair = "+",
    warehouse = "H",
    zap = "Z",
    sparkles = "*",
    eye = "O",
    settings = "S",
    shield = "V",
    server = "N",
    compass = "C",
    user = "U",
    sliders = "=",
    key = "K",
    loader = "~",
    check = "/",
    search = "?",
    layers = "#",
    activity = "~",
    target = "+",
    ["rotate-ccw"] = "R",
}

local function getHttpFetcher()
    local req = (type(request) == "function" and request)
        or (type(http_request) == "function" and http_request)
        or (syn and type(syn.request) == "function" and syn.request)
    return req
end

local function isValidImageBytes(bytes)
    if type(bytes) ~= "string" or #bytes < 64 then
        return false
    end
    local h4 = string.sub(bytes, 1, 4)
    local h3 = string.sub(bytes, 1, 3)
    return h4 == "\137PNG" or h3 == "\255\216\255"
end

function Icons.HttpGetBytes(url, minBytes)
    if type(url) ~= "string" or url == "" then
        return nil
    end
    local req = getHttpFetcher()
    local threshold = minBytes or 16
    for attempt = 1, 2 do
        if req then
            local ok, res = pcall(req, { Url = url, Method = "GET" })
            if ok and type(res) == "table" and res.StatusCode == 200 and type(res.Body) == "string" and #res.Body >= threshold then
                return res.Body
            end
        end
        local ok2, body = pcall(game.HttpGet, game, url)
        if ok2 and type(body) == "string" and #body >= threshold then
            return body
        end
        if attempt == 1 then
            task.wait(0.25)
        end
    end
    return nil
end

local function ensureDir(path)
    if type(isfolder) ~= "function" or type(makefolder) ~= "function" then
        return false
    end
    local cur = ""
    for part in string.gmatch(path, "[^/\\]+") do
        cur = if cur == "" then part else (cur .. "/" .. part)
        if not isfolder(cur) then
            pcall(makefolder, cur)
        end
    end
    return isfolder(path)
end

function Icons.InstantAvatarFallback()
    local lp = Players.LocalPlayer
    if lp and lp.UserId > 0 then
        return "rbxthumb://type=AvatarHeadShot&id=" .. tostring(lp.UserId) .. "&w=150&h=150"
    end
    return ""
end

function Icons.ResolveGameIcon()
    local gid = game.GameId
    if type(gid) == "number" and gid > 0 then
        return "rbxthumb://type=GameIcon&id=" .. tostring(gid) .. "&w=150&h=150"
    end
    local pid = game.PlaceId
    if type(pid) == "number" and pid > 0 then
        return "rbxthumb://type=PlaceIcon&id=" .. tostring(pid) .. "&w=150&h=150"
    end
    return ""
end

function Icons.LoadCustomImage(relPath, repoBase)
    if type(relPath) ~= "string" or relPath == "" then
        return nil
    end
    local cacheKey = tostring(repoBase or "") .. "::" .. relPath
    if _assetCache[cacheKey] ~= nil then
        return if _assetCache[cacheKey] == false then nil else _assetCache[cacheKey]
    end
    local assetFn = (type(getcustomasset) == "function" and getcustomasset)
        or (type(getsynasset) == "function" and getsynasset)
    if not assetFn then
        _assetCache[cacheKey] = false
        return nil
    end

    local candidates = {
        "vxnqr-hub/" .. relPath,
        "VXNQRHub/" .. relPath,
        relPath,
    }
    if type(isfile) == "function" then
        for _, p in ipairs(candidates) do
            if isfile(p) then
                local validLocal = true
                if type(readfile) == "function" then
                    local okR, raw = pcall(readfile, p)
                    if okR and not isValidImageBytes(raw) then
                        validLocal = false
                    end
                end
                if validLocal then
                    local ok, id = pcall(assetFn, p)
                    if ok and type(id) == "string" and id ~= "" then
                        _assetCache[cacheKey] = id
                        return id
                    end
                end
            end
        end
    end

    if type(repoBase) == "string" and repoBase ~= "" and type(writefile) == "function" and type(isfile) == "function" then
        local savePath = "VXNQRHub/" .. relPath
        local dir = string.match(savePath, "^(.*)/[^/]+$")
        if dir then
            ensureDir(dir)
        end
        local url = string.gsub(repoBase, "/+$", "") .. "/" .. relPath
        local bytes = Icons.HttpGetBytes(url, 64)
        if isValidImageBytes(bytes) then
            local okW = pcall(writefile, savePath, bytes)
            if okW and isfile(savePath) then
                local okA, id = pcall(assetFn, savePath)
                if okA and type(id) == "string" and id ~= "" then
                    _assetCache[cacheKey] = id
                    return id
                end
            end
        end
    end

    _assetCache[cacheKey] = false
    return nil
end

function Icons.ResolveHubLogo(customRelPath, repoBase)
    local custom = Icons.LoadCustomImage(customRelPath or "assets/vxnqr_pfp.png", repoBase)
    if custom then
        return custom, true
    end
    return "", false
end

function Icons.ResolvePlayerAvatar()
    local lp = Players.LocalPlayer
    if lp then
        local ok, url = pcall(function()
            return Players:GetUserThumbnailAsync(lp.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
        end)
        if ok and type(url) == "string" and url ~= "" then
            return url
        end
    end
    return Icons.InstantAvatarFallback()
end

function Icons.ResolveAvatar(customRelPath, repoBase)
    local custom, ok = Icons.ResolveHubLogo(customRelPath, repoBase)
    if ok then
        return custom, true
    end
    return Icons.ResolvePlayerAvatar(), false
end

function Icons.EnsurePackAsync()
    if _lucideAttempted then
        return _lucidePack
    end
    _lucideAttempted = true
    local src = Icons.HttpGetBytes(LUCIDE_URL, 200)
    if not src then
        return nil
    end
    local fn = loadstring(src)
    if type(fn) ~= "function" then
        return nil
    end
    local ok, mod = pcall(fn)
    if ok and type(mod) == "table" and type(mod.Icon) == "function" then
        pcall(function()
            if type(mod.SetIconsType) == "function" then
                mod.SetIconsType("lucide")
            end
        end)
        _lucidePack = mod
    end
    return _lucidePack
end

function Icons.Apply(targetImage, iconName, repoBase, fallbackColor)
    if typeof(targetImage) ~= "Instance" or not targetImage:IsA("ImageLabel") then
        return
    end
    if type(iconName) ~= "string" or iconName == "" then
        targetImage.Visible = false
        return
    end

    if string.match(iconName, "^rbxassetid://") or string.match(iconName, "^rbxthumb://") then
        targetImage.Image = iconName
        targetImage.ImageRectOffset = Vector2.zero
        targetImage.ImageRectSize = Vector2.zero
        targetImage.Visible = true
        return
    end

    local customPng = Icons.LoadCustomImage("assets/icons/" .. iconName .. ".png", repoBase)
    if customPng then
        targetImage.Image = customPng
        targetImage.ImageRectOffset = Vector2.zero
        targetImage.ImageRectSize = Vector2.zero
        targetImage.Visible = true
        return
    end

    local function tryBindLucide()
        if not _lucidePack then
            return false
        end
        local ok, data = pcall(_lucidePack.Icon, iconName, "lucide")
        if not (ok and type(data) == "table" and data[1]) then
            return false
        end
        local img = tostring(data[1])
        local meta = data[2]
        if not targetImage.Parent then
            return false
        end
        targetImage.Image = img
        if type(meta) == "table" then
            targetImage.ImageRectSize = meta.ImageRectSize or Vector2.zero
            targetImage.ImageRectOffset = meta.ImageRectPosition or Vector2.zero
        else
            targetImage.ImageRectSize = Vector2.zero
            targetImage.ImageRectOffset = Vector2.zero
        end
        targetImage.Visible = true
        return true
    end

    if tryBindLucide() then
        return
    end

    targetImage.Image = ""
    local existingGlyph = targetImage:FindFirstChild("_GlyphFallback")
    if not existingGlyph then
        local g = Instance.new("TextLabel")
        g.Name = "_GlyphFallback"
        g.Size = UDim2.fromScale(1, 1)
        g.BackgroundTransparency = 1
        g.Font = Enum.Font.BuilderSansBold
        g.TextSize = 11
        g.TextColor3 = fallbackColor or targetImage.ImageColor3
        g.TextTransparency = 0.15
        g.Text = SAFE_PLACEHOLDER_GLYPHS[iconName] or string.upper(string.sub(iconName, 1, 1))
        g.Parent = targetImage
    end

    task.spawn(function()
        Icons.EnsurePackAsync()
        if targetImage.Parent and tryBindLucide() then
            local gf = targetImage:FindFirstChild("_GlyphFallback")
            if gf then
                gf:Destroy()
            end
        end
    end)
end

return Icons
