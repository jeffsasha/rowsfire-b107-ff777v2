-- B107 V2 / FlightFactor 777 v2 XP12. Shared FlyWithLua companion, v0.7.7.
-- Only command-begin handlers invoke X-Plane. Cockpit DataRefs are read only here.

local ffi = require("ffi")
ffi.cdef[[
void XPLMGetNthAircraftModel(int, char *, char *);
void *XPLMFindDataRef(const char *);
float XPLMGetDataf(void *);
void *XPLMFindCommand(const char *);
void XPLMCommandOnce(void *);
float XPLMGetElapsedTime(void);
]]
local xplm = ffi.load("XPLM_64")
local aircraftName = ffi.new("char[256]")
local aircraftPath = ffi.new("char[512]")
local supportedAircraft = {
    ["777-300er_xp12.acf"] = true,
    ["777-200er_xp12.acf"] = true,
    ["777-f_xp12.acf"] = true,
}

local function currentFF777()
    xplm.XPLMGetNthAircraftModel(0, aircraftName, aircraftPath)
    local name = ffi.string(aircraftName):lower()
    if supportedAircraft[name] then return name end
    return nil
end

local controls = {
    eng1 = { button = "hydEngLeftButton" },
    elec2 = { button = "hydElecC1Button", selectors = { "hydAirC1Switch", "hydElecLeftSwitch" } },
    elec1 = { button = "hydElecC2Button", selectors = { "hydAirC2Switch", "hydElecRightSwitch" } },
    eng2 = { button = "hydEngRightButton" },
    left_pack = { button = "leftPackButton", isPack = true },
    right_pack = { button = "rightPackButton", isPack = true },
}

local function warn(message)
    logMsg("[B107 FF777] " .. message)
end

local function readPosition(ref)
    local position = xplm.XPLMGetDataf(ref)
    if math.abs(position) <= 0.05 then return 0 end
    if math.abs(position - 1) <= 0.05 then return 1 end
    return nil
end

function B107_FF777_v06_apply(key, target)
    if not currentFF777() then return end

    local control = controls[key]
    local ref = xplm.XPLMFindDataRef("1-sim/ckpt/" .. control.button .. "/anim")
    local button = xplm.XPLMFindCommand("1-sim/command/" .. control.button .. "_button")
    if ref == nil or button == nil then
        warn(key .. " skipped: cockpit button or switch readback missing")
        return
    end

    local current = readPosition(ref)
    if current == nil then
        warn(key .. " skipped: switch animation is between stable positions")
        return
    end

    -- Check every selector command before issuing any action for a group.
    local commands = {}
    for index, selector in ipairs(control.selectors or {}) do
        local name = "1-sim/command/" .. selector .. "_set_" .. target
        local command = xplm.XPLMFindCommand(name)
        if command == nil then
            warn(key .. " group skipped: " .. name .. " missing")
            return
        end
        commands[index] = command
    end

    -- AUTO and HIGH requests are identical. Suppress a second PACK pulse
    -- during the brief interval before its visual state updates.
    local now = xplm.XPLMGetElapsedTime()
    if control.isPack and control.lastPulseTarget == target
        and now >= control.lastPulseTime and now - control.lastPulseTime < 0.5 then
        return
    end

    if current ~= target then
        xplm.XPLMCommandOnce(button)
        if control.isPack then
            control.lastPulseTarget = target
            control.lastPulseTime = now
        end
    elseif control.isPack then
        control.lastPulseTarget = nil
    end
    for _, command in ipairs(commands) do
        xplm.XPLMCommandOnce(command)
    end
end

for key, control in pairs(controls) do
    for target = 0, 1 do
        local mode = target == 0 and "off" or (control.isPack and "auto" or "on")
        local name = "FlyWithLua/B107_FF777/" .. key .. "_" .. mode
        create_command(name, "B107 FF777 " .. key .. " " .. mode,
            string.format("B107_FF777_v06_apply(%q, %d)", key, target), "", "")
    end
end

-- V0.7 cockpit position guards and lighting inputs.
local groups = {
    battery = { "batteryButton_button" },
    fuel_lf = { "fuelLeftFwdPumpSwitch_button" },
    fuel_la = { "fuelLeftAftPumpSwitch_button" },
    fuel_rf = { "fuelRightFwdPumpSwitch_button" },
    fuel_ra = { "fuelRightAftPumpSwitch_button" },
    fuel_cl = { "fuelCenterLPumpSwitch_button" },
    fuel_cr = { "fuelCenterRPumpSwitch_button" },
    logo = { "logoLightSwitch_button" },
    wing = { "wingLightSwitch_button" },
    taxi = { "taxiLightSwitch_trigger" },
    runway_l = { "runwayTurnoffLeftSwitch_trigger" },
    runway_r = { "runwayTurnoffRightSwitch_trigger" },
    landing_l = { "landingLightLeftSwitch_trigger", "landingLightNoseSwitch_trigger" },
    landing_r = { "landingLightRightSwitch_trigger" },
    crossfeed = { "fuelCenterCrossFwdSwitch_button" },
    beacon = { "beaconLightSwitch_button" },
    window_ls = { "windowSideLeftSwitch_button" },
    window_lf = { "windowFwdLeftSwitch_button" },
    window_rf = { "windowFwdRightSwitch_button" },
    window_rs = { "windowSideRightSwitch_button" },
    bleed_l = { "leftEngBleedButton_button" },
    bleed_apu = { "apuEngBleedButton_button" },
    bleed_r = { "rightEngBleedButton_button" },
    strobe = { "strobeLightSwitch_trigger" },
    apu_gen = { "apuGenButton_button" },
    recirc_upper = { "recircFansButton_button" },
    recirc_lower = { "recircFansLowerButton_button" },
    trim_air = { "leftTrimAirButton_button", "rightTrimAirButton_button" },
    cabin_util = { "cabinPassButton_button", "cabinUtilButton_button" },
    storm = { "stormLightSwitch_button" },
}

-- These FF777 exterior light switch animations use 0 for ON and 1 for OFF.
-- All members of each listed group share that polarity.
local invertedLightPosition = {
    landing_l = true,
    landing_r = true,
    runway_l = true,
    runway_r = true,
    taxi = true,
    strobe = true,
}

local function setGroup(key, target)
    local pending = {}
    for _, name in ipairs(groups[key]) do
        local control = name:gsub("_button$", ""):gsub("_trigger$", "")
        local ref = xplm.XPLMFindDataRef("1-sim/ckpt/" .. control .. "/anim")
        local command = xplm.XPLMFindCommand("1-sim/command/" .. name)
        if ref == nil or command == nil then
            warn(key .. " skipped: " .. control .. " interface missing")
            return false
        end
        local current = readPosition(ref)
        if current == nil then
            warn(key .. " skipped: " .. control .. " is between detents")
            return false
        end
        if invertedLightPosition[key] then current = 1 - current end
        if current ~= target then pending[#pending + 1] = command end
    end
    for _, command in ipairs(pending) do xplm.XPLMCommandOnce(command) end
    return true
end

function B107_FF777_v07_switch(key, target)
    if currentFF777() then setGroup(key, target) end
end

function B107_FF777_v07_dome(mode)
    if not currentFF777() then return end
    if mode == "storm" then
        setGroup("storm", 1)
        return
    end
    local step = mode == "bright" and "+" or "-"
    local command = xplm.XPLMFindCommand("1-sim/command/domeLightRotary_rotary" .. step)
    if command ~= nil and setGroup("storm", 0) then xplm.XPLMCommandOnce(command) end
end

-- Intermediate positions use the original relative movement. Only the
-- two end buckets can start the short, cancellable end-stop assist.
local lastBrightness
local brightnessAircraft
local brightnessEndstop

local function findBrightnessCommand(direction)
    local step = direction > 0 and "+" or "-"
    return xplm.XPLMFindCommand("1-sim/command/masterBrightLightRotary_rotary" .. step)
end

function B107_FF777_v07_brightness(level)
    local aircraft = currentFF777()
    if aircraft ~= brightnessAircraft then
        lastBrightness = nil
        brightnessEndstop = nil
        brightnessAircraft = aircraft
    end
    if not aircraft then return end

    local previous = lastBrightness
    if level == previous then return end
    lastBrightness = level
    brightnessEndstop = nil

    if previous ~= nil then
        local change = level - previous
        local command = findBrightnessCommand(change)
        if command == nil then
            warn("MASTER BRIGHT rotary command missing")
            return
        end
        for _ = 1, math.abs(change) do xplm.XPLMCommandOnce(command) end
    end

    if level ~= 0 and level ~= 26 then return end
    local position = xplm.XPLMFindDataRef("1-sim/ckpt/masterBrightLightRotary/anim")
    local command = findBrightnessCommand(level == 26 and 1 or -1)
    if position == nil or command == nil then
        warn("MASTER BRIGHT end-stop interface missing")
        return
    end

    local now = xplm.XPLMGetElapsedTime()
    brightnessEndstop = {
        position = position,
        command = command,
        nextUpdate = now + 0.2,
        deadline = now + 12,
        pulses = 0,
        stalled = 0,
    }
end

function B107_FF777_v074_updateBrightnessEndstop()
    if brightnessAircraft and currentFF777() ~= brightnessAircraft then
        lastBrightness = nil
        brightnessEndstop = nil
        brightnessAircraft = nil
    end
    local job = brightnessEndstop
    if not job then return end
    local now = xplm.XPLMGetElapsedTime()
    if now < job.nextUpdate then return end
    if now >= job.deadline then
        brightnessEndstop = nil
        return
    end

    local current = xplm.XPLMGetDataf(job.position)
    if job.beforePulse == nil or math.abs(current - job.beforePulse) >= 0.01 then
        job.stalled = 0
    else
        job.stalled = job.stalled + 1
    end
    if job.stalled >= 3 or job.pulses >= 265 then
        brightnessEndstop = nil
        return
    end

    job.beforePulse = current
    job.pulses = job.pulses + 1
    job.nextUpdate = now + 0.035
    xplm.XPLMCommandOnce(job.command)
end

do_every_frame("B107_FF777_v074_updateBrightnessEndstop()")

local prefix = "FlyWithLua/B107_FF777/"
for key in pairs(groups) do
    if key ~= "storm" then
        for target = 0, 1 do
            local mode = target == 0 and "off" or "on"
            create_command(prefix .. key .. "_" .. mode, "B107 FF777 " .. key .. " " .. mode,
                string.format("B107_FF777_v07_switch(%q, %d)", key, target), "", "")
        end
    end
end
for _, mode in ipairs({ "bright", "storm", "dim" }) do
    create_command(prefix .. "dome_" .. mode, "B107 FF777 dome " .. mode,
        string.format("B107_FF777_v07_dome(%q)", mode), "", "")
end
for level = 0, 26 do
    create_command(prefix .. "master_bright_" .. level, "B107 FF777 master brightness " .. level,
        string.format("B107_FF777_v07_brightness(%d)", level), "", "")
end

