--[[
    VXNQR HUB - Universal Entrypoint & Animated Splash Loader
    Displays bespoke animated splash (core/intro.luau), preloads crisp vector icons,
    fetches Maclib UI framework, detects active game via core/registry.luau,
    and smoothly crossfades into the active workspace without pre-mount UI flicker.
]]

if _G.__VxnqrCleanup then
    pcall(_G.__VxnqrCleanup)
    _G.__VxnqrCleanup = nil
end

local CONFIG = {
    HubName = "VXNQR HUB",
    RepoBase = "https://raw.githubusercontent.com/verseplayzxd-droid/vxnqr-hub/main",
    FluentUrl = "https://github.com/ActualMasterOogway/Fluent-Renewed/releases/latest/download/Fluent.luau",
    CustomPfp = "assets/vxnqr_pfp.png",
    RequireKey = false, -- Phase 2 hook
}

local Players = game:GetService("Players")

local function cleanupStaleUIs()
    local roots = {}
    if type(gethui) == "function" then
        local okH, h = pcall(gethui)
        if okH and typeof(h) == "Instance" then
            table.insert(roots, h)
        end
    end
    if #roots == 0 then
        table.insert(roots, game:GetService("CoreGui"))
    end
    local lp = Players.LocalPlayer
    if lp then
        local pg = lp:FindFirstChildOfClass("PlayerGui")
        if pg then
            table.insert(roots, pg)
        end
    end
    for _, root in ipairs(roots) do
        for _, child in ipairs(root:GetChildren()) do
            if child:IsA("ScreenGui") and (
                child.Name == "VXNQR_IntroGui"
                or child.Name == "VxnqrMaclibToggle"
                or child:GetAttribute("VXNQR_UI") == true
            ) then
                pcall(function() child:Destroy() end)
            end
        end
    end
end

cleanupStaleUIs()

local function httpFetchText(url)
    local req = (type(request) == "function" and request)
        or (type(http_request) == "function" and http_request)
        or (syn and type(syn.request) == "function" and syn.request)
    for attempt = 1, 2 do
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
        if attempt == 1 then
            task.wait(0.35)
        end
    end
    return nil
end

local CACHE_DIR = "VXNQRHub/cache_v7"

local function ensureCacheDir(relPath)
    if type(makefolder) ~= "function" then return end
    pcall(makefolder, "VXNQRHub")
    pcall(makefolder, CACHE_DIR)
    local dir = string.match(relPath, "^(.+)/[^/]+$")
    if dir then
        pcall(makefolder, CACHE_DIR .. "/" .. dir)
    end
end

local function readCached(relPath)
    if type(isfile) == "function" and type(readfile) == "function" then
        local path = CACHE_DIR .. "/" .. relPath
        if isfile(path) then
            local ok, raw = pcall(readfile, path)
            if ok and type(raw) == "string" and #raw > 40 then
                return raw
            end
        end
    end
    return nil
end

local function writeCached(relPath, body)
    if type(writefile) == "function" and type(body) == "string" and #body > 40 then
        ensureCacheDir(relPath)
        pcall(writefile, CACHE_DIR .. "/" .. relPath, body)
    end
end

local function loadRemoteLib(url, chunkName, cacheName)
    local cached = cacheName and readCached(cacheName) or nil
    if cached then
        -- Refresh cache silently in background so boot stays instant
        task.spawn(function()
            local fresh = httpFetchText(url)
            if fresh and fresh ~= cached then
                writeCached(cacheName, fresh)
            end
        end)
        local fn = loadstring(cached, "=" .. tostring(chunkName or "maclib"))
        if type(fn) == "function" then
            local ok, mod = pcall(fn)
            if ok and mod then return mod, nil end
        end
    end

    local src = httpFetchText(url)
    if not src then
        return nil, "Failed to download " .. tostring(chunkName or url)
    end
    if cacheName then
        writeCached(cacheName, src)
    end
    local fn, compileErr = loadstring(src, "=" .. tostring(chunkName or "maclib"))
    if type(fn) ~= "function" then
        return nil, "Compile error in " .. tostring(chunkName) .. ": " .. tostring(compileErr)
    end
    local ok, mod = pcall(fn)
    if not ok then
        return nil, "Runtime error in " .. tostring(chunkName) .. ": " .. tostring(mod)
    end
    return mod, nil
end

local function loadSource(relPath)
    if type(isfile) == "function" and type(readfile) == "function" then
        for _, candidate in ipairs({ "vxnqr-hub/" .. relPath, relPath }) do
            if isfile(candidate) then
                local ok, raw = pcall(readfile, candidate)
                if ok and type(raw) == "string" and #raw > 20 then
                    return raw, "local"
                end
            end
        end
    end

    local url = string.gsub(CONFIG.RepoBase, "/+$", "") .. "/" .. relPath
    local cached = readCached(relPath)
    if cached then
        task.spawn(function()
            local fresh = httpFetchText(url)
            if fresh and fresh ~= cached then
                writeCached(relPath, fresh)
            end
        end)
        return cached, "cache"
    end

    local remoteText = httpFetchText(url)
    if remoteText then
        writeCached(relPath, remoteText)
        return remoteText, "github"
    end
    return nil, "Failed to fetch " .. relPath .. " (check connection)"
end

local function compileModule(relPath)
    local src, originOrErr = loadSource(relPath)
    if not src then
        return nil, originOrErr
    end
    local fn, compileErr = loadstring(src, "=" .. relPath)
    if type(fn) ~= "function" then
        return nil, "Compile error in " .. relPath .. ": " .. tostring(compileErr)
    end
    local ok, mod = pcall(fn)
    if not ok then
        return nil, "Runtime error in " .. relPath .. ": " .. tostring(mod)
    end
    return mod, nil
end

local function boot()
    local fast = _G.__VxnqrBootedBefore == true

    -- 1. Load icon cache & preload only the hub PFP lazily (Fluent Renewed uses built-in Lucide icons)
    local Icons = compileModule("core/icons.luau")
    if Icons and type(Icons.PreloadHubLogo) == "function" then
        task.spawn(function()
            pcall(Icons.PreloadHubLogo, CONFIG.CustomPfp, CONFIG.RepoBase)
        end)
    end

    -- 2. Launch animated VXNQR splash loader (core/intro.luau)
    local Intro, introErr = compileModule("core/intro.luau")
    if not Intro or type(Intro.Start) ~= "function" then
        warn("[VXNQR HUB] Intro loader unavailable:", introErr)
    end

    local intro = if Intro and type(Intro.Start) == "function"
        then Intro.Start({
            HubName = CONFIG.HubName,
            CustomPfp = CONFIG.CustomPfp,
            RepoBase = CONFIG.RepoBase,
            Icons = Icons,
            RequireKey = CONFIG.RequireKey,
            FastMode = fast,
        })
        else nil

    local function setProg(pct, msg, stage)
        if intro and type(intro.SetProgress) == "function" then
            pcall(function() intro:SetProgress(pct, msg, stage) end)
        end
    end

    local function showLoaderError(msg, retryFn)
        warn("[VXNQR HUB]", msg)
        if intro and type(intro.ShowError) == "function" then
            pcall(function() intro:ShowError(msg, retryFn) end)
        end
    end

    local activeFluent = nil
    _G.__VxnqrCleanup = function()
        if intro and type(intro.Close) == "function" then
            pcall(function() intro:Close(true) end)
        end
        if activeFluent and type(activeFluent.Destroy) == "function" then
            pcall(function() activeFluent:Destroy() end)
        end
        cleanupStaleUIs()
    end

    local function runPipeline()
        local okPipe, pipeErr = pcall(function()
            setProg(0.14, "Initializing experience router...", 1)
            local Registry, regErr = compileModule("core/registry.luau")
            if not Registry then
                showLoaderError(tostring(regErr), runPipeline)
                return
            end

            setProg(0.28, "Scanning active experience...", 2)
            local route = Registry.Detect()
            if intro and type(intro.SetGameText) == "function" then
                pcall(function()
                    intro:SetGameText(route.ExperienceName or route.Name, route.Kind)
                end)
            end

            setProg(0.46, "Loading Fluent UI...", 3)
            local FluentLib, fluentErr = loadRemoteLib(CONFIG.FluentUrl, "FluentRenewed", "fluent_renewed.luau")
            if not FluentLib then
                showLoaderError(tostring(fluentErr), runPipeline)
                return
            end
            activeFluent = FluentLib

            setProg(0.62, "Preparing custom UI adapter & icons...", 3)
            local UILib, uiErr = compileModule("core/ui.luau")
            if not UILib then
                showLoaderError(tostring(uiErr), runPipeline)
                return
            end

            setProg(0.76, "Fetching " .. tostring(route.Name) .. " module...", 4)
            local modSrc, fetchErr = loadSource(route.File)
            if not modSrc then
                if route.Kind == "Dedicated" then
                    setProg(0.80, "Module unavailable, falling back to Universal...", 4)
                    modSrc, fetchErr = loadSource(Registry.UniversalFile)
                    route.Kind = "Universal"
                    route.File = Registry.UniversalFile
                    route.Name = "Universal"
                end
            end
            if not modSrc then
                showLoaderError(tostring(fetchErr), runPipeline)
                return
            end

            setProg(0.90, "Mounting " .. tostring(route.Name) .. " workspace...", 4)
            local launchFn, modCompileErr = loadstring(modSrc, "=" .. route.File)
            if type(launchFn) ~= "function" then
                showLoaderError("Compile error in " .. route.File .. ": " .. tostring(modCompileErr), runPipeline)
                return
            end

            local revealed = false
            local function finishBootAndReveal(revealFn)
                if revealed then return end
                revealed = true
                setProg(1.0, (route.Name or "VXNQR HUB") .. " ready", 4)
                _G.__VxnqrBootedBefore = true
                if intro and type(intro.ShowSuccess) == "function" then
                    pcall(function() intro:ShowSuccess((route.ExperienceName or route.Name or "Script") .. " loaded") end)
                    task.wait(if fast then 0.22 else 0.55)
                else
                    task.wait(if fast then 0.08 else 0.24)
                end
                if intro and type(intro.Close) == "function" then
                    pcall(function() intro:Close(false) end)
                end
                task.wait(if fast then 0.04 else 0.16)
                if type(revealFn) == "function" then
                    pcall(revealFn)
                end
            end

            local LoaderCtx = {
                HubName = CONFIG.HubName,
                RepoBase = CONFIG.RepoBase,
                CustomPfp = CONFIG.CustomPfp,
                RequireKey = CONFIG.RequireKey,
                Icons = Icons,
                UI = UILib,
                Fluent = FluentLib,
                Registry = Registry,
                Route = route,
                DeferShow = true,
                OnReady = finishBootAndReveal,
            }

            local okRun, runErr = pcall(launchFn, LoaderCtx)
            if not okRun then
                showLoaderError("Launch error in " .. route.File .. ": " .. tostring(runErr), runPipeline)
                return
            end

            if not revealed then
                finishBootAndReveal(nil)
            end
        end)

        if not okPipe then
            showLoaderError("Boot error: " .. tostring(pipeErr), runPipeline)
        end
    end

    task.spawn(runPipeline)
end

boot()
