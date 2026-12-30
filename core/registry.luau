--[[
    VXNQR HUB - Automatic Game Detection & Router
    Checks PlaceId first, then GameId (UniverseId) so lobby + sub-places map cleanly.
    Any unrecognized game safely routes to universal/universal.luau.
]]

local MarketplaceService = game:GetService("MarketplaceService")

local Registry = {}

Registry.Games = {
    {
        Key = "snipe_for_animals",
        Name = "Snipe For Animals",
        File = "games/snipe_for_animals.luau",
        PlaceIds = { 134649509355224 },
        GameIds = { 10776692342 },
    },
    {
        Key = "steal_an_egg",
        Name = "Steal An Egg",
        File = "games/steal_an_egg.luau",
        PlaceIds = { 107778070777162 },
        GameIds = { 10563114921 },
    },
    {
        Key = "blox_fruits",
        Name = "Blox Fruits",
        File = "games/blox_fruits.luau",
        PlaceIds = { 2753915549, 85211729168715, 4442272183, 7449423635 },
        GameIds = { 994732206 },
    },
    {
        Key = "blue_lock_rivals",
        Name = "Blue Lock: Rivals",
        File = "games/blue_lock_rivals.luau",
        PlaceIds = { 18668065416, 115110570222234 },
        GameIds = { 6325068386 },
    },
    -- Add future per-game scripts here, e.g.:
    -- {
    --     Key = "rivals",
    --     Name = "RIVALS",
    --     File = "games/rivals.luau",
    --     PlaceIds = { ... },
    --     GameIds = { ... },
    -- },
}

Registry.UniversalFile = "universal/universal.luau"

local function containsId(list, target)
    if type(list) ~= "table" then
        return false
    end
    for _, v in ipairs(list) do
        if v == target then
            return true
        end
    end
    return false
end

function Registry.GetExperienceName(fallbackName)
    local ok, info = pcall(function()
        if type(MarketplaceService.GetProductInfoAsync) == "function" then
            return MarketplaceService:GetProductInfoAsync(game.PlaceId)
        end
        return MarketplaceService:GetProductInfo(game.PlaceId)
    end)
    if ok and type(info) == "table" and type(info.Name) == "string" and info.Name ~= "" then
        return info.Name
    end
    return fallbackName or "Roblox Experience"
end

function Registry.Detect()
    local pid = game.PlaceId
    local gid = game.GameId

    local matched = nil
    for _, entry in ipairs(Registry.Games) do
        if containsId(entry.PlaceIds, pid) then
            matched = entry
            break
        end
    end
    if not matched then
        for _, entry in ipairs(Registry.Games) do
            if containsId(entry.GameIds, gid) then
                matched = entry
                break
            end
        end
    end

    if matched then
        return {
            Kind = "Dedicated",
            Key = matched.Key,
            Name = matched.Name,
            ExperienceName = matched.Name,
            File = matched.File,
            PlaceId = pid,
            GameId = gid,
        }
    end

    -- For unrecognized games, resolve experience name with a short timeout so HTTP stalls never block boot
    local expName = "Universal Experience"
    local done = false
    task.spawn(function()
        expName = Registry.GetExperienceName("Universal Experience")
        done = true
    end)
    local t0 = os.clock()
    while not done and (os.clock() - t0) < 1.2 do
        task.wait(0.05)
    end

    return {
        Kind = "Universal",
        Key = "universal",
        Name = "Universal",
        ExperienceName = expName,
        File = Registry.UniversalFile,
        PlaceId = pid,
        GameId = gid,
    }
end

return Registry
