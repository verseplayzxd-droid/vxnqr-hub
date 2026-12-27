--[[
    VXNQR HUB V5 - Obsidian Library & Built-In Animated Loader
    Uses official deividcomsono/Obsidian (pure Luau, Lucide icons, Library:CreateLoading)
    as both the animated boot loader and hub UI framework, routing cleanly per experience.
]]

if _G.__VxnqrCleanup then
    pcall(_G.__VxnqrCleanup)
    _G.__VxnqrCleanup = nil
end

local function clearGlobalObsidian()
    if type(getgenv) == "function" then
        local ok, g = pcall(getgenv)
        if ok and type(g) == "table" and g.Library and type(g.Library.Unload) == "function" then
            pcall(g.Library.Unload, g.Library)
            g.Library = nil
        end
    end
end
clearGlobalObsidian()

local CONFIG = {
    HubName = "VXNQR HUB",
    RepoBase = "https://raw.githubusercontent.com/verseplayzxd-droid/vxnqr-hub/main",
    ObsidianBase = "https://raw.githubusercontent.com/deividcomsono/Obsidian/main",
    CustomPfp = "assets/vxnqr_pfp.png",
    RequireKey = false, -- Phase 2 hook
}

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

local function loadRemoteLib(url, chunkName)
    local src = httpFetchText(url)
    if not src then
        return nil, "Failed to download " .. tostring(chunkName or url)
    end
    local fn, compileErr = loadstring(src, "=" .. tostring(chunkName or "obsidian"))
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
    local remoteText = httpFetchText(url)
    if remoteText then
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
    return mod, originOrErr
end

local function boot()
    local fast = _G.__VxnqrBootedBefore == true
    local Icons = compileModule("core/icons.luau")

    -- Load official Obsidian Library first so its native CreateLoading splash handles the whole boot flow
    local ObsidianLib, obsErr = loadRemoteLib(CONFIG.ObsidianBase .. "/Library.lua", "Obsidian/Library")
    if not ObsidianLib then
        warn("[VXNQR HUB] Obsidian load failed:", obsErr)
        return
    end

    -- Apply clean VXNQR Obsidian styling + Montserrat before spawning Loading UI
    pcall(function()
        ObsidianLib.Scheme.BackgroundColor = Color3.fromRGB(13, 14, 19)
        ObsidianLib.Scheme.MainColor = Color3.fromRGB(22, 24, 31)
        ObsidianLib.Scheme.AccentColor = Color3.fromRGB(59, 130, 246)
        ObsidianLib.Scheme.OutlineColor = Color3.fromRGB(43, 47, 60)
        ObsidianLib.Scheme.FontColor = Color3.fromRGB(244, 245, 248)
        ObsidianLib:SetFont(Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Medium))
    end)

    local bootIcon = "crosshair"
    if Icons and type(Icons.PreloadHubLogo) == "function" then
        local logoId, okLogo = Icons.PreloadHubLogo(CONFIG.CustomPfp, CONFIG.RepoBase)
        if okLogo and type(logoId) == "string" and (string.match(logoId, "^rbxasset://") or string.match(logoId, "^content://")) then
            bootIcon = logoId
        end
    end

    local loading = ObsidianLib:CreateLoading({
        Title = CONFIG.HubName,
        Icon = bootIcon,
        IconSize = UDim2.fromOffset(26, 26),
        LoadingIconTweenTime = 0.9,
        CurrentStep = 1,
        TotalSteps = 5,
        AlwaysOnTop = true,
        WindowWidth = 430,
        WindowHeight = 250,
    })

    _G.__VxnqrCleanup = function()
        pcall(function()
            if ObsidianLib and ObsidianLib.Unload then
                ObsidianLib:Unload()
            end
        end)
    end

    local function stepWait(sec)
        if not fast then task.wait(sec) end
    end

    local function showLoaderError(msg, retryFn)
        if not loading or loading.Destroyed then
            warn("[VXNQR HUB]", msg)
            return
        end
        pcall(function()
            loading:ShowErrorPage(true)
            loading:SetErrorMessage(tostring(msg or "Unknown loader error"))
            loading:SetErrorButtons({
                Retry = {
                    Title = "Retry",
                    Variant = "Primary",
                    Callback = function()
                        loading:ShowErrorPage(false)
                        loading:SetCurrentStep(1)
                        task.spawn(retryFn)
                    end,
                },
                Close = {
                    Title = "Close",
                    Variant = "Destructive",
                    Callback = function()
                        loading:Destroy()
                    end,
                },
            })
        end)
    end

    local function runPipeline()
        local okPipe, pipeErr = pcall(function()
            loading:SetMessage("Loading experience router...")
            loading:SetDescription("Checking supported game modules")
            loading:SetCurrentStep(1)

            local Registry, regErr = compileModule("core/registry.luau")
            if not Registry then
                showLoaderError(regErr, runPipeline)
                return
            end
            stepWait(0.14)

            loading:SetCurrentStep(2)
            local route = Registry.Detect()
            loading:SetMessage(route.ExperienceName or "Roblox Experience")
            loading:SetDescription(if route.Kind == "Dedicated" then "Matched dedicated script module" else "Routing to Universal fallback")
            stepWait(0.18)

            loading:SetCurrentStep(3)
            loading:SetMessage("Loading Obsidian UI addons...")
            loading:SetDescription("ThemeManager & SaveManager")
            local ThemeManager = loadRemoteLib(CONFIG.ObsidianBase .. "/addons/ThemeManager.lua", "Obsidian/ThemeManager")
            local SaveManager = loadRemoteLib(CONFIG.ObsidianBase .. "/addons/SaveManager.lua", "Obsidian/SaveManager")

            loading:SetCurrentStep(4)
            loading:SetMessage("Fetching " .. route.Name .. "...")
            loading:SetDescription("Preparing features & UI controls")
            local UILib, uiErr = compileModule("core/ui.luau")
            if not UILib then
                showLoaderError(uiErr, runPipeline)
                return
            end

            local modSrc, fetchErr = loadSource(route.File)
            if not modSrc then
                if route.Kind == "Dedicated" then
                    loading:SetDescription("Dedicated module unavailable — switching to Universal...")
                    modSrc, fetchErr = loadSource(Registry.UniversalFile)
                    if modSrc then
                        route.Kind = "Universal"
                        route.File = Registry.UniversalFile
                        route.Name = "Universal"
                    end
                end
                if not modSrc then
                    showLoaderError(fetchErr, runPipeline)
                    return
                end
            end

            local launchFn, modCompileErr = loadstring(modSrc, "=" .. route.File)
            if type(launchFn) ~= "function" then
                showLoaderError("Compile error in " .. route.File .. ": " .. tostring(modCompileErr), runPipeline)
                return
            end

            local revealed = false
            local function finishBootAndReveal(revealFn)
                if revealed then return end
                revealed = true
                if loading and not loading.Destroyed then
                    loading:SetCurrentStep(5)
                    loading:SetMessage("Ready")
                    loading:SetDescription(route.ExperienceName or "Loaded")
                    stepWait(0.16)
                    _G.__VxnqrBootedBefore = true
                    pcall(loading.Continue, loading)
                end
                if type(revealFn) == "function" then
                    pcall(revealFn)
                end
            end

            local okRun, runErr = pcall(launchFn, {
                Config = CONFIG,
                UI = UILib,
                ObsidianLib = ObsidianLib,
                ObsidianTheme = ThemeManager,
                ObsidianSave = SaveManager,
                Icons = Icons,
                Registry = Registry,
                Route = route,
                DeferShow = true,
                OnReady = finishBootAndReveal,
                LoadSource = loadSource,
                CompileModule = compileModule,
            })
            if not okRun then
                showLoaderError("Module error: " .. tostring(runErr), runPipeline)
                return
            end
            finishBootAndReveal(nil)
        end)
        if not okPipe then
            showLoaderError("Boot error: " .. tostring(pipeErr), runPipeline)
        end
    end

    task.spawn(runPipeline)
end

boot()
