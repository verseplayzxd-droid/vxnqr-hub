--[[
    VXNQR HUB - Universal Auto-Detect Loader (Phase 1 Keyless / Key-Ready)
    Supports both:
      1) Local workspace execution (vxnqr-hub/<path>) for offline testing
      2) GitHub raw hosting via CONFIG.RepoBase for single-line loadstring
]]

if _G.__VxnqrCleanup then
    pcall(_G.__VxnqrCleanup)
end

local CONFIG = {
    HubName = "VXNQR HUB",
    RepoBase = "https://raw.githubusercontent.com/verseplayzxd-droid/vxnqr-hub/main",
    CustomPfp = "assets/vxnqr_pfp.png",
    RequireKey = false, -- Phase 2: turn true once Universal + Per-Game scripts are finalized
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
    return nil, "Failed to fetch " .. relPath .. " (check RepoBase or connection)"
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
        pcall(function()
            intro:Close(true)
        end)
    end

    local function stepDelay(sec)
        if not fast then
            task.wait(sec)
        end
    end

    local function runPipeline()
        local okPipe, pipeErr = pcall(function()
            intro:SetProgress(0.16, "Loading game router...")
            local Registry, regErr = compileModule("core/registry.luau")
            if not Registry then
                intro:ShowError(regErr, runPipeline)
                return
            end
            stepDelay(0.18)

            intro:SetProgress(0.36, "Detecting current experience...")
            local route = Registry.Detect()
            local modeLabel = if route.Kind == "Dedicated"
                then (route.ExperienceName .. " • Dedicated")
                else (route.ExperienceName .. " • Universal")
            intro:SetGameText(modeLabel)
            stepDelay(0.28)

            -- Phase 2 key check hook (disabled while CONFIG.RequireKey == false)
            if CONFIG.RequireKey then
                intro:SetProgress(0.52, "Checking key authorization...")
                local KeySys, keyErr = compileModule("core/keysystem.luau")
                if KeySys and type(KeySys.Verify) == "function" then
                    local verified = KeySys.Verify(CONFIG, intro)
                    if not verified then
                        intro:ShowError("Key verification cancelled or invalid", runPipeline)
                        return
                    end
                elseif keyErr then
                    intro:ShowError(keyErr, runPipeline)
                    return
                end
            end

            intro:SetProgress(0.66, "Initializing frosted glass UI...")
            local UILib, uiErr = compileModule("core/ui.luau")
            if not UILib then
                intro:ShowError(uiErr, runPipeline)
                return
            end
            stepDelay(0.18)

            intro:SetProgress(0.84, "Loading " .. route.Name .. " module...")
            local modSrc, fetchErr = loadSource(route.File)
            if not modSrc then
                if route.Kind == "Dedicated" then
                    intro:SetProgress(0.86, "Dedicated script missing, loading Universal...")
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

            intro:SetProgress(1.0, "Launching " .. CONFIG.HubName .. "...")
            stepDelay(0.26)
            _G.__VxnqrBootedBefore = true
            intro:Close(fast)

            local okRun, runErr = pcall(launchFn, {
                Config = CONFIG,
                UI = UILib,
                Icons = Icons,
                Registry = Registry,
                Route = route,
                LoadSource = loadSource,
                CompileModule = compileModule,
            })
            if not okRun then
                warn("[VXNQR HUB] Module runtime error:", runErr)
            end
        end)
        if not okPipe then
            intro:ShowError("Boot error: " .. tostring(pipeErr), runPipeline)
        end
    end

    task.spawn(runPipeline)
end

boot()
