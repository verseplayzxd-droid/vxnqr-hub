--[[
    VXNQR HUB V3 - Preloaded Atomic-Reveal Loader
    Downloads the custom PNG icon atlas + modules cleanly during the splash screen,
    builds the main UI completely hidden in one pass, and reveals it zero-flicker at 100%.
]]

if _G.__VxnqrCleanup then
    pcall(_G.__VxnqrCleanup)
end

local CONFIG = {
    HubName = "VXNQR HUB",
    RepoBase = "https://raw.githubusercontent.com/verseplayzxd-droid/vxnqr-hub/main",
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
    local IntroMod, introErr = compileModule("core/intro.luau")
    if not IntroMod then
        warn("[VXNQR HUB] Intro failed:", introErr)
        return
    end

    local okIntro, intro = pcall(IntroMod.Start, {
        HubName = CONFIG.HubName,
        RepoBase = CONFIG.RepoBase,
        CustomPfp = CONFIG.CustomPfp,
        Icons = Icons,
        RequireKey = CONFIG.RequireKey,
        FastMode = fast,
    })
    if not okIntro or type(intro) ~= "table" then
        warn("[VXNQR HUB] Intro.Start error:", intro)
        return
    end

    _G.__VxnqrCleanup = function()
        pcall(function() intro:Close(true) end)
    end

    local function stepDelay(sec)
        if not fast then task.wait(sec) end
    end

    local function runPipeline()
        local okPipe, pipeErr = pcall(function()
            intro:SetProgress(0.14, "Loading router...", 1)
            local Registry, regErr = compileModule("core/registry.luau")
            if not Registry then
                intro:ShowError(regErr, runPipeline)
                return
            end
            stepDelay(0.14)

            intro:SetProgress(0.34, "Matching experience...", 2)
            local route = Registry.Detect()
            intro:SetGameText(route.ExperienceName, route.Kind)
            stepDelay(0.18)

            -- Preload 1024x384 custom icon pack + anime PFP into GPU memory ONCE during boot
            intro:SetProgress(0.56, "Syncing assets & icons...", 3)
            if Icons then
                if type(Icons.PreloadAll) == "function" then
                    pcall(Icons.PreloadAll, CONFIG.RepoBase, CONFIG.CustomPfp)
                elseif type(Icons.PreloadAtlas) == "function" then
                    pcall(Icons.PreloadAtlas, CONFIG.RepoBase)
                end
            end

            -- Phase 2 key check hook
            if CONFIG.RequireKey then
                intro:SetProgress(0.66, "Verifying key...", 3)
                local KeySys, keyErr = compileModule("core/keysystem.luau")
                if KeySys and type(KeySys.Verify) == "function" then
                    if not KeySys.Verify(CONFIG, intro) then
                        intro:ShowError("Key verification cancelled or invalid", runPipeline)
                        return
                    end
                elseif keyErr then
                    intro:ShowError(keyErr, runPipeline)
                    return
                end
            end

            intro:SetProgress(0.76, "Mounting interface...", 4)
            local UILib, uiErr = compileModule("core/ui.luau")
            if not UILib then
                intro:ShowError(uiErr, runPipeline)
                return
            end

            intro:SetProgress(0.90, "Building " .. route.Name .. "...", 4)
            local modSrc, fetchErr = loadSource(route.File)
            if not modSrc then
                if route.Kind == "Dedicated" then
                    intro:SetProgress(0.92, "Fallback to Universal...", 4)
                    modSrc, fetchErr = loadSource(Registry.UniversalFile)
                    if modSrc then
                        route.Kind = "Universal"
                        route.File = Registry.UniversalFile
                        route.Name = "Universal"
                    end
                end
                if not modSrc then
                    intro:ShowError(fetchErr, runPipeline)
                    return
                end
            end

            local launchFn, modCompileErr = loadstring(modSrc, "=" .. route.File)
            if type(launchFn) ~= "function" then
                intro:ShowError("Compile error in " .. route.File .. ": " .. tostring(modCompileErr), runPipeline)
                return
            end

            -- Handshake: build hidden UI first, hold briefly at 100%, then smoothly crossfade intro -> main hub
            local revealed = false
            local function finishBootAndReveal(revealFn)
                if revealed then return end
                revealed = true
                intro:SetProgress(1.0, "Ready", 5)
                task.wait(if fast then 0.08 else 0.22)
                _G.__VxnqrBootedBefore = true
                task.spawn(function() intro:Close(false) end)
                if type(revealFn) == "function" then
                    pcall(revealFn)
                end
            end

            local okRun, runErr = pcall(launchFn, {
                Config = CONFIG,
                UI = UILib,
                Icons = Icons,
                Registry = Registry,
                Route = route,
                DeferShow = true,
                OnReady = finishBootAndReveal,
                LoadSource = loadSource,
                CompileModule = compileModule,
            })
            if not okRun then
                intro:ShowError("Module error: " .. tostring(runErr), runPipeline)
                return
            end
            finishBootAndReveal(nil)
        end)
        if not okPipe then
            intro:ShowError("Boot error: " .. tostring(pipeErr), runPipeline)
        end
    end

    task.spawn(runPipeline)
end

boot()
