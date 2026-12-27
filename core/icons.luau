--[[
    VXNQR HUB V4 - Custom 1024x384 Retina Vector Icon Atlas, Brand Crest & Avatar Resolver
    Uses a single bundled 1024x384 RGBA PNG atlas (assets/vxnqr_icons.png, 8x3 grid of 128x128 icons)
    preloaded into GPU memory during boot — zero stale-cache conflicts and zero blank PFP pills.
]]

local Players = game:GetService("Players")
local ContentProvider = game:GetService("ContentProvider")

local Icons = {}
local _assetCache = {}
local _inflight = {}
local _atlasAssetId = nil
local _logoAssetId = nil

local CELL_PX = 128
local EXPECTED_ATLAS_W = 1024
local CACHE_VERSION = "v5"
local DEFAULT_REPO_BASE = "https://raw.githubusercontent.com/verseplayzxd-droid/vxnqr-hub/main"
local ATLAS_PATH = "assets/vxnqr_icons.png"

local MACLIB_ICON_PATHS = {
    crosshair = "assets/icons/crosshair.png",
    farm = "assets/icons/farm.png",
    zap = "assets/icons/zap.png",
    sparkles = "assets/icons/sparkles.png",
    eye = "assets/icons/eye.png",
    settings = "assets/icons/settings.png",
    compass = "assets/icons/compass.png",
    user = "assets/icons/user.png",
    vxnqr = "assets/icons/vxnqr.png",
}

local MACLIB_FALLBACK_IDS = {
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

local ATLAS_MAP = {
    -- Row 0: Navigation (128x128 cells)
    crosshair = { 0, 0 },
    snipe = { 0, 0 },
    warehouse = { 1, 0 },
    farm = { 1, 0 },
    zap = { 2, 0 },
    train = { 2, 0 },
    sparkles = { 3, 0 },
    events = { 3, 0 },
    eye = { 4, 0 },
    visuals = { 4, 0 },
    settings = { 5, 0 },
    sliders = { 5, 0 },
    compass = { 6, 0 },
    universal = { 6, 0 },
    user = { 7, 0 },
    players = { 7, 0 },
    -- Row 1: UI Chrome & Actions
    search = { 0, 1 },
    layers = { 1, 1 },
    glass = { 1, 1 },
    minus = { 2, 1 },
    x = { 3, 1 },
    close = { 3, 1 },
    ["chevron-down"] = { 4, 1 },
    ["chevron-right"] = { 5, 1 },
    shield = { 6, 1 },
    check = { 7, 1 },
    -- Row 2: Brand Crest & Utility
    server = { 0, 2 },
    vxnqr = { 1, 2 },
    brand = { 1, 2 },
    key = { 2, 2 },
    target = { 3, 2 },
    activity = { 4, 2 },
    flame = { 5, 2 },
    refresh = { 6, 2 },
    ["refresh-cw"] = { 6, 2 },
    crown = { 7, 2 },
}

local SAFE_PLACEHOLDER_GLYPHS = {
    vxnqr = "V",
    brand = "V",
    crosshair = "+",
    warehouse = "#",
    farm = "#",
    zap = "Z",
    sparkles = "*",
    eye = "O",
    settings = "=",
    sliders = "=",
    shield = "V",
    server = "N",
    compass = "C",
    user = "U",
    key = "K",
    search = "?",
    layers = "#",
    minus = "-",
    x = "x",
    check = "/",
    target = "+",
    ["chevron-down"] = "v",
    ["chevron-right"] = ">",
}

local function getHttpFetcher()
    local req = (type(request) == "function" and request)
        or (type(http_request) == "function" and http_request)
        or (syn and type(syn.request) == "function" and syn.request)
    return req
end

local function readPngWidth(bytes)
    if type(bytes) ~= "string" or #bytes < 24 or string.sub(bytes, 1, 4) ~= "\137PNG" then
        return 0
    end
    local b1, b2, b3, b4 = string.byte(bytes, 17, 20)
    return ((b1 * 256 + b2) * 256 + b3) * 256 + b4
end

local function isValidImageBytes(bytes, relPath)
    if type(bytes) ~= "string" or #bytes < 64 then
        return false
    end
    local h4 = string.sub(bytes, 1, 4)
    local h3 = string.sub(bytes, 1, 3)
    if h4 == "\137PNG" then
        if relPath == ATLAS_PATH and readPngWidth(bytes) ~= EXPECTED_ATLAS_W then
            return false
        end
        return true
    end
    return h3 == "\255\216\255"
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
    local resolvedRepo = if type(repoBase) == "string" and repoBase ~= "" then repoBase else DEFAULT_REPO_BASE
    local cacheKey = resolvedRepo .. "::" .. CACHE_VERSION .. "::" .. relPath
    if _assetCache[cacheKey] ~= nil then
        return _assetCache[cacheKey]
    end
    while _inflight[cacheKey] do
        task.wait(0.04)
    end
    if _assetCache[cacheKey] ~= nil then
        return _assetCache[cacheKey]
    end

    local assetFn = (type(getcustomasset) == "function" and getcustomasset)
        or (type(getsynasset) == "function" and getsynasset)
    if not assetFn then
        return nil
    end

    _inflight[cacheKey] = true
    local result = nil

    pcall(function()
        local candidates = {
            "VXNQRHub/" .. CACHE_VERSION .. "/" .. relPath,
            "vxnqr-hub/" .. relPath,
            relPath,
        }
        if type(isfile) == "function" then
            for _, p in ipairs(candidates) do
                if isfile(p) then
                    local validLocal = true
                    if type(readfile) == "function" then
                        local okR, raw = pcall(readfile, p)
                        if not okR or not isValidImageBytes(raw, relPath) then
                            validLocal = false
                        end
                    end
                    if validLocal then
                        local ok, id = pcall(assetFn, p)
                        if ok and type(id) == "string" and id ~= "" then
                            result = id
                            return
                        end
                    end
                end
            end
        end

        if type(writefile) == "function" and type(isfile) == "function" then
            local savePath = "VXNQRHub/" .. CACHE_VERSION .. "/" .. relPath
            local dir = string.match(savePath, "^(.*)/[^/]+$")
            if dir then
                ensureDir(dir)
            end
            local url = string.gsub(resolvedRepo, "/+$", "") .. "/" .. relPath
            local bytes = Icons.HttpGetBytes(url, 64)
            if isValidImageBytes(bytes, relPath) then
                local okW = pcall(writefile, savePath, bytes)
                if okW and isfile(savePath) then
                    local okA, id = pcall(assetFn, savePath)
                    if okA and type(id) == "string" and id ~= "" then
                        result = id
                        return
                    end
                end
            end
        end
    end)

    _inflight[cacheKey] = nil
    if result then
        _assetCache[cacheKey] = result
    end
    return result
end

function Icons.PreloadAtlas(repoBase)
    if _atlasAssetId then
        return _atlasAssetId
    end
    _atlasAssetId = Icons.LoadCustomImage(ATLAS_PATH, repoBase)
    return _atlasAssetId
end

function Icons.PreloadHubLogo(customRelPath, repoBase)
    if _logoAssetId then
        return _logoAssetId, true
    end
    local custom = Icons.LoadCustomImage(customRelPath or "assets/vxnqr_pfp.png", repoBase)
    if custom then
        _logoAssetId = custom
        return custom, true
    end
    return "", false
end

function Icons.PreloadAll(repoBase, customPfp)
    local atlasId = Icons.PreloadAtlas(repoBase)
    local logoId = Icons.PreloadHubLogo(customPfp or "assets/vxnqr_pfp.png", repoBase)
    local list = {}
    if type(atlasId) == "string" and atlasId ~= "" then table.insert(list, atlasId) end
    if type(logoId) == "string" and logoId ~= "" then table.insert(list, logoId) end
    if #list > 0 then
        pcall(ContentProvider.PreloadAsync, ContentProvider, list)
    end
    return atlasId, logoId
end

function Icons.ResolveHubLogo(customRelPath, repoBase)
    return Icons.PreloadHubLogo(customRelPath, repoBase)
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

function Icons.PreloadMaclibIcons(repoBase)
    for _, relPath in pairs(MACLIB_ICON_PATHS) do
        task.spawn(Icons.LoadCustomImage, relPath, repoBase)
    end
end

function Icons.ResolveMaclibIcon(iconName, repoBase)
    if type(iconName) ~= "string" or iconName == "" then
        return nil
    end
    if string.match(iconName, "^rbxassetid://") or string.match(iconName, "^rbxthumb://") then
        return iconName
    end
    local relPath = MACLIB_ICON_PATHS[iconName]
    if relPath then
        local customId = Icons.LoadCustomImage(relPath, repoBase)
        if type(customId) == "string" and customId ~= "" then
            return customId
        end
    end
    return MACLIB_FALLBACK_IDS[iconName] or "rbxassetid://18821914323"
end

-- Applies a pre-rendered custom VXNQR atlas icon instantly (0 network stalls!)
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

    local coords = ATLAS_MAP[iconName]
    local atlasId = _atlasAssetId or Icons.PreloadAtlas(repoBase)
    if coords and type(atlasId) == "string" and atlasId ~= "" then
        targetImage.Image = atlasId
        targetImage.ImageRectSize = Vector2.new(CELL_PX, CELL_PX)
        targetImage.ImageRectOffset = Vector2.new(coords[1] * CELL_PX, coords[2] * CELL_PX)
        targetImage.Visible = true
        local gf = targetImage:FindFirstChild("_GlyphFallback")
        if gf then
            gf:Destroy()
        end
        return
    end

    -- Fallback geometric glyph if executor has no getcustomasset
    targetImage.Image = ""
    local existingGlyph = targetImage:FindFirstChild("_GlyphFallback")
    if not existingGlyph then
        local g = Instance.new("TextLabel")
        g.Name = "_GlyphFallback"
        g.Size = UDim2.fromScale(1, 1)
        g.BackgroundTransparency = 1
        g.Font = Enum.Font.GothamBold
        g.TextSize = 11
        g.TextColor3 = fallbackColor or targetImage.ImageColor3
        g.TextTransparency = 0.12
        g.Text = SAFE_PLACEHOLDER_GLYPHS[iconName] or string.upper(string.sub(iconName, 1, 1))
        g.Parent = targetImage
    end
end

return Icons
