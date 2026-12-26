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
local core       = require("openmw.core")
local const      = require("scripts.MinorDiseases.const")
local pself      = require("openmw.self")
local types        = require("openmw.types")

local function bookChance()
    local HEALER_CLASSES = {
        ["healer"] = true,
        ["healer service"] = true,
    }
    local sellsBooks     = types.NPC.record(pself).servicesOffered.Books == true
    local isHealer       = HEALER_CLASSES[string.lower(types.NPC.record(pself).class)] == true
    local chance         = 0
    if sellsBooks then
        chance = chance + 0.6
    end
    if isHealer then
        chance = chance + 0.3
    end
    return chance
end

local function onInit()
    if math.random() < bookChance() then
        core.sendGlobalEvent(MOD_NAME .. "onAddItem", {
            actor = pself,
            item = const.BOOK
        })
    end
end



return {
    engineHandlers = {
        onInit = onInit,
    },
}
