-- /ENVYHUB goated
local Players = game:GetService("Players")
local RunService = game:GetService("RunService") -- UI animation and Speed controller
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local LP = Players.LocalPlayer
if not LP then return end

local _anyKeyListening = false
local State = {
    guiVisible = true,
    uiScale = 85,
    introEnabled = true,
    selectedIntroMusic = 1,
    -- User-facing speed configuration from Vynx.
    speedEnabled = false,
    selectedProfile = "Normal",
    manualCarry = false, -- Q toggles a manual override; auto detection stays independent.
    autoCarryEnabled = true,
    autoCarryMode = "NORMAL", -- SOFT also arms near enemy brainrot podiums.
    autoCarrying = false,
    autoCarrySource = "NONE",
    autoCarryRadius = 9.5,
    autoPlayEnabled = false,
    autoPlayActive = false,
    autoPlayPreference = "AUTO", -- choose side automatically unless user selects otherwise
    autoPlaySide = "NONE",
    autoPlayWaypoint = 0,
    autoPlayStatus = "IDLE",
    grabEnabled = false,
    -- Single Auto Grab: Y78 90% hold + close-range trigger (no V1/V2/0.5 modes).
    grabRadius = 61,
    grabDuration = 1.3,
    grabHoldRatio = 0.90,
    grabDelayRadius = 9,
    grabActive = false,
    grabStatus = "OFF",
    grabTarget = "NONE",
    grabPhase = "idle",
    grabProgress = 0,
    grabAttempts = 0,
    grabCarrySignals = 0,
    grabHudVisible = true,
    grabLastEventAt = -math.huge,
    speedMethod = "V2", -- Vynx's carry-speed selection method, not a separate physics engine.
    profiles = {
        Normal = {boost=60, steal=30},
        Lagger = {boost=15, steal=24.5},
    },
    customs = {},
    -- PHASE 3AB: movement + survival (opt-in, except keybind actions)
    infiniteJumpEnabled = false, infJumpMode = "MANUAL", jumpPower = 55,
    autoTPDownEnabled = false, autoTPDownHeight = 20,
    dropMode = "STAND", dropActive = false, dropStatus = "IDLE",
    antiRagdollEnabled = false, antiFlingEnabled = false,
    antiDieEnabled = false, instaResetBusy = false, survivalStatus = "IDLE",
    -- Phase 3C: Vynx-derived bat modes. Runtime statuses are NOT persisted.
    batAimbotEnabled=false, batAimbotMode="NORMAL", batAimbotVersion="V1",
    tpBatEnabled=false, tpBatVersion="V1", autoSwingEnabled=false,
    batCounterEnabled=false, batApproachSpeed=62, batTargetRange=90,
    batSwingRange=6, batSwingCooldown=0.16, batTarget="NONE",batStatus="IDLE",
    -- Phase 3D: true visual state; saved in the same verified config file.
    espEnabled=false, espNamesEnabled=true, skeletonESPEnabled=false,
    tracerEnabled=false, espMaxDistance=450, visualStatus="OFF",
    customFovEnabled=false, customFov=90, stretchEnabled=false,
    stretchIntensity=0.75, skyEnabled=false, skyPreset="blue",
    -- Phase 3E: all new settings saved by verified config. HUD visuals are local only.
    perfAntiLagEnabled=false,perfFPSBoostEnabled=false,
    perfAccessoriesHidden=false,perfDarkModeEnabled=false,
    perfStatus="OFF",fpsHudEnabled=false,
    speedOverheadEnabled=true,speedOverheadSize=18,
    grabHudScale=100,grabHudTransparency=5,
    -- Original V6 mechanics, retained V7 toggles and verified JSON config.
    unwalkEnabled=false,medusaCounterEnabled=false,
    otherPlayerOverheadEnabled=true,antiDropEnabled=true,
    noPlayerCollisionEnabled=true,antiDropStatus="OFF",medusaStatus="IDLE",
    -- One movable grid, default at the center of the right edge.
    mobileButtonsEnabled=UIS.TouchEnabled,
    mobileButtonsLocked=true,
    mobileButtonsScale=100,
    mobileButtonsX=.98,mobileButtonsY=.5,
    -- Per-button screen positions (scale 0-1). Empty = use default grid layout.
    mobileButtonPos={},
}
function State.GetProfile()
    return State.profiles[State.selectedProfile] or State.profiles.Normal
end
function State.UsingCarrySpeed()
    return State.manualCarry or (State.autoCarryEnabled and State.autoCarrying)
end
function State.ActiveSpeed()
    local p = State.GetProfile()
    return State.UsingCarrySpeed() and p.steal or p.boost
end
-- Compensate client physics drag so the number you type is the speed you run.
-- Measured shortfall was ~2.3 at 59 and ~3 at 29; +3 covers both.
function State.AppliedSpeed(base)
    local spd = tonumber(base) or State.ActiveSpeed()
    if not spd or spd ~= spd or spd <= 0 then return 0 end
    return spd + 3
end
-- Auto Left / Auto Right always use Normal Boost (never Carry).
function State.AutoRouteSpeed()
    local p = State.profiles.Normal or State.GetProfile()
    return State.AppliedSpeed(p.boost)
end
function State.RefreshSpeedMode()
    if State.drawSpeedMode then State.drawSpeedMode() end
end
function State.SetProfile(name)
    if not State.profiles[name] then return end
    State.selectedProfile = name
    State.speedEnabled = true
    State.RefreshSpeedMode()
end
function State.SetManualCarry(on)
    State.manualCarry = on == true
    State.speedEnabled = true
    State.RefreshSpeedMode()
end
-- ENVY V6 Q: from Lagger jump back to Normal Carry; otherwise toggle Carry.
-- The existing automatic carry detector still takes priority when enabled.
function State.ToggleCarry()
    if State.selectedProfile=="Lagger" then
        State.SetProfile("Normal")
        State.SetManualCarry(true)
    else
        State.SetManualCarry(not State.manualCarry)
    end
end
function State.SetAutoCarry(on)
    State.autoCarryEnabled = on == true
    if not State.autoCarryEnabled then
        State.autoCarrying = false
        State.autoCarrySource = "NONE"
    end
    State.RefreshSpeedMode()
end
-- ENVY V6 R phase cycle: enter Lagger Carry, then toggle Lagger Normal/Carry.
-- Press Q to exit Lagger into Normal Carry, matching the uploaded V6 behavior.
function State.ToggleLagger()
    if State.selectedProfile~="Lagger" then
        State.SetProfile("Lagger")
        State.SetManualCarry(true)
    else
        State.SetManualCarry(not State.manualCarry)
    end
end

local KB = {
    AutoLeft  = {kb = Enum.KeyCode.Z, gp = nil},
    AutoRight = {kb = Enum.KeyCode.C, gp = nil},
    AutoPlay  = {kb = nil, gp = nil}, -- Vynx leaves the key unbound by default.
    AutoGrab  = {kb = nil, gp = nil}, -- optional Phase 2B keybind
    Drop      = {kb = Enum.KeyCode.X, gp = nil},
    TPFloor   = {kb = Enum.KeyCode.F, gp = nil},
    AutoBat   = {kb = Enum.KeyCode.E, gp = nil},
    Speed     = {kb = Enum.KeyCode.Q, gp = nil},
    Lagger    = {kb = Enum.KeyCode.R, gp = nil},
    LaggerCarry={kb = nil, gp = nil},
    GuiHide   = {kb = Enum.KeyCode.LeftControl, gp = nil},
    InstaReset= {kb = nil, gp = nil},
    TPBat = {kb = Enum.KeyCode.P, gp=nil},
    AutoSwing = {kb=nil, gp=nil},
    BatCounter = {kb=nil, gp=nil},
}


-- PHASE 2C | VERIFIED CONFIG STORAGE -----------------------------------------
-- All persistence goes through JSON and executor-provided file APIs.
-- Never report a successful save until readfile confirms the written bytes.
-- Original V6 optional Anti Drop metatable hook is enabled separately after config load.
local Config = {
    file = "ENVY_V7_Config.json", version = 2,
    lastSaved = nil, lastObserved = nil,
    lastChangeAt = nil, pollAcc = 0, retryAt = 0,
    loaded = false, status = "NOT SAVED", savedAt = "NEVER",
    enabled = true, suspended = false,
}
local PreviewState = {toggles = {}, inputs = {}}
State.Visual = {ui={}, entries={}, live=false, highlighted=0, tracked=0, cameraBound=false}
State.Performance = {ui={}, Refresh=nil, SetAccessories=nil, SetDark=nil, SetStatus=nil}
State.Hud = {ui={}, ApplyGrabHUD=nil, ApplyOverhead=nil, ApplyFPS=nil}
State.Mechanics = {ui={}, ApplyUnwalk=nil, ApplyMedusa=nil, ApplyAntiDrop=nil,
    ApplyNoCollision=nil, ApplyOtherOverhead=nil, Refresh=nil}
local configStatusLabel, configSavedAtLabel, saveBtn
local function configStatus(message)
    Config.status = message
    if configStatusLabel then configStatusLabel.Text = message end
    if configSavedAtLabel then configSavedAtLabel.Text = Config.savedAt end
end
local function configFileFunction(name)
    local direct
    if name == "writefile" then direct = writefile
    elseif name == "readfile" then direct = readfile
    else direct = isfile end
    if type(direct) == "function" then return direct end
    local environments = {}
    if type(getgenv) == "function" then
        local ok,env = pcall(getgenv)
        if ok and type(env) == "table" then environments[#environments + 1] = env end
    end
    if type(syn) == "table" then environments[#environments + 1] = syn end
    for _,env in ipairs(environments) do
        local f = env[name]
        if type(f) == "function" then return f end
    end
    return nil
end
local function configNumber(value,default,lo,hi)
    value = tonumber(value)
    if not value or value ~= value or value == math.huge or value == -math.huge then return default end
    return math.clamp(value,lo,hi)
end
local function configEqual(a,b)
    if type(a) ~= type(b) then return false end
    if type(a) ~= "table" then return a == b end
    for k,v in pairs(a) do if not configEqual(v,b[k]) then return false end end
    for k in pairs(b) do if a[k] == nil then return false end end
    return true
end
function Config.Capture()
    local profiles, customs, bindings = {}, {}, {}
    local previewToggles, previewInputs = {}, {}
    for k,v in pairs(PreviewState.toggles) do previewToggles[k]=v end
    for k,v in pairs(PreviewState.inputs) do previewInputs[k]=v end
    for _,name in ipairs({"Normal","Lagger"}) do
        local p = State.profiles[name]
        profiles[name] = {boost=p.boost,steal=p.steal}
    end
    for _,name in ipairs(State.customs) do
        local p = State.profiles[name]
        if p then
            profiles[name] = {boost=p.boost,steal=p.steal}
            customs[#customs + 1] = name
        end
    end
    for name,entry in pairs(KB) do
        bindings[name] = {kb=entry.kb and entry.kb.Name or "",gp=entry.gp and entry.gp.Name or ""}
    end
    return {
        version=Config.version,
        settings={
            speedEnabled=State.speedEnabled,selectedProfile=State.selectedProfile,
            manualCarry=State.manualCarry,autoCarryEnabled=State.autoCarryEnabled,
            autoCarryMode=State.autoCarryMode,autoCarryRadius=State.autoCarryRadius,
            speedMethod=State.speedMethod,
            mobileButtonsEnabled=State.mobileButtonsEnabled,
            mobileButtonsLocked=State.mobileButtonsLocked,
            mobileButtonsScale=State.mobileButtonsScale,
            mobileButtonsX=State.mobileButtonsX,mobileButtonsY=State.mobileButtonsY,
            mobileButtonPos=State.mobileButtonPos,
            autoPlayEnabled=State.autoPlayEnabled,autoPlayPreference=State.autoPlayPreference,
            grabEnabled=State.grabEnabled,
            grabRadius=State.grabRadius,grabDuration=State.grabDuration,
            grabHoldRatio=State.grabHoldRatio,grabDelayRadius=State.grabDelayRadius,
            grabHudVisible=State.grabHudVisible,
            uiScale=State.uiScale,introEnabled=State.introEnabled,
            selectedIntroMusic=State.selectedIntroMusic,guiVisible=State.guiVisible,
            batAimbotEnabled=State.batAimbotEnabled,batAimbotMode=State.batAimbotMode,
            batAimbotVersion=State.batAimbotVersion,tpBatEnabled=State.tpBatEnabled,
            tpBatVersion=State.tpBatVersion,autoSwingEnabled=State.autoSwingEnabled,
            batCounterEnabled=State.batCounterEnabled,
            batApproachSpeed=State.batApproachSpeed,batTargetRange=State.batTargetRange,
            batSwingRange=State.batSwingRange,batSwingCooldown=State.batSwingCooldown,
            espEnabled=State.espEnabled,espNamesEnabled=State.espNamesEnabled,
            skeletonESPEnabled=State.skeletonESPEnabled,tracerEnabled=State.tracerEnabled,
            espMaxDistance=State.espMaxDistance,
            customFovEnabled=State.customFovEnabled,customFov=State.customFov,
            stretchEnabled=State.stretchEnabled,stretchIntensity=State.stretchIntensity,
            skyEnabled=State.skyEnabled,skyPreset=State.skyPreset,
            perfAntiLagEnabled=State.perfAntiLagEnabled,
            perfFPSBoostEnabled=State.perfFPSBoostEnabled,
            perfAccessoriesHidden=State.perfAccessoriesHidden,
            perfDarkModeEnabled=State.perfDarkModeEnabled,
            fpsHudEnabled=State.fpsHudEnabled,
            speedOverheadEnabled=State.speedOverheadEnabled,
            speedOverheadSize=State.speedOverheadSize,
            unwalkEnabled=State.unwalkEnabled,medusaCounterEnabled=State.medusaCounterEnabled,
            otherPlayerOverheadEnabled=State.otherPlayerOverheadEnabled,
            antiDropEnabled=State.antiDropEnabled,noPlayerCollisionEnabled=State.noPlayerCollisionEnabled,
            grabHudScale=State.grabHudScale,
            grabHudTransparency=State.grabHudTransparency,
            infiniteJumpEnabled=State.infiniteJumpEnabled,infJumpMode=State.infJumpMode,
            jumpPower=State.jumpPower,autoTPDownEnabled=State.autoTPDownEnabled,
            autoTPDownHeight=State.autoTPDownHeight,dropMode=State.dropMode,
            antiRagdollEnabled=State.antiRagdollEnabled,
            antiFlingEnabled=State.antiFlingEnabled,antiDieEnabled=State.antiDieEnabled,
        },
        profiles=profiles,customs=customs,keybinds=bindings,
        preview={toggles=previewToggles,inputs=previewInputs},
    }
end
local function configKeyCode(name)
    if type(name) ~= "string" or name == "" then return nil end
    local ok,value = pcall(function() return Enum.KeyCode[name] end)
    return ok and value or nil
end
function Config.Apply(data)
    if type(data) ~= "table" or data.version ~= Config.version or type(data.settings) ~= "table" then
        return false,"UNRECOGNIZED CONFIG"
    end
    local d = data.settings
    for _,key in ipairs({"speedEnabled","manualCarry","autoCarryEnabled","autoPlayEnabled",
        "grabEnabled","grabHudVisible","introEnabled","guiVisible",
        "infiniteJumpEnabled","autoTPDownEnabled","antiRagdollEnabled",
        "antiFlingEnabled","antiDieEnabled","batAimbotEnabled","tpBatEnabled",
        "autoSwingEnabled","batCounterEnabled","espEnabled","espNamesEnabled",
        "skeletonESPEnabled","tracerEnabled","customFovEnabled","stretchEnabled",
        "skyEnabled","perfAntiLagEnabled","perfFPSBoostEnabled",
        "perfAccessoriesHidden","perfDarkModeEnabled","fpsHudEnabled",
        "speedOverheadEnabled","mobileButtonsEnabled","mobileButtonsLocked",
        "unwalkEnabled","medusaCounterEnabled","otherPlayerOverheadEnabled",
        "antiDropEnabled","noPlayerCollisionEnabled"}) do
        if type(d[key]) == "boolean" then State[key] = d[key] end
    end
    if d.autoCarryMode == "NORMAL" or d.autoCarryMode == "SOFT" then State.autoCarryMode=d.autoCarryMode end
    if d.speedMethod == "V1" or d.speedMethod == "V2" then State.speedMethod=d.speedMethod end
    if d.autoPlayPreference == "AUTO" or d.autoPlayPreference == "LEFT" or d.autoPlayPreference == "RIGHT" then
        State.autoPlayPreference=d.autoPlayPreference
    end
    if d.batAimbotMode=="NORMAL" or d.batAimbotMode=="BYPASS" then State.batAimbotMode=d.batAimbotMode end
    if d.batAimbotVersion=="V1" or d.batAimbotVersion=="V2" or d.batAimbotVersion=="V3" then State.batAimbotVersion=d.batAimbotVersion end
    if d.tpBatVersion=="V1" or d.tpBatVersion=="V2" then State.tpBatVersion=d.tpBatVersion end
    State.batApproachSpeed=configNumber(d.batApproachSpeed,State.batApproachSpeed,10,120)
    State.batTargetRange=configNumber(d.batTargetRange,State.batTargetRange,10,200)
    State.batSwingRange=configNumber(d.batSwingRange,State.batSwingRange,2,15)
    State.batSwingCooldown=configNumber(d.batSwingCooldown,State.batSwingCooldown,.08,1.5)
    State.espMaxDistance=math.floor(configNumber(d.espMaxDistance,State.espMaxDistance,25,1500)+.5)
    State.customFov=math.floor(configNumber(d.customFov,State.customFov,30,120)+.5)
    State.stretchIntensity=configNumber(d.stretchIntensity,State.stretchIntensity,0,1.5)
    State.speedOverheadSize=math.floor(configNumber(d.speedOverheadSize,State.speedOverheadSize,12,32)+.5)
    State.mobileButtonsScale=math.floor(configNumber(d.mobileButtonsScale,State.mobileButtonsScale,65,135)+.5)
    State.mobileButtonsX=configNumber(d.mobileButtonsX,State.mobileButtonsX,0,1)
    State.mobileButtonsY=configNumber(d.mobileButtonsY,State.mobileButtonsY,0,1)
    if type(d.mobileButtonPos)=="table" then
        State.mobileButtonPos={}
        for id,pos in pairs(d.mobileButtonPos) do
            if type(id)=="string" and type(pos)=="table" then
                local x=tonumber(pos.x) or tonumber(pos[1])
                local y=tonumber(pos.y) or tonumber(pos[2])
                if x and y and x==x and y==y then
                    State.mobileButtonPos[id]={x=math.clamp(x,0,1),y=math.clamp(y,0,1)}
                end
            end
        end
    end
    State.grabHudScale=math.floor(configNumber(d.grabHudScale,State.grabHudScale,65,150)+.5)
    State.grabHudTransparency=math.floor(configNumber(d.grabHudTransparency,State.grabHudTransparency,0,85)+.5)
    -- Older configs could store both values, but only one visual optimization is active at a time.
    if State.perfFPSBoostEnabled then State.perfAntiLagEnabled=false end
    if type(d.skyPreset)=="string" and table.find({"blue","sunset","galaxy","cherry","aurora","ocean","dusk","toxic"},d.skyPreset) then
        State.skyPreset=d.skyPreset
    end
    if d.infJumpMode == "MANUAL" or d.infJumpMode == "HOLD" then State.infJumpMode=d.infJumpMode end
    if d.dropMode == "STAND" or d.dropMode == "JUMP" or d.dropMode == "WALKFLING" then State.dropMode=d.dropMode end
    State.jumpPower=configNumber(d.jumpPower,State.jumpPower,20,150)
    State.autoTPDownHeight=configNumber(d.autoTPDownHeight,State.autoTPDownHeight,1,1000)
    State.autoCarryRadius=configNumber(d.autoCarryRadius,State.autoCarryRadius,1,25)
    State.grabDuration=configNumber(d.grabDuration,State.grabDuration,.2,5)
    State.grabRadius=math.floor(configNumber(d.grabRadius,State.grabRadius,1,150)+.5)
    State.grabHoldRatio=configNumber(d.grabHoldRatio,State.grabHoldRatio,.5,1)
    State.grabDelayRadius=configNumber(d.grabDelayRadius,State.grabDelayRadius,1,30)
    State.uiScale=math.floor(configNumber(d.uiScale,100,50,150)+.5)
    State.selectedIntroMusic=math.floor(configNumber(d.selectedIntroMusic,1,1,9)+.5)
    local sourceProfiles=type(data.profiles)=="table" and data.profiles or {}
    for _,name in ipairs({"Normal","Lagger"}) do
        local saved=sourceProfiles[name]
        if type(saved)=="table" then
            State.profiles[name].boost=configNumber(saved.boost,State.profiles[name].boost,0,500)
            State.profiles[name].steal=configNumber(saved.steal,State.profiles[name].steal,0,500)
        end
    end
    State.customs={}
    for name in pairs(State.profiles) do
        if name~="Normal" and name~="Lagger" then State.profiles[name]=nil end
    end
    if type(data.customs)=="table" then
        for _,name in ipairs(data.customs) do
            if #State.customs>=8 then break end
            local p=sourceProfiles[name]
            if type(name)=="string" and name~="" and #name<=22 and not State.profiles[name]
                and type(p)=="table" then
                State.profiles[name]={boost=configNumber(p.boost,59,0,500),steal=configNumber(p.steal,29,0,500)}
                State.customs[#State.customs+1]=name
            end
        end
    end
    if type(d.selectedProfile)=="string" and State.profiles[d.selectedProfile] then
        State.selectedProfile=d.selectedProfile
    else
        State.selectedProfile="Normal"
    end
    if type(data.keybinds)=="table" then
        for name,entry in pairs(KB) do
            local saved=data.keybinds[name]
            if type(saved)=="table" then
                entry.kb=configKeyCode(saved.kb)
                entry.gp=configKeyCode(saved.gp)
            end
        end
    end
    if type(data.preview)=="table" then
        PreviewState.toggles={}
        PreviewState.inputs={}
        for k,v in pairs(type(data.preview.toggles)=="table" and data.preview.toggles or {}) do
            if type(k)=="string" and type(v)=="boolean" and k~="Mechanics/Auto Steal (Preview)"
                and k~="Mechanics/Bat Counter" then PreviewState.toggles[k]=v end
        end
        for k,v in pairs(type(data.preview.inputs)=="table" and data.preview.inputs or {}) do
            if type(k)=="string" and type(v)=="number" and v==v and math.abs(v)<1000000
                and k~="Mechanics/Steal Radius" then
                PreviewState.inputs[k]=v
            end
        end
    end
    for _,oldKey in ipairs({"Performance/Anti Lag","Performance/Stretch Rez",
        "Performance/Remove Accessories","Performance/Dark Mode"}) do
        PreviewState.toggles[oldKey]=nil
    end
    return true
end
function Config.Load()
    local read = configFileFunction("readfile")
    if not read then configStatus("NO FILE ACCESS: readfile"); return false end
    local exists = configFileFunction("isfile")
    if exists then
        local ok,found=pcall(exists,Config.file)
        if ok and not found then configStatus("NO SAVED CONFIG"); return false end
    end
    local ok,raw=pcall(read,Config.file)
    if not ok or type(raw)~="string" or raw=="" then
        configStatus("NO SAVED CONFIG")
        return false
    end
    local decoded,data=pcall(function() return HttpService:JSONDecode(raw) end)
    if not decoded then
        Config.suspended=true
        configStatus("INVALID JSON / MANUAL SAVE TO REPLACE")
        return false
    end
    local applied,reason=Config.Apply(data)
    if not applied then
        Config.suspended=true
        configStatus(reason or "LOAD FAILED")
        return false
    end
    Config.loaded=true
    Config.lastSaved=Config.Capture()
    Config.lastObserved=Config.Capture()
    Config.savedAt="LOADED"
    configStatus("CONFIG LOADED")
    return true
end
function Config.Save(manual)
    if Config.suspended and not manual then return false,"INVALID CONFIG; MANUAL SAVE NEEDED" end
    local write=configFileFunction("writefile")
    local read=configFileFunction("readfile")
    if not write or not read then
        configStatus("FILES UNSUPPORTED: readfile + writefile")
        return false,"File APIs missing"
    end
    local snapshot=Config.Capture()
    local encodedOk,payload=pcall(function() return HttpService:JSONEncode(snapshot) end)
    if not encodedOk or type(payload)~="string" or payload=="" then
        configStatus("JSON ENCODE FAILED")
        return false,"Encode failed"
    end
    local ok,err=pcall(write,Config.file,payload)
    if not ok then
        configStatus("WRITE FAILED: "..tostring(err):sub(1,55))
        return false,tostring(err)
    end
    local verified,actual=pcall(read,Config.file)
    if not verified or actual~=payload then
        configStatus("SAVE FAILED: FILE MISMATCH")
        return false,"Read-back mismatch"
    end
    local parseOk,roundtrip=pcall(function() return HttpService:JSONDecode(actual) end)
    if not parseOk or type(roundtrip)~="table" or roundtrip.version~=Config.version then
        configStatus("SAVE FAILED: VERIFY JSON")
        return false,"Read-back JSON invalid"
    end
    Config.suspended=false
    Config.lastSaved=snapshot
    Config.lastObserved=Config.Capture()
    Config.lastChangeAt=nil
    Config.savedAt=os.date("%H:%M:%S")
    configStatus(manual and "SAVED + VERIFIED" or "AUTO SAVED + VERIFIED")
    return true
end
function Config.Poll(dt)
    if not Config.enabled or Config.suspended then return end
    Config.pollAcc=Config.pollAcc+(dt or 0)
    if Config.pollAcc<0.8 then return end
    Config.pollAcc=0
    local now=os.clock()
    local current=Config.Capture()
    if configEqual(current,Config.lastSaved) then
        Config.lastObserved=current
        Config.lastChangeAt=nil
        return
    end
    if not configEqual(current,Config.lastObserved) then
        Config.lastObserved=current
        Config.lastChangeAt=now
        return
    end
    if Config.lastChangeAt and now-Config.lastChangeAt>=1.2 and now>=Config.retryAt then
        local ok=Config.Save(false)
        if not ok then Config.retryAt=now+10 end
    end
end
-- Load after the prior ENVY GUI has been destroyed, flushing its pending saves.

local BG         = Color3.fromRGB(0, 0, 0)
local SIDEBAR_BG = Color3.fromRGB(0, 0, 0)
local CARD_BG    = Color3.fromRGB(14, 14, 14)
local CARD_HOV   = Color3.fromRGB(24, 24, 24)
local BORDER     = Color3.fromRGB(40, 40, 40)
local BORDER2    = Color3.fromRGB(70, 70, 70)
local WHITE      = Color3.fromRGB(255, 255, 255)
local DIM        = Color3.fromRGB(160, 160, 160)
local DIM2       = Color3.fromRGB(45, 45, 45)
local KB_BG      = Color3.fromRGB(10, 10, 10)
local INPUT_BG   = Color3.fromRGB(10, 10, 10)

for _, name in pairs({"EnvyHubGUI"}) do
	local old = game:GetService("CoreGui"):FindFirstChild(name)
	if old then old:Destroy() end
	local pg = LP:FindFirstChild("PlayerGui")
	if pg then local o = pg:FindFirstChild(name); if o then o:Destroy() end end
end
Config.Load() -- Restore before creating any UI widgets.
local function makeDraggable(frame)
	local dragging, dragInput, dragStart, startPos = false, nil, nil, nil
	frame.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging = true; dragStart = inp.Position; startPos = frame.Position
			inp.Changed:Connect(function() if inp.UserInputState == Enum.UserInputState.End then dragging = false end end)
		end
	end)
	frame.InputChanged:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then dragInput = inp end
	end)
	UIS.InputChanged:Connect(function(inp)
		if inp == dragInput and dragging then
			local d = inp.Position - dragStart
			frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset+d.X, startPos.Y.Scale, startPos.Y.Offset+d.Y)
		end
	end)
end

local modeValLbl, progressFill, progressPct, progressRadLbl
local activeSpeedLbl, carryStatusLbl, speedFamilyUpdater, speedMethodUpdater, autoCarryModeUpdater, autoCarryUpdater, speedEnabledUpdater, refreshCustomRows
-- UI callbacks are declared here, assigned by the Auto Play runtime below.
local setAutoPlay, toggleAutoPlaySide
-- Combat UI callbacks: assigned once after engines have been initialized.
local CombatAPI = {}
function State.RefreshCombatUI()
    -- Do not create new tweens on every status/HUD refresh.
    local last=CombatAPI.last or {}
    CombatAPI.last=last
    if CombatAPI.aimVisual and last.aim~=State.batAimbotEnabled then
        last.aim=State.batAimbotEnabled; CombatAPI.aimVisual(last.aim)
    end
    if CombatAPI.tpVisual and last.tp~=State.tpBatEnabled then
        last.tp=State.tpBatEnabled; CombatAPI.tpVisual(last.tp)
    end
    if CombatAPI.swingVisual and last.swing~=State.autoSwingEnabled then
        last.swing=State.autoSwingEnabled; CombatAPI.swingVisual(last.swing)
    end
    if CombatAPI.counterVisual and last.counter~=State.batCounterEnabled then
        last.counter=State.batCounterEnabled; CombatAPI.counterVisual(last.counter)
    end
    if CombatAPI.statusLabel and CombatAPI.statusLabel.Text~=State.batStatus then CombatAPI.statusLabel.Text=State.batStatus end
    if CombatAPI.targetLabel and CombatAPI.targetLabel.Text~=State.batTarget then CombatAPI.targetLabel.Text=State.batTarget end
    if CombatAPI.tpVersionUI and last.tpVer~=State.tpBatVersion then
        last.tpVer=State.tpBatVersion; CombatAPI.tpVersionUI()
    end
end
-- Phase 3AB callbacks are connected after the main Speed/Auto engines initialize.
local runTPDown, runDrop, runInstaReset
local autoLeftVisual,autoRightVisual,autoTPDownVisual,infJumpVisual
local antiRagdollVisual,antiFlingVisual,antiDieVisual
local moveStatusLabel,survivalStatusLabel,dropStatusLabel
local function refreshMovementAndSurvival()
    if autoLeftVisual then autoLeftVisual(State.autoPlayActive and State.autoPlaySide=="LEFT") end
    if autoRightVisual then autoRightVisual(State.autoPlayActive and State.autoPlaySide=="RIGHT") end
    if autoTPDownVisual then autoTPDownVisual(State.autoTPDownEnabled) end
    if infJumpVisual then infJumpVisual(State.infiniteJumpEnabled) end
    if antiRagdollVisual then antiRagdollVisual(State.antiRagdollEnabled) end
    if antiFlingVisual then antiFlingVisual(State.antiFlingEnabled) end
    if antiDieVisual then antiDieVisual(State.antiDieEnabled) end
    if moveStatusLabel then moveStatusLabel.Text=State.autoPlayStatus end
    if survivalStatusLabel then survivalStatusLabel.Text=State.survivalStatus end
    if dropStatusLabel then dropStatusLabel.Text=State.dropStatus end
end
local autoPlayToggleVisual, autoPlaySideRefresh, autoPlayStatusLabel, autoPlaySideLabel, autoPlayWaypointLabel
local setAutoGrab, grabToggleVisual, grabStatusLabel, grabTargetLabel
local grabAttemptsLabel, grabRadiusBox, grabHudToggleVisual, grabHudCleanup
local previousGrabEnabled,previousGrabHudVisible=nil,nil
function State.RefreshAutoGrabUI()
    -- Avoid spawning new switch tweens every time status changes.
    if grabToggleVisual and previousGrabEnabled~=State.grabEnabled then
        previousGrabEnabled=State.grabEnabled
        grabToggleVisual(State.grabEnabled)
    end
    if grabHudToggleVisual and previousGrabHudVisible~=State.grabHudVisible then
        previousGrabHudVisible=State.grabHudVisible
        grabHudToggleVisual(State.grabHudVisible)
    end
    if grabStatusLabel then grabStatusLabel.Text=State.grabStatus end
    if grabTargetLabel then grabTargetLabel.Text=State.grabTarget end
    if grabAttemptsLabel then
        grabAttemptsLabel.Text=tostring(State.grabAttempts).." ATTEMPTS / "..tostring(State.grabCarrySignals).." CARRY SIGNALS"
    end
end
function State.RefreshAutoPlayUI()
    if autoPlayToggleVisual then autoPlayToggleVisual(State.autoPlayEnabled) end
    if autoLeftVisual then autoLeftVisual(State.autoPlayActive and State.autoPlaySide=="LEFT") end
    if autoRightVisual then autoRightVisual(State.autoPlayActive and State.autoPlaySide=="RIGHT") end
    if autoPlaySideRefresh then autoPlaySideRefresh() end
    if autoPlayStatusLabel then autoPlayStatusLabel.Text = State.autoPlayStatus end
    if autoPlaySideLabel then autoPlaySideLabel.Text = State.autoPlaySide end
    if autoPlayWaypointLabel then
        autoPlayWaypointLabel.Text = State.autoPlayWaypoint > 0 and (tostring(State.autoPlayWaypoint).." / 2") or "-- / 2"
    end
end
State.drawSpeedMode = function()
    if modeValLbl then modeValLbl.Text = State.selectedProfile end
    if activeSpeedLbl then
        activeSpeedLbl.Text = string.format("%g  /  %s", State.ActiveSpeed(), State.UsingCarrySpeed() and "CARRY" or "BOOST")
    end
    if carryStatusLbl then
        if not State.autoCarryEnabled then
            carryStatusLbl.Text = State.manualCarry and "MANUAL (Q)" or "AUTO OFF"
        elseif State.autoCarrying then
            carryStatusLbl.Text = "AUTO: " .. State.autoCarrySource
        elseif State.manualCarry then
            carryStatusLbl.Text = "MANUAL (Q)"
        else
            carryStatusLbl.Text = "WAITING"
        end
    end
    if speedFamilyUpdater then speedFamilyUpdater() end
    if speedMethodUpdater then speedMethodUpdater() end
    if autoCarryUpdater then autoCarryUpdater(State.autoCarryEnabled) end
    if autoCarryModeUpdater then autoCarryModeUpdater() end
    if speedEnabledUpdater then speedEnabledUpdater(State.speedEnabled) end
    if refreshCustomRows then refreshCustomRows() end
end

local normalBox, carryBox, laggerBox, laggerBox2, stealDurBox, uiScaleBox, saveBtn

local gui = Instance.new("ScreenGui")
gui.Name = "EnvyHubGUI"
gui.ResetOnSpawn = false
gui.DisplayOrder = 10
gui.IgnoreGuiInset = true
if not pcall(function() gui.Parent = game:GetService("CoreGui") end) then gui.Parent = LP:WaitForChild("PlayerGui") end
local W, H, SW = 420, 400, 78
local PW = 140
local CORNER = 14
local uiScaleValue = State.uiScale
local mainUIScale = nil
local main = Instance.new("Frame", gui)
main.Name = "Main"
main.Size = UDim2.new(0, W, 0, H)
main.Position = UDim2.new(0, 50, 0, 50)
main.BackgroundColor3 = BG
main.BorderSizePixel = 0
main.Active = true
main.ClipsDescendants = true
Instance.new("UICorner", main).CornerRadius = UDim.new(0, CORNER)
local mainStroke = Instance.new("UIStroke", main)
mainStroke.Color = Color3.fromRGB(65,65,72)
mainStroke.Transparency=.35
mainStroke.Thickness = 1
makeDraggable(main)
mainUIScale = Instance.new("UIScale", main)
mainUIScale.Scale = uiScaleValue / 100

local topbar = Instance.new("Frame", main)
topbar.Size = UDim2.new(1, 0, 0, 38)
topbar.BackgroundColor3 = Color3.fromRGB(8, 8, 8)
topbar.BorderSizePixel = 0
topbar.ZIndex = 10
Instance.new("UICorner", topbar).CornerRadius = UDim.new(0, CORNER)
local topPatch = Instance.new("Frame", topbar)
topPatch.Size = UDim2.new(1, 0, 0, CORNER)
topPatch.Position = UDim2.new(0, 0, 1, -CORNER)
topPatch.BackgroundColor3 = Color3.fromRGB(8, 8, 8)
topPatch.BorderSizePixel = 0
topPatch.ZIndex = 9
local topDiv = Instance.new("Frame", topbar)
topDiv.Size = UDim2.new(1, 0, 0, 1)
topDiv.Position = UDim2.new(0, 0, 1, -1)
topDiv.BackgroundColor3 = BORDER
topDiv.BorderSizePixel = 0
topDiv.ZIndex = 11
local titleLbl = Instance.new("TextLabel", topbar)
titleLbl.Size = UDim2.new(0, 160, 1, 0)
titleLbl.Position = UDim2.new(0, 14, 0, 0)
titleLbl.BackgroundTransparency = 1
titleLbl.Text = "ENVY  /  HUB"
titleLbl.TextColor3 = WHITE
titleLbl.Font = Enum.Font.GothamBlack
titleLbl.TextSize = 13
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.ZIndex = 12
local verLbl = Instance.new("TextLabel", topbar)
verLbl.Size = UDim2.new(0, 130, 1, 0)
verLbl.Position = UDim2.new(0, 100, 0, 0)
verLbl.BackgroundTransparency = 1
verLbl.Text = "discord.gg/envyhub"
verLbl.TextColor3 = DIM
verLbl.Font = Enum.Font.Gotham
verLbl.TextSize = 9
verLbl.TextXAlignment = Enum.TextXAlignment.Left
verLbl.ZIndex = 12
minBtn = Instance.new("TextButton", topbar)
minBtn.Size = UDim2.new(0, 26, 0, 26)
minBtn.Position = UDim2.new(1, -36, 0.5, -13)
minBtn.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
minBtn.BorderSizePixel = 0
minBtn.Text = "–"
minBtn.TextColor3 = WHITE
minBtn.Font = Enum.Font.GothamBlack
minBtn.TextSize = 16
minBtn.ZIndex = 13
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 6)
Instance.new("UIStroke", minBtn).Color = BORDER
minBtn.MouseEnter:Connect(function() TweenService:Create(minBtn, TweenInfo.new(0.1), {BackgroundColor3=Color3.fromRGB(40,40,40)}):Play() end)
minBtn.MouseLeave:Connect(function() TweenService:Create(minBtn, TweenInfo.new(0.1), {BackgroundColor3=Color3.fromRGB(18,18,18)}):Play() end)

local portrait = Instance.new("Frame", main)
portrait.Size = UDim2.new(0, PW, 1, -38)
portrait.Position = UDim2.new(0, 0, 0, 38)
portrait.BackgroundColor3 = Color3.fromRGB(6, 6, 6)
portrait.BorderSizePixel = 0
portrait.ClipsDescendants = true
portrait.ZIndex = 3
local portCorner = Instance.new("UICorner", portrait)
portCorner.CornerRadius = UDim.new(0, CORNER)
local portTopPatch = Instance.new("Frame", portrait)
portTopPatch.Size = UDim2.new(1, 0, 0, CORNER)
portTopPatch.BackgroundColor3 = Color3.fromRGB(6, 6, 6)
portTopPatch.BorderSizePixel = 0
portTopPatch.ZIndex = 2
local portRightPatch = Instance.new("Frame", portrait)
portRightPatch.Size = UDim2.new(0, CORNER, 1, 0)
portRightPatch.Position = UDim2.new(1, -CORNER, 0, 0)
portRightPatch.BackgroundColor3 = Color3.fromRGB(6, 6, 6)
portRightPatch.BorderSizePixel = 0
portRightPatch.ZIndex = 2
local portImg = Instance.new("ImageLabel", portrait)
portImg.Size = UDim2.new(1, 0, 1, 0)
portImg.BackgroundTransparency = 1
portImg.Image = "rbxassetid://105044056375613"
portImg.ScaleType = Enum.ScaleType.Crop
portImg.ZIndex = 3
local vigFrame = Instance.new("Frame", portrait)
vigFrame.Size = UDim2.new(0.5, 0, 1, 0)
vigFrame.Position = UDim2.new(0.5, 0, 0, 0)
vigFrame.BackgroundColor3 = BG
vigFrame.BorderSizePixel = 0
vigFrame.ZIndex = 4
local vigGrad = Instance.new("UIGradient", vigFrame)
vigGrad.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0), })
local portBot = Instance.new("Frame", portrait)
portBot.Size = UDim2.new(1, 0, 0.3, 0)
portBot.Position = UDim2.new(0, 0, 0.7, 0)
portBot.BackgroundColor3 = BG
portBot.BorderSizePixel = 0
portBot.ZIndex = 4
local botGrad = Instance.new("UIGradient", portBot)
botGrad.Rotation = 90
botGrad.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0), })
local nameTag = Instance.new("TextLabel", portrait)
nameTag.Size = UDim2.new(1, -8, 0, 22)
nameTag.Position = UDim2.new(0, 8, 1, -52)
nameTag.BackgroundTransparency = 1
nameTag.Text = "ENVY HUB"
nameTag.TextColor3 = WHITE
nameTag.Font = Enum.Font.GothamBlack
nameTag.TextSize = 13
nameTag.TextXAlignment = Enum.TextXAlignment.Left
nameTag.ZIndex = 6
local nameLine = Instance.new("Frame", portrait)
nameLine.Size = UDim2.new(0.7, 0, 0, 1)
nameLine.Position = UDim2.new(0, 8, 1, -30)
nameLine.BackgroundColor3 = WHITE
nameLine.BorderSizePixel = 0
nameLine.ZIndex = 6
local byTag = Instance.new("TextLabel", portrait)
byTag.Size = UDim2.new(1, -8, 0, 14)
byTag.Position = UDim2.new(0, 8, 1, -26)
byTag.BackgroundTransparency = 1
byTag.Text = "discord.gg/envyhub"
byTag.TextColor3 = DIM
byTag.Font = Enum.Font.Gotham
byTag.TextSize = 9
byTag.TextXAlignment = Enum.TextXAlignment.Left
byTag.ZIndex = 6
local portDiv = Instance.new("Frame", main)
portDiv.Size = UDim2.new(0, 1, 1, -38)
portDiv.Position = UDim2.new(0, PW, 0, 38)
portDiv.BackgroundColor3 = BORDER
portDiv.BorderSizePixel = 0
portDiv.ZIndex = 5
local sidebar

sidebar = Instance.new("Frame", main)
sidebar.Size = UDim2.new(0, SW, 1, -38)
sidebar.Position = UDim2.new(0, PW + 1, 0, 38)
sidebar.BackgroundColor3 = SIDEBAR_BG
sidebar.BorderSizePixel = 0
sidebar.ZIndex = 5
sidebar.ClipsDescendants = false
local sideTopPatch = Instance.new("Frame", main)
sideTopPatch.Size = UDim2.new(0, SW, 0, CORNER)
sideTopPatch.Position = UDim2.new(0, PW + 1, 0, 38)
sideTopPatch.BackgroundColor3 = SIDEBAR_BG
sideTopPatch.BorderSizePixel = 0
sideTopPatch.ZIndex = 4
local sideDiv = Instance.new("Frame", sidebar)
sideDiv.Size = UDim2.new(0, 1, 1, 0)
sideDiv.Position = UDim2.new(1, -1, 0, 0)
sideDiv.BackgroundColor3 = BORDER
sideDiv.BorderSizePixel = 0
sideDiv.ZIndex = 6
local content = Instance.new("Frame", main)
content.Name = "ContentArea"
content.Size = UDim2.new(1, -(PW + 1 + SW + 1), 1, -38 - CORNER)
content.Position = UDim2.new(0, PW + 1 + SW + 1, 0, 38)
content.BackgroundColor3 = BG
content.BackgroundTransparency = 0
content.BorderSizePixel = 0
content.ClipsDescendants = true
content.ZIndex = 2
local mini

mini = Instance.new("TextButton", gui)
mini.Name = "EnvyMini"
mini.Size = UDim2.new(0, 160, 0, 30)
mini.Position = UDim2.new(0, 50, 0, 50)
mini.BackgroundColor3 = Color3.fromRGB(8, 8, 8)
mini.BorderSizePixel = 0
mini.Text = "ENVY HUB"
mini.TextColor3 = WHITE
mini.Font = Enum.Font.GothamBold
mini.TextSize = 11
mini.TextXAlignment = Enum.TextXAlignment.Center
mini.ZIndex = 20
mini.Visible = false
Instance.new("UICorner", mini).CornerRadius = UDim.new(0, 8)
local miniStroke = Instance.new("UIStroke", mini)
miniStroke.Color = Color3.fromRGB(0, 0, 0)
miniStroke.Thickness = 1
makeDraggable(mini)
local function showGui() main.Visible=true; mini.Visible=false; State.guiVisible=true end
local function hideGui() main.Visible=false; mini.Visible=true; State.guiVisible=false end
minBtn.MouseButton1Click:Connect(hideGui)
mini.MouseButton1Click:Connect(showGui)
mini.MouseEnter:Connect(function() TweenService:Create(mini,TweenInfo.new(0.1),{BackgroundColor3=Color3.fromRGB(24, 24, 24)}):Play() end)
mini.MouseLeave:Connect(function() TweenService:Create(mini,TweenInfo.new(0.1),{BackgroundColor3=Color3.fromRGB(8, 8, 8)}):Play() end)

local tabs = {}
local tabPages = {}
-- Keep section layout references in an existing table to avoid Luau main-local limits.
tabPages.__ENVY_tidy = {}
local activeTabName = nil
local switchTab
local tabDefs = { {name="Speed"}, {name="Auto"}, {name="Combat"}, {name="Visuals"}, {name="Settings"}, }
local tabListFrame = Instance.new("Frame", sidebar)
tabListFrame.Size = UDim2.new(1, 0, 1, 0)
tabListFrame.Position = UDim2.new(0, 0, 0, 0)
tabListFrame.BackgroundTransparency = 1
tabListFrame.BorderSizePixel = 0
tabListFrame.ZIndex = 6
local tabLL = Instance.new("UIListLayout", tabListFrame)
tabLL.SortOrder = Enum.SortOrder.LayoutOrder
tabLL.Padding = UDim.new(0, 3)
local tabPad = Instance.new("UIPadding", tabListFrame)
tabPad.PaddingTop = UDim.new(0, 8)
tabPad.PaddingLeft = UDim.new(0, 4)
tabPad.PaddingRight = UDim.new(0, 4)
local ACTIVE_TAB_BG  = Color3.fromRGB(35,35,40)
local ACTIVE_TAB_TXT = WHITE
local IDLE_TAB_BG    = Color3.fromRGB(16, 16, 16)
local IDLE_TAB_TXT   = Color3.fromRGB(155,155,166)
switchTab = function(name)
	activeTabName = name
	for _, td in ipairs(tabDefs) do
		local t = tabs[td.name]
		local isA = td.name == name
        if t.rail then t.rail.Visible=isA end
		TweenService:Create(t.frame, TweenInfo.new(0.14), {BackgroundColor3 = isA and ACTIVE_TAB_BG or IDLE_TAB_BG}):Play()
		TweenService:Create(t.lbl,   TweenInfo.new(0.14), {TextColor3 = isA and ACTIVE_TAB_TXT or IDLE_TAB_TXT}):Play()
		tabPages[td.name].Visible = isA
	end
end

local pageLOs = {}
for i, td in ipairs(tabDefs) do
	local btn = Instance.new("TextButton", tabListFrame)
	btn.Size = UDim2.new(1, 0, 0, 38)
	btn.BackgroundColor3 = IDLE_TAB_BG
	btn.BorderSizePixel = 0
	btn.Text = ""
	btn.LayoutOrder = i
	btn.ZIndex = 7
	-- Rectangle category tabs (no rounded corners)
	local lbl = Instance.new("TextLabel", btn)
	lbl.Size = UDim2.new(1, -6, 1, 0)
	lbl.Position = UDim2.new(0, 6, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = td.name
	lbl.TextColor3 = IDLE_TAB_TXT
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 10
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextWrapped = true
	lbl.ZIndex = 9
	-- Left selection bar (sharp rectangle)
	local rail=Instance.new("Frame",btn)
	rail.Name="SelectionRail"
	rail.Size=UDim2.new(0,3,1,0)
	rail.Position=UDim2.new(0,0,0,0)
	rail.BackgroundColor3=WHITE
	rail.BorderSizePixel=0
	rail.ZIndex=9
	rail.Visible=false
	tabs[td.name] = {frame=btn, lbl=lbl,rail=rail}
	local page = Instance.new("ScrollingFrame", content)
	page.Size = UDim2.new(1, 0, 1, 0)
	page.BackgroundColor3 = BG
	page.BackgroundTransparency = 0
	page.BorderSizePixel = 0
	page.ScrollBarThickness = 2
	page.ScrollBarImageColor3 = BORDER2
	page.AutomaticCanvasSize = Enum.AutomaticSize.Y
	page.CanvasSize = UDim2.new(0, 0, 0, 0)
	page.Visible = false
	page.ZIndex = 3
	local pll = Instance.new("UIListLayout", page)
	pll.SortOrder = Enum.SortOrder.LayoutOrder
	pll.Padding = UDim.new(0, 10)
	local pp = Instance.new("UIPadding", page)
	pp.PaddingLeft = UDim.new(0, 8)
	pp.PaddingRight = UDim.new(0, 8)
	pp.PaddingTop = UDim.new(0, 10)
	pp.PaddingBottom = UDim.new(0, 10)
	tabPages[td.name] = page
	pageLOs[td.name] = 0
	btn.MouseButton1Click:Connect(function() switchTab(td.name) end)
	btn.MouseEnter:Connect(function()
		if activeTabName ~= td.name then TweenService:Create(btn, TweenInfo.new(0.1), {BackgroundColor3=Color3.fromRGB(28, 28, 28)}):Play() end
	end)
	btn.MouseLeave:Connect(function()
		if activeTabName ~= td.name then TweenService:Create(btn, TweenInfo.new(0.1), {BackgroundColor3=IDLE_TAB_BG}):Play() end
	end)
end

local function lo(tabName) pageLOs[tabName] = pageLOs[tabName] + 1; return pageLOs[tabName] end
local function pg(tabName)
    local section = tabPages.__ENVY_tidy[tabName]
    return (section and section.body) or tabPages[tabName]
end

-- ENVY compact organized sections. Each section owns the SAME original cards,
-- inputs and callbacks. Collapsing only hides UI: it does not disable gameplay.
-- Manual height calculation avoids AutoSize/UIListLayout issues under UI Scale.
local function makeSecHeader(tabName, text, minor)
    if (tabName == "Speed" or tabName == "Settings") and not minor then
        local section = Instance.new("Frame",tabPages[tabName])
        section.Name = "ENVY_Section_"..text:gsub("[^%w]","_")
        section.Size = UDim2.new(1,0,0,46)
        section.BackgroundColor3 = Color3.fromRGB(9,9,9)
        section.BorderSizePixel = 0
        section.LayoutOrder = lo(tabName)
        section.ClipsDescendants = true
        section.ZIndex = 4
        Instance.new("UICorner",section).CornerRadius = UDim.new(0,10)
        local sectionBorder = Instance.new("UIStroke",section)
        sectionBorder.Color = BORDER
        sectionBorder.Thickness = 1
        sectionBorder.Transparency = .15

        local head = Instance.new("TextButton",section)
        head.Name = "SectionTitle"
        head.Size = UDim2.new(1,-16,0,34)
        head.Position = UDim2.fromOffset(8,5)
        head.BackgroundTransparency = 1
        head.AutoButtonColor = false
        head.Text = text:upper()
        head.TextColor3 = WHITE
        head.Font = Enum.Font.GothamBold
        head.TextSize = 10
        head.TextXAlignment = Enum.TextXAlignment.Left
        head.ZIndex = 8

        local indicator = Instance.new("TextLabel",head)
        indicator.Name = "ExpandIndicator"
        indicator.Size = UDim2.fromOffset(20,22)
        indicator.Position = UDim2.new(1,-22,.5,-11)
        indicator.BackgroundColor3 = Color3.fromRGB(22,22,22)
        indicator.BorderSizePixel = 0
        indicator.Text = "−"
        indicator.TextColor3 = WHITE
        indicator.TextSize = 17
        indicator.Font = Enum.Font.GothamBold
        indicator.ZIndex = 9
        Instance.new("UICorner",indicator).CornerRadius = UDim.new(0,5)

        local divider = Instance.new("Frame",section)
        divider.Size = UDim2.new(1,-16,0,1)
        divider.Position = UDim2.fromOffset(8,42)
        divider.BorderSizePixel = 0
        divider.BackgroundColor3 = BORDER
        divider.ZIndex = 5

        local body = Instance.new("Frame",section)
        body.Name = "SectionContent"
        body.Position = UDim2.fromOffset(0,46)
        body.Size = UDim2.new(1,0,0,0)
        body.BackgroundTransparency = 1
        body.ZIndex = 5
        local list = Instance.new("UIListLayout",body)
        list.SortOrder = Enum.SortOrder.LayoutOrder
        list.Padding = UDim.new(0,6)
        local opened = (text ~= "Custom Presets" and text ~= "Keyboard Shortcuts")
        local function resize()
            local count, height = 0, 0
            for _, child in ipairs(body:GetChildren()) do
                if child:IsA("GuiObject") then
                    count += 1
                    height += child.Size.Y.Offset
                end
            end
            height += math.max(count-1,0)*6
            local target = opened and (54 + height) or 46
            if section.Size.Y.Offset ~= target then
                section.Size = UDim2.new(1,0,0,target)
            end
            local wantedHeight = opened and height or 0
            if body.Size.Y.Offset ~= wantedHeight then
                body.Size = UDim2.new(1,0,0,wantedHeight)
            end
            body.Visible = opened
            divider.Visible = opened
            indicator.Text = opened and "−" or "+"
        end
        head.MouseButton1Click:Connect(function()
            if _anyKeyListening then return end
            opened = not opened
            resize()
        end)
        body.ChildAdded:Connect(function(child)
            if child:IsA("GuiObject") then task.defer(resize) end
        end)
        body.ChildRemoved:Connect(function(child)
            if child:IsA("GuiObject") then task.defer(resize) end
        end)
        list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(resize)
        tabPages.__ENVY_tidy[tabName] = {body=body,frame=section}
        resize()
        return
    end

	local f = Instance.new("Frame", pg(tabName))
	f.Size = UDim2.new(1, 0, 0, 18)
	f.BackgroundTransparency = 1
	f.BorderSizePixel = 0
	f.LayoutOrder = lo(tabName)
	f.ZIndex = 4
	local t = Instance.new("TextLabel", f)
	t.Size = UDim2.new(1, 0, 1, 0)
	t.BackgroundTransparency = 1
	t.Text = text:upper()
	t.TextColor3 = WHITE
	t.Font = Enum.Font.GothamBold
	t.TextSize = 8
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.ZIndex = 5
	local line = Instance.new("Frame", f)
	line.Size = UDim2.new(1, 0, 0, 1)
	line.Position = UDim2.new(0, 0, 1, -1)
	line.BackgroundColor3 = BORDER
	line.BorderSizePixel = 0
	line.ZIndex = 4
end

local function baseCard(tabName, h2)
	local c = Instance.new("Frame", pg(tabName))
	c.Size = UDim2.new(1, 0, 0, (h2 or 38)+4)
	c.BackgroundColor3 = CARD_BG
	c.BorderSizePixel = 0
	c.LayoutOrder = lo(tabName)
	c.ZIndex = 4
	Instance.new("UICorner", c).CornerRadius = UDim.new(0, 10)
	local edge=Instance.new("UIStroke",c);edge.Color=BORDER;edge.Transparency=.25
 edge.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
 local surface=Instance.new("UIGradient",c);surface.Rotation=100;surface.Color=ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(205,205,215))
	c.MouseEnter:Connect(function() TweenService:Create(c, TweenInfo.new(0.1), {BackgroundColor3=CARD_HOV}):Play() end)
	c.MouseLeave:Connect(function() TweenService:Create(c, TweenInfo.new(0.1), {BackgroundColor3=CARD_BG}):Play() end)
	return c
end

local function cLabel(p, text, x, w, sz, col, font, xa)
	local l = Instance.new("TextLabel", p)
	l.Size = UDim2.new(0, w or 140, 1, 0)
	l.Position = UDim2.new(0, x or 10, 0, 0)
	l.BackgroundTransparency = 1
	l.Text = text
	l.TextColor3 = col or WHITE
	l.Font = font or Enum.Font.GothamBold
	l.TextSize = sz or 11
	l.TextXAlignment = xa or Enum.TextXAlignment.Left
	l.ZIndex = 10
	return l
end

local function makePillToggle(parent, defOn, onToggle)
	local PW2, PH = 36, 19
	local pbg = Instance.new("Frame", parent)
	pbg.Size = UDim2.new(0, PW2, 0, PH)
	pbg.Position = UDim2.new(1, -(PW2+10), 0.5, -PH/2)
	pbg.BackgroundColor3 = defOn and WHITE or Color3.fromRGB(16, 16, 16)
	pbg.BorderSizePixel = 0
	pbg.ZIndex = 8
	Instance.new("UICorner", pbg).CornerRadius = UDim.new(0, 10)
	local ps = Instance.new("UIStroke", pbg); ps.Color = defOn and WHITE or BORDER2; ps.Thickness = 1
	local dot = Instance.new("Frame", pbg)
	dot.Size = UDim2.new(0, 13, 0, 13)
	dot.Position = defOn and UDim2.new(1, -15, 0.5, -6) or UDim2.new(0, 2, 0.5, -6)
	dot.BackgroundColor3 = defOn and BG or DIM2
	dot.BorderSizePixel = 0
	dot.ZIndex = 9
	Instance.new("UICorner", dot).CornerRadius = UDim.new(0, 4)
	local isOn = defOn or false
	local function setV(on)
		isOn = on
		TweenService:Create(pbg, TweenInfo.new(0.18), {BackgroundColor3=on and WHITE or Color3.fromRGB(16, 16, 16)}):Play()
		TweenService:Create(ps,  TweenInfo.new(0.18), {Color=on and WHITE or BORDER2}):Play()
		TweenService:Create(dot, TweenInfo.new(0.18, Enum.EasingStyle.Back), {
			Position = on and UDim2.new(1,-15,0.5,-6) or UDim2.new(0,2,0.5,-6), BackgroundColor3 = on and BG or DIM2
		}):Play()
	end
	local clk = Instance.new("TextButton", parent)
	clk.Size = UDim2.new(1, 0, 1, 0)
	clk.BackgroundTransparency = 1
	clk.Text = ""
	clk.ZIndex = 6
	clk.MouseButton1Click:Connect(function()
		if _anyKeyListening then return end
		isOn = not isOn; setV(isOn); if onToggle then pcall(onToggle, isOn) end
	end)
	return setV
end

local function makeKB(parent, kbEntry, onChange)
	local b = Instance.new("TextButton", parent)
	b.Size = UDim2.new(0, 44, 0, 20)
	b.BackgroundColor3 = KB_BG
	b.BorderSizePixel = 0
	local function getDisplayText()
		if kbEntry.gp then return "GP:"..kbEntry.gp.Name
		elseif kbEntry.kb then return kbEntry.kb.Name
		else return "None" end
	end
	b.Text = getDisplayText()
	b.TextColor3 = WHITE
	b.Font = Enum.Font.GothamBold
	b.TextSize = 8
	b.ZIndex = 11
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)
	local bs = Instance.new("UIStroke", b); bs.Color = BORDER2; bs.Thickness = 1
	local li = false; local lc; local pv = b.Text
	b.MouseButton1Click:Connect(function()
		if li then li=false; _anyKeyListening=false; if lc then lc:Disconnect(); lc=nil end; b.Text=pv; b.TextColor3=WHITE; return end
		pv=b.Text; li=true; _anyKeyListening=true; b.Text="···"; b.TextColor3=DIM
		TweenService:Create(bs, TweenInfo.new(0.1), {Color=WHITE}):Play()
		lc = UIS.InputBegan:Connect(function(inp)
			if not li then return end
			local isKb = inp.UserInputType == Enum.UserInputType.Keyboard
			local isGp = inp.UserInputType == Enum.UserInputType.Gamepad1
			if not isKb and not isGp then return end
			if inp.KeyCode == Enum.KeyCode.Escape then li=false; _anyKeyListening=false; if lc then lc:Disconnect(); lc=nil end
				b.Text=pv; b.TextColor3=WHITE; TweenService:Create(bs,TweenInfo.new(0.1),{Color=BORDER2}):Play(); return
			end
			if isGp then kbEntry.gp = inp.KeyCode; kbEntry.kb = nil
				b.Text = "GP:"..inp.KeyCode.Name; pv = b.Text
			else kbEntry.kb = inp.KeyCode; kbEntry.gp = nil
				b.Text = inp.KeyCode.Name; pv = b.Text
			end
			b.TextColor3=WHITE
			li=false; _anyKeyListening=false; if lc then lc:Disconnect(); lc=nil end
			TweenService:Create(bs, TweenInfo.new(0.1), {Color=BORDER2}):Play()
			if onChange then onChange(inp.KeyCode) end
		end)
	end)
	return b
end

local function rowToggle(tabName, label, sub, defOn, onToggle)
	local c = baseCard(tabName, sub and 48 or 38)
	local title = cLabel(c, label, 10, 160, 11, WHITE, Enum.Font.GothamBold)
	if sub then
        title.Size = UDim2.fromOffset(160, 17)
        title.Position = UDim2.fromOffset(10, 7)
        title.TextTruncate = Enum.TextTruncate.AtEnd
		local sl = cLabel(c, sub, 10, 170, 9, DIM, Enum.Font.Gotham)
        sl.Size = UDim2.fromOffset(170, 13)
        sl.Position = UDim2.fromOffset(10, 29)
        sl.TextWrapped = false
        sl.TextTruncate = Enum.TextTruncate.AtEnd
	end
	return makePillToggle(c, defOn, onToggle)
end

local function rowToggleKB(tabName, label, sub, kbEntry, defOn, onToggle, onKeyChange)
	local c = baseCard(tabName, sub and 48 or 38)
	local title = cLabel(c, label, 10, 120, 11, WHITE, Enum.Font.GothamBold)
	if sub then
        title.Size = UDim2.fromOffset(120, 17)
        title.Position = UDim2.fromOffset(10, 7)
        title.TextTruncate = Enum.TextTruncate.AtEnd
		local sl = cLabel(c, sub, 10, 150, 9, DIM, Enum.Font.Gotham)
        sl.Size = UDim2.new(1, -116, 0, 13)
        sl.Position = UDim2.fromOffset(10, 29)
        sl.TextWrapped = false
        sl.TextTruncate = Enum.TextTruncate.AtEnd
	end
	local kb = makeKB(c, kbEntry, function(k) if onKeyChange then onKeyChange(k) end end)
	kb.Position = UDim2.new(1, -(44+10+36+8), 0.5, -10)
	kb.ZIndex = 11
	local PW2, PH = 36, 19
	local pbg = Instance.new("Frame", c)
	pbg.Size = UDim2.new(0, PW2, 0, PH)
	pbg.Position = UDim2.new(1, -(PW2+10), 0.5, -PH/2)
	pbg.BackgroundColor3 = defOn and WHITE or Color3.fromRGB(16, 16, 16)
	pbg.BorderSizePixel = 0
	pbg.ZIndex = 8
	Instance.new("UICorner", pbg).CornerRadius = UDim.new(0, 10)
	local ps = Instance.new("UIStroke", pbg); ps.Color = defOn and WHITE or BORDER2; ps.Thickness = 1
	local dot = Instance.new("Frame", pbg)
	dot.Size = UDim2.new(0, 13, 0, 13)
	dot.Position = defOn and UDim2.new(1, -15, 0.5, -6) or UDim2.new(0, 2, 0.5, -6)
	dot.BackgroundColor3 = defOn and BG or DIM2
	dot.BorderSizePixel = 0
	dot.ZIndex = 9
	Instance.new("UICorner", dot).CornerRadius = UDim.new(0, 4)
	local isOn = defOn or false
	local function setV(on)
		isOn = on
		TweenService:Create(pbg, TweenInfo.new(0.18), {BackgroundColor3=on and WHITE or Color3.fromRGB(16, 16, 16)}):Play()
		TweenService:Create(ps,  TweenInfo.new(0.18), {Color=on and WHITE or BORDER2}):Play()
		TweenService:Create(dot, TweenInfo.new(0.18, Enum.EasingStyle.Back), {
			Position = on and UDim2.new(1,-15,0.5,-6) or UDim2.new(0,2,0.5,-6), BackgroundColor3 = on and BG or DIM2
		}):Play()
	end
	local clk = Instance.new("TextButton", c)
	clk.Size = UDim2.new(1, 0, 1, 0)
	clk.BackgroundTransparency = 1
	clk.Text = ""
	clk.ZIndex = 6
	clk.MouseButton1Click:Connect(function()
		if _anyKeyListening then return end
		isOn = not isOn; setV(isOn); if onToggle then pcall(onToggle, isOn) end
	end)
	return setV, kb
end

local function rowKBOnly(tabName, label, sub, kbEntry, onKeyChange)
	local c = baseCard(tabName, sub and 48 or 38)
	local title = cLabel(c, label, 10, 160, 11, WHITE, Enum.Font.GothamBold)
	if sub then
        title.Size = UDim2.fromOffset(160, 17)
        title.Position = UDim2.fromOffset(10, 7)
        title.TextTruncate = Enum.TextTruncate.AtEnd
		local sl = cLabel(c, sub, 10, 170, 9, DIM, Enum.Font.Gotham)
        sl.Size = UDim2.fromOffset(170, 13)
        sl.Position = UDim2.fromOffset(10, 29)
        sl.TextWrapped = false
        sl.TextTruncate = Enum.TextTruncate.AtEnd
	end
	local kb = makeKB(c, kbEntry, function(k) if onKeyChange then onKeyChange(k) end end)
	kb.Position = UDim2.new(1, -(44+10), 0.5, -10)
	kb.ZIndex = 11
	return kb
end

local function rowInput(tabName, label, sub, default, onChange)
	local c = baseCard(tabName, sub and 48 or 38)
	local title = cLabel(c, label, 10, 130, 11, WHITE, Enum.Font.GothamBold)
	if sub then
        title.Size = UDim2.fromOffset(130, 17)
        title.Position = UDim2.fromOffset(10, 7)
        title.TextTruncate = Enum.TextTruncate.AtEnd
		local sl = cLabel(c, sub, 10, 160, 9, DIM, Enum.Font.Gotham)
        sl.Size = UDim2.new(1, -88, 0, 13)
        sl.Position = UDim2.fromOffset(10, 29)
        sl.TextWrapped = false
        sl.TextTruncate = Enum.TextTruncate.AtEnd
	end
	local box = Instance.new("TextBox", c)
	box.Size = UDim2.new(0, 64, 0, 24)
	box.Position = UDim2.new(1, -74, 0.5, -12)
	box.BackgroundColor3 = INPUT_BG
	box.BorderSizePixel = 0
	box.Text = tostring(default)
	box.TextColor3 = WHITE
	box.Font = Enum.Font.GothamBold
	box.TextSize = 11
	box.ClearTextOnFocus = false
	box.ZIndex = 11
	Instance.new("UICorner", box).CornerRadius = UDim.new(0, 5)
	local bs = Instance.new("UIStroke", box); bs.Color = BORDER2; bs.Thickness = 1; bs.ZIndex = 12
	box.Focused:Connect(function() TweenService:Create(bs, TweenInfo.new(0.1), {Color=WHITE}):Play() end)
	box.FocusLost:Connect(function()
		TweenService:Create(bs, TweenInfo.new(0.1), {Color=BORDER2}):Play()
		if onChange then local n = tonumber(box.Text); if n then onChange(n) else box.Text = tostring(default) end end
	end)
	return box
end

local function rowActionBtn(tabName, label, onClick)
	local b = Instance.new("TextButton", pg(tabName))
	b.Size = UDim2.new(1, 0, 0, 36)
	b.BackgroundColor3 = WHITE
	b.BorderSizePixel = 0
	b.Text = label
	b.TextColor3 = BG
	b.Font = Enum.Font.GothamBold
	b.TextSize = 11
	b.LayoutOrder = lo(tabName)
	b.ZIndex = 5
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
	b.MouseButton1Click:Connect(function()
		TweenService:Create(b, TweenInfo.new(0.08), {BackgroundColor3=Color3.fromRGB(200,200,200)}):Play()
		task.delay(0.15, function() TweenService:Create(b, TweenInfo.new(0.1), {BackgroundColor3=WHITE}):Play() end)
		if onClick then pcall(onClick) end
	end)
	b.MouseEnter:Connect(function() TweenService:Create(b, TweenInfo.new(0.1), {BackgroundColor3=Color3.fromRGB(210,210,210)}):Play() end)
	b.MouseLeave:Connect(function() TweenService:Create(b, TweenInfo.new(0.1), {BackgroundColor3=WHITE}):Play() end)
	return b
end


-- PHASE 2B | LIVE AUTO GRAB HUD -------------------------------------------
-- Lightweight renderer; the original MONEY engine scans independently on Heartbeat.
-- One persistent RenderStepped connection, throttled to ~30 updates/second.
do
    local function make(class, props, parent)
        local item=Instance.new(class)
        for key,value in pairs(props) do item[key]=value end
        item.Parent=parent
        return item
    end
    local function round(item,radius)
        make("UICorner",{CornerRadius=UDim.new(0,radius)},item)
    end
    -- Steal progress HUD styled like the reference pill bar:
    -- black body, white outline, E badge, discord.gg/envyhub, FPS/PING, STEALING status.
    local HUD_W, HUD_H = 280, 50
    local hud=make("Frame",{
        Name="EnvyStealHUD",Size=UDim2.fromOffset(HUD_W,HUD_H),
        Position=UDim2.new(0.5,-HUD_W/2,0,12),BackgroundColor3=Color3.fromRGB(0,0,0),
        BorderSizePixel=0,Active=true,ZIndex=25,Visible=false
    },gui)
    round(hud,14)
    local hudScale=Instance.new("UIScale",hud)
    local function applyGrabHudAppearance()
        local camera=workspace.CurrentCamera
        local maxScreenScale=camera and math.max(.35,(camera.ViewportSize.X-24)/HUD_W) or 1.5
        hudScale.Scale=math.min(State.grabHudScale/100,maxScreenScale)
        -- Force solid black body; transparency setting only softens the stroke slightly.
        hud.BackgroundColor3=Color3.fromRGB(0,0,0)
        hud.BackgroundTransparency=0
    end
    State.Hud.ApplyGrabHUD=applyGrabHudAppearance
    applyGrabHudAppearance()
    make("UIStroke",{Color=Color3.fromRGB(255,255,255),Transparency=.15,Thickness=1.5,ApplyStrokeMode=Enum.ApplyStrokeMode.Border},hud)

    -- Left badge: rounded square with "E"
    local crest=make("Frame",{
        Size=UDim2.fromOffset(26,26),Position=UDim2.fromOffset(8,8),
        BackgroundColor3=Color3.fromRGB(18,18,20),BorderSizePixel=0,ZIndex=26
    },hud)
    round(crest,8)
    make("UIStroke",{Color=Color3.fromRGB(255,255,255),Transparency=.55,Thickness=1},crest)
    make("TextLabel",{
        Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Text="E",
        Font=Enum.Font.GothamBlack,TextSize=13,TextColor3=WHITE,ZIndex=27
    },crest)

    -- Percentage (top-left of text cluster)
    local pctLabel=make("TextLabel",{
        Position=UDim2.fromOffset(40,6),Size=UDim2.fromOffset(48,14),
        BackgroundTransparency=1,Text="0%",TextColor3=WHITE,
        Font=Enum.Font.GothamBold,TextSize=12,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=26
    },hud)

    -- discord.gg/envyhub under percentage
    make("TextLabel",{
        Position=UDim2.fromOffset(40,20),Size=UDim2.fromOffset(130,11),
        BackgroundTransparency=1,Text="discord.gg/envyhub",
        TextColor3=Color3.fromRGB(170,170,175),Font=Enum.Font.GothamMedium,
        TextSize=8,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=26
    },hud)

    -- FPS / PING top-right
    local statsLabel=make("TextLabel",{
        Position=UDim2.new(1,-118,0,6),Size=UDim2.fromOffset(106,11),
        BackgroundTransparency=1,Text="FPS --  PING --ms",
        TextColor3=Color3.fromRGB(200,200,205),Font=Enum.Font.GothamBold,
        TextSize=8,TextXAlignment=Enum.TextXAlignment.Right,ZIndex=26
    },hud)

    -- Status on the right (STEALING / IDLE / etc.)
    local statusLabel=make("TextLabel",{
        Position=UDim2.new(1,-82,0,18),Size=UDim2.fromOffset(70,11),
        BackgroundTransparency=1,Text="IDLE",
        TextColor3=WHITE,Font=Enum.Font.GothamBold,
        TextSize=9,TextXAlignment=Enum.TextXAlignment.Right,ZIndex=26
    },hud)

    -- Segmented progress track
    local rail=make("Frame",{
        Position=UDim2.fromOffset(9,36),Size=UDim2.new(1,-18,0,7),
        BackgroundColor3=Color3.fromRGB(28,28,32),BorderSizePixel=0,
        ClipsDescendants=true,ZIndex=26
    },hud)
    round(rail,3)
    make("UIStroke",{Color=Color3.fromRGB(255,255,255),Transparency=.82,Thickness=1},rail)
    local fill=make("Frame",{
        Size=UDim2.fromScale(0,1),BackgroundColor3=Color3.fromRGB(255,255,255),
        BorderSizePixel=0,ClipsDescendants=true,ZIndex=27
    },rail)
    round(fill,4)
    -- Soft segment dividers (visual only)
    for i=1,3 do
        make("Frame",{
            Size=UDim2.new(0,1,1,0),Position=UDim2.fromScale(i/4,0),
            BackgroundColor3=Color3.fromRGB(0,0,0),BackgroundTransparency=.35,
            BorderSizePixel=0,ZIndex=28
        },rail)
    end

    local displayed,accum,clock=0,0,0
    local previousViewport=nil
    local fpsFrames,fpsLast,fpsValue=0,os.clock(),60
    local dragStart, dragPosition, dragging=nil,nil,false
    local function clampToScreen()
        local camera=workspace.CurrentCamera
        if not camera then return end
        local viewport=camera.ViewportSize
        applyGrabHudAppearance()
        local width=HUD_W*hudScale.Scale
        local height=HUD_H*hudScale.Scale
        hud.Size=UDim2.fromOffset(HUD_W,HUD_H)
        local pos=hud.Position
        local x=math.clamp(pos.X.Scale*viewport.X+pos.X.Offset,8,math.max(8,viewport.X-width-8))
        local y=math.clamp(pos.Y.Scale*viewport.Y+pos.Y.Offset,8,math.max(8,viewport.Y-height-8))
        hud.Position=UDim2.fromOffset(x,y)
    end
    hud.InputBegan:Connect(function(input)
        if input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch then return end
        dragging=true
        dragStart=input.Position
        dragPosition=hud.Position
        input.Changed:Connect(function()
            if input.UserInputState==Enum.UserInputState.End then dragging=false end
        end)
    end)
    local dragConnection=UIS.InputChanged:Connect(function(input)
        if not dragging or not dragStart then return end
        if input.UserInputType~=Enum.UserInputType.MouseMovement and input.UserInputType~=Enum.UserInputType.Touch then return end
        local delta=input.Position-dragStart
        hud.Position=UDim2.new(dragPosition.X.Scale,dragPosition.X.Offset+delta.X,dragPosition.Y.Scale,dragPosition.Y.Offset+delta.Y)
    end)
    local drawConnection
    drawConnection=RunService.RenderStepped:Connect(function(dt)
        if not hud.Parent then return end
        local enabled=State.grabHudVisible and (State.grabEnabled or State.grabActive or (os.clock()-State.grabLastEventAt<1.1))
        if hud.Visible~=enabled then hud.Visible=enabled end
        if not enabled then return end
        fpsFrames=fpsFrames+1
        local now=os.clock()
        if now-fpsLast>=0.5 then
            fpsValue=math.floor(fpsFrames/(now-fpsLast)+.5)
            fpsFrames=0
            fpsLast=now
            local ping=0
            pcall(function()
                ping=math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue())
            end)
            statsLabel.Text=string.format("FPS %d  PING %dms",fpsValue,ping)
        end
        accum=accum+math.max(dt,0)
        if accum<1/30 then return end
        local elapsed=math.min(accum,.15)
        accum=0
        clock=clock+elapsed
        local raw=math.clamp(tonumber(State.grabProgress) or 0,0,1)
        if raw~=raw then raw=0 end
        displayed=displayed+(raw-displayed)*(1-math.exp(-20*elapsed))
        if math.abs(displayed-raw)<.002 then displayed=raw end
        fill.Size=UDim2.fromScale(displayed,1)
        local percentage=tostring(math.floor(displayed*100+.5)).."%"
        if pctLabel.Text~=percentage then pctLabel.Text=percentage end
        local st=State.grabStatus or "OFF"
        local displayStatus="IDLE"
        if State.grabActive or st=="HOLDING" or st=="WAITING CLOSE" or st=="TRIGGERED" then
            displayStatus="STEALING"
        elseif st=="CARRYING" then
            displayStatus="CARRYING"
        elseif st=="SEARCHING" or st=="TARGET FOUND" then
            displayStatus="SEARCHING"
        elseif State.grabEnabled then
            displayStatus="READY"
        end
        if statusLabel.Text~=displayStatus then statusLabel.Text=displayStatus end
        local view=workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
        if view and view~=previousViewport then previousViewport=view;clampToScreen() end
    end)
    local closed=false
    grabHudCleanup=function()
        if closed then return end
        closed=true
        if drawConnection then drawConnection:Disconnect() end
        if dragConnection then dragConnection:Disconnect() end
    end
    gui.Destroying:Connect(grabHudCleanup)
end

-- Shared ENVY row constructors; organization below changes presentation only.
local function visualToggle(tabName, label, initial)
    local key=tabName.."/"..label
    local saved=PreviewState.toggles[key]
    if saved==nil then saved=initial==true end
    return rowToggle(tabName,label,nil,saved,function(on)
        PreviewState.toggles[key]=on
    end)
end
local function visualToggleKB(tabName, label, binding)
    local key=tabName.."/"..label
    return rowToggleKB(tabName,label,nil,binding,PreviewState.toggles[key]==true,function(on)
        PreviewState.toggles[key]=on
    end)
end
local function visualInput(tabName, label, initial)
    local key=tabName.."/"..label
    return rowInput(tabName,label,nil,PreviewState.inputs[key] or initial,function(value)
        if value==value and value~=math.huge and value~=-math.huge then PreviewState.inputs[key]=value end
    end)
end

makeSecHeader("Speed", "Speed Control")

-- Source has three named speed families, each with Boost and Steal speeds.
-- UI controls are native ENVY cards, never Vynx's original graphical library.
local function clampSpeed(value)
    if type(value) ~= "number" or value ~= value or value == math.huge or value == -math.huge then return nil end
    return math.floor(math.clamp(value, 0, 500) * 10 + 0.5) / 10
end

speedEnabledUpdater = rowToggle("Speed", "Speed Boost", nil, State.speedEnabled, function(on)
    State.speedEnabled = on
    State.RefreshSpeedMode()
end)
autoCarryUpdater = rowToggle("Speed", "Auto Carry Speed", nil, true, State.SetAutoCarry)

local function makeSelectRow(label, choices, valueFn, selectFn, tabName)
    local card = baseCard(tabName or "Speed", 46)
    local lbl = cLabel(card, label, 10, 195, 10, DIM, Enum.Font.GothamBold)
    lbl.Size = UDim2.new(1,-20,0,17)
    lbl.Position=UDim2.fromOffset(10,4)
    local controlArea = Instance.new("Frame",card)
    controlArea.Position = UDim2.fromOffset(8,21)
    controlArea.Size = UDim2.new(1,-16,0,23)
    controlArea.BackgroundTransparency = 1
    controlArea.ZIndex = 11
    local layout=Instance.new("UIListLayout",controlArea)
    layout.FillDirection = Enum.FillDirection.Horizontal
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    layout.Padding=UDim.new(0,3)
    local buttons={}
    for _, choice in ipairs(choices) do
        local b=Instance.new("TextButton", controlArea)
        b.Name="ENVY_"..choice
        b.Size=UDim2.new(1/#choices,-3,1,0)
        b.BackgroundColor3=KB_BG
        b.BorderSizePixel=0
        b.Font=Enum.Font.GothamBold
        b.TextSize=9
        b.TextColor3=DIM
        b.Text=choice
        b.ZIndex=12
        Instance.new("UICorner",b).CornerRadius=UDim.new(0,5)
        local stroke=Instance.new("UIStroke",b)
        stroke.Color=BORDER2
        stroke.Thickness=1
        buttons[choice]={button=b, stroke=stroke}
        b.MouseButton1Click:Connect(function()
            if _anyKeyListening then return end
            selectFn(choice)
        end)
    end
    local function refresh()
        local selected=valueFn()
        for choice, obj in pairs(buttons) do
            local active=choice==selected
            obj.button.BackgroundColor3=active and WHITE or KB_BG
            obj.button.TextColor3=active and BG or DIM
            obj.stroke.Color=active and WHITE or BORDER2
        end
    end
    refresh()
    return refresh
end

autoCarryModeUpdater=makeSelectRow("Carry Detection", {"NORMAL", "SOFT"},
    function() return State.autoCarryMode end,
    function(mode)
        State.autoCarryMode = mode
        State.RefreshSpeedMode()
    end)
speedFamilyUpdater=makeSelectRow("Active Speed Family", {"Normal", "Lagger"},
    function() return State.selectedProfile end, State.SetProfile)
speedMethodUpdater=makeSelectRow("Carry Handling", {"V1", "V2"},
    function() return State.speedMethod end,
    function(method)
        State.speedMethod=method
        -- V1/V2 is retained for compatibility; the speed ENGINE always uses V6 Velocity.
        State.RefreshSpeedMode()
    end)

makeSecHeader("Speed", "Boost / Carry Values")
makeSecHeader("Speed", "Normal", true)
local function makeProfileInput(family, field, label)
    local b
    b=rowInput("Speed",label,nil,State.profiles[family][field],function(value)
        local num=clampSpeed(value)
        if not num then b.Text=tostring(State.profiles[family][field]);return end
        State.profiles[family][field]=num
        b.Text=tostring(num)
        State.RefreshSpeedMode()
    end)
    return b
end
makeProfileInput("Normal","boost","Normal Boost")
makeProfileInput("Normal","steal","Normal Carry")
makeSecHeader("Speed", "Lagger", true)
makeProfileInput("Lagger","boost","Lagger Boost")
makeProfileInput("Lagger","steal","Lagger Carry")

makeSecHeader("Speed", "Hotkeys & Live Status")
local setSpeedModeLabel
-- Original ENVY hotkeys retained: Q forces manual carry; R switches Lagger family.
do
    local c=baseCard("Speed",38)
    cLabel(c,"Q: Manual Carry",10,125,10,WHITE)
    local kb=makeKB(c,KB.Speed)
    kb.Position=UDim2.new(1,-54,.5,-10)
    kb.ZIndex=11
    local b=Instance.new("TextButton",c)
    b.Size=UDim2.new(1,-60,1,0)
    b.BackgroundTransparency=1; b.Text=""; b.ZIndex=6
    b.MouseButton1Click:Connect(function() if not _anyKeyListening then State.ToggleCarry() end end)
end
do
    local c=baseCard("Speed",38)
    cLabel(c,"R: Normal / Lagger",10,130,10,WHITE)
    local kb=makeKB(c,KB.Lagger)
    kb.Position=UDim2.new(1,-54,.5,-10)
    kb.ZIndex=11
    local b=Instance.new("TextButton",c)
    b.Size=UDim2.new(1,-60,1,0)
    b.BackgroundTransparency=1; b.Text=""; b.ZIndex=6
    b.MouseButton1Click:Connect(function() if not _anyKeyListening then State.ToggleLagger() end end)
end

do
    local c=baseCard("Speed",38)
    cLabel(c,"Active Mode",10,80,10,WHITE)
    modeValLbl=cLabel(c,"Normal",90,90,10,DIM,Enum.Font.GothamBold)
end
do
    local c=baseCard("Speed",38)
    cLabel(c,"Target Speed",10,100,10,WHITE)
    activeSpeedLbl=cLabel(c,"59 / BOOST",100,100,10,DIM,Enum.Font.GothamBold)
end
do
    local c=baseCard("Speed",38)
    cLabel(c,"Carry Status",10,90,10,WHITE)
    carryStatusLbl=cLabel(c,"WAITING",100,115,9,DIM,Enum.Font.GothamBold)
end

makeSecHeader("Speed", "Custom Presets")
-- Custom Boost/Carry pairs are restored from the versioned config file.
local customName, customBoost, customSteal = "", 59, 29
local customNameCard=baseCard("Speed",38)
cLabel(customNameCard,"Preset Name",10,100,10,WHITE)
local customNameInput=Instance.new("TextBox",customNameCard)
customNameInput.Position=UDim2.new(1,-99,0.5,-11)
customNameInput.Size=UDim2.fromOffset(89,22)
customNameInput.BackgroundColor3=INPUT_BG
customNameInput.TextColor3=WHITE
customNameInput.PlaceholderText="New mode"
customNameInput.Text=""
customNameInput.ClearTextOnFocus=false
customNameInput.Font=Enum.Font.GothamBold
customNameInput.TextSize=9
customNameInput.ZIndex=12
Instance.new("UICorner",customNameInput).CornerRadius=UDim.new(0,5)
Instance.new("UIStroke",customNameInput).Color=BORDER2
customNameInput.FocusLost:Connect(function() customName=customNameInput.Text end)
rowInput("Speed","Preset Boost",nil,customBoost,function(n) customBoost=clampSpeed(n) or customBoost end)
rowInput("Speed","Preset Carry",nil,customSteal,function(n) customSteal=clampSpeed(n) or customSteal end)
local customRows={}
refreshCustomRows=function()
    for _, row in pairs(customRows) do
        if row.Parent then
            row.BackgroundColor3=(row:GetAttribute("ProfileName")==State.selectedProfile) and CARD_HOV or CARD_BG
        end
    end
end
local function createCustomRow(name)
    if customRows[name] then return end
    local card=baseCard("Speed",38)
    card:SetAttribute("ProfileName",name)
    customRows[name]=card
    cLabel(card,name,10,115,10,WHITE)
    local select=Instance.new("TextButton",card)
    select.Size=UDim2.fromOffset(50,23)
    select.Position=UDim2.new(1,-89,.5,-11)
    select.Text="USE"
    select.TextColor3=WHITE
    select.BackgroundColor3=KB_BG
    select.Font=Enum.Font.GothamBold
    select.TextSize=10
    select.ZIndex=12
    Instance.new("UICorner",select).CornerRadius=UDim.new(0,5)
    select.MouseButton1Click:Connect(function() State.SetProfile(name);refreshCustomRows() end)
    local delete=Instance.new("TextButton",card)
    delete.Size=UDim2.fromOffset(23,23)
    delete.Position=UDim2.new(1,-33,.5,-11)
    delete.Text="X"
    delete.TextColor3=WHITE
    delete.BackgroundColor3=Color3.fromRGB(24,24,24)
    delete.Font=Enum.Font.GothamBold
    delete.TextSize=10
    delete.ZIndex=12
    Instance.new("UICorner",delete).CornerRadius=UDim.new(0,5)
    delete.MouseButton1Click:Connect(function()
        if State.selectedProfile==name then State.SetProfile("Normal") end
        State.profiles[name]=nil
        for i=#State.customs,1,-1 do if State.customs[i]==name then table.remove(State.customs,i) end end
        customRows[name]=nil
        card:Destroy()
        refreshCustomRows()
    end)
end
for _,name in ipairs(State.customs) do createCustomRow(name) end
refreshCustomRows()
local customButton
customButton=rowActionBtn("Speed","ADD CUSTOM SPEED",function()
    local name=customNameInput.Text:match("^%s*(.-)%s*$")
    if not name or name=="" or #name>22 or State.profiles[name] then
        customButton.Text="INVALID OR DUPLICATE NAME"
        task.delay(1,function() if customButton.Parent then customButton.Text="ADD CUSTOM SPEED" end end)
        return
    end
    if #State.customs>=8 then
        customButton.Text="MAX 8 PRESETS"
        task.delay(1,function() if customButton.Parent then customButton.Text="ADD CUSTOM SPEED" end end)
        return
    end
    State.profiles[name]={boost=customBoost,steal=customSteal}
    State.customs[#State.customs+1]=name
    createCustomRow(name)
    customNameInput.Text=""
    State.SetProfile(name)
    refreshCustomRows()
end)


-- PHASE 2A | AUTO PLAY TAB --------------------------------------------------
-- Semi-only two-waypoint routes ported from the supplied Vynx Duels source.
-- Use original ENVY row components and its compact black-and-white palette.
makeSecHeader("Auto", "Auto Play / Semi")
autoPlayToggleVisual=rowToggleKB("Auto", "Auto Play", "Semi route to your base", KB.AutoPlay, State.autoPlayEnabled, function(on)
    if setAutoPlay then setAutoPlay(on) end
end)
autoPlaySideRefresh=makeSelectRow("Preferred Side", {"AUTO", "LEFT", "RIGHT"},
    function() return State.autoPlayPreference end,
    function(side)
        State.autoPlayPreference=side
        if State.autoPlayEnabled and setAutoPlay then setAutoPlay(true) end
        State.RefreshAutoPlayUI()
    end, "Auto")

-- Like Vynx's quick side buttons, clicking an active side stops its route.
rowActionBtn("Auto", "AUTO LEFT", function()
    if toggleAutoPlaySide then toggleAutoPlaySide("LEFT") end
end)
rowActionBtn("Auto", "AUTO RIGHT", function()
    if toggleAutoPlaySide then toggleAutoPlaySide("RIGHT") end
end)
rowActionBtn("Auto", "STOP AUTO PLAY", function()
    if setAutoPlay then setAutoPlay(false) end
end)
makeSecHeader("Auto", "Route Status")
do
    local c=baseCard("Auto",38)
    cLabel(c,"Status",10,85,10,WHITE)
    autoPlayStatusLabel=cLabel(c,"IDLE",85,125,9,DIM,Enum.Font.GothamBold)
end
do
    local c=baseCard("Auto",38)
    cLabel(c,"Active Side",10,85,10,WHITE)
    autoPlaySideLabel=cLabel(c,"NONE",100,115,10,DIM,Enum.Font.GothamBold)
end
do
    local c=baseCard("Auto",38)
    cLabel(c,"Waypoint",10,85,10,WHITE)
    autoPlayWaypointLabel=cLabel(c,"-- / 2",100,105,10,DIM,Enum.Font.GothamBold)
end
makeSecHeader("Auto", "Auto Grab (Y78 90% hold)")
grabToggleVisual=rowToggleKB("Auto", "Auto Grab", "90% hold then close-range trigger", KB.AutoGrab, State.grabEnabled, function(on)
    if setAutoGrab then setAutoGrab(on) end
end)
grabRadiusBox=rowInput("Auto","Grab Scan Radius",nil,State.grabRadius,function(value)
    State.grabRadius=math.floor(math.clamp(value,1,150)+.5)
    grabRadiusBox.Text=tostring(State.grabRadius)
end)
rowInput("Auto","Hold Duration",nil,State.grabDuration,function(value)
    State.grabDuration=math.floor(math.clamp(value,.2,5)*100+.5)/100
end)
rowInput("Auto","Hold Ratio (0-1)",nil,State.grabHoldRatio,function(value)
    State.grabHoldRatio=math.clamp(value,.5,1)
end)
rowInput("Auto","Close Trigger Radius",nil,State.grabDelayRadius,function(value)
    State.grabDelayRadius=math.clamp(value,1,30)
end)
grabHudToggleVisual=rowToggle("Auto","Progress HUD","Show while Auto Grab is running",State.grabHudVisible,function(on)
    State.grabHudVisible=on
    if State.Hud.ui.grab then State.Hud.ui.grab(on) end
end)
rowActionBtn("Auto","STOP AUTO GRAB",function()
    if setAutoGrab then setAutoGrab(false,"STOPPED") end
end)
makeSecHeader("Auto","Grab Diagnostics")
do
    local c=baseCard("Auto",38)
    cLabel(c,"Grab Status",10,83,10,WHITE)
    grabStatusLabel=cLabel(c,"OFF",93,111,9,DIM,Enum.Font.GothamBold)
end
do
    local c=baseCard("Auto",38)
    cLabel(c,"Target",10,65,10,WHITE)
    grabTargetLabel=cLabel(c,"NONE",75,132,9,DIM,Enum.Font.GothamBold)
end
do
    local c=baseCard("Auto",38)
    grabAttemptsLabel=cLabel(c,"0 ATTEMPTS / 0 CARRY SIGNALS",10,193,9,DIM,Enum.Font.GothamBold)
end
State.RefreshAutoPlayUI()
State.RefreshAutoGrabUI()

makeSecHeader("Settings", "Game Mechanics")
-- Auto Steal is deliberately removed: Auto Grab is the one supported grab system.
State.Mechanics.ui.unwalk=rowToggle("Settings","Unwalk","Remove walking animation, restore on disable",State.unwalkEnabled,function(on)
    State.unwalkEnabled=on
    if State.Mechanics.ApplyUnwalk then State.Mechanics.ApplyUnwalk() end
end)
State.Mechanics.ui.medusa=rowToggle("Settings","Medusa Counter","V6 invisible anchored part detection",State.medusaCounterEnabled,function(on)
    State.medusaCounterEnabled=on
    if State.Mechanics.ApplyMedusa then State.Mechanics.ApplyMedusa() end
end)
State.Mechanics.ui.antiDrop=rowToggle("Settings","Anti Drop","V6 Velocity hook (executor support required)",State.antiDropEnabled,function(on)
    State.antiDropEnabled=on
    if State.Mechanics.ApplyAntiDrop then State.Mechanics.ApplyAntiDrop() end
end)
State.Mechanics.ui.noCollision=rowToggle("Settings","No Player Collision","V6 player-part collision override",State.noPlayerCollisionEnabled,function(on)
    State.noPlayerCollisionEnabled=on
    if State.Mechanics.ApplyNoCollision then State.Mechanics.ApplyNoCollision() end
end)
do
    local c=baseCard("Settings",38)
    cLabel(c,"Anti Drop Status",10,95,10,WHITE)
    State.Mechanics.ui.status=cLabel(c,State.antiDropStatus,113,92,8,DIM,Enum.Font.GothamBold)
end

-- PHASE 3A | MOVEMENT UI -----------------------------------------------
-- Reuses Vynx Semi Auto Play's routes, so only one route driver controls velocity.
makeSecHeader("Auto", "Vynx Routes")
autoLeftVisual=rowToggleKB("Auto","Auto Left","Vynx left-side route",KB.AutoLeft,false,function(on)
    if on then if toggleAutoPlaySide then toggleAutoPlaySide("LEFT") end
    elseif State.autoPlayActive and State.autoPlaySide=="LEFT" and setAutoPlay then setAutoPlay(false) end
end)
autoRightVisual=rowToggleKB("Auto","Auto Right","Vynx right-side route",KB.AutoRight,false,function(on)
    if on then if toggleAutoPlaySide then toggleAutoPlaySide("RIGHT") end
    elseif State.autoPlayActive and State.autoPlaySide=="RIGHT" and setAutoPlay then setAutoPlay(false) end
end)
rowActionBtn("Auto","STOP ROUTE",function() if setAutoPlay then setAutoPlay(false) end end)
makeSecHeader("Auto", "Teleports")
rowActionBtn("Auto","TP DOWN",function() if runTPDown then runTPDown() end end)
rowKBOnly("Auto","TP Down Key",nil,KB.TPFloor)
autoTPDownVisual=rowToggle("Auto","Auto TP Down","Only while game reports Stealing",State.autoTPDownEnabled,function(on)
    State.autoTPDownEnabled=on
    refreshMovementAndSurvival()
end)
local tpHeightBox
tpHeightBox=rowInput("Auto","Auto TP Height",nil,State.autoTPDownHeight,function(value)
    State.autoTPDownHeight=math.floor(math.clamp(value,1,1000)+.5)
    tpHeightBox.Text=tostring(State.autoTPDownHeight)
end)
makeSecHeader("Auto", "Drop Brainrot")
rowActionBtn("Auto","DROP BRAINROT",function() if runDrop then runDrop() end end)
rowKBOnly("Auto","Drop Key",nil,KB.Drop)
local refreshDropMode
refreshDropMode=makeSelectRow("Drop Mode",{"STAND","JUMP","WALKFLING"},function()return State.dropMode end,function(mode)
    State.dropMode=mode
    if refreshDropMode then refreshDropMode() end
end,"Auto")
do
    local c=baseCard("Auto",38)
    cLabel(c,"Drop Status",10,85,10,WHITE)
    dropStatusLabel=cLabel(c,State.dropStatus,100,110,9,DIM,Enum.Font.GothamBold)
end
makeSecHeader("Auto","Jump")
infJumpVisual=rowToggle("Auto","Infinite Jump","Manual pulse or Crimson HOLD boost",State.infiniteJumpEnabled,function(on)
    State.infiniteJumpEnabled=on
    refreshMovementAndSurvival()
end)
local refreshJumpMode
refreshJumpMode=makeSelectRow("Jump Mode",{"MANUAL","HOLD"},function()return State.infJumpMode end,function(mode)
    State.infJumpMode=mode
    if refreshJumpMode then refreshJumpMode() end
end,"Auto")
local jumpPowerBox
jumpPowerBox=rowInput("Auto","Jump Power",nil,State.jumpPower,function(value)
    State.jumpPower=math.floor(math.clamp(value,20,150)+.5)
    jumpPowerBox.Text=tostring(State.jumpPower)
end)
-- PHASE 3B | SURVIVAL UI --------------------------------------------------
makeSecHeader("Combat", "Survival / Recovery")
antiRagdollVisual=rowToggle("Combat","Anti Ragdoll","Crimson-style recovery (GettingUp + joints/constraints)",State.antiRagdollEnabled,function(on)
    State.antiRagdollEnabled=on
    refreshMovementAndSurvival()
end)
antiFlingVisual=rowToggle("Combat","Anti Fling","Stop extreme unrequested velocity",State.antiFlingEnabled,function(on)
    State.antiFlingEnabled=on
    refreshMovementAndSurvival()
end)
antiDieVisual=rowToggle("Combat","Anti Die","Client-side survival only",State.antiDieEnabled,function(on)
    State.antiDieEnabled=on
    refreshMovementAndSurvival()
end)
makeSecHeader("Combat", "Reset")
rowActionBtn("Combat","INSTA RESET",function() if runInstaReset then runInstaReset() end end)
rowKBOnly("Combat","Insta Reset Key",nil,KB.InstaReset)
do
    local c=baseCard("Combat",42)
    cLabel(c,"Survival",10,75,10,WHITE)
    survivalStatusLabel=cLabel(c,State.survivalStatus,90,125,9,DIM,Enum.Font.GothamBold)
end
-- PHASE 3C | VYNX COMBAT CONTROLS ---------------------------------------
makeSecHeader("Combat", "Bat Aimbot")
CombatAPI.aimVisual=rowToggleKB("Combat","Bat Aimbot","K7 Regular (Draven Normal)",KB.AutoBat,State.batAimbotEnabled,
    function(on) if CombatAPI.SetAim then CombatAPI.SetAim(on) end end)
rowInput("Combat","Approach Speed",nil,State.batApproachSpeed,function(value)
    State.batApproachSpeed=math.floor(math.clamp(value,10,120)*10+.5)/10
end)
rowInput("Combat","Target Range",nil,State.batTargetRange,function(value)
    State.batTargetRange=math.floor(math.clamp(value,10,200)+.5)
end)
makeSecHeader("Combat", "TP Bat")
CombatAPI.tpVisual=rowToggleKB("Combat","TP Bat","V1 direct / V2 orbit",KB.TPBat,State.tpBatEnabled,
    function(on) if CombatAPI.SetTP then CombatAPI.SetTP(on) end end)
CombatAPI.tpVersionUI=makeSelectRow("TP Bat Version",{"V1","V2"},
    function()return State.tpBatVersion end,
    function(version)
        State.tpBatVersion=version
        State.RefreshCombatUI()
    end,"Combat")
makeSecHeader("Combat", "Attack & Counter")
CombatAPI.swingVisual=rowToggleKB("Combat","Auto Swing","Swing in close range",KB.AutoSwing,State.autoSwingEnabled,
    function(on) if CombatAPI.SetSwing then CombatAPI.SetSwing(on) end end)
rowInput("Combat","Swing Distance",nil,State.batSwingRange,function(value)
    State.batSwingRange=math.floor(math.clamp(value,2,15)*10+.5)/10
end)
rowInput("Combat","Swing Delay",nil,State.batSwingCooldown,function(value)
    State.batSwingCooldown=math.floor(math.clamp(value,.08,1.5)*100+.5)/100
end)
CombatAPI.counterVisual=rowToggleKB("Combat","Ragdoll Counter","Attempt bat swing when ragdolled",KB.BatCounter,
    State.batCounterEnabled,function(on) if CombatAPI.SetCounter then CombatAPI.SetCounter(on) end end)
rowActionBtn("Combat","STOP COMBAT",function()
    if CombatAPI.SetAim then CombatAPI.SetAim(false) end
    if CombatAPI.SetTP then CombatAPI.SetTP(false) end
    if CombatAPI.SetSwing then CombatAPI.SetSwing(false) end
end)
do
    local c=baseCard("Combat",38)
    cLabel(c,"Combat Status",10,91,10,WHITE)
    CombatAPI.statusLabel=cLabel(c,State.batStatus,104,100,9,DIM,Enum.Font.GothamBold)
end
do
    local c=baseCard("Combat",38)
    cLabel(c,"Target",10,65,10,WHITE)
    CombatAPI.targetLabel=cLabel(c,State.batTarget,76,132,9,DIM,Enum.Font.GothamBold)
end
State.RefreshCombatUI()

-- PHASE 3D | VISUALS TAB --------------------------------------------------
-- The card library and black/white ENVY design are unchanged.
makeSecHeader("Visuals", "Player ESP")
State.Visual.ui.esp = rowToggle("Visuals","ESP Players","Highlight + 2D player box",State.espEnabled,function(on)
    State.espEnabled=on; if State.Visual.SetESP then State.Visual.SetESP(on) end
end)
State.Visual.ui.names = rowToggle("Visuals","Player Names","Name and distance over box",State.espNamesEnabled,function(on)
    State.espNamesEnabled=on
end)
State.Visual.ui.skeleton = rowToggle("Visuals","Skeleton ESP","Client-side bones",State.skeletonESPEnabled,function(on)
    State.skeletonESPEnabled=on; if State.Visual.SetESP then State.Visual.SetESP() end
end)
State.Visual.ui.tracer = rowToggle("Visuals","Player Tracers","Line to nearest visible player",State.tracerEnabled,function(on)
    State.tracerEnabled=on
end)
do
    local b
    b=rowInput("Visuals","ESP Max Distance",nil,State.espMaxDistance,function(n)
        State.espMaxDistance=math.floor(math.clamp(n,25,1500)+.5)
        b.Text=tostring(State.espMaxDistance)
    end)
end
makeSecHeader("Visuals", "Camera")
State.Visual.ui.fov = rowToggle("Visuals","Custom FOV","Override camera field of view",State.customFovEnabled,function(on)
    State.customFovEnabled=on; if State.Visual.UpdateCamera then State.Visual.UpdateCamera() end
end)
do
    local b
    b=rowInput("Visuals","FOV",nil,State.customFov,function(n)
        State.customFov=math.floor(math.clamp(n,30,120)+.5)
        b.Text=tostring(State.customFov)
        if State.Visual.UpdateCamera then State.Visual.UpdateCamera() end
    end)
end
State.Visual.ui.stretch = rowToggle("Visuals","Stretch Rez","Vynx-style camera effect (experimental)",State.stretchEnabled,function(on)
    State.stretchEnabled=on; if State.Visual.UpdateCamera then State.Visual.UpdateCamera() end
end)
do
    local b
    b=rowInput("Visuals","Stretch Intensity",nil,State.stretchIntensity,function(n)
        State.stretchIntensity=math.floor(math.clamp(n,0,1.5)*100+.5)/100
        b.Text=tostring(State.stretchIntensity)
    end)
end
makeSecHeader("Visuals", "Sky Themes")
State.Visual.ui.sky = rowToggle("Visuals","Sky Themes","Vynx lighting presets",State.skyEnabled,function(on)
    State.skyEnabled=on; if State.Visual.ApplySky then State.Visual.ApplySky() end
end)
State.Visual.ui.skyButton=rowActionBtn("Visuals","SKY: "..string.upper(State.skyPreset),function()
    local order={"blue","sunset","galaxy","cherry","aurora","ocean","dusk","toxic"}
    local i=table.find(order,State.skyPreset) or 0
    State.skyPreset=order[i%#order+1]
    State.Visual.ui.skyButton.Text="SKY: "..string.upper(State.skyPreset)
    if State.Visual.ApplySky then State.Visual.ApplySky() end
end)
do
    local c=baseCard("Visuals",38)
    cLabel(c,"ESP Status",10,88,10,WHITE)
    State.Visual.ui.status=cLabel(c,State.visualStatus,95,103,9,DIM,Enum.Font.GothamBold)
end
rowActionBtn("Visuals","RESET VISUALS",function()
    State.espEnabled=false;State.skeletonESPEnabled=false;State.tracerEnabled=false
    State.customFovEnabled=false;State.stretchEnabled=false;State.skyEnabled=false
    if State.Visual.SetESP then State.Visual.SetESP(false) end
    if State.Visual.ApplySky then State.Visual.ApplySky() end
    if State.Visual.UpdateCamera then State.Visual.UpdateCamera() end
    for _,key in ipairs({"esp","skeleton","tracer","fov","stretch","sky"}) do
        if State.Visual.ui[key] then State.Visual.ui[key](false) end
    end
end)

-- PHASE 3E | PERFORMANCE + HUD (functional controls, not previews).
makeSecHeader("Visuals", "Graphics / FPS")
State.Performance.ui.antiLag=rowToggle("Visuals","Anti Lag","Light FX reduction, reversible",State.perfAntiLagEnabled,function(on)
    State.perfAntiLagEnabled=on
    if on then
        State.perfFPSBoostEnabled=false
        if State.Performance.ui.fpsBoost then State.Performance.ui.fpsBoost(false) end
    end
    if State.Performance.Refresh then State.Performance.Refresh() end
end)
State.Performance.ui.fpsBoost=rowToggle("Visuals","FPS Boost","FX + shadows + texture reduction",State.perfFPSBoostEnabled,function(on)
    State.perfFPSBoostEnabled=on
    if on then
        State.perfAntiLagEnabled=false
        if State.Performance.ui.antiLag then State.Performance.ui.antiLag(false) end
    end
    if State.Performance.Refresh then State.Performance.Refresh() end
end)
State.Performance.ui.accessories=rowToggle("Visuals","Hide Accessories","Local visual hide, fully reversible",State.perfAccessoriesHidden,function(on)
    State.perfAccessoriesHidden=on
    if State.Performance.SetAccessories then State.Performance.SetAccessories(on) end
end)
State.Performance.ui.dark=rowToggle("Visuals","Dark World","Subtle local color correction",State.perfDarkModeEnabled,function(on)
    State.perfDarkModeEnabled=on
    if State.Performance.SetDark then State.Performance.SetDark(on) end
end)
do
    local card=baseCard("Visuals",38)
    cLabel(card,"Graphics Status",10,112,10,WHITE)
    State.Performance.ui.status=cLabel(card,State.perfStatus,121,148,9,DIM,Enum.Font.GothamBold)
end
makeSecHeader("Visuals", "HUD / Overhead")
State.Hud.ui.overhead=rowToggle("Visuals","Speed Overhead","Pure white speed above your head",State.speedOverheadEnabled,function(on)
    State.speedOverheadEnabled=on
    if State.Hud.ApplyOverhead then State.Hud.ApplyOverhead() end
end)
do
    local box
    box=rowInput("Visuals","Overhead Text Size",nil,State.speedOverheadSize,function(value)
        State.speedOverheadSize=math.floor(math.clamp(value,12,32)+.5)
        box.Text=tostring(State.speedOverheadSize)
        if State.Hud.ApplyOverhead then State.Hud.ApplyOverhead() end
    end)
    State.Hud.ui.overheadSizeInput=box
end
State.Mechanics.ui.otherOverhead=rowToggle("Visuals","Other Player Speed","V6 white overhead, one decimal, 10 FPS",State.otherPlayerOverheadEnabled,function(on)
    State.otherPlayerOverheadEnabled=on
    if State.Mechanics.ApplyOtherOverhead then State.Mechanics.ApplyOtherOverhead() end
end)
State.Hud.ui.fps=rowToggle("Visuals","FPS Counter","Small white FPS panel",State.fpsHudEnabled,function(on)
    State.fpsHudEnabled=on
    if State.Hud.ApplyFPS then State.Hud.ApplyFPS() end
end)
State.Hud.ui.grab=rowToggle("Visuals","Grab Progress HUD","Same HUD toggle as Auto tab",State.grabHudVisible,function(on)
    State.grabHudVisible=on
    if grabHudToggleVisual then grabHudToggleVisual(on) end
end)
do
    local box
    box=rowInput("Visuals","Grab HUD Scale %",nil,State.grabHudScale,function(value)
        State.grabHudScale=math.floor(math.clamp(value,65,150)+.5)
        box.Text=tostring(State.grabHudScale)
        if State.Hud.ApplyGrabHUD then State.Hud.ApplyGrabHUD() end
    end)
    State.Hud.ui.grabScaleInput=box
end
do
    local box
    box=rowInput("Visuals","HUD Transparency %",nil,State.grabHudTransparency,function(value)
        State.grabHudTransparency=math.floor(math.clamp(value,0,85)+.5)
        box.Text=tostring(State.grabHudTransparency)
        if State.Hud.ApplyGrabHUD then State.Hud.ApplyGrabHUD() end
    end)
    State.Hud.ui.grabOpacityInput=box
end
rowActionBtn("Visuals","RESET PERFORMANCE + HUD",function()
    State.perfAntiLagEnabled=false;State.perfFPSBoostEnabled=false
    State.perfAccessoriesHidden=false;State.perfDarkModeEnabled=false
    State.fpsHudEnabled=false;State.speedOverheadEnabled=true;State.speedOverheadSize=18
    State.grabHudScale=100;State.grabHudTransparency=5
    for _,name in ipairs({"antiLag","fpsBoost","accessories","dark"}) do
        if State.Performance.ui[name] then State.Performance.ui[name](false) end
    end
    if State.Performance.Refresh then State.Performance.Refresh() end
    if State.Performance.SetAccessories then State.Performance.SetAccessories(false) end
    if State.Performance.SetDark then State.Performance.SetDark(false) end
    if State.Hud.ui.fps then State.Hud.ui.fps(false) end
    if State.Hud.ui.overhead then State.Hud.ui.overhead(true) end
    if State.Hud.ui.overheadSizeInput then State.Hud.ui.overheadSizeInput.Text="18" end
    if State.Hud.ui.grabScaleInput then State.Hud.ui.grabScaleInput.Text="100" end
    if State.Hud.ui.grabOpacityInput then State.Hud.ui.grabOpacityInput.Text="5" end
    if State.Hud.ApplyOverhead then State.Hud.ApplyOverhead() end
    if State.Hud.ApplyGrabHUD then State.Hud.ApplyGrabHUD() end
    if State.Hud.ApplyFPS then State.Hud.ApplyFPS() end
end)

makeSecHeader("Settings", "Intro & Appearance")
rowToggle("Settings", "Play Intro", nil, State.introEnabled, function(on)
    State.introEnabled=on
    if not on and State.StopIntro then State.StopIntro() end
end)
do
    local c = baseCard("Settings", 38)
    cLabel(c, "Intro Music", 10, 130, 11, WHITE, Enum.Font.GothamBold)
    local musicBtn = Instance.new("TextButton", c)
    musicBtn.Size = UDim2.new(0, 80, 0, 24)
    musicBtn.Position = UDim2.new(1, -90, 0.5, -12)
    musicBtn.BackgroundColor3 = WHITE
    musicBtn.BorderSizePixel = 0
    musicBtn.Text = "Music " .. State.selectedIntroMusic
    musicBtn.TextColor3 = BG
    musicBtn.Font = Enum.Font.GothamBold
    musicBtn.TextSize = 11
    musicBtn.ZIndex = 11
    Instance.new("UICorner", musicBtn).CornerRadius = UDim.new(0, 5)
    musicBtn.MouseButton1Click:Connect(function()
        State.selectedIntroMusic = State.selectedIntroMusic % 9 + 1
        musicBtn.Text = "Music " .. State.selectedIntroMusic
        -- Preview the selected ORIGINAL ENVY V6 music, if executor audio/file APIs work.
        if State.PlayIntroPreview then State.PlayIntroPreview(State.selectedIntroMusic) end
    end)
    musicBtn.MouseEnter:Connect(function()
        TweenService:Create(musicBtn, TweenInfo.new(0.1), {BackgroundColor3=Color3.fromRGB(210,210,210)}):Play()
    end)
    musicBtn.MouseLeave:Connect(function()
        TweenService:Create(musicBtn, TweenInfo.new(0.1), {BackgroundColor3=WHITE}):Play()
    end)
end
rowActionBtn("Settings", "REPLAY ORIGINAL V6 INTRO", function()
    if State.PlayIntro then State.PlayIntro(true) end
end)
rowInput("Settings", "UI Scale", nil, uiScaleValue, function(v)
    local n = math.clamp(math.floor(v + 0.5), 50, 150)
    uiScaleValue = n
    State.uiScale = n
    if mainUIScale then mainUIScale.Scale = n / 100 end
end)
makeSecHeader("Settings", "Keyboard Shortcuts")
rowKBOnly("Settings", "Hide / Show GUI", nil, KB.GuiHide)
rowKBOnly("Settings", "Lagger Carry Key", nil, KB.LaggerCarry)
-- MOBILE QUICK KEYS -------------------------------------------------------
-- Touch buttons call exactly the same action dispatcher as keyboard binds.
-- Display can be forced on for desktop testing from Settings.
do
makeSecHeader("Settings", "Mobile Controls")
local mobileVisibilityUI=rowToggle("Settings","Show Mobile Buttons",nil,State.mobileButtonsEnabled,function(on)
    State.mobileButtonsEnabled=on
    if State.MobileButtons and State.MobileButtons.Refresh then State.MobileButtons.Refresh() end
end)
local mobileLockUI=rowToggle("Settings","Lock Mobile Buttons",nil,State.mobileButtonsLocked,function(on)
    State.mobileButtonsLocked=on
    if State.MobileButtons and State.MobileButtons.Refresh then State.MobileButtons.Refresh() end
end)
local mobileScaleBox=rowInput("Settings","Mobile Button Scale",nil,State.mobileButtonsScale,function(n)
    State.mobileButtonsScale=math.floor(math.clamp(n,65,135)+.5)
    if State.MobileButtons and State.MobileButtons.Refresh then State.MobileButtons.Refresh() end
end)
rowActionBtn("Settings","RESET MOBILE BUTTON POSITIONS",function()
    State.mobileButtonPos={}
    State.mobileButtonsX=.98
    State.mobileButtonsY=.5
    if State.MobileButtons and State.MobileButtons.Refresh then State.MobileButtons.Refresh() end
end)
State.MobileButtons={
    Refresh=nil,
    SyncSettings=function()
        mobileVisibilityUI(State.mobileButtonsEnabled)
        mobileLockUI(State.mobileButtonsLocked)
        if mobileScaleBox then mobileScaleBox.Text=tostring(State.mobileButtonsScale) end
    end,
}

end -- mobile settings construction scope
makeSecHeader("Settings", "Config & Auto Save")
do
    local c=baseCard("Settings",38)
    cLabel(c,"Auto Save",10,100,10,WHITE)
    cLabel(c,"ON / 0.8s CHECK",91,110,9,DIM,Enum.Font.GothamBold)
end
do
    local c=baseCard("Settings",56)
    cLabel(c,"SAVE STATUS",10,110,9,WHITE)
    configStatusLabel=cLabel(c,Config.status,10,190,8,DIM,Enum.Font.GothamBold)
    configStatusLabel.Size=UDim2.new(1,-20,0,29)
    configStatusLabel.Position=UDim2.fromOffset(10,21)
    configStatusLabel.TextWrapped=true
    configStatusLabel.TextYAlignment=Enum.TextYAlignment.Top
end
do
    local c=baseCard("Settings",38)
    cLabel(c,"Last Saved",10,85,10,WHITE)
    configSavedAtLabel=cLabel(c,Config.savedAt,96,104,9,DIM,Enum.Font.GothamBold)
end
saveBtn = rowActionBtn("Settings", "SAVE CONFIG", function()
    -- Forced write + read-back verification; real status, no fake success text.
    local ok=Config.Save(true)
    saveBtn.Text=ok and "SAVED + VERIFIED" or "SAVE FAILED / CHECK STATUS"
    task.delay(2,function()
        if saveBtn and saveBtn.Parent then saveBtn.Text="SAVE CONFIG" end
    end)
end)

-- PHASE 1 VYNX SPEED RUNTIME -----------------------------------------------
-- Reapplying this script disconnects the preceding Speed controller.
-- No metatable, network spoof, executor hook, or remote access is required.
-- Stop any previously loaded VX7-derived ENVY speed controller as part of the reset.
local legacy=_G.__ENVY_V7_SPEED_RUNTIME
if type(legacy)=="table" and type(legacy.Destroy)=="function" then pcall(legacy.Destroy) end
local runtime={conns={}, destroyed=false, hum=nil, root=nil}
local function track(c) runtime.conns[#runtime.conns+1]=c;return c end
function runtime.Destroy()
    if runtime.destroyed then return end
    runtime.destroyed=true
    if runtime.StopAutoPlay then pcall(runtime.StopAutoPlay, "STOPPED", true) end
    if runtime.StopAutoGrab then pcall(runtime.StopAutoGrab, "STOPPED", true) end
    if runtime.StopMovement then pcall(runtime.StopMovement) end
    if runtime.StopCombat then pcall(runtime.StopCombat) end
    if runtime.StopVisual then pcall(runtime.StopVisual) end
    if runtime.StopPerformance then pcall(runtime.StopPerformance) end
    if runtime.StopIntro then pcall(runtime.StopIntro) end
    if runtime.StopV6Mechanics then pcall(runtime.StopV6Mechanics) end
    if grabHudCleanup then pcall(grabHudCleanup) end
    for _,c in ipairs(runtime.conns) do pcall(function()c:Disconnect()end) end
    table.clear(runtime.conns)
    runtime.hum=nil; runtime.root=nil
    if _G.__ENVY_VYNX_SPEED_RUNTIME==runtime then _G.__ENVY_VYNX_SPEED_RUNTIME=nil end
end
local old=_G.__ENVY_VYNX_SPEED_RUNTIME
if type(old)=="table" and type(old.Destroy)=="function" then pcall(old.Destroy) end
_G.__ENVY_VYNX_SPEED_RUNTIME=runtime

local function bindCharacter(character)
    local hum=character:WaitForChild("Humanoid",5)
    local root=character:WaitForChild("HumanoidRootPart",5)
    if runtime.destroyed or LP.Character~=character then return end
    runtime.hum=hum
    runtime.root=root
end
track(LP.CharacterAdded:Connect(function(character)
    runtime.hum=nil;runtime.root=nil
    task.spawn(bindCharacter,character)
end))
track(LP.CharacterRemoving:Connect(function()
    runtime.hum=nil;runtime.root=nil
end))
if LP.Character then task.spawn(bindCharacter, LP.Character) end

-- PHASE 1.1 | AUTO CARRY DETECTOR -------------------------------------------
-- Derived from Vynx's Auto Carry Speed logic, without copying its hooks.
-- NORMAL: Stealing attribute or a WalkSpeed drop below 25.
-- SOFT: NORMAL plus <=9.5 studs from a podium on another player's plot.
-- This is client-side inference, not confirmation that a brainrot was collected.
local carryDetector = {
    lastCheck=0, lastScan=-math.huge, scanInterval=2,
    podiumPositions={}, lastPositive=0, character=nil, sawFastWalk=false,
}

local function resetCarryDetector(character)
    carryDetector.character=character
    carryDetector.lastPositive=0
    carryDetector.sawFastWalk=false
    carryDetector.lastCheck=0
    carryDetector.lastScan=-math.huge
    table.clear(carryDetector.podiumPositions)
    State.autoCarrying=false
    State.autoCarrySource="NONE"
    State.RefreshSpeedMode()
end

track(LP.CharacterAdded:Connect(resetCarryDetector))
track(LP.CharacterRemoving:Connect(function() resetCarryDetector(nil) end))
resetCarryDetector(LP.Character)

local function scanEnemyPodiums()
    local now=os.clock()
    if now-carryDetector.lastScan < carryDetector.scanInterval then return end
    carryDetector.lastScan=now
    local list={}
    local plots=workspace:FindFirstChild("Plots")
    if plots then
        for _,plot in ipairs(plots:GetChildren()) do
            if plot:IsA("Model") then
                local sign=plot:FindFirstChild("PlotSign")
                local yours=sign and sign:FindFirstChild("YourBase")
                local isMine=yours and yours:IsA("BillboardGui") and yours.Enabled==true
                if not isMine then
                    local podiums=plot:FindFirstChild("AnimalPodiums")
                    if podiums then
                        for _,podium in ipairs(podiums:GetChildren()) do
                            if podium:IsA("Model") then
                                local base=podium:FindFirstChild("Base")
                                local spawn=base and base:FindFirstChild("Spawn")
                                if spawn and spawn:IsA("BasePart") then
                                    list[#list+1]=spawn.Position
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    carryDetector.podiumPositions=list
end

local function nearEnemyPodium(root)
    scanEnemyPodiums()
    if not root then return false end
    local radius=State.autoCarryRadius
    for _,pos in ipairs(carryDetector.podiumPositions) do
        local offset=root.Position-pos
        if offset:Dot(offset) <= radius*radius then return true end
    end
    return false
end

local function sampleAutoCarry()
    if not State.autoCarryEnabled then
        carryDetector.lastPositive=0
        if State.autoCarrying then
            State.autoCarrying=false
            State.autoCarrySource="NONE"
            State.RefreshSpeedMode()
        end
        return
    end
    local char=LP.Character
    local hum=runtime.hum
    local root=runtime.root
    local active=char and hum and hum.Parent and root and root.Parent and hum.Health>0
    local source="NONE"
    if active then
        if LP:GetAttribute("Stealing")==true or char:GetAttribute("Stealing")==true then
            source="STEALING"
        else
            -- Vynx checks WalkSpeed < 25. Guard against places where ordinary
            -- walking is already below 25, which would misreport constant carry.
            local speed=hum.WalkSpeed
            if speed >= 25 then carryDetector.sawFastWalk=true end
            if speed>0 and speed<25 and carryDetector.sawFastWalk then
                source="WALK SPEED"
            elseif State.autoCarryMode=="SOFT" and nearEnemyPodium(root) then
                source="NEAR PODIUM"
            end
        end
    end
    local now=os.clock()
    if source~="NONE" then
        carryDetector.lastPositive=now
    elseif State.autoCarrying and active and now-carryDetector.lastPositive < 0.22 then
        -- Brief release grace prevents flicker while the game's carry flags update.
        source=State.autoCarrySource
    end
    local on=source~="NONE"
    if State.autoCarrying~=on or State.autoCarrySource~=source then
        State.autoCarrying=on
        State.autoCarrySource=source
        State.RefreshSpeedMode()
    end
end

track(RunService.Heartbeat:Connect(function()
    if runtime.destroyed then return end
    local now=os.clock()
    if now-carryDetector.lastCheck<0.1 then return end
    carryDetector.lastCheck=now
    sampleAutoCarry()
end))

-- PHASE 2A | VYNX SEMI AUTO PLAY RUNTIME ------------------------------------
-- User-provided Vynx route coordinates. Semi mode reaches waypoint 2 only.
-- No Auto Grab or proximity prompt execution is enabled in this phase.
local autoLeftWaypoints={
    Vector3.new(-475.86,-7,91.97), Vector3.new(-485.83,-7,97.37),
}
local autoRightWaypoints={
    Vector3.new(-475.84,-7,28.81), Vector3.new(-486.04,-7,23.32),
}
local routes={LEFT=autoLeftWaypoints, RIGHT=autoRightWaypoints}
local autoPlayRouteStarted=0
local autoPlayForcedSide=nil

local function detectBaseSide()
    -- Keep Vynx's selection convention (the side label means the escape route).
    local plots=workspace:FindFirstChild("Plots")
    if not plots then return "LEFT" end
    for _,plot in ipairs(plots:GetChildren()) do
        local sign=plot:FindFirstChild("PlotSign")
        local yours=sign and sign:FindFirstChild("YourBase")
        if yours and yours:IsA("BillboardGui") and yours.Enabled then
            local target=plot:FindFirstChild("AnimalTarget", true)
            local delivery=plot:FindFirstChild("DeliveryHitbox")
            local reference=(target and target:IsA("BasePart") and target.Position)
                or (delivery and delivery:IsA("BasePart") and delivery.Position)
            if reference then
                local ld=(reference-autoLeftWaypoints[1]).Magnitude
                local rd=(reference-autoRightWaypoints[1]).Magnitude
                return ld<=rd and "RIGHT" or "LEFT"
            end
            local pivot=nil
            if plot:IsA("Model") then
                local ok,value=pcall(function() return plot:GetPivot().Position end)
                if ok then pivot=value end
            end
            if pivot then return pivot.Z>=60 and "RIGHT" or "LEFT" end
            local root=runtime.root
            return (root and root.Position.Z>=60) and "RIGHT" or "LEFT"
        end
    end
    return "LEFT"
end

local function stopAutoPlay(reason, onDestroy)
    local wasActive=State.autoPlayActive
    State.autoPlayEnabled=false
    State.autoPlayActive=false
    State.autoPlayWaypoint=0
    State.autoPlaySide="NONE"
    State.autoPlayStatus=reason or "IDLE"
    autoPlayForcedSide=nil
    if wasActive then
        local root=runtime.root
        if root and root.Parent then
            local velocity=root.AssemblyLinearVelocity
            root.AssemblyLinearVelocity=Vector3.new(0,velocity.Y,0)
        end
        local hum=runtime.hum
        if hum and hum.Parent then hum:Move(Vector3.zero,false) end
    end
    if not onDestroy then State.RefreshAutoPlayUI() end
end
runtime.StopAutoPlay=stopAutoPlay

local function startAutoPlay(forcedSide)
    if runtime.destroyed then return end
    if CombatAPI.SetAim then CombatAPI.SetAim(false) end
    if CombatAPI.SetTP then CombatAPI.SetTP(false) end
    if not workspace:FindFirstChild("Plots") then
        stopAutoPlay("MAP NOT FOUND")
        return
    end
    local preference=forcedSide or State.autoPlayPreference
    local side=(preference=="AUTO") and detectBaseSide() or preference
    if not routes[side] then
        stopAutoPlay("INVALID SIDE")
        return
    end
    State.autoPlayEnabled=true
    State.autoPlayActive=true
    State.autoPlaySide=side
    State.autoPlayWaypoint=1
    State.autoPlayStatus="RUNNING"
    autoPlayRouteStarted=os.clock()
    autoPlayForcedSide=forcedSide
    State.RefreshAutoPlayUI()
end
setAutoPlay=function(on)
    if on then startAutoPlay(nil) else stopAutoPlay("IDLE") end
end
toggleAutoPlaySide=function(side)
    if State.autoPlayActive and State.autoPlaySide==side then
        stopAutoPlay("IDLE")
    else
        startAutoPlay(side)
    end
end

track(LP.CharacterRemoving:Connect(function()
    if State.autoPlayEnabled then stopAutoPlay("RESPAWN / STOPPED") end
end))

track(RunService.Heartbeat:Connect(function(dt)
    if runtime.destroyed or not State.autoPlayActive then return end
    local hum,root=runtime.hum,runtime.root
    if not hum or not root or not hum.Parent or not root.Parent then
        if State.autoPlayStatus~="WAITING FOR CHARACTER" then
            State.autoPlayStatus="WAITING FOR CHARACTER"
            State.RefreshAutoPlayUI()
        end
        return
    end
    if hum.Health<=0 or root.Anchored or hum.PlatformStand then
        stopAutoPlay("CHARACTER STOPPED")
        return
    end
    local physics=hum:GetState()
    if physics==Enum.HumanoidStateType.Physics or
       physics==Enum.HumanoidStateType.FallingDown or
       physics==Enum.HumanoidStateType.Ragdoll then
        stopAutoPlay("RAGDOLL / STOPPED")
        return
    end
    if os.clock()-autoPlayRouteStarted>30 then
        stopAutoPlay("ROUTE TIMEOUT")
        return
    end
    local wp=routes[State.autoPlaySide] and routes[State.autoPlaySide][State.autoPlayWaypoint]
    if not wp then stopAutoPlay("ROUTE COMPLETE");return end
    local delta=Vector3.new(wp.X-root.Position.X,0,wp.Z-root.Position.Z)
    local dist=delta.Magnitude
    if dist>350 then stopAutoPlay("OUT OF ROUTE RANGE");return end
    if dist<=1.1 then
        local current=root.AssemblyLinearVelocity
        root.AssemblyLinearVelocity=Vector3.new(0,current.Y,0)
        hum:Move(Vector3.zero,false)
        if State.autoPlayWaypoint==1 then
            State.autoPlayWaypoint=2
            State.autoPlayStatus="RUNNING"
            State.RefreshAutoPlayUI()
            return
        end
        -- Vynx's Semi route waits at waypoint 2 while the game says we're stealing.
        local char=LP.Character
        if LP:GetAttribute("Stealing")==true or (char and char:GetAttribute("Stealing")==true) then
            if State.autoPlayStatus~="WAITING TO DELIVER" then
                State.autoPlayStatus="WAITING TO DELIVER"
                State.RefreshAutoPlayUI()
            end
        else
            stopAutoPlay("ROUTE COMPLETE")
        end
        return
    end
    if State.autoPlayStatus~="RUNNING" then
        State.autoPlayStatus="RUNNING"
        State.RefreshAutoPlayUI()
    end
    if dist<=0.001 then return end
    local direction=delta.Unit
    -- Auto Left / Auto Right always run at Normal Boost (user request: 59),
    -- never Carry, with the same physics compensation as manual speed.
    local pace=math.max(1,State.AutoRouteSpeed())
    if dist<1.5 then pace=pace*math.clamp(dist/1.5,0.6,1) end
    pace=math.min(pace,dist/math.max(dt or 1/60,1/240))
    hum:Move(direction,false)
    local current=root.AssemblyLinearVelocity
    root.AssemblyLinearVelocity=Vector3.new(direction.X*pace,current.Y,direction.Z*pace)
end))

-- ============================================================
-- AUTO GRAB ENGINE (Y78 single logic only)
-- 90% hold, then finish + trigger when within close (pet) radius.
-- No V1 / V2 / 0.5 modes.
-- ============================================================
do
    local isStealing = false
    local promptCache = setmetatable({}, {__mode = "k"})
    local semiConn = nil
    local generation = 0

    local function isMyPlot(plot)
        local sign = plot and plot:FindFirstChild("PlotSign")
        local yourBase = sign and sign:FindFirstChild("YourBase")
        return yourBase and yourBase:IsA("BillboardGui") and yourBase.Enabled == true
    end

    local function getPromptPosition(prompt)
        local att = prompt and prompt.Parent
        local spawn = att and att.Parent
        return spawn and spawn:IsA("BasePart") and spawn.Position or nil
    end

    local function distanceToPrompt(prompt)
        local root = runtime.root
        local pos = getPromptPosition(prompt)
        if not root or not root.Parent or not pos then return math.huge end
        return (root.Position - pos).Magnitude
    end

    local function findNearestPrompt()
        local root = runtime.root
        if not root or not root.Parent then return nil, nil end
        local plots = workspace:FindFirstChild("Plots")
        if not plots then return nil, nil end
        local nearest, minDist, nearestName = nil, math.huge, "NONE"
        local radius = State.grabRadius
        for _, plot in ipairs(plots:GetChildren()) do
            if isMyPlot(plot) then continue end
            local podiums = plot:FindFirstChild("AnimalPodiums")
            if not podiums then continue end
            for _, podium in ipairs(podiums:GetChildren()) do
                local base = podium:FindFirstChild("Base")
                local spawn = base and base:FindFirstChild("Spawn")
                if not spawn or not spawn:IsA("BasePart") then continue end
                local dist = (spawn.Position - root.Position).Magnitude
                if dist > radius or dist >= minDist then continue end
                local att = spawn:FindFirstChild("PromptAttachment")
                if not att then continue end
                for _, p in ipairs(att:GetChildren()) do
                    if p:IsA("ProximityPrompt") and p.Enabled and string.find(string.lower(p.ActionText or ""), "steal", 1, true) then
                        nearest = p
                        minDist = dist
                        nearestName = podium.Name
                    end
                end
            end
        end
        return nearest, nearestName
    end

    local function cachePromptCallbacks(prompt)
        if promptCache[prompt] then return promptCache[prompt] end
        local data = { hold = {}, trigger = {}, ready = true }
        if getconnections then
            local ok, conns = pcall(getconnections, prompt.PromptButtonHoldBegan)
            if ok and conns then
                for _, c in ipairs(conns) do
                    if c.Function then table.insert(data.hold, c.Function) end
                end
            end
            local ok2, conns2 = pcall(getconnections, prompt.Triggered)
            if ok2 and conns2 then
                for _, c in ipairs(conns2) do
                    if c.Function then table.insert(data.trigger, c.Function) end
                end
            end
        end
        promptCache[prompt] = data
        return data
    end

    local function updateStatus(status, target)
        State.grabStatus = status
        if target ~= nil then State.grabTarget = target end
        State.grabLastEventAt = os.clock()
        State.RefreshAutoGrabUI()
    end

    local function executeSteal(prompt, targetName)
        if isStealing or not prompt or not prompt.Parent then return end
        local data = cachePromptCallbacks(prompt)
        if not data or not data.ready then return end
        data.ready = false
        isStealing = true
        State.grabActive = true
        State.grabPhase = "holding"
        State.grabAttempts = State.grabAttempts + 1
        local gen = generation
        updateStatus("HOLDING", targetName or "TARGET")

        task.spawn(function()
            for _, fn in ipairs(data.hold) do task.spawn(fn) end

            local duration = math.max(State.grabDuration, 0.2)
            local holdRatio = math.clamp(State.grabHoldRatio or 0.90, 0.5, 1)
            local holdTime = duration * holdRatio
            local delayRadius = State.grabDelayRadius or 9
            local startTime = tick()
            local cancelled = false

            -- Phase 1: hold to ~90%
            while isStealing and gen == generation and prompt.Parent do
                local elapsed = tick() - startTime
                State.grabProgress = math.clamp(elapsed / duration, 0, holdRatio)
                if distanceToPrompt(prompt) > State.grabRadius then
                    cancelled = true
                    break
                end
                if elapsed >= holdTime then break end
                task.wait()
            end

            -- Phase 2: wait until close to pet, then finish + trigger
            if not cancelled and isStealing and gen == generation and prompt.Parent then
                State.grabPhase = "range"
                updateStatus("WAITING CLOSE", targetName or "TARGET")
                local waitStart = tick()
                local maxWait = 3.0
                local inRange = false
                while isStealing and gen == generation and prompt.Parent and (tick() - waitStart) < maxWait do
                    local dist = distanceToPrompt(prompt)
                    if dist > State.grabRadius then
                        cancelled = true
                        break
                    end
                    if dist <= delayRadius then
                        inRange = true
                        break
                    end
                    task.wait()
                end

                if inRange and not cancelled and isStealing and gen == generation and prompt.Parent then
                    local remaining = math.max(duration - holdTime, 0.05)
                    local t0 = tick()
                    while isStealing and gen == generation and (tick() - t0) < remaining do
                        State.grabProgress = math.clamp(holdRatio + (1 - holdRatio) * ((tick() - t0) / remaining), 0, 1)
                        task.wait()
                    end
                    State.grabProgress = 1
                    if isStealing and gen == generation and prompt.Parent then
                        for _, fn in ipairs(data.trigger) do task.spawn(fn) end
                        State.grabCarrySignals = State.grabCarrySignals + 1
                        updateStatus("TRIGGERED", targetName or "TARGET")
                    end
                end
            end

            if cancelled then
                updateStatus("CANCELLED / OUT OF RANGE", targetName or "NONE")
            elseif State.grabStatus ~= "TRIGGERED" then
                updateStatus(State.grabEnabled and "SEARCHING" or "OFF", "NONE")
            end

            task.wait(0.06)
            data.ready = true
            isStealing = false
            State.grabActive = false
            State.grabPhase = "idle"
            State.grabProgress = 0
            if State.grabEnabled and State.grabStatus == "TRIGGERED" then
                updateStatus("SEARCHING", "NONE")
            end
            State.RefreshAutoGrabUI()
        end)
    end

    local function stopLoop()
        generation = generation + 1
        isStealing = false
        State.grabActive = false
        State.grabPhase = "idle"
        State.grabProgress = 0
        if semiConn then
            semiConn:Disconnect()
            semiConn = nil
        end
    end

    local function startLoop()
        stopLoop()
        generation = generation + 1
        local gen = generation
        semiConn = RunService.Heartbeat:Connect(function()
            if runtime.destroyed or gen ~= generation or not State.grabEnabled then return end
            if isStealing then return end
            local char = LP.Character
            local carrying = (LP:GetAttribute("Stealing") == true)
                or (char and char:GetAttribute("Stealing") == true)
                or (State.autoCarrying and State.autoCarrySource ~= "NEAR PODIUM")
            if carrying then
                if State.grabStatus ~= "CARRYING" then updateStatus("CARRYING", "NONE") end
                return
            end
            if not runtime.root or not runtime.root.Parent then
                if State.grabStatus ~= "NO CHARACTER" then updateStatus("NO CHARACTER", "NONE") end
                return
            end
            local prompt, name = findNearestPrompt()
            if prompt then
                if State.grabTarget ~= name and State.grabStatus ~= "WAITING CLOSE" and State.grabStatus ~= "HOLDING" then
                    updateStatus("TARGET FOUND", name)
                end
                executeSteal(prompt, name)
            elseif State.grabStatus ~= "SEARCHING" and State.grabStatus ~= "HOLDING" and State.grabStatus ~= "WAITING CLOSE" then
                updateStatus("SEARCHING", "NONE")
            end
        end)
        track(semiConn)
    end

    local function endAutoGrab(reason, destroying)
        stopLoop()
        State.grabEnabled = false
        updateStatus(reason or "OFF", "NONE")
        if not destroying then State.RefreshAutoGrabUI() end
    end

    runtime.StopAutoGrab = endAutoGrab
    setAutoGrab = function(enabled, reason)
        if enabled then
            State.grabEnabled = true
            updateStatus("SEARCHING", "NONE")
            startLoop()
        else
            endAutoGrab(reason or "OFF", false)
        end
        State.RefreshAutoGrabUI()
    end

    track(LP.CharacterRemoving:Connect(function()
        if State.grabEnabled then
            generation = generation + 1
            isStealing = false
            State.grabActive = false
            State.grabPhase = "idle"
            State.grabProgress = 0
            updateStatus("RESPAWN / WAITING", "NONE")
        end
    end))
end

-- PHASE 3A + 3B | MOVEMENT & SURVIVAL RUNTIME -----------------------------
-- Vynx-derived actions, no executor hooks, no frame-by-frame workspace scans.
-- All recurring tasks are owned by the existing runtime and cleaned on reload.
do
    local movement={dropConn=nil,dropGeneration=0,dropRoot=nil,dropOriginalVelocity=nil,lastTP=-math.huge,
        autoTick=0,autoTriggered=false,jumpAt=-math.huge,
        recoveryAt=-math.huge,flingTick=0,healthConnection=nil,
        savedHum=nil,savedDeadState=nil,savedBreakJoints=nil,jointCache=nil,
        resetGeneration=0,resetAt=-math.huge,resetChar=nil,touchHeld=false}
    local function validCharacter()
        local c=LP.Character
        local h,r=runtime.hum,runtime.root
        if not c or not h or not r or not h.Parent or not r.Parent or h.Health<=0 or r.Anchored then
            return nil,nil,nil
        end
        return c,h,r
    end
    local function isCarrying()
        local c=LP.Character
        return LP:GetAttribute("Stealing")==true or (c and c:GetAttribute("Stealing")==true) or false
    end
    local function stopDrop(resetVel)
        movement.dropGeneration=movement.dropGeneration+1
        if movement.dropConn then movement.dropConn:Disconnect();movement.dropConn=nil end
        -- If WALKFLING was interrupted in its high-velocity frame, restore the prior velocity.
        if movement.dropRoot and movement.dropRoot.Parent and movement.dropOriginalVelocity then
            pcall(function() movement.dropRoot.Velocity=movement.dropOriginalVelocity end)
        end
        movement.dropRoot=nil; movement.dropOriginalVelocity=nil
        if resetVel and runtime.root and runtime.root.Parent then
            local v=runtime.root.AssemblyLinearVelocity
            runtime.root.AssemblyLinearVelocity=Vector3.new(v.X,0,v.Z)
        end
        State.dropActive=false
        if State.dropStatus=="DROPPING" then State.dropStatus="IDLE" end
        refreshMovementAndSurvival()
    end
    runTPDown=function()
        if runtime.destroyed or State.dropActive or State.instaResetBusy then return false end
        local c,h,r=validCharacter()
        if not c or h.Sit or h.SeatPart or os.clock()-movement.lastTP<.1 then return false end
        movement.lastTP=os.clock()
        local _,yaw=r.CFrame:ToEulerAnglesYXZ()
        local ok=pcall(function()
            -- Vynx map-specific TP Down plane.
            r.CFrame=CFrame.new(r.Position.X,-7,r.Position.Z)*CFrame.Angles(0,yaw,0)
            r.AssemblyLinearVelocity=Vector3.zero
            r.AssemblyAngularVelocity=Vector3.zero
        end)
        State.survivalStatus=ok and "TP DOWN" or "TP FAILED"
        refreshMovementAndSurvival()
        return ok
    end
    runDrop=function()
        if runtime.destroyed or State.dropActive or State.instaResetBusy then return false end
        if CombatAPI.SetAim then CombatAPI.SetAim(false) end
        if CombatAPI.SetTP then CombatAPI.SetTP(false) end
        local c,h,r=validCharacter()
        if not c or h.SeatPart then return false end
        if State.autoPlayActive and setAutoPlay then setAutoPlay(false) end
        stopDrop(false)
        State.dropActive=true
        State.dropStatus="DROPPING"
        refreshMovementAndSurvival()
        local savedY=r.Position.Y
        local token=movement.dropGeneration
        -- Exact V6 Walkfling Drop physics: Velocity * 10000, Y +10000,
        -- RenderStepped restoration, then a .1 Y nudge on Stepped, for .1s.
        -- The button and X key both reach this same branch.
        if State.dropMode=="WALKFLING" then
            State.dropStatus="WALKFLING"
            refreshMovementAndSurvival()
            -- V6 refuses a deliberate Walkfling while the Jump key is held.
            if State.Mechanics.AuthorizeDrop and not State.Mechanics.AuthorizeDrop() then
                stopDrop(false)
                State.dropStatus="BLOCKED / JUMP OR COOLDOWN"
                refreshMovementAndSurvival()
                return false
            end
            local temporaryCollision={}
            for _,other in ipairs(Players:GetPlayers()) do
                if other~=LP and other.Character then
                    for _,part in ipairs(other.Character:GetChildren()) do
                        if part:IsA("BasePart") and part.CanCollide then
                            temporaryCollision[part]=true
                            part.CanCollide=false
                        end
                    end
                end
            end
            task.delay(.12,function()
                -- V6 briefly disables other-player collision during Drop.
                -- Restore it only if the persistent No Player Collision mode is off.
                if not State.noPlayerCollisionEnabled then
                    for part in pairs(temporaryCollision) do
                        if part.Parent then pcall(function() part.CanCollide=true end) end
                    end
                end
            end)
            task.spawn(function()
                local started=os.clock()
                while not runtime.destroyed and token==movement.dropGeneration and State.dropActive
                    and LP.Character==c and r.Parent and os.clock()-started<.1 do
                    RunService.Heartbeat:Wait()
                    if runtime.destroyed or token~=movement.dropGeneration or not r.Parent then break end
                    local vel=r.Velocity
                    movement.dropRoot=r;movement.dropOriginalVelocity=vel
                    r.Velocity=vel*10000+Vector3.new(0,10000,0)
                    RunService.RenderStepped:Wait()
                    if r.Parent then r.Velocity=vel end
                    movement.dropOriginalVelocity=nil;movement.dropRoot=nil
                    RunService.Stepped:Wait()
                    if r.Parent and token==movement.dropGeneration then
                        r.Velocity=vel+Vector3.new(0,.1,0)
                    end
                end
                if token==movement.dropGeneration then
                    stopDrop(false)
                    State.dropStatus="DONE / CHECK CARRY"
                    refreshMovementAndSurvival()
                end
            end)
            return true
        end
        local duration=State.dropMode=="JUMP" and .24 or .2
        local speed=State.dropMode=="JUMP" and 165 or 150
        local started=os.clock()
        movement.dropConn=RunService.Heartbeat:Connect(function()
            if runtime.destroyed or token~=movement.dropGeneration or LP.Character~=c or not r.Parent then
                stopDrop(false);return
            end
            if os.clock()-started>=duration then
                movement.dropConn:Disconnect();movement.dropConn=nil
                local _,yaw=r.CFrame:ToEulerAnglesYXZ()
                pcall(function()
                    r.CFrame=CFrame.new(r.Position.X,savedY,r.Position.Z)*CFrame.Angles(0,yaw,0)
                    r.AssemblyLinearVelocity=Vector3.zero
                end)
                State.dropActive=false
                State.dropStatus="DONE / CHECK CARRY"
                refreshMovementAndSurvival()
                return
            end
            local v=r.AssemblyLinearVelocity
            r.AssemblyLinearVelocity=Vector3.new(v.X,speed,v.Z)
        end)
        return true
    end
    -- MANUAL: discrete JumpRequest pulses (original Envy behavior).
    -- Allowed during Auto Left/Right so you can jump while routing.
    local function jumpOnce()
        if not State.infiniteJumpEnabled or State.infJumpMode~="MANUAL" then return end
        if State.dropActive or State.instaResetBusy
            or State.batAimbotEnabled or State.tpBatEnabled then return end
        if UIS:GetFocusedTextBox() then return end
        if os.clock()-movement.jumpAt<.09 then return end
        local c,h,r=validCharacter()
        if not c or not h or not r or h.Sit or h.SeatPart then return end
        movement.jumpAt=os.clock()
        local v=r.AssemblyLinearVelocity
        r.AssemblyLinearVelocity=Vector3.new(v.X,State.jumpPower,v.Z)
    end
    track(UIS.JumpRequest:Connect(jumpOnce))
    -- HOLD: Crimson-style continuous vertical boost while Space / Jump is held.
    -- Works during Auto Left/Right (route only drives XZ; Y is preserved).
    track(RunService.Heartbeat:Connect(function()
        if runtime.destroyed or not State.infiniteJumpEnabled or State.infJumpMode~="HOLD" then return end
        if State.dropActive or State.instaResetBusy
            or State.batAimbotEnabled or State.tpBatEnabled then return end
        local c,h,r=validCharacter()
        if not c or not h or not r or h.Sit or h.SeatPart then return end
        local jumpHeld=false
        pcall(function()
            jumpHeld=UIS:IsKeyDown(Enum.KeyCode.Space)
                or UIS:IsGamepadButtonDown(Enum.UserInputType.Gamepad1,Enum.KeyCode.ButtonA)
                or h.Jump==true
                or movement.touchHeld==true
        end)
        local velocity=r.AssemblyLinearVelocity
        if jumpHeld and velocity.Y<35 then
            r.AssemblyLinearVelocity=Vector3.new(velocity.X,math.max(State.jumpPower,55),velocity.Z)
        end
        if r.AssemblyLinearVelocity.Y<-120 then
            local v=r.AssemblyLinearVelocity
            r.AssemblyLinearVelocity=Vector3.new(v.X,-120,v.Z)
        end
    end))
    -- Mobile JumpButton hold tracking (shared by HOLD mode).
    if UIS.TouchEnabled then
        local playerGui=LP:FindFirstChildOfClass("PlayerGui")
        if playerGui then
            local bound=setmetatable({},{__mode="k"})
            local function bindJumpButton(button)
                if not button or not button:IsA("GuiButton") or button.Name~="JumpButton" or bound[button] then return end
                bound[button]=true
                track(button.InputBegan:Connect(function(input)
                    if input.UserInputType==Enum.UserInputType.Touch then movement.touchHeld=true end
                end))
                track(button.InputEnded:Connect(function(input)
                    if input.UserInputType==Enum.UserInputType.Touch then movement.touchHeld=false end
                end))
                track(button.AncestryChanged:Connect(function(_,parent)
                    if not parent then movement.touchHeld=false end
                end))
            end
            local initial=playerGui:FindFirstChild("JumpButton",true)
            if initial then bindJumpButton(initial) end
            track(playerGui.DescendantAdded:Connect(bindJumpButton))
        end
    end
    local function restoreAntiDie()
        if movement.healthConnection then movement.healthConnection:Disconnect();movement.healthConnection=nil end
        if movement.savedHum and movement.savedHum.Parent then
            pcall(function()
                if movement.savedDeadState~=nil then movement.savedHum:SetStateEnabled(Enum.HumanoidStateType.Dead,movement.savedDeadState) end
                if movement.savedBreakJoints~=nil then movement.savedHum.BreakJointsOnDeath=movement.savedBreakJoints end
            end)
        end
        movement.savedHum=nil;movement.savedDeadState=nil;movement.savedBreakJoints=nil
    end
    local function applyAntiDie(h)
        if movement.savedHum==h then return end
        restoreAntiDie()
        if not h then return end
        movement.savedHum=h
        movement.savedDeadState=h:GetStateEnabled(Enum.HumanoidStateType.Dead)
        movement.savedBreakJoints=h.BreakJointsOnDeath
        pcall(function()
            h.BreakJointsOnDeath=false
            h:SetStateEnabled(Enum.HumanoidStateType.Dead,false)
        end)
        movement.healthConnection=h:GetPropertyChangedSignal("Health"):Connect(function()
            if runtime.destroyed or not State.antiDieEnabled or State.instaResetBusy then return end
            if h.Parent and h.Health<=0 then pcall(function() h.Health=h.MaxHealth end) end
        end)
    end
    runInstaReset=function()
        if runtime.destroyed or State.instaResetBusy or os.clock()-movement.resetAt<.5 then return false end
        if CombatAPI.SetAim then CombatAPI.SetAim(false) end
        if CombatAPI.SetTP then CombatAPI.SetTP(false) end
        local c,h,r=validCharacter()
        if not c then return false end
        movement.resetAt=os.clock()
        movement.resetGeneration=movement.resetGeneration+1
        local token=movement.resetGeneration
        State.instaResetBusy=true
        State.survivalStatus="RESET REQUESTED"
        if State.autoPlayActive and setAutoPlay then setAutoPlay(false) end
        stopDrop(false)
        restoreAntiDie() -- temporarily unblock a deliberate reset
        refreshMovementAndSurvival()
        -- Client-side reset request, server authority determines whether respawn occurs.
        pcall(function()
            h.BreakJointsOnDeath=true
            h:SetStateEnabled(Enum.HumanoidStateType.Dead,true)
            h.Health=0
            h:ChangeState(Enum.HumanoidStateType.Dead)
            c:BreakJoints()
        end)
        task.delay(2,function()
            if runtime.destroyed or token~=movement.resetGeneration then return end
            State.instaResetBusy=false
            if LP.Character==c then
                State.survivalStatus="RESET UNCONFIRMED"
                if State.antiDieEnabled then applyAntiDie(h) end
            else
                State.survivalStatus="RESPAWNED"
            end
            refreshMovementAndSurvival()
        end)
        return true
    end
    track(LP.CharacterAdded:Connect(function(c)
        movement.autoTriggered=false
        movement.jumpAt=-math.huge
        movement.jointCache=nil
        movement.touchHeld=false
        stopDrop(false)
        restoreAntiDie()
        if State.instaResetBusy then
            State.instaResetBusy=false
            movement.resetGeneration=movement.resetGeneration+1
            State.survivalStatus="RESPAWNED"
            refreshMovementAndSurvival()
        end
    end))
    track(LP.CharacterRemoving:Connect(function()
        stopDrop(false)
        restoreAntiDie()
        movement.autoTriggered=false
        movement.jointCache=nil
        movement.touchHeld=false
    end))
    local autoTPRaycast=RaycastParams.new()
    autoTPRaycast.FilterType=Enum.RaycastFilterType.Exclude
    local safetyAcc=0
    track(RunService.Heartbeat:Connect(function(dt)
        if runtime.destroyed then return end
        safetyAcc=safetyAcc+(dt or 0)
        if safetyAcc<.1 then return end
        safetyAcc=0
        local c,h,r=validCharacter()
        -- Auto TP Down mirrors Vynx: only while Stealing, once per air excursion,
        -- and only when horizontal velocity is low enough to avoid route conflicts.
        if not State.autoTPDownEnabled or State.dropActive or State.autoPlayActive or State.instaResetBusy
            or State.batAimbotEnabled or State.tpBatEnabled or not isCarrying() then
            movement.autoTriggered=false
        elseif c and h and r then
            local v=r.AssemblyLinearVelocity
            if Vector3.new(v.X,0,v.Z).Magnitude<25 then
                local result
                autoTPRaycast.FilterDescendantsInstances={c}
                local ok,value=pcall(function() return workspace:Raycast(r.Position,Vector3.new(0,-2048,0),autoTPRaycast) end)
                if ok then result=value end
                local above=result and math.max(0,r.Position.Y-result.Position.Y) or 0
                if above>=State.autoTPDownHeight and not movement.autoTriggered then
                    if runTPDown() then movement.autoTriggered=true end
                elseif above<State.autoTPDownHeight then movement.autoTriggered=false end
            else
                movement.autoTriggered=false
            end
        end
        if State.antiDieEnabled and not State.instaResetBusy and h then
            applyAntiDie(h)
            if h.Health<=0 then pcall(function()h.Health=h.MaxHealth end) end
        elseif movement.savedHum then
            restoreAntiDie()
        end
        if not c or not h or not r or State.dropActive or State.instaResetBusy then return end
        local velocity=r.AssemblyLinearVelocity
        if State.antiFlingEnabled and not State.autoPlayActive and not State.batAimbotEnabled and not State.tpBatEnabled then
            local horizontal=Vector3.new(velocity.X,0,velocity.Z)
            local angular=r.AssemblyAngularVelocity
            if horizontal.Magnitude>375 or math.abs(velocity.Y)>300 or angular.Magnitude>110 then
                r.AssemblyLinearVelocity=Vector3.zero
                r.AssemblyAngularVelocity=Vector3.zero
                State.survivalStatus="FLING BLOCKED"
                refreshMovementAndSurvival()
                return
            end
        end
        -- Crimson-style anti-ragdoll recovery (ported)
        if State.antiRagdollEnabled and os.clock()-movement.recoveryAt>=.15 then
            local current=h:GetState()
            if current==Enum.HumanoidStateType.Physics or current==Enum.HumanoidStateType.Ragdoll or
                current==Enum.HumanoidStateType.FallingDown or h.PlatformStand then
                movement.recoveryAt=os.clock()
                pcall(function()
                    h:ChangeState(Enum.HumanoidStateType.GettingUp)
                    r.AssemblyLinearVelocity=Vector3.zero
                    r.AssemblyAngularVelocity=Vector3.zero
                    for _,obj in ipairs(c:GetDescendants()) do
                        if obj:IsA("Motor6D") then obj.Enabled=true end
                        if obj:IsA("Constraint") then obj.Enabled=true end
                    end
                    local camera=workspace.CurrentCamera
                    if camera then camera.CameraSubject=h end
                    local PM=LP:FindFirstChild("PlayerScripts") and LP.PlayerScripts:FindFirstChild("PlayerModule")
                    if PM then
                        local ok,CM=pcall(function() return require(PM:FindFirstChild("ControlModule")) end)
                        if ok and CM and type(CM.Enable)=="function" then pcall(function() CM:Enable() end) end
                    end
                    h.AutoRotate=true
                    h.PlatformStand=false
                    h.Sit=false
                end)
                State.survivalStatus="GETTING UP"
                refreshMovementAndSurvival()
            end
        end
    end))
    runtime.StopMovement=function()
        stopDrop(false)
        restoreAntiDie()
        movement.resetGeneration=movement.resetGeneration+1
        State.instaResetBusy=false
    end
end


-- PHASE 3C | COMBAT RUNTIME -------------------------------------------------
-- Vynx-inspired: nearest living player detection, follow & prediction, tool
-- activation, direct TP Bat and orbit mode. No hidden hooks, remote spoofing,
-- or arbitrary FireServer calls. Local movement depends on server authority.
do
    local combat={target=nil,lastScan=0,lastSwing=-math.huge,lastUpdate=0,
        orbitAngle=0,oldTarget=nil,prevAutoRotate=nil,rotHum=nil,
        counterConnections={},counterLatched=false,counterLast=-math.huge,
        ragdollChar=nil}
    local function restoreRotation()
        local hum=combat.rotHum
        if hum and hum.Parent and combat.prevAutoRotate~=nil then
            pcall(function() hum.AutoRotate=combat.prevAutoRotate end)
        end
        combat.rotHum=nil;combat.prevAutoRotate=nil
    end
    local function freezeMovement()
        local root=runtime.root
        if root and root.Parent then
            local velocity=root.AssemblyLinearVelocity
            root.AssemblyLinearVelocity=Vector3.new(0,velocity.Y,0)
            root.AssemblyAngularVelocity=Vector3.zero
        end
    end
    local function stopMotion()
        restoreRotation()
        freezeMovement()
        combat.oldTarget=nil
        combat.target=nil
        combat.orbitAngle=0
        combat.lagRoot=nil
        combat.lagLastPos=nil
        combat.lagVelocity=Vector3.zero
    end
    local function getBat(equip)
        local character=LP.Character
        if not character then return nil end
        local function isBat(obj)
            if not obj or not obj:IsA("Tool") then return false end
            local name=string.lower(obj.Name)
            return string.find(name,"bat",1,true)~=nil or string.find(name,"slap",1,true)~=nil
        end
        local tool=character:FindFirstChildOfClass("Tool")
        if isBat(tool) then return tool end
        local backpack=LP:FindFirstChildOfClass("Backpack")
        if not backpack then return nil end
        for _,obj in ipairs(backpack:GetChildren()) do
            if isBat(obj) then
                if equip then
                    local humanoid=runtime.hum
                    if humanoid then pcall(function() humanoid:EquipTool(obj) end) end
                end
                return obj
            end
        end
        return nil
    end
    local function findNearest(range)
        local root=runtime.root
        if not root or not root.Parent then return nil end
        local best,distance=nil,range
        for _,other in ipairs(Players:GetPlayers()) do
            if other~=LP and other.Character then
                local c=other.Character
                local rh=c:FindFirstChild("HumanoidRootPart")
                local h=c:FindFirstChildOfClass("Humanoid")
                if rh and h and h.Health>0 and not rh.Anchored then
                    local dist=(rh.Position-root.Position).Magnitude
                    if dist<distance then best=other;distance=dist end
                end
            end
        end
        return best,distance
    end
    local function isRagdolled(h)
        if not h then return false end
        local state=h:GetState()
        return h.PlatformStand or state==Enum.HumanoidStateType.Ragdoll
            or state==Enum.HumanoidStateType.FallingDown or state==Enum.HumanoidStateType.Physics
    end
    local function trySwing(force)
        local now=os.clock()
        -- Akuma-style tight swing cadence (0.08) when force or aimbot active
        local cd=force and 0.08 or math.min(State.batSwingCooldown or 0.16,0.12)
        if now-combat.lastSwing<cd then return false end
        local tool=getBat(true)
        local character=LP.Character
        if not tool or not character or tool.Parent~=character then
            State.batStatus="NO BAT";return false
        end
        local ok=pcall(function()tool:Activate()end)
        if ok then combat.lastSwing=now end
        return ok
    end
    local function targetRoot()
        local t=combat.target
        if not t or not t.Character then return nil end
        local r=t.Character:FindFirstChild("HumanoidRootPart")
        local h=t.Character:FindFirstChildOfClass("Humanoid")
        return (r and h and h.Health>0) and r or nil
    end
    -- K7 / Draven lag tracker for aimbot prediction
    local lagTrack={root=nil,lastPos=nil,lastChanged=0,velocity=Vector3.zero,lastSample=0,lastPingSample=0,ping=0.1}
    local function resetLag()
        lagTrack.root,lagTrack.lastPos=nil,nil
        lagTrack.lastChanged,lagTrack.lastSample=0,0
        lagTrack.velocity=Vector3.zero
    end
    local function sampleLag(target)
        local now,pos=os.clock(),target.Position
        if lagTrack.root~=target or not lagTrack.lastPos then
            lagTrack.root,lagTrack.lastPos=target,pos
            lagTrack.lastChanged,lagTrack.lastSample=now,now
            lagTrack.velocity=Vector3.zero
        end
        local delta=pos-lagTrack.lastPos
        local elapsed=now-lagTrack.lastChanged
        if delta.Magnitude>=0.12 then
            if delta.Magnitude>30 or elapsed>0.8 then
                lagTrack.velocity=Vector3.zero
            else
                local measured=delta/math.max(elapsed,1/60)
                local flat=Vector3.new(measured.X,0,measured.Z)
                if flat.Magnitude>90 then flat=flat.Unit*90 end
                measured=Vector3.new(flat.X,math.clamp(measured.Y,-70,70),flat.Z)
                lagTrack.velocity=lagTrack.velocity:Lerp(measured,0.55)
            end
            lagTrack.lastPos,lagTrack.lastChanged=pos,now
        end
        local age=now-lagTrack.lastChanged
        local frameDt=math.clamp(now-lagTrack.lastSample,0,0.1)
        lagTrack.lastSample=now
        if age>0.12 then lagTrack.velocity=lagTrack.velocity*math.exp(-5*frameDt) end
        if now-lagTrack.lastPingSample>=0.5 then
            lagTrack.lastPingSample=now
            local ok,ping=pcall(function() return LP:GetNetworkPing() end)
            if ok and type(ping)=="number" then lagTrack.ping=math.clamp(ping,0,0.25) end
        end
        local confidence=math.clamp(1-math.max(age-0.25,0)/0.4,0,1)
        local velocity=lagTrack.velocity*confidence
        local horizon=math.clamp(0.04+lagTrack.ping*0.4+math.min(age,0.18),0.04,0.22)
        local extraLead=velocity*horizon
        if extraLead.Magnitude>8 then extraLead=extraLead.Unit*8 end
        return velocity,extraLead
    end
    local function updateTarget(now)
        if now-combat.lastScan<.12 then return end
        combat.lastScan=now
        combat.target=findNearest(State.batTargetRange)
        local currentPlayer=combat.target
        local nextName=currentPlayer and currentPlayer.DisplayName or "NONE"
        if State.batTarget~=nextName then State.batTarget=nextName;State.RefreshCombatUI() end
    end
    local function combatTick(dt)
        if runtime.destroyed or State.dropActive or State.instaResetBusy then return end
        local active=State.batAimbotEnabled or State.tpBatEnabled or State.autoSwingEnabled
        if not active then return end
        local char=LP.Character
        local hum=runtime.hum
        local root=runtime.root
        if not char or not hum or not root or hum.Health<=0 or root.Anchored or isRagdolled(hum) then return end
        local now=os.clock()
        updateTarget(now)
        local rh=targetRoot()
        if not rh then
            resetLag()
            if State.batStatus~="NO TARGET" then State.batStatus="NO TARGET";State.RefreshCombatUI() end
            return
        end
        local delta=rh.Position-root.Position
        local dist=delta.Magnitude
        if State.batAimbotEnabled then
            if State.autoPlayActive then return end
            -- K7 Regular / Draven Normal aimbot (sole aimbot engine)
            if combat.rotHum~=hum then
                restoreRotation()
                combat.rotHum=hum
                combat.prevAutoRotate=hum.AutoRotate
            end
            hum.AutoRotate=false
            if not char:FindFirstChildOfClass("Tool") then getBat(true) end
            local targetVel,lagLead=sampleLag(rh)
            local myPos=root.Position
            local targetPos=rh.Position
            local speed=math.clamp(tonumber(State.batApproachSpeed) or 62,1,300)
            local predictPos=targetPos+targetVel*0.14+lagLead
            predictPos=predictPos+rh.CFrame.LookVector*0.3
            local direction=predictPos-myPos
            local flatDir=Vector3.new(direction.X,0,direction.Z)
            if flatDir.Magnitude>0 then flatDir=flatDir.Unit else flatDir=Vector3.zero end
            local desiredHeight=targetPos.Y+3.7
            local yVel=(desiredHeight-myPos.Y)*19.5+targetVel.Y*0.8
            if hum.FloorMaterial~=Enum.Material.Air then yVel=math.max(yVel,13) end
            yVel=math.clamp(yVel,-70,110)
            local desiredVel=Vector3.new(flatDir.X*speed,yVel,flatDir.Z*speed)
            root.AssemblyLinearVelocity=root.AssemblyLinearVelocity:Lerp(desiredVel,0.8)
            local speed3=targetVel.Magnitude
            local predictTime=math.clamp(speed3/150,0.05,0.2)
            local predictedPos=targetPos+targetVel*predictTime+lagLead
            local toPredict=predictedPos-myPos
            if toPredict.Magnitude>0.1 then
                local goalCF=CFrame.lookAt(myPos,predictedPos)
                local diffCF=root.CFrame:Inverse()*goalCF
                local rx,ry,rz=diffCF:ToEulerAnglesXYZ()
                rx=math.clamp(rx,-2.5,2.5)
                ry=math.clamp(ry,-2.5,2.5)
                rz=math.clamp(rz,-2.5,2.5)
                root.AssemblyAngularVelocity=root.CFrame:VectorToWorldSpace(Vector3.new(rx*42,ry*42,rz*42))
            end
            State.batStatus="AIMING / K7"
            if dist<=8 and State.autoSwingEnabled then trySwing(true) end
        elseif State.tpBatEnabled then
            if State.autoPlayActive then return end
            if State.tpBatVersion=="V1" then
                local offset=rh.CFrame.LookVector*3
                local pos=rh.Position-offset+Vector3.new(0,.9,0)
                root.CFrame=CFrame.lookAt(pos,rh.Position)
                root.AssemblyLinearVelocity=Vector3.zero
            else
                -- Orbit from Vynx TP Bat V2: predicted position + 4.2-stud radius.
                local velocity=rh.AssemblyLinearVelocity
                local horizontal=Vector3.new(velocity.X,0,velocity.Z)
                if horizontal.Magnitude>110 then horizontal=horizontal.Unit*110 end
                local predicted=rh.Position+Vector3.new(0,.9,0)+horizontal*.05
                combat.orbitAngle=combat.orbitAngle+math.min(dt or .016,.05)*80
                local angle=combat.orbitAngle
                local pos=predicted+Vector3.new(math.cos(angle)*4.2,0,math.sin(angle)*4.2)
                root.CFrame=CFrame.lookAt(pos,predicted)
                root.AssemblyLinearVelocity=Vector3.zero
            end
            root.AssemblyAngularVelocity=Vector3.zero
            State.batStatus="TP BAT / "..State.tpBatVersion
        elseif State.autoSwingEnabled then
            State.batStatus="AUTO SWING"
        end
        if dist<=State.batSwingRange and (State.autoSwingEnabled or State.batAimbotEnabled or State.tpBatEnabled) then
            trySwing(false)
        end
        if now-combat.lastUpdate>.1 then
            combat.lastUpdate=now
            State.RefreshCombatUI()
        end
    end
    CombatAPI.SetAim=function(on)
        on=on==true and not runtime.destroyed
        if on and State.tpBatEnabled then State.tpBatEnabled=false end
        if on and State.autoPlayActive and setAutoPlay then setAutoPlay(false) end
        local was=State.batAimbotEnabled
        State.batAimbotEnabled=on
        if on then
            local hum=runtime.hum or (LP.Character and LP.Character:FindFirstChildOfClass("Humanoid"))
            if hum then
                combat.rotHum=hum
                combat.prevAutoRotate=hum.AutoRotate
                hum.AutoRotate=false
            end
        elseif was then
            stopMotion()
        end
        State.batStatus=on and "AIMBOT ON" or (State.tpBatEnabled and "TP BAT" or "IDLE")
        State.RefreshCombatUI()
    end
    CombatAPI.SetTP=function(on)
        on=on==true and not runtime.destroyed
        if on and State.batAimbotEnabled then State.batAimbotEnabled=false;stopMotion() end
        if on and State.autoPlayActive and setAutoPlay then setAutoPlay(false) end
        local was=State.tpBatEnabled
        State.tpBatEnabled=on
        if was and not on then stopMotion() end
        State.batStatus=on and "TP BAT" or (State.batAimbotEnabled and "AIMBOT" or "IDLE")
        State.RefreshCombatUI()
    end
    CombatAPI.SetSwing=function(on)
        State.autoSwingEnabled=on==true
        State.RefreshCombatUI()
    end
    CombatAPI.SetCounter=function(on)
        State.batCounterEnabled=on==true
        combat.counterLatched=false
        State.RefreshCombatUI()
    end
    local function counterEvent(h)
        if not State.batCounterEnabled or runtime.destroyed or State.dropActive or State.instaResetBusy then return end
        local now=os.clock()
        if now-combat.counterLast<.65 then return end
        h=h or runtime.hum
        if not isRagdolled(h) then return end
        combat.counterLast=now
        local root=runtime.root
        local opponent=select(1,findNearest(10))
        local other=opponent and opponent.Character and opponent.Character:FindFirstChild("HumanoidRootPart")
        if root and other and (root.Position-other.Position).Magnitude<=State.batSwingRange+2 then
            local target=Vector3.new(other.Position.X,root.Position.Y,other.Position.Z)
            if (target-root.Position).Magnitude>.1 then pcall(function()root.CFrame=CFrame.lookAt(root.Position,target)end) end
        end
        local attempted=trySwing(true)
        State.batStatus=attempted and "COUNTER ATTEMPT" or "COUNTER / NO BAT"
        State.RefreshCombatUI()
    end
    local function unbindCounter()
        for _,c in ipairs(combat.counterConnections) do pcall(function() c:Disconnect() end) end
        table.clear(combat.counterConnections)
        combat.counterLatched=false
    end
    local function bindCounter(character)
        unbindCounter()
        if runtime.destroyed or not character then return end
        local hum=character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid",5)
        if not hum then return end
        combat.counterConnections[#combat.counterConnections+1]=hum.StateChanged:Connect(function(_,state)
            if state==Enum.HumanoidStateType.Physics or state==Enum.HumanoidStateType.Ragdoll
               or state==Enum.HumanoidStateType.FallingDown then counterEvent(hum) end
        end)
        combat.counterConnections[#combat.counterConnections+1]=hum:GetPropertyChangedSignal("PlatformStand"):Connect(function()
            if hum.PlatformStand then counterEvent(hum) end
        end)
    end
    track(LP.CharacterAdded:Connect(function(c)
        combat.target=nil;combat.oldTarget=nil;combat.orbitAngle=0;combat.lastScan=0
        if State.batAimbotEnabled then CombatAPI.SetAim(false) end
        if State.tpBatEnabled then CombatAPI.SetTP(false) end
        task.defer(bindCounter,c)
    end))
    track(LP.CharacterRemoving:Connect(function()
        unbindCounter()
        stopMotion()
    end))
    if LP.Character then task.defer(bindCounter,LP.Character) end
    track(RunService.Heartbeat:Connect(combatTick))
    runtime.StopCombat=function()
        State.batAimbotEnabled=false
        State.tpBatEnabled=false
        State.autoSwingEnabled=false
        State.batCounterEnabled=false
        unbindCounter()
        stopMotion()
    end
    State.RefreshCombatUI()
end

-- PHASE 3D | VYNX-STYLE ESP / CAMERA / SKY RUNTIME ---------------------------
-- No Drawing API dependency: screen-space overlays use Roblox GuiObjects.
-- One 20 FPS visual update, no per-player Heartbeat loops or full-workspace scans.
function State.SetupVisualEngine()
    local Lighting=game:GetService("Lighting")
    local overlay=Instance.new("Frame",gui)
    overlay.Name="ENVY_VisualOverlay";overlay.Size=UDim2.fromScale(1,1)
    overlay.BackgroundTransparency=1;overlay.Active=false;overlay.ZIndex=1
    local function newLine(parent,width)
        local f=Instance.new("Frame",parent)
        f.Size=UDim2.fromOffset(0,width or 2)
        f.AnchorPoint=Vector2.new(.5,.5)
        f.BackgroundColor3=Color3.fromRGB(250,250,250)
        f.BackgroundTransparency=.05;f.BorderSizePixel=0
        f.ZIndex=2;f.Visible=false;f.Active=false
        return f
    end
    local function drawLine(f,a,b,width)
        local dx,dy=b.X-a.X,b.Y-a.Y
        local length=math.sqrt(dx*dx+dy*dy)
        if length<1 or length>4000 then f.Visible=false;return end
        f.Position=UDim2.fromOffset((a.X+b.X)*.5,(a.Y+b.Y)*.5)
        f.Size=UDim2.fromOffset(length,width or 2)
        f.Rotation=math.deg(math.atan2(dy,dx))
        f.Visible=true
    end
    local skeletonR15={
        {"Head","UpperTorso"},{"UpperTorso","LowerTorso"},
        {"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},{"LeftLowerArm","LeftHand"},
        {"UpperTorso","RightUpperArm"},{"RightUpperArm","RightLowerArm"},{"RightLowerArm","RightHand"},
        {"LowerTorso","LeftUpperLeg"},{"LeftUpperLeg","LeftLowerLeg"},{"LeftLowerLeg","LeftFoot"},
        {"LowerTorso","RightUpperLeg"},{"RightUpperLeg","RightLowerLeg"},{"RightLowerLeg","RightFoot"},
    }
    local skeletonR6={
        {"Head","Torso"},{"Torso","Left Arm"},{"Torso","Right Arm"},
        {"Torso","Left Leg"},{"Torso","Right Leg"},
    }
    local function ensureEntry(plr)
        if plr==LP or State.Visual.entries[plr] then return end
        local e={lines={},bones={}}
        e.highlight=Instance.new("Highlight")
        e.highlight.Name="ENVY_ESP_Highlight"
        e.highlight.FillColor=WHITE;e.highlight.OutlineColor=WHITE
        e.highlight.FillTransparency=.88;e.highlight.OutlineTransparency=.18
        e.highlight.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
        e.highlight.Enabled=false;e.highlight.Parent=gui
        for i=1,4 do e.lines[i]=newLine(overlay,2) end
        for i=1,14 do
            e.bones[i]=newLine(overlay,1)
            e.bones[i].BackgroundColor3=Color3.fromRGB(210,210,210)
        end
        e.name=Instance.new("TextLabel",overlay)
        e.name.Size=UDim2.fromOffset(180,21);e.name.AnchorPoint=Vector2.new(.5,1)
        e.name.BackgroundTransparency=1;e.name.TextColor3=WHITE
        e.name.TextStrokeColor3=BG;e.name.TextStrokeTransparency=.22
        e.name.Font=Enum.Font.GothamBold;e.name.TextSize=11
        e.name.TextTruncate=Enum.TextTruncate.AtEnd;e.name.Visible=false
        e.name.ZIndex=3;e.name.Active=false
        State.Visual.entries[plr]=e
    end
    local function removeEntry(plr)
        local e=State.Visual.entries[plr]
        if not e then return end
        if e.highlight then e.highlight:Destroy() end
        for _,l in ipairs(e.lines) do l:Destroy() end
        for _,l in ipairs(e.bones) do l:Destroy() end
        if e.name then e.name:Destroy() end
        State.Visual.entries[plr]=nil
    end
    local function hideEntry(e)
        if e.highlight then e.highlight.Enabled=false;e.highlight.Adornee=nil end
        if e.name then e.name.Visible=false end
        for _,l in ipairs(e.lines) do l.Visible=false end
        for _,l in ipairs(e.bones) do l.Visible=false end
    end
    State.Visual.tracer=newLine(overlay,2)
    State.Visual.tracer.BackgroundColor3=WHITE
    local skyPresets={
        blue={14,2,{30,60,120},{70,110,190},{40,80,160},{140,180,255},.4,.1,{120,170,255},{80,130,220},.25,.3},
        sunset={17.8,2,{120,60,50},{200,110,80},{255,140,90},{255,190,150},.45,.1,{255,150,90},{200,90,80},.35,.4},
        galaxy={0,1,{50,25,95},{80,50,150},{35,15,70},{200,160,255},.5,.15,{110,60,190},{60,30,120},.4,.1},
        cherry={16.5,2,{140,80,105},{220,150,180},{255,175,205},{255,205,225},.35,.05,{255,170,205},{230,130,170},.3,.2},
        aurora={1,1.2,{20,80,70},{40,150,120},{15,60,70},{170,255,220},.5,.12,{60,220,170},{30,120,140},.35,.2},
        ocean={13,2,{20,90,110},{60,160,190},{30,130,160},{160,235,255},.4,.08,{80,200,230},{40,130,170},.3,.25},
        dusk={18.5,1.5,{70,50,110},{120,90,170},{110,70,150},{215,180,255},.3,.1,{170,110,210},{100,60,150},.35,.3},
        toxic={2,1.3,{50,100,30},{90,170,50},{60,120,30},{190,255,150},.55,.15,{140,230,70},{70,130,40},.4,.2}
    }
    local lightingOrig={Ambient=Lighting.Ambient,OutdoorAmbient=Lighting.OutdoorAmbient,
        ClockTime=Lighting.ClockTime,Brightness=Lighting.Brightness,FogColor=Lighting.FogColor}
    local skyFx={}
    local function c3(rgb) return Color3.fromRGB(rgb[1],rgb[2],rgb[3]) end
    local function restoreSky()
        for _,obj in ipairs(skyFx) do if obj.Parent then obj:Destroy() end end
        table.clear(skyFx)
        for k,v in pairs(lightingOrig) do pcall(function() Lighting[k]=v end) end
    end
    State.Visual.ApplySky=function()
        restoreSky()
        if runtime.destroyed or not State.skyEnabled then return end
        local p=skyPresets[State.skyPreset] or skyPresets.blue
        Lighting.ClockTime=p[1];Lighting.Brightness=p[2]
        Lighting.Ambient=c3(p[3]);Lighting.OutdoorAmbient=c3(p[4]);Lighting.FogColor=c3(p[5])
        local cc=Instance.new("ColorCorrectionEffect")
        cc.Name="ENVY_SkyTint";cc.TintColor=c3(p[6]);cc.Saturation=p[7];cc.Contrast=p[8]
        cc.Parent=Lighting;skyFx[#skyFx+1]=cc
        local at=Instance.new("Atmosphere")
        at.Name="ENVY_SkyAtmosphere";at.Color=c3(p[9]);at.Decay=c3(p[10]);at.Density=p[11];at.Haze=p[12]
        at.Parent=Lighting;skyFx[#skyFx+1]=at
    end
    local cameraOriginal=nil
    local renderId="ENVY_V7_VISUAL_CAMERA"
    local function restoreCamera()
        if cameraOriginal and cameraOriginal.camera and cameraOriginal.camera.Parent then
            pcall(function() cameraOriginal.camera.FieldOfView=cameraOriginal.fov end)
        end
        cameraOriginal=nil
    end
    local function updateCamera()
        if runtime.destroyed then return end
        local cam=workspace.CurrentCamera
        if not cam then return end
        if not State.customFovEnabled and not State.stretchEnabled then
            restoreCamera();return
        end
        if not cameraOriginal or cameraOriginal.camera~=cam then
            restoreCamera();cameraOriginal={camera=cam,fov=cam.FieldOfView}
        end
        local target=State.customFovEnabled and State.customFov
            or (State.stretchEnabled and 90 or cameraOriginal.fov)
        if math.abs(cam.FieldOfView-target)>.01 then cam.FieldOfView=target end
        if State.stretchEnabled and State.stretchIntensity>0 then
            -- Vynx camera scaling effect. Not a real display-resolution change.
            local vp=cam.ViewportSize
            local aspect=vp.X/math.max(vp.Y,1)
            local targetScale=math.clamp((1420/1080)/math.max(aspect,.1),.3,1.5)
            local scale=math.clamp(1+(targetScale-1)*State.stretchIntensity,.2,2)
            pcall(function()
                cam.CFrame=cam.CFrame*CFrame.new(0,0,0,1,0,0,0,scale,0,0,0,1)
            end)
        end
    end
    State.Visual.UpdateCamera=updateCamera
    pcall(function()
        RunService:UnbindFromRenderStep(renderId)
    end)
    RunService:BindToRenderStep(renderId,Enum.RenderPriority.Camera.Value+1,updateCamera)
    State.Visual.cameraBound=true
    local function setESP()
        if not State.espEnabled and not State.skeletonESPEnabled then
            for _,e in pairs(State.Visual.entries) do hideEntry(e) end
        else
            for _,p in ipairs(Players:GetPlayers()) do ensureEntry(p) end
        end
    end
    State.Visual.SetESP=setESP
    local acc=0
    local function updateESP(dt)
        if runtime.destroyed then return end
        acc=acc+(dt or 0)
        if acc<.05 then return end
        acc=0
        local cam=workspace.CurrentCamera
        if not cam then return end
        local me=LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        local screen=cam.ViewportSize
        local showESP=State.espEnabled or State.skeletonESPEnabled
        local nearestPoint,nearestDistance=nil,math.huge
        local count=0
        if showESP then setESP() end
        for plr,e in pairs(State.Visual.entries) do
            local ch=plr.Character
            local hum=ch and ch:FindFirstChildOfClass("Humanoid")
            local root=ch and (ch:FindFirstChild("HumanoidRootPart") or ch:FindFirstChild("Torso"))
            local distance=me and root and (root.Position-me.Position).Magnitude or math.huge
            local eligible=showESP and root and hum and hum.Health>0 and distance<=State.espMaxDistance
            if not eligible then hideEntry(e)
            else
                local point,onScreen=cam:WorldToViewportPoint(root.Position)
                if point.Z<=0 then onScreen=false end
                e.highlight.Adornee=ch
                e.highlight.Enabled=State.espEnabled
                if State.espEnabled then count=count+1 end
                if State.espEnabled and onScreen then
                    local top=ch:FindFirstChild("Head")
                    local topPoint=cam:WorldToViewportPoint(top and top.Position+Vector3.new(0,.9,0) or root.Position+Vector3.new(0,3,0))
                    local low=cam:WorldToViewportPoint(root.Position-Vector3.new(0,3.2,0))
                    local halfH=math.clamp(math.abs(low.Y-topPoint.Y)/2,5,500)
                    local halfW=halfH*.62
                    local centerX=point.X
                    local x1,x2=centerX-halfW,centerX+halfW
                    local y1,y2=point.Y-halfH,point.Y+halfH
                    local tl=Vector2.new(x1,y1)
                    local tr=Vector2.new(x2,y1)
                    local br=Vector2.new(x2,y2)
                    local bl=Vector2.new(x1,y2)
                    drawLine(e.lines[1],tl,tr,2)
                    drawLine(e.lines[2],tr,br,2)
                    drawLine(e.lines[3],br,bl,2)
                    drawLine(e.lines[4],bl,tl,2)
                    e.name.Visible=State.espNamesEnabled
                    if State.espNamesEnabled then
                        local name=plr.DisplayName or plr.Name
                        local value=string.format("%s  [%d]",name,math.floor(distance+.5))
                        if e.name.Text~=value then e.name.Text=value end
                        e.name.Position=UDim2.fromOffset(centerX,y1-2)
                    end
                else
                    for _,l in ipairs(e.lines) do l.Visible=false end
                    e.name.Visible=false
                end
                local bones=ch:FindFirstChild("UpperTorso") and skeletonR15 or skeletonR6
                if State.skeletonESPEnabled and onScreen then
                    for i,seg in ipairs(bones) do
                        local pa=ch:FindFirstChild(seg[1]);local pb=ch:FindFirstChild(seg[2])
                        local line=e.bones[i]
                        if pa and pb and line then
                            local a=cam:WorldToViewportPoint(pa.Position)
                            local b=cam:WorldToViewportPoint(pb.Position)
                            if a.Z>0 and b.Z>0 then
                                drawLine(line,Vector2.new(a.X,a.Y),Vector2.new(b.X,b.Y),1.6)
                            else line.Visible=false end
                        elseif line then line.Visible=false end
                    end
                    for i=#bones+1,#e.bones do e.bones[i].Visible=false end
                else
                    for _,line in ipairs(e.bones) do line.Visible=false end
                end
            end
        end
        if State.tracerEnabled then
            for _,plr in ipairs(Players:GetPlayers()) do
                if plr~=LP then
                    local ch=plr.Character
                    local hum=ch and ch:FindFirstChildOfClass("Humanoid")
                    local root=ch and (ch:FindFirstChild("HumanoidRootPart") or ch:FindFirstChild("Torso"))
                    if root and hum and hum.Health>0 and me then
                        local dist=(root.Position-me.Position).Magnitude
                        if dist<nearestDistance and dist<=State.espMaxDistance then
                            local p,inside=cam:WorldToViewportPoint(root.Position)
                            if inside and p.Z>0 then nearestDistance=dist;nearestPoint=Vector2.new(p.X,p.Y) end
                        end
                    end
                end
            end
        end
        if nearestPoint then
            drawLine(State.Visual.tracer,Vector2.new(screen.X*.5,screen.Y-20),nearestPoint,2)
        else
            State.Visual.tracer.Visible=false
        end
        State.Visual.highlighted=count
        local label=string.format("ESP %d | TRACER %s",count,nearestPoint and "TRACKING" or "IDLE")
        if State.visualStatus~=label then
            State.visualStatus=label
            if State.Visual.ui.status then State.Visual.ui.status.Text=label end
        end
    end
    track(RunService.Heartbeat:Connect(updateESP))
    track(Players.PlayerRemoving:Connect(removeEntry))
    track(Players.PlayerAdded:Connect(function(plr) if State.espEnabled or State.skeletonESPEnabled then ensureEntry(plr) end end))
    runtime.StopVisual=function()
        if State.Visual.cameraBound then
            pcall(function()RunService:UnbindFromRenderStep(renderId)end)
            State.Visual.cameraBound=false
        end
        restoreCamera()
        restoreSky()
        for plr in pairs(State.Visual.entries) do removeEntry(plr) end
        if State.Visual.tracer and State.Visual.tracer.Parent then State.Visual.tracer:Destroy() end
        if overlay.Parent then overlay:Destroy() end
    end
    setESP()
    State.Visual.ApplySky()
    updateCamera()
end
State.SetupVisualEngine()

-- PHASE 3E | REVERSIBLE PERFORMANCE, HUD AND WHITE OVERHEAD SPEED ----------
-- Independent of movement, combat and the original MONEY grab engine.
-- Small bounded queues avoid freezing the client during graphics changes.
function State.SetupPerformanceEngine()
    local Lighting=game:GetService("Lighting")
    local perf={stored=setmetatable({}, {__mode="k"}),queue={},cursor=1,tail=0,
        phase="idle",mode="OFF",requested="OFF",generation=0,serial=0,
        accessories=setmetatable({}, {__mode="k"}),accClock=0,
        hudClock=0,fpsClock=0,fpsSamples=0,fpsSum=0,oldHead=nil,headLabel=nil,
        overhead=nil,darkFx=nil,fpsPanel=nil,fpsText=nil,stopped=false}
    local function setStatus(status)
        if State.perfStatus~=status then
            State.perfStatus=status
            if State.Performance.ui.status then State.Performance.ui.status.Text=status end
        end
    end
    State.Performance.SetStatus=setStatus
    local function snapshot(obj,property,target)
        if not obj or not obj.Parent then return end
        local ok,was=pcall(function() return obj[property] end)
        if not ok or was==target then return end
        local originals=perf.stored[obj]
        if not originals then originals={};perf.stored[obj]=originals end
        if originals[property]==nil then originals[property]=was end
        pcall(function() obj[property]=target end)
    end
    local function insideCharacter(obj)
        local cursor=obj
        while cursor and cursor~=workspace do
            if cursor:IsA("Model") and cursor:FindFirstChildOfClass("Humanoid") then return true end
            cursor=cursor.Parent
        end
        return false
    end
    local function graphicsApply(obj)
        if not obj or not obj.Parent or obj.Name:sub(1,5)=="ENVY_" then return end
        local mode=perf.requested
        if mode=="OFF" then return end
        -- Shared anti-lag + FPS reductions (particles, trails, post FX, lights)
        if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam")
            or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") then
            snapshot(obj,"Enabled",false)
        elseif obj:IsA("BloomEffect") or obj:IsA("BlurEffect")
            or obj:IsA("DepthOfFieldEffect") or obj:IsA("SunRaysEffect")
            or obj:IsA("ColorCorrectionEffect") then
            if obj.Name~="ENVY_DarkWorld" and obj.Name~="ENVY_SkyTint" then
                snapshot(obj,"Enabled",false)
            end
        elseif obj:IsA("PointLight") or obj:IsA("SpotLight") or obj:IsA("SurfaceLight") then
            if not insideCharacter(obj) then
                snapshot(obj,"Enabled",false)
            end
        elseif obj:IsA("MeshPart") then
            pcall(function()
                if obj.RenderFidelity~=Enum.RenderFidelity.Performance then
                    snapshot(obj,"RenderFidelity",Enum.RenderFidelity.Performance)
                end
            end)
        end
        -- Extra FPS-only reductions
        if mode=="FPS" then
            if (obj:IsA("Decal") or obj:IsA("Texture")) and not insideCharacter(obj) then
                snapshot(obj,"Transparency",1)
            elseif obj:IsA("BasePart") and not insideCharacter(obj) then
                snapshot(obj,"CastShadow",false)
            end
        end
    end
    local function restoreOne(obj)
        local originals=perf.stored[obj]
        if originals and obj and obj.Parent then
            for property,value in pairs(originals) do
                pcall(function()obj[property]=value end)
            end
        end
        perf.stored[obj]=nil
    end
    local function queueRestore()
        perf.queue={};perf.cursor=1;perf.tail=0;perf.phase="restore"
        for obj in pairs(perf.stored) do
            perf.queue[#perf.queue+1]=obj
        end
        perf.tail=#perf.queue
        setStatus("RESTORING")
    end
    local function queueScan()
        if perf.requested=="OFF" then
            perf.phase="idle";perf.queue={};perf.cursor=1;perf.tail=0
            setStatus("OFF")
            return
        end
        perf.phase="apply";perf.queue=workspace:GetDescendants()
        local ls=Lighting:GetDescendants()
        for _,obj in ipairs(ls) do perf.queue[#perf.queue+1]=obj end
        perf.queue[#perf.queue+1]=Lighting
        perf.cursor=1;perf.tail=#perf.queue
        setStatus("APPLYING")
    end
    local function desiredMode()
        if State.perfFPSBoostEnabled then return "FPS" end
        if State.perfAntiLagEnabled then return "LIGHT" end
        return "OFF"
    end
    State.Performance.Refresh=function()
        if runtime.destroyed or perf.stopped then return end
        perf.requested=desiredMode()
        perf.generation=perf.generation+1
        queueRestore()
    end
    local function enableDark(on)
        if perf.darkFx then perf.darkFx:Destroy();perf.darkFx=nil end
        if on and not perf.stopped then
            local fx=Instance.new("ColorCorrectionEffect")
            fx.Name="ENVY_DarkWorld"
            fx.Brightness=-.14;fx.Contrast=.08;fx.Saturation=-.18
            fx.TintColor=Color3.fromRGB(225,225,225)
            fx.Parent=Lighting;perf.darkFx=fx
        end
    end
    State.Performance.SetDark=enableDark
    local function accessoryRestore()
        for handle,previous in pairs(perf.accessories) do
            if handle and handle.Parent then
                pcall(function()handle.LocalTransparencyModifier=previous end)
            end
            perf.accessories[handle]=nil
        end
    end
    local function accessoryHide()
        if not State.perfAccessoriesHidden then return end
        for _,plr in ipairs(Players:GetPlayers()) do
            local character=plr.Character
            if character then
                for _,child in ipairs(character:GetChildren()) do
                    if child:IsA("Accessory") then
                        local handle=child:FindFirstChild("Handle")
                        if handle and handle:IsA("BasePart") then
                            if perf.accessories[handle]==nil then
                                perf.accessories[handle]=handle.LocalTransparencyModifier
                            end
                            handle.LocalTransparencyModifier=1
                        end
                    end
                end
            end
        end
    end
    State.Performance.SetAccessories=function(enabled)
        if enabled then accessoryHide() else accessoryRestore() end
    end
    -- HUD components stay in the original ENVY ScreenGui, not a new always-on ScreenGui.
    local overhead=Instance.new("BillboardGui")
    overhead.Name="ENVY_WhiteSpeedOverhead"
    overhead.AlwaysOnTop=true;overhead.LightInfluence=0
    overhead.MaxDistance=160;overhead.Size=UDim2.fromOffset(210,52)
    overhead.StudsOffsetWorldSpace=Vector3.new(0,2.2,0)
    overhead.ResetOnSpawn=false;overhead.Enabled=State.speedOverheadEnabled
    overhead.Parent=LP:WaitForChild("PlayerGui")
    perf.overhead=overhead
    local label=Instance.new("TextLabel",overhead)
    label.Name="SpeedText";label.Size=UDim2.new(1,0,0,29)
    label.BackgroundTransparency=1
    label.Text="SPEED 0.0";label.TextColor3=Color3.fromRGB(255,255,255)
    label.TextStrokeColor3=Color3.fromRGB(0,0,0)
    label.TextStrokeTransparency=.22
    label.Font=Enum.Font.GothamBlack
    label.TextSize=State.speedOverheadSize;label.TextScaled=false
    label.TextXAlignment=Enum.TextXAlignment.Center
    perf.headLabel=label
    local sublabel=Instance.new("TextLabel",overhead)
    sublabel.Name="EnvyHubText"
    sublabel.Size=UDim2.new(1,0,0,19)
    sublabel.Position=UDim2.fromOffset(0,27)
    sublabel.BackgroundTransparency=1
    sublabel.Text="i love /envyhub"
    sublabel.TextColor3=Color3.fromRGB(255,255,255)
    sublabel.TextStrokeColor3=Color3.fromRGB(0,0,0)
    sublabel.TextStrokeTransparency=.22
    sublabel.Font=Enum.Font.GothamBold
    sublabel.TextSize=math.max(11,math.floor(State.speedOverheadSize*.7+.5))
    sublabel.TextXAlignment=Enum.TextXAlignment.Center
    local function bindOverhead(character)
        if runtime.destroyed or perf.stopped then return end
        perf.oldHead=nil
        overhead.Adornee=nil
        if not character then return end
        local head=character:FindFirstChild("Head") or character:WaitForChild("Head",4)
        if runtime.destroyed or perf.stopped or LP.Character~=character then return end
        if head then perf.oldHead=head;overhead.Adornee=head end
    end
    State.Hud.ApplyOverhead=function()
        overhead.Enabled=State.speedOverheadEnabled
        label.TextSize=State.speedOverheadSize
        sublabel.TextSize=math.max(11,math.floor(State.speedOverheadSize*.7+.5))
        if State.speedOverheadEnabled and LP.Character and not overhead.Adornee then
            task.spawn(bindOverhead,LP.Character)
        end
    end
    local fpsPanel=Instance.new("Frame",gui)
    fpsPanel.Name="ENVY_FPSHUD"
    fpsPanel.Size=UDim2.fromOffset(112,29)
    fpsPanel.Position=UDim2.new(1,-125,0,14)
    fpsPanel.BackgroundColor3=Color3.fromRGB(9,9,9)
    fpsPanel.BackgroundTransparency=.12
    fpsPanel.BorderSizePixel=0;fpsPanel.ZIndex=45
    fpsPanel.Visible=State.fpsHudEnabled
    Instance.new("UICorner",fpsPanel).CornerRadius=UDim.new(0,8)
    local stroke=Instance.new("UIStroke",fpsPanel)
    stroke.Color=Color3.fromRGB(120,120,120)
    stroke.Transparency=.45;stroke.Thickness=1
    local fpsLabel=Instance.new("TextLabel",fpsPanel)
    fpsLabel.Size=UDim2.fromScale(1,1);fpsLabel.BackgroundTransparency=1
    fpsLabel.Text="FPS --";fpsLabel.Font=Enum.Font.GothamBold
    fpsLabel.TextSize=12;fpsLabel.TextColor3=Color3.fromRGB(255,255,255)
    fpsLabel.ZIndex=46
    perf.fpsPanel=fpsPanel;perf.fpsText=fpsLabel
    State.Hud.ApplyFPS=function()fpsPanel.Visible=State.fpsHudEnabled end
    track(LP.CharacterAdded:Connect(function(char)task.defer(bindOverhead,char)end))
    track(LP.CharacterRemoving:Connect(function()
        perf.oldHead=nil;overhead.Adornee=nil;label.Text="SPEED 0.0"
    end))
    if LP.Character then task.defer(bindOverhead,LP.Character) end
    -- Only touch the original properties changed by ENVY. No destroying map parts.
    local function stop()
        if perf.stopped then return end
        perf.stopped=true
        for obj in pairs(perf.stored) do restoreOne(obj) end
        accessoryRestore()
        enableDark(false)
        if overhead and overhead.Parent then overhead:Destroy() end
        if fpsPanel and fpsPanel.Parent then fpsPanel:Destroy() end
        perf.queue={};perf.phase="idle"
    end
    runtime.StopPerformance=stop
    track(workspace.DescendantAdded:Connect(function(obj)
        if not perf.stopped and perf.phase=="live" and perf.requested~="OFF" then
            perf.tail=perf.tail+1;perf.queue[perf.tail]=obj
        end
    end))
    track(Lighting.DescendantAdded:Connect(function(obj)
        if not perf.stopped and perf.phase=="live" and perf.requested~="OFF" then
            perf.tail=perf.tail+1;perf.queue[perf.tail]=obj
        end
    end))
    track(RunService.Heartbeat:Connect(function(dt)
        if perf.stopped or runtime.destroyed then return end
        if perf.phase=="restore" or perf.phase=="apply" or perf.phase=="live" then
            local count=0
            local started=os.clock()
            while perf.cursor<=perf.tail and count<85 and (os.clock()-started)<.0025 do
                local obj=perf.queue[perf.cursor]
                perf.queue[perf.cursor]=nil;perf.cursor=perf.cursor+1
                if perf.phase=="restore" then restoreOne(obj) else graphicsApply(obj) end
                count=count+1
            end
            if perf.cursor>perf.tail then
                if perf.phase=="restore" then
                    queueScan()
                elseif perf.phase=="apply" then
                    perf.phase="live";perf.queue={};perf.cursor=1;perf.tail=0
                    -- Both Anti Lag and FPS Boost kill global shadows for a real FPS gain
                    if perf.requested=="FPS" or perf.requested=="LIGHT" then
                        snapshot(Lighting,"GlobalShadows",false)
                    end
                    setStatus(perf.requested=="FPS" and "FPS BOOST ON" or "ANTI LAG ON")
                elseif perf.phase=="live" then
                    perf.queue={};perf.cursor=1;perf.tail=0
                end
            end
        end
        perf.hudClock=perf.hudClock+dt
        perf.fpsClock=perf.fpsClock+dt
        perf.fpsSamples=perf.fpsSamples+1
        if perf.fpsClock>=.6 then
            local fps=math.floor(perf.fpsSamples/math.max(perf.fpsClock,.01)+.5)
            if State.fpsHudEnabled then fpsLabel.Text="FPS "..tostring(fps) end
            perf.fpsSamples=0;perf.fpsClock=0
        end
        if perf.hudClock>=.1 then
            local dtHud=math.min(perf.hudClock,.3)
            perf.hudClock=0
            if State.speedOverheadEnabled then
                local root=runtime.root
                if not root or not root.Parent then
                    root=LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
                end
                if root then
                    local vel=root.AssemblyLinearVelocity
                    local studsPerSecond=math.sqrt(vel.X*vel.X+vel.Z*vel.Z)
                    if studsPerSecond~=studsPerSecond then studsPerSecond=0 end
                    local text=string.format("SPEED %.1f",math.clamp(studsPerSecond,0,9999))
                    if label.Text~=text then label.Text=text end
                elseif label.Text~="SPEED 0.0" then label.Text="SPEED 0.0" end
            end
            perf.accClock=perf.accClock+dtHud
            if perf.accClock>=1.2 then perf.accClock=0;accessoryHide() end
        end
    end))
    State.Performance.Refresh()
    enableDark(State.perfDarkModeEnabled)
    accessoryHide()
end
State.SetupPerformanceEngine()

-- V6 MECHANICS | Unwalk, Medusa Counter, Other Player Speed, Anti Drop,
-- No Player Collision. Event connections belong to the ENVY runtime.
-- V6 drop physics is integrated into the existing Movement runDrop branch.
;(function()
    local mech={unwalkChar=nil,unwalkClone=nil,unwalkEnabled=false,
        anchorConnections={},anchorChar=nil,lastMedusa=-math.huge,medusaBusy=false,
        playerConnections={},overheads={},otherTimer=0,
        collisionConnections={},collisionParts=setmetatable({},{__mode="k"}),
        collisionTimer=0,antiDropHook=nil}
    local function clearConnections(conns)
        for _,c in ipairs(conns) do pcall(function() c:Disconnect() end) end
        table.clear(conns)
    end
    local function restoreUnwalk()
        local char=mech.unwalkChar
        if char and char.Parent and not char:FindFirstChild("Animate") and mech.unwalkClone then
            pcall(function() mech.unwalkClone:Clone().Parent=char end)
        end
        if mech.unwalkClone then mech.unwalkClone:Destroy();mech.unwalkClone=nil end
        mech.unwalkChar=nil;mech.unwalkEnabled=false
    end
    local function applyUnwalk(char)
        if not State.unwalkEnabled or not char then return end
        if mech.unwalkChar~=char then restoreUnwalk() end
        mech.unwalkChar=char;mech.unwalkEnabled=true
        local h=char:FindFirstChildOfClass("Humanoid")
        if h then
            for _,animation in ipairs(h:GetPlayingAnimationTracks()) do
                pcall(function() animation:Stop() end)
            end
        end
        local animate=char:FindFirstChild("Animate")
        if animate then
            if mech.unwalkClone then mech.unwalkClone:Destroy() end
            mech.unwalkClone=animate:Clone()
            animate:Destroy()
        end
    end
    State.Mechanics.ApplyUnwalk=function()
        if State.unwalkEnabled then applyUnwalk(LP.Character) else restoreUnwalk() end
    end

    -- V6 Medusa: any invisible anchored character part triggers tool activation,
    -- with a 25 second cooldown and matching medusa/head/stone tool-name search.
    local function findMedusa()
        local char=LP.Character
        if not char then return nil end
        for _,part in ipairs(char:GetChildren()) do
            if part:IsA("Tool") then
                local name=part.Name:lower()
                if name:find("medusa") or name:find("head") or name:find("stone") then return part end
            end
        end
        local backpack=LP:FindFirstChild("Backpack")
        if backpack then
            for _,part in ipairs(backpack:GetChildren()) do
                if part:IsA("Tool") then
                    local name=part.Name:lower()
                    if name:find("medusa") or name:find("head") or name:find("stone") then return part end
                end
            end
        end
        return nil
    end
    local function useMedusa()
        if not State.medusaCounterEnabled or mech.medusaBusy or os.clock()-mech.lastMedusa<25 then return end
        local char=LP.Character
        local medusa=findMedusa()
        if not char or not medusa then return end
        mech.medusaBusy=true
        pcall(function()
            if medusa.Parent~=char then
                local hum=char:FindFirstChildOfClass("Humanoid")
                if hum then hum:EquipTool(medusa) end
            end
            medusa:Activate()
        end)
        mech.lastMedusa=os.clock()
        State.medusaStatus="ACTIVATED"
        mech.medusaBusy=false
    end
    local function clearAnchors()
        clearConnections(mech.anchorConnections)
        mech.anchorChar=nil
    end
    local function watchAnchor(obj)
        if not obj:IsA("BasePart") then return end
        mech.anchorConnections[#mech.anchorConnections+1]=obj:GetPropertyChangedSignal("Anchored"):Connect(function()
            if State.medusaCounterEnabled and obj.Anchored and obj.Transparency==1 then useMedusa() end
        end)
    end
    local function setupMedusa(char)
        clearAnchors()
        if not State.medusaCounterEnabled or not char then return end
        mech.anchorChar=char
        for _,obj in ipairs(char:GetDescendants()) do watchAnchor(obj) end
        mech.anchorConnections[#mech.anchorConnections+1]=char.DescendantAdded:Connect(watchAnchor)
    end
    State.Mechanics.ApplyMedusa=function() setupMedusa(LP.Character) end

    -- Other player speed HUD: same V6 white display (%.1f) and Discord text.
    -- One 10Hz update loop shared across players, rather than one task per player.
    local function destroyOther(player)
        local entry=mech.overheads[player]
        if entry and entry.gui then entry.gui:Destroy() end
        mech.overheads[player]=nil
    end
    local function attachOther(player,character)
        if runtime.destroyed or player==LP or not State.otherPlayerOverheadEnabled then return end
        destroyOther(player)
        local head=character:FindFirstChild("Head") or character:WaitForChild("Head",4)
        local root=character:FindFirstChild("HumanoidRootPart") or character:WaitForChild("HumanoidRootPart",4)
        if runtime.destroyed or player.Character~=character or not State.otherPlayerOverheadEnabled or not head or not root then return end
        local pg=LP:FindFirstChildOfClass("PlayerGui")
        if not pg then return end
        local bb=Instance.new("BillboardGui")
        bb.Name="ENVY_V6_OtherPlayerSpeed_"..tostring(player.UserId)
        bb.Size=UDim2.fromOffset(160,52)
        bb.StudsOffset=Vector3.new(0,3,0)
        bb.AlwaysOnTop=true;bb.LightInfluence=0;bb.MaxDistance=180
        bb.Adornee=head;bb.ResetOnSpawn=false;bb.Parent=pg
        local label=Instance.new("TextLabel",bb)
        label.Name="SpeedBillLbl";label.Size=UDim2.new(1,0,0,24)
        label.BackgroundTransparency=1;label.Text="0.0"
        label.TextColor3=Color3.fromRGB(255,255,255)
        label.TextStrokeColor3=Color3.new(0,0,0);label.TextStrokeTransparency=0
        label.Font=Enum.Font.GothamBlack;label.TextScaled=true
        local discord=Instance.new("TextLabel",bb)
        discord.Size=UDim2.new(1,0,0,28);discord.Position=UDim2.fromOffset(0,26)
        discord.BackgroundTransparency=1;discord.Text="discord.gg/envyhub"
        discord.TextColor3=Color3.fromRGB(255,255,255)
        discord.TextStrokeColor3=Color3.new(0,0,0);discord.TextStrokeTransparency=.1
        discord.Font=Enum.Font.GothamBold;discord.TextScaled=true
        mech.overheads[player]={gui=bb,label=label,root=root,character=character}
    end
    local function clearPlayerConnections(player)
        local watchers=mech.playerConnections[player]
        if watchers then clearConnections(watchers);mech.playerConnections[player]=nil end
    end
    local function registerPlayer(player)
        if player==LP or mech.playerConnections[player] then return end
        local connections={}
        mech.playerConnections[player]=connections
        connections[#connections+1]=player.CharacterAdded:Connect(function(c)
            if State.otherPlayerOverheadEnabled then task.spawn(attachOther,player,c) end
            if State.noPlayerCollisionEnabled then task.defer(function() State.Mechanics.ApplyNoCollision() end) end
        end)
        connections[#connections+1]=player.CharacterRemoving:Connect(function() destroyOther(player) end)
        if State.otherPlayerOverheadEnabled and player.Character then task.spawn(attachOther,player,player.Character) end
    end
    State.Mechanics.ApplyOtherOverhead=function()
        if State.otherPlayerOverheadEnabled then
            for _,player in ipairs(Players:GetPlayers()) do
                registerPlayer(player)
                if player~=LP and player.Character and not mech.overheads[player] then task.spawn(attachOther,player,player.Character) end
            end
        else
            for player in pairs(mech.overheads) do destroyOther(player) end
        end
    end
    track(RunService.Heartbeat:Connect(function(dt)
        if runtime.destroyed or not State.otherPlayerOverheadEnabled then return end
        mech.otherTimer=mech.otherTimer+(dt or 0)
        if mech.otherTimer<.1 then return end
        mech.otherTimer=0
        for player,entry in pairs(mech.overheads) do
            if player.Character~=entry.character or not entry.root.Parent then
                destroyOther(player)
            else
                local v=entry.root.Velocity
                local horizontal=math.sqrt(v.X*v.X+v.Z*v.Z)
                if horizontal~=horizontal then horizontal=0 end
                local value=string.format("%.1f",math.clamp(horizontal,0,9999))
                if entry.label.Text~=value then entry.label.Text=value end
            end
        end
    end))

    -- V6 No Player Collision. Keep CanCollide disabled on other characters.
    -- Event-driven updates avoid V6's expensive all-player Stepped loop.
    local function restoreCollisions()
        clearConnections(mech.collisionConnections)
        for part,previous in pairs(mech.collisionParts) do
            if part and part.Parent then pcall(function() part.CanCollide=previous end) end
        end
        mech.collisionParts=setmetatable({},{__mode="k"})
    end
    local function applyCollisionPart(obj)
        if not State.noPlayerCollisionEnabled or not obj:IsA("BasePart") or mech.collisionParts[obj]~=nil then return end
        mech.collisionParts[obj]=obj.CanCollide
        if obj.CanCollide then obj.CanCollide=false end
        mech.collisionConnections[#mech.collisionConnections+1]=obj:GetPropertyChangedSignal("CanCollide"):Connect(function()
            if not runtime.destroyed and State.noPlayerCollisionEnabled and obj.Parent and obj.CanCollide then
                obj.CanCollide=false
            end
        end)
    end
    local function scanCollisions()
        if not State.noPlayerCollisionEnabled then return end
        for _,player in ipairs(Players:GetPlayers()) do
            if player~=LP and player.Character then
                for _,obj in ipairs(player.Character:GetDescendants()) do applyCollisionPart(obj) end
            end
        end
    end
    State.Mechanics.ApplyNoCollision=function()
        if State.noPlayerCollisionEnabled then scanCollisions() else restoreCollisions() end
    end
    track(workspace.DescendantAdded:Connect(function(obj)
        if not State.noPlayerCollisionEnabled or not obj:IsA("BasePart") then return end
        local char=obj:FindFirstAncestorOfClass("Model")
        if char and Players:GetPlayerFromCharacter(char) and Players:GetPlayerFromCharacter(char)~=LP then
            applyCollisionPart(obj)
        end
    end))
    track(RunService.Heartbeat:Connect(function(dt)
        if not State.noPlayerCollisionEnabled or runtime.destroyed then return end
        mech.collisionTimer=mech.collisionTimer+(dt or 0)
        if mech.collisionTimer>=2 then
            mech.collisionTimer=0;scanCollisions()
        end
    end))
    track(Players.PlayerAdded:Connect(registerPlayer))
    track(Players.PlayerRemoving:Connect(function(player)
        destroyOther(player)
        clearPlayerConnections(player)
    end))

    -- V6 Anti Drop: preserve original getrawmetatable/__index/__newindex hooks.
    -- Single reusable hook per executor, disabled on ENVY unload to avoid nesting.
    local hookName="__ENVY_V6_ANTI_DROP_SHARED"
    local function updateAntiDropStatus(status)
        State.antiDropStatus=status
        if State.Mechanics.ui.status then State.Mechanics.ui.status.Text=status end
    end
    local function installAntiDrop()
        local shared=_G[hookName]
        if type(shared)=="table" and shared.installed then return shared end
        for _,name in ipairs({"getrawmetatable","setreadonly","newcclosure","checkcaller"}) do
            if type(({getrawmetatable=getrawmetatable,setreadonly=setreadonly,
                newcclosure=newcclosure,checkcaller=checkcaller})[name])~="function" then
                return nil,"MISSING "..name
            end
        end
        local sharedState={enabled=false,installed=false,spoofed=Vector3.zero,authorizedUntil=0}
        local ok,err=pcall(function()
            local mt=getrawmetatable(game)
            local oldIndex,oldNewIndex=mt.__index,mt.__newindex
            assert(type(oldIndex)=="function" or type(oldIndex)=="table","UNSUPPORTED __index")
            assert(type(oldNewIndex)=="function" or type(oldNewIndex)=="table","UNSUPPORTED __newindex")
            local function target(object,key)
                if key~="AssemblyLinearVelocity" and key~="Velocity" then return false end
                if not sharedState.enabled or checkcaller() or os.clock()<sharedState.authorizedUntil then return false end
                local char=LP.Character
                return typeof(object)=="Instance" and object:IsA("BasePart") and object.Name=="HumanoidRootPart"
                    and char~=nil and object:IsDescendantOf(char)
            end
            local readHook=newcclosure(function(object,key)
                if target(object,key) then return sharedState.spoofed end
                if type(oldIndex)=="function" then return oldIndex(object,key) end
                return oldIndex[key]
            end)
            local writeHook=newcclosure(function(object,key,value)
                if target(object,key) then sharedState.spoofed=value;return end
                if type(oldNewIndex)=="function" then return oldNewIndex(object,key,value) end
                oldNewIndex[key]=value
            end)
            -- Restore metatable on partial installation failure.
            local changed,reason=pcall(function()
                setreadonly(mt,false)
                mt.__index=readHook;mt.__newindex=writeHook
                setreadonly(mt,true)
            end)
            if not changed then
                pcall(function()
                    setreadonly(mt,false)
                    if mt.__index==readHook then mt.__index=oldIndex end
                    if mt.__newindex==writeHook then mt.__newindex=oldNewIndex end
                    setreadonly(mt,true)
                end)
                error(reason)
            end
            sharedState.installed=true
            sharedState.mt=mt
        end)
        if not ok then return nil,tostring(err) end
        _G[hookName]=sharedState
        return sharedState
    end
    local lastDropRequest=-math.huge
    State.Mechanics.AuthorizeDrop=function()
        if State.dropActive and State.dropStatus~="WALKFLING" then return false end
        if os.clock()-lastDropRequest<.45 then return false end
        local char=LP.Character
        local hum=char and char:FindFirstChildOfClass("Humanoid")
        local root=char and char:FindFirstChild("HumanoidRootPart")
        if not hum or not root or hum.Health<=0 or root.Anchored then return false end
        local ok,jumping=pcall(function()
            return UIS:IsKeyDown(Enum.KeyCode.Space) or UIS:IsKeyDown(Enum.KeyCode.ButtonA) or hum.Jump==true
        end)
        if ok and jumping then return false end
        lastDropRequest=os.clock()
        local hook=mech.antiDropHook
        if hook then hook.authorizedUntil=os.clock()+2.5 end
        return true
    end
    State.Mechanics.ApplyAntiDrop=function()
        if not State.antiDropEnabled then
            if mech.antiDropHook then mech.antiDropHook.enabled=false end
            updateAntiDropStatus("OFF")
            return
        end
        local hook,err=installAntiDrop()
        if not hook then
            updateAntiDropStatus("UNSUPPORTED")
            warn("[ENVY V6 Anti Drop] "..tostring(err))
            return
        end
        mech.antiDropHook=hook
        hook.enabled=true
        updateAntiDropStatus("ON / V6")
    end

    local function bindMechanicsCharacter(c)
        if State.unwalkEnabled then task.defer(function() if LP.Character==c then applyUnwalk(c) end end) end
        if State.medusaCounterEnabled then task.defer(function() if LP.Character==c then setupMedusa(c) end end) end
    end
    track(LP.CharacterAdded:Connect(bindMechanicsCharacter))
    track(LP.CharacterRemoving:Connect(function()
        restoreUnwalk()
        clearAnchors()
    end))
    for _,player in ipairs(Players:GetPlayers()) do registerPlayer(player) end
    if LP.Character then bindMechanicsCharacter(LP.Character) end
    State.Mechanics.ApplyOtherOverhead()
    State.Mechanics.ApplyNoCollision()
    State.Mechanics.ApplyAntiDrop()
    runtime.StopV6Mechanics=function()
        if mech.antiDropHook then mech.antiDropHook.enabled=false end
        restoreUnwalk()
        clearAnchors()
        for player in pairs(mech.overheads) do destroyOther(player) end
        for player in pairs(mech.playerConnections) do clearPlayerConnections(player) end
        restoreCollisions()
    end
end)()

-- MAIN SPEED: ENVY V6 NO ANGULAR SPIN, moved into V7's shared runtime.
-- Source behavior: RenderStepped -> Humanoid.MoveDirection -> HRP.Velocity.
-- Keep the existing V7 safety/feature guards and the selected Boost/Carry pace.
-- As in V6, do NOT override horizontal velocity when no movement key is active.
State.lastMoveDir=Vector3.zero
State.V6_MOVE_KEYS={
    Enum.KeyCode.W,Enum.KeyCode.A,Enum.KeyCode.S,Enum.KeyCode.D,
    Enum.KeyCode.Up,Enum.KeyCode.Down,Enum.KeyCode.Left,Enum.KeyCode.Right,
}
track(RunService.RenderStepped:Connect(function()
    if runtime.destroyed or not State.speedEnabled or State.autoPlayActive or State.dropActive or State.instaResetBusy
        or State.batAimbotEnabled or State.tpBatEnabled then return end
    local hum,root=runtime.hum,runtime.root
    if not hum or not root or not hum.Parent or not root.Parent or hum.Health<=0 or root.Anchored then return end
    local status=hum:GetState()
    if hum.PlatformStand or status==Enum.HumanoidStateType.Physics or
       status==Enum.HumanoidStateType.FallingDown or status==Enum.HumanoidStateType.Ragdoll then
        State.lastMoveDir=Vector3.zero
        return
    end
    local md=hum.MoveDirection
    local spd=State.AppliedSpeed(State.ActiveSpeed())
    local currentY=root.AssemblyLinearVelocity.Y
    if md.Magnitude>0 then
        State.lastMoveDir=md
        root.AssemblyLinearVelocity=Vector3.new(md.X*spd,currentY,md.Z*spd)
    elseif State.antiRagdollEnabled and State.lastMoveDir.Magnitude>0 then
        local anyHeld=false
        for _,key in ipairs(State.V6_MOVE_KEYS) do
            if UIS:IsKeyDown(key) then anyHeld=true;break end
        end
        if anyHeld then
            local last=State.lastMoveDir
            root.AssemblyLinearVelocity=Vector3.new(last.X*spd,currentY,last.Z*spd)
        end
    end
end))

-- One shared dispatcher for keyboard, gamepad and touch quick buttons.
State.RunKeyAction=function(action)
    if runtime.destroyed then return false end
    if action=="GuiHide" then
        if main.Visible then hideGui() else showGui() end
    elseif action=="Speed" then
        State.ToggleCarry()
    elseif action=="AutoPlay" then
        if setAutoPlay then setAutoPlay(not State.autoPlayEnabled) end
    elseif action=="AutoGrab" then
        if setAutoGrab then setAutoGrab(not State.grabEnabled) end
    elseif action=="AutoBat" then
        if CombatAPI.SetAim then CombatAPI.SetAim(not State.batAimbotEnabled) end
    elseif action=="TPBat" then
        if CombatAPI.SetTP then CombatAPI.SetTP(not State.tpBatEnabled) end
    elseif action=="AutoSwing" then
        if CombatAPI.SetSwing then CombatAPI.SetSwing(not State.autoSwingEnabled) end
    elseif action=="BatCounter" then
        if CombatAPI.SetCounter then CombatAPI.SetCounter(not State.batCounterEnabled) end
    elseif action=="Lagger" then
        State.ToggleLagger()
    elseif action=="LaggerCarry" then
        if State.selectedProfile=="Lagger" and State.manualCarry then
            State.SetManualCarry(false)
        else
            State.SetProfile("Lagger")
            State.SetManualCarry(true)
        end
    elseif action=="AutoLeft" then
        if toggleAutoPlaySide then toggleAutoPlaySide("LEFT") end
    elseif action=="AutoRight" then
        if toggleAutoPlaySide then toggleAutoPlaySide("RIGHT") end
    elseif action=="TPFloor" then
        if runTPDown then runTPDown() end
    elseif action=="Drop" then
        if runDrop then runDrop() end
    elseif action=="InstaReset" then
        if runInstaReset then runInstaReset() end
    else
        return false
    end
    return true
end
local function keyMatches(entry,kc)
    return entry and kc~=Enum.KeyCode.Unknown and
        (entry.kb==kc or entry.gp~=nil and entry.gp==kc)
end
State.keyActionPriority={"GuiHide","Speed","AutoPlay","AutoGrab","AutoBat",
    "TPBat","AutoSwing","BatCounter","Lagger","LaggerCarry","AutoLeft","AutoRight",
    "TPFloor","Drop","InstaReset"}
track(UIS.InputBegan:Connect(function(input,processed)
    if runtime.destroyed or processed or _anyKeyListening or UIS:GetFocusedTextBox() then return end
    for _,action in ipairs(State.keyActionPriority) do
        if keyMatches(KB[action],input.KeyCode) then
            State.RunKeyAction(action)
            break
        end
    end
end))
-- MOBILE QUICK KEYS | 2-column layout matching reference. Individual drag when unlocked.
-- Lock control lives only in Settings (no on-screen LOCK button).
-- Shared with the real keyboard dispatcher via State.RunKeyAction.
;(function()
    local container=Instance.new("Frame")
    container.Name="ENVY_MobileQuickKeys"
    container.Size=UDim2.fromScale(1,1)
    container.Position=UDim2.fromScale(0,0)
    container.BackgroundTransparency=1
    container.BorderSizePixel=0
    container.Active=false
    container.ZIndex=100
    container.Parent=gui

    local ui={buttons={},clock=0,dragId=nil,dragInput=nil,dragOrigin=nil,dragStartPos=nil,moved=false}
    local BTN_W, BTN_H = 92, 92

    local function rounded(target,r)
        local c=Instance.new("UICorner")
        c.CornerRadius=UDim.new(0,r)
        c.Parent=target
    end

    -- 2-column layout (left/right), 4 rows — matches the reference image
    -- Positions are button centers in scale (0-1)
    local defaults={
        Drop={x=.72,y=.30},        AutoLeft={x=.90,y=.30},
        AutoBat={x=.72,y=.44},     AutoRight={x=.90,y=.44},
        TPFloor={x=.72,y=.58},     Speed={x=.90,y=.58},
        LaggerCarry={x=.72,y=.72}, Lagger={x=.90,y=.72},
    }
    local specs={
        {id="Drop",label="DROP\nBR"},
        {id="AutoLeft",label="AUTO\nLEFT"},
        {id="AutoBat",label="BAT\nAIMBOT"},
        {id="AutoRight",label="AUTO\nRIGHT"},
        {id="TPFloor",label="TP\nDOWN"},
        {id="Speed",label="CARRY\nSPD"},
        {id="LaggerCarry",label="LAGGER\nCARRY"},
        {id="Lagger",label="LAGGER\nMODE"},
    }

    local function statusFor(id)
        if id=="AutoLeft" then return State.autoPlayActive and State.autoPlaySide=="LEFT" end
        if id=="AutoRight" then return State.autoPlayActive and State.autoPlaySide=="RIGHT" end
        if id=="Speed" then return State.manualCarry or (State.autoCarryEnabled and State.autoCarrying) end
        if id=="LaggerCarry" then return State.selectedProfile=="Lagger" and State.manualCarry end
        if id=="Lagger" then return State.selectedProfile=="Lagger" end
        if id=="AutoBat" then return State.batAimbotEnabled end
        return false
    end

    local function updateStyle(id,active)
        local obj=ui.buttons[id]
        if not obj then return end
        if obj.current==active then return end
        obj.current=active
        -- Active = white fill / black text; idle = pure black / white text (reference look)
        obj.button.BackgroundColor3=active and Color3.fromRGB(255,255,255) or Color3.fromRGB(0,0,0)
        obj.button.TextColor3=active and Color3.fromRGB(0,0,0) or Color3.fromRGB(255,255,255)
        if obj.edge then
            obj.edge.Transparency=active and 0 or .35
        end
    end

    local function viewport()
        local cam=workspace.CurrentCamera
        return cam and cam.ViewportSize or Vector2.new(390,844)
    end

    local function getPos(id)
        local saved=State.mobileButtonPos and State.mobileButtonPos[id]
        if saved and type(saved.x)=="number" and type(saved.y)=="number" then
            return saved.x, saved.y
        end
        local d=defaults[id] or {x=.9,y=.5}
        return d.x, d.y
    end

    local function setPos(id,x,y)
        local size=viewport()
        local scale=math.clamp(State.mobileButtonsScale/100,.5,1.5)
        local btnW=BTN_W*scale
        local btnH=BTN_H*scale
        local halfX=(btnW/2)/math.max(size.X,1)
        local halfY=(btnH/2)/math.max(size.Y,1)
        x=math.clamp(x,halfX,1-halfX)
        y=math.clamp(y,halfY,1-halfY)
        if not State.mobileButtonPos then State.mobileButtonPos={} end
        State.mobileButtonPos[id]={x=x,y=y}
        local obj=ui.buttons[id]
        if obj then
            obj.button.Position=UDim2.fromScale(x,y)
        end
    end

    local function applyScale()
        local s=math.clamp(State.mobileButtonsScale/100,.5,1.5)
        for _,obj in pairs(ui.buttons) do
            if obj.scale then obj.scale.Scale=s end
        end
    end

    local function refresh()
        if runtime.destroyed or not container.Parent then return end
        container.Visible=State.mobileButtonsEnabled
        applyScale()
        for id in pairs(ui.buttons) do
            local x,y=getPos(id)
            setPos(id,x,y)
            updateStyle(id, statusFor(id))
        end
    end
    State.MobileButtons.Refresh=refresh

    local function startDrag(id,input)
        if State.mobileButtonsLocked or not State.mobileButtonsEnabled then return end
        if input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch then return end
        ui.dragId=id
        ui.dragInput=input
        ui.dragOrigin=input.Position
        local x,y=getPos(id)
        ui.dragStartPos=Vector2.new(x,y)
        ui.moved=false
    end

    for _,spec in ipairs(specs) do
        local button=Instance.new("TextButton")
        button.Name="Quick_"..spec.id
        button.Size=UDim2.fromOffset(BTN_W,BTN_H)
        button.AnchorPoint=Vector2.new(.5,.5)
        local x,y=getPos(spec.id)
        button.Position=UDim2.fromScale(x,y)
        button.BackgroundColor3=Color3.fromRGB(0,0,0)
        button.BorderSizePixel=0
        button.Text=spec.label
        button.TextWrapped=true
        button.TextColor3=Color3.fromRGB(255,255,255)
        button.Font=Enum.Font.GothamBlack
        button.TextSize=14
        button.AutoButtonColor=false
        button.ZIndex=102
        button.Parent=container
        rounded(button,22)
        local edge=Instance.new("UIStroke")
        edge.Color=Color3.fromRGB(255,255,255)
        edge.Transparency=.35
        edge.Thickness=1.25
        edge.Parent=button
        local scale=Instance.new("UIScale")
        scale.Scale=1
        scale.Parent=button
        ui.buttons[spec.id]={button=button,edge=edge,scale=scale,current=nil,untilTime=0}

        button.InputBegan:Connect(function(input)
            startDrag(spec.id,input)
        end)
        button.Activated:Connect(function()
            if runtime.destroyed or not State.mobileButtonsEnabled then return end
            if ui.moved and ui.dragId==spec.id then
                ui.moved=false
                return
            end
            State.RunKeyAction(spec.id)
            local item=ui.buttons[spec.id]
            if item then item.untilTime=os.clock()+.12 end
            refresh()
        end)
    end

    track(UIS.InputChanged:Connect(function(input)
        if not ui.dragId or State.mobileButtonsLocked or not State.mobileButtonsEnabled then return end
        if ui.dragInput and ui.dragInput.UserInputType==Enum.UserInputType.Touch then
            if input~=ui.dragInput then return end
        elseif input.UserInputType~=Enum.UserInputType.MouseMovement then
            return
        end
        local delta=input.Position-ui.dragOrigin
        if delta.Magnitude<7 and not ui.moved then return end
        ui.moved=true
        local size=viewport()
        local nx=ui.dragStartPos.X+delta.X/math.max(1,size.X)
        local ny=ui.dragStartPos.Y+delta.Y/math.max(1,size.Y)
        setPos(ui.dragId,nx,ny)
    end))
    track(UIS.InputEnded:Connect(function(input)
        if ui.dragInput and (input==ui.dragInput or
            (ui.dragInput.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseButton1)) then
            ui.dragId=nil
            ui.dragInput=nil
        end
    end))
    track(RunService.Heartbeat:Connect(function(dt)
        if runtime.destroyed or not container.Parent then return end
        ui.clock=ui.clock+math.max(dt,0)
        if ui.clock<.12 then return end
        ui.clock=0
        if not State.mobileButtonsEnabled then return end
        for id,obj in pairs(ui.buttons) do
            local active=statusFor(id)
            if obj.untilTime>os.clock() then active=true end
            updateStyle(id,active)
        end
    end))
    refresh()
end)()

-- Restore persisted running toggles only after the runtime exists. Use the same
-- public controls as user clicks so the corresponding engine actually starts.
local startSavedAutoPlay=State.autoPlayEnabled
local startSavedGrab=State.grabEnabled
if startSavedAutoPlay then
    State.autoPlayEnabled=false
    if setAutoPlay then setAutoPlay(true) end
end
if startSavedGrab then
    State.grabEnabled=false
    if setAutoGrab then setAutoGrab(true) end
end
if not State.guiVisible then hideGui() end
-- Watch persisted settings only. Grab progress, status text, and movement
-- frames are deliberately excluded to prevent per-frame disk writes.
track(RunService.Heartbeat:Connect(function(dt)
    if runtime.destroyed then return end
    Config.Poll(dt)
end))
track(gui.Destroying:Connect(function()
    if not runtime.destroyed and not Config.suspended and
       not configEqual(Config.Capture(),Config.lastSaved) then
        Config.Save(false)
    end
    runtime.Destroy()
end))
switchTab("Speed")
State.RefreshSpeedMode()
State.RefreshAutoPlayUI()
State.RefreshAutoGrabUI()
refreshMovementAndSurvival()
State.RefreshCombatUI()

-- ========================================================================
-- ORIGINAL ENVY V6 INTRO (adapted from the user's NO ANGULAR SPIN upload)
-- Source: the final "INTRO ANIMATION" block of ENVY V6, lines 3358-3524.
-- Same logo, text, entry tweens, flicker, blur, 9 MP3 choices and fade timing.
-- Uses the already persisted Play Intro / Intro Music settings above.
-- Audio requires executor-provided HTTP/file/custom-asset functions; visuals
-- always run even when those APIs are not available.
-- ========================================================================
do
    local introMusicURLs = {
        "https://files.catbox.moe/zuid5n.mp3",
        "https://files.catbox.moe/z6eqnt.mp3",
        "https://files.catbox.moe/t0nlhv.mp3",
        "https://files.catbox.moe/mthg31.mp3",
        "https://files.catbox.moe/ddnbup.mp3",
        "https://files.catbox.moe/hg5cr4.mp3",
        "https://files.catbox.moe/nps6gk.mp3",
        "https://files.catbox.moe/iyw1cb.mp3",
        "https://files.catbox.moe/2w0wtv.mp3",
    }
    local originalLogo = "rbxassetid://115490552666225"
    local activeIntro = nil
    local previewSound = nil
    local previewSerial = 0
    local audioSerial = 0

    local function stopSound(sound)
        if sound then
            pcall(function() sound:Stop() end)
            pcall(function() sound:Destroy() end)
        end
    end
    local function stopPreview()
        previewSerial = previewSerial + 1
        stopSound(previewSound)
        previewSound = nil
    end
    local function resolveAudioAPI(name)
        if name=="writefile" and type(writefile)=="function" then return writefile end
        if name=="getcustomasset" and type(getcustomasset)=="function" then return getcustomasset end
        if type(getgenv)=="function" then
            local ok,env=pcall(getgenv)
            if ok and type(env)=="table" and type(env[name])=="function" then return env[name] end
        end
        return nil
    end
    -- Original V6 loaded Catbox MP3 files through HttpGet -> writefile ->
    -- getcustomasset. Keep that source and flow, but fail silently if unsupported.
    local function loadV6Music(idx, filename, volume, isPreview, serial)
        local writer=resolveAudioAPI("writefile")
        local customAsset=resolveAudioAPI("getcustomasset")
        if not writer or not customAsset then return nil end
        local url=introMusicURLs[math.clamp(math.floor(tonumber(idx) or 1),1,#introMusicURLs)]
        local ok,body=pcall(function() return game:HttpGet(url) end)
        if not ok or type(body)~="string" or #body==0 then return nil end
        if runtime.destroyed then return nil end
        if isPreview then
            if serial~=previewSerial then return nil end
        elseif not activeIntro or activeIntro.serial~=serial or not activeIntro.active then
            return nil
        end
        local saved=pcall(writer,filename,body)
        if not saved then return nil end
        local assetOk,asset=pcall(customAsset,filename)
        if not assetOk or not asset then return nil end
        local sound=Instance.new("Sound")
        sound.Name=isPreview and "EnvyV6MusicPreview" or "EnvyV6IntroMusic"
        sound.SoundId=asset
        sound.PlaybackSpeed=1
        sound.Volume=volume
        local parent=LP:FindFirstChild("PlayerGui")
        if type(gethui)=="function" then
            local got,hui=pcall(gethui)
            if got and typeof(hui)=="Instance" then parent=hui end
        end
        if not parent then sound:Destroy();return nil end
        sound.Parent=parent
        local played=pcall(function() sound:Play() end)
        if not played then sound:Destroy();return nil end
        return sound
    end

    State.PlayIntroPreview=function(idx)
        stopPreview()
        local serial=previewSerial
        task.spawn(function()
            local sound=loadV6Music(idx,"ENVY_V7_V6_Preview.mp3",.5,true,serial)
            if not sound then return end
            if runtime.destroyed or serial~=previewSerial then stopSound(sound);return end
            previewSound=sound
            task.delay(10,function()
                if serial==previewSerial then stopPreview() end
            end)
        end)
    end

    local function cleanupIntro(session)
        if not session or not session.active then return end
        session.active=false
        session.flickering=false
        audioSerial=audioSerial+1
        stopSound(session.sound)
        session.sound=nil
        if session.blur then pcall(function() session.blur:Destroy() end) end
        if session.gui then pcall(function() session.gui:Destroy() end) end
        if activeIntro==session then activeIntro=nil end
    end
    State.StopIntro=function()
        cleanupIntro(activeIntro)
        stopPreview()
    end
    runtime.StopIntro=State.StopIntro

    State.PlayIntro=function(force)
        if runtime.destroyed or (not force and not State.introEnabled) then return end
        if activeIntro and activeIntro.active then return end
        stopPreview()
        local playerGui=LP:FindFirstChild("PlayerGui") or LP:WaitForChild("PlayerGui",5)
        if not playerGui then return end
        local oldOverlay=playerGui:FindFirstChild("EnvyV6Intro")
        if oldOverlay then oldOverlay:Destroy() end
        audioSerial=audioSerial+1
        local session={active=true,serial=audioSerial,gui=nil,blur=nil,sound=nil,flickering=false}
        activeIntro=session
        local function stillRunning()
            return not runtime.destroyed and activeIntro==session and session.active and session.gui and session.gui.Parent~=nil
        end

        local introGui=Instance.new("ScreenGui")
        introGui.Name="EnvyV6Intro"
        introGui.ResetOnSpawn=false
        introGui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
        introGui.DisplayOrder=999
        introGui.IgnoreGuiInset=true
        introGui.Parent=playerGui
        session.gui=introGui

        local introFrame=Instance.new("Frame")
        introFrame.Size=UDim2.new(1,0,1,0)
        introFrame.Position=UDim2.new(0,0,0,0)
        introFrame.BackgroundColor3=Color3.fromRGB(5,8,18)
        introFrame.BackgroundTransparency=.35
        introFrame.BorderSizePixel=0
        introFrame.Parent=introGui

        local logoImage=Instance.new("ImageLabel")
        logoImage.Name="SoulLogo"
        logoImage.Size=UDim2.new(0,280,0,280)
        logoImage.Position=UDim2.new(.5,0,.5,0)
        logoImage.AnchorPoint=Vector2.new(.5,.5)
        logoImage.BackgroundTransparency=1
        logoImage.Image=originalLogo
        logoImage.ImageTransparency=0
        logoImage.ScaleType=Enum.ScaleType.Fit
        logoImage.ZIndex=0
        logoImage.Parent=introFrame

        local envyLabel=Instance.new("TextLabel")
        envyLabel.Size=UDim2.new(0,400,0,110)
        envyLabel.Position=UDim2.new(0,-350,.5,-95)
        envyLabel.AnchorPoint=Vector2.new(.5,.5)
        envyLabel.BackgroundTransparency=1
        envyLabel.Text="Envy"
        envyLabel.TextColor3=Color3.fromRGB(0,0,0)
        envyLabel.TextTransparency=0
        envyLabel.TextSize=88
        envyLabel.Font=Enum.Font.GothamBold
        envyLabel.TextStrokeColor3=Color3.fromRGB(0,0,0)
        envyLabel.TextStrokeTransparency=1
        envyLabel.ZIndex=2
        envyLabel.Parent=introFrame

        local hubLabel=Instance.new("TextLabel")
        hubLabel.Size=UDim2.new(0,400,0,110)
        hubLabel.Position=UDim2.new(1,350,.5,95)
        hubLabel.AnchorPoint=Vector2.new(.5,.5)
        hubLabel.BackgroundTransparency=1
        hubLabel.Text="Hub"
        hubLabel.TextColor3=Color3.fromRGB(0,0,0)
        hubLabel.TextTransparency=0
        hubLabel.TextSize=88
        hubLabel.Font=Enum.Font.GothamBold
        hubLabel.TextStrokeColor3=Color3.fromRGB(0,0,0)
        hubLabel.TextStrokeTransparency=1
        hubLabel.ZIndex=2
        hubLabel.Parent=introFrame

        -- Music downloads independently of the visual intro, avoiding visual stalls.
        local selectedMusic=State.selectedIntroMusic or 1
        task.spawn(function()
            local sound=loadV6Music(selectedMusic,"ENVY_V7_V6_Intro.mp3",1,false,session.serial)
            if not sound then return end
            if not stillRunning() then stopSound(sound);return end
            session.sound=sound
        end)
        task.spawn(function()
            pcall(function()
                game:GetService("ContentProvider"):PreloadAsync({originalLogo})
            end)
        end)

        task.spawn(function()
            task.wait(.3)
            if not stillRunning() then return end
            local camera=workspace.CurrentCamera
            if camera then
                local blur=Instance.new("BlurEffect")
                blur.Size=56
                blur.Parent=camera
                session.blur=blur
            end
            session.flickering=true
            task.spawn(function()
                while stillRunning() and session.flickering do
                    logoImage.ImageTransparency=1
                    envyLabel.TextTransparency=1
                    envyLabel.TextStrokeTransparency=1
                    hubLabel.TextTransparency=1
                    hubLabel.TextStrokeTransparency=1
                    task.wait(.08)
                    if not stillRunning() or not session.flickering then break end
                    logoImage.ImageTransparency=0
                    envyLabel.TextTransparency=.25
                    envyLabel.TextStrokeTransparency=.3
                    hubLabel.TextTransparency=.25
                    hubLabel.TextStrokeTransparency=.3
                    task.wait(.08)
                end
            end)
            local tweenInfo=TweenInfo.new(1.5,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
            TweenService:Create(envyLabel,tweenInfo,{Position=UDim2.new(.5,0,.5,-95)}):Play()
            task.wait(.55)
            if not stillRunning() then return end
            TweenService:Create(hubLabel,tweenInfo,{Position=UDim2.new(.5,0,.5,95)}):Play()
            task.wait(.95) -- original soulTween.Completed:Wait() (1.5s from first tween)
            if not stillRunning() then return end
            task.wait(.5)
            if not stillRunning() then return end
            session.flickering=false
            task.wait(1.2)
            if not stillRunning() then return end
            local fadeInfo=TweenInfo.new(.5,Enum.EasingStyle.Quad)
            TweenService:Create(logoImage,fadeInfo,{ImageTransparency=1}):Play()
            TweenService:Create(envyLabel,fadeInfo,{TextTransparency=1,TextStrokeTransparency=1}):Play()
            TweenService:Create(hubLabel,fadeInfo,{TextTransparency=1,TextStrokeTransparency=1}):Play()
            TweenService:Create(introFrame,fadeInfo,{BackgroundTransparency=1}):Play()
            task.wait(.55)
            cleanupIntro(session)
        end)
    end

    -- V6 auto-play: wait half a second after the main hub finishes building.
    task.delay(.5,function()
        if not runtime.destroyed and State.introEnabled then State.PlayIntro(false) end
    end)
end
