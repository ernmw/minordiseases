--[[
MinorDiseases for OpenMW.
Copyright (C) 2026 Erin Pentecost

This program is free software: you can redistribute it and/or modify
it under the terms of the GNU Affero General Public License as
published by the Free Software Foundation, either version 3 of the
License, or (at your option) any later version.

This program is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
GNU Affero General Public License for more details.

You should have received a copy of the GNU Affero General Public License
along with this program.  If not, see <https://www.gnu.org/licenses/>.
]]
local settings   = require("scripts.MinorDiseases.settings.settings")
local MOD_NAME   = require("scripts.MinorDiseases.ns")
local animation = require('openmw.animation')
local interfaces          = require("openmw.interfaces")
local aux_util           = require("openmw_aux.util")
local core       = require("openmw.core")
local localization = core.l10n(MOD_NAME)
local const      = require("scripts.MinorDiseases.const")
local gear = require("scripts.MinorDiseases.gear.load")
local pself      = require("openmw.self")
local util          = require("openmw.util")
local types      = require("openmw.types")

---@class persist
---@field sun number
---@field ash number
---@field wet number
---@field dry number
local persist    = {
    sun = 0,
    ash = 0,
    wet = 0,
    dry = 0,
    snow = 0,
}

local function fixPersist()
    for _, key in ipairs({ "sun", "ash", "wet", "dry", "snow" }) do
        if persist[key] == nil then
            persist[key] = 0
        end
    end
end

local MAGIC_SCHOOL_FAILURE_SOUNDS = {}
local function getAllSpellSchools()
    for _, skill in pairs(core.stats.Skill.records) do
        -- only look at magic school skills
        if skill.school then
            MAGIC_SCHOOL_FAILURE_SOUNDS[skill.id] = skill.school.failureSound
        end
    end
    settings.debugPrint("magic school stuff: "..aux_util.deepToString(MAGIC_SCHOOL_FAILURE_SOUNDS, 3))
end

local function onInit(initData)
    getAllSpellSchools()
    if initData ~= nil then
        persist = initData
        fixPersist()
    end
end
local function onLoad(data)
    getAllSpellSchools()
    if data ~= nil then
        persist = data
        fixPersist()
    end
end
local function onSave()
    return persist
end


local function getRecord(entity)
    return entity.type.records[entity.recordId]
end

---comment
---@param base number that is multiplied by (resist - weakness)
---@param resistEffect string?
---@param weaknessEffect string?
---@return number between 0 and 100
local function getCatchChance(base, resistEffect, weaknessEffect)
    if not resistEffect then
        resistEffect = core.magic.EFFECT_TYPE.ResistCommonDisease
    end
    if not weaknessEffect then
        weaknessEffect = core.magic.EFFECT_TYPE.WeaknessToCommonDisease
    end
    local commonDiseaseResist = types.Actor.activeEffects(pself):getEffect(resistEffect)
    local resistMagnitude = commonDiseaseResist and commonDiseaseResist.magnitude or 0
    local commonDiseaseWeakness = types.Actor.activeEffects(pself):getEffect(weaknessEffect)
    local weaknessMagnitude = commonDiseaseWeakness and commonDiseaseWeakness.magnitude or 0
    local mag = 1 + ((weaknessMagnitude - resistMagnitude) / 100)
    return math.min(100, math.max(0, base * settings.gameplay.catchchance * mag))
end

--- base is a percent chance from 0 to 100.
local function rollCatchChance(base)
    return (100 * math.random()) < getCatchChance(base)
end

local function applyDisease(id)
    if settings.admin.disable then
        return
    end
    if not settings.gameplay[id] then
        settings.debugPrint("apply disease disabled: " .. tostring(id))
        return
    end
    settings.debugPrint("apply disease: " .. tostring(id))
    for _, cspell in pairs(types.Actor.spells(pself)) do
        if cspell.id == id then
            --- already applied
            return
        end
    end
    local name = core.magic.spells.records[id].name
    pself:sendEvent("ShowMessage", {message = localization("contracted", {disease=name})})
    types.Actor.spells(pself):add(id)
end

local function onConsume(item)
    if types.Ingredient.objectIsInstance(item) then
        local sus = false
        local rec = getRecord(item)
        for _, effect in pairs(rec.effects) do
            if effect.effect.harmful then
                sus = true
            end
        end
        if sus and rollCatchChance(5) then
            applyDisease(const.DISEASES.CHURN_SPELL)
        end
    end
end

local function getHeadgearRecord()
    local helmet = types.Actor.getEquipment(pself, types.Actor.EQUIPMENT_SLOT.Helmet)
    if not helmet then
        return nil
    end
    return getRecord(helmet)
end

---Don't use this directly. this is cached so it's not called before character creation completes.
---@type table?
local cachedRace = nil
local function race()
    if cachedRace ~= nil then
        return cachedRace
    end
    local raceID = getRecord(pself).race
    local record = types.NPC.races.record(raceID)
    cachedRace = record
    return cachedRace
end

local fatigueStat = types.Actor.stats.dynamic.fatigue(pself)
local healthStat = types.Actor.stats.dynamic.health(pself)

local SUNBURN_PROTECTION = {
    [types.Actor.EQUIPMENT_SLOT.Boots] = 0.1,
    [types.Actor.EQUIPMENT_SLOT.Cuirass] = 0.5,
    [types.Actor.EQUIPMENT_SLOT.Greaves] = 0.2,
    [types.Actor.EQUIPMENT_SLOT.Helmet] = 0.1,
    [types.Actor.EQUIPMENT_SLOT.LeftGauntlet] = 0.1,
    [types.Actor.EQUIPMENT_SLOT.RightGauntlet] = 0.1,
    [types.Actor.EQUIPMENT_SLOT.LeftPauldron] = 0.1,
    [types.Actor.EQUIPMENT_SLOT.RightPauldron] = 0.1,
    [types.Actor.EQUIPMENT_SLOT.Robe] = 0.7,
    [types.Actor.EQUIPMENT_SLOT.Shirt] = 0.5,
    [types.Actor.EQUIPMENT_SLOT.Skirt] = 0.2,
    [types.Actor.EQUIPMENT_SLOT.Pants] = 0.2,
}
local function sunburnChance()
    local protection = 0
    for slot, obj in pairs(types.Actor.getEquipment(pself)) do
        if obj and obj:isValid() then
            protection = protection + (SUNBURN_PROTECTION[slot] or 0)
        end
    end
    return 5-(5*util.clamp(protection, 0, 0.9))
end

local function blisterfootChance()
    local mod = 0.1
    local boots = types.Actor.getEquipment(pself, types.Actor.EQUIPMENT_SLOT.Boots)
    if boots then
        local bootCurrentHealth = types.Item.itemData(boots).condition
        local bootMaxHealth = getRecord(boots).health
        if bootCurrentHealth ~= nil and bootMaxHealth ~= nil then
            mod = 1 - (bootCurrentHealth / bootMaxHealth)
        end
    end
    return 3 + (5 * mod)
end

local function isRunning()
    local group = animation.getActiveGroup(pself, animation.BONE_GROUP.LowerBody) or ""
    for _, pattern in ipairs({ "^runforward", "^runback", "^runleft", "^runright" }) do
        if string.find(group, pattern) then
            return true
        end
    end
    return false
end

local LOOP_DELAY = 1.433
local WOUND_WINDOW = math.max(LOOP_DELAY, 4)

local healthSamples = {}
local function healthSample(sample)
    local now = core.getSimulationTime()
    --- delete everything older than wound window
    while healthSamples[1] and now - healthSamples[1].time > WOUND_WINDOW do
        table.remove(healthSamples, 1)
    end
    table.insert(healthSamples, {sample=sample, time=now})
    --- return highest
    local highest = sample
    for _, v in ipairs(healthSamples) do
        if v.sample > highest then
            highest = v.sample
        end
    end
    return highest
end

local delay = 0
local function onUpdate(dt)
    if settings.admin.disable then
        return
    end
    delay = delay + dt
    if delay < LOOP_DELAY then
        return
    end
    local sinceLastFrame = delay
    delay = 0

    ---@param name string
    ---@param amount number
    local increase = function(name, amount)
        local previous = persist[name]
        settings.debugPrint("increase " .. name .. " (" .. tostring(previous) ..
        ") by " .. tostring(amount * sinceLastFrame))
        if amount and amount > 0.1 then
            persist[name] = previous + (amount - 0.1) * sinceLastFrame
        else
            persist[name] = persist[name] * (0.9 ^ sinceLastFrame)
        end
    end

    local exterior = pself.cell.isExterior or pself.cell:hasTag("QuasiExterior")

    local newDryMod = exterior and 1 or 0
    local newWetMod = 0
    if (pself.cell.waterLevel) and (pself.cell.waterLevel - 1 > pself.position.z) then
        newWetMod = 1
        newDryMod = 0
    end
    local newSunMod = 0
    local newAshMod = 0
    local newSnowMod = 0

    if exterior then
        --- getCurrentSunPercentage actually returns a value between 0 and 1, not 0 and 100 like the name implies.
        newSunMod = core.weather.getCurrentSunPercentage(pself.cell)

        local weather = core.weather.getCurrent(pself.cell)
        if weather and weather.recordId then
            if weather.recordId == "ashstorm" or weather.recordId == "blight" then
                newAshMod = 1
                newSunMod = 0
            end

            if weather.recordId == "thunderstorm" then
                newWetMod = 1
                newDryMod = 0
                newSunMod = 0
            elseif weather.recordId == "rain" then
                newWetMod = math.max(newWetMod, 0.5)
                newDryMod = 0
                newSunMod = 0
            end

            if weather.recordId == "snow" then
                newSnowMod = 0.25
                -- snow is very reflective, no change to sunMod
            elseif weather.recordId == "blizzard" then
                newSnowMod = 1
                newSunMod = 0
            end
        end
    end

    --- sunburn weather check. non-beast only.
    if not race().isBeast then
        increase("sun", newSunMod)
        if persist.sun > 500 * settings.gameplay.duration then
            settings.debugPrint(const.DISEASES.SUNBURN_SPELL .. " possible")
            if rollCatchChance(sunburnChance() * sinceLastFrame) then
                applyDisease(const.DISEASES.SUNBURN_SPELL)
                persist.sun = 0
            else
                persist.sun = persist.sun * 0.8
            end
        end
    end

    --- ash eye weather check
    increase("ash", newAshMod)
    if persist.ash > 300 * settings.gameplay.duration then
        local helmet = getHeadgearRecord()
        local info = gear.GetGearInfo(helmet)
        if (not info) or (not info.eyeProtection) then
            --- beasts have a lower chance to catch this because they can't wear a protective helmet.
            settings.debugPrint(const.DISEASES.ASHEYE_SPELL .. " possible")
            if rollCatchChance((race().isBeast and 10 or 15) * sinceLastFrame) then
                applyDisease(const.DISEASES.ASHEYE_SPELL)
                persist.ash = 0
            else
                persist.ash = persist.ash * 0.8
            end
        end
    end

    increase("snow", newSnowMod)
    if persist.snow > 600 * settings.gameplay.duration then
        settings.debugPrint(const.DISEASES.FROSTBITE_SPELL .. " possible")
        --- both the player's resist frost and resist common disease should be taken into account
        --- (also weaknesses)
        local frostChance = getCatchChance(10, core.magic.EFFECT_TYPE.ResistFrost, core.magic.EFFECT_TYPE.WeaknessToFrost)
        if rollCatchChance(frostChance * sinceLastFrame) then
            applyDisease(const.DISEASES.FROSTBITE_SPELL)
            persist.snow = 0
        else
            persist.snow = persist.snow * 0.8
        end
    end

    --- beast races are immune to sunburn, so make them care about water.
    increase("wet", newWetMod)
    if persist.wet > 500 * settings.gameplay.duration and race().id == "khajiit" then
        settings.debugPrint(const.DISEASES.KNOTFUR_SPELL .. " possible")
        if rollCatchChance(5 * sinceLastFrame) then
            applyDisease(const.DISEASES.KNOTFUR_SPELL)
            persist.wet = 0
        else
            persist.wet = persist.wet * 0.8
        end
    end

    increase("dry", newDryMod)
    if persist.dry > 600 * settings.gameplay.duration and race().id == "argonian" then
        settings.debugPrint(const.DISEASES.THINSCALE_SPELL.." possible")
        if rollCatchChance(5 * sinceLastFrame) then
            applyDisease(const.DISEASES.THINSCALE_SPELL)
            persist.dry = 0
        else
            persist.dry = persist.dry * 0.8
        end
    end

    if (fatigueStat.current / fatigueStat.base) < 0.25 and types.Actor.isOnGround(pself) and isRunning() then
        settings.debugPrint(const.DISEASES.BLISTERFOOT_SPELL.." possible")
        if rollCatchChance(blisterfootChance() * sinceLastFrame) then
            applyDisease(const.DISEASES.BLISTERFOOT_SPELL)
        end
    end

    --- check if we lost more than 33.333% of health in the wound window
    local fortify = types.Actor.activeEffects(pself):getEffect(core.magic.EFFECT_TYPE.FortifyHealth)
    local fortifyMag = fortify and fortify.magnitude or 0
    local newHealthRatio = (healthStat.current - fortifyMag) / healthStat.base
    local highest = healthSample(newHealthRatio)
    if newHealthRatio + (1/3) < highest then
        --- we lost over 33.333% of health sometime in the last wound window
        settings.debugPrint(const.DISEASES.WOUNDED_SPELL.." possible")
        if rollCatchChance(75*(highest - newHealthRatio)) then
            applyDisease(const.DISEASES.WOUNDED_SPELL)
        end
        --- empty out samples since we eval'd already
        healthSamples = {}
    end
end


interfaces.AnimationController.addTextKeyHandler("spellcast", function(_, key)
    if string.find(key, " release$") then
        if types.Actor.getSelectedEnchantedItem(pself) then
            --- enchanted items are skipped
            return
        end
        for school, failSound in pairs(MAGIC_SCHOOL_FAILURE_SOUNDS) do
            if core.sound.isSoundPlaying(failSound, pself) then
                settings.debugPrint(const.DISEASES.DREAMFALL_SPELL.." possible")
                if rollCatchChance(5) then
                    applyDisease(const.DISEASES.DREAMFALL_SPELL)
                end
                return
            end
        end
    end
end)

return {
    engineHandlers = {
        onConsume = onConsume,
        onInit = onInit,
        onLoad = onLoad,
        onSave = onSave,
        onUpdate = onUpdate,
    },
}
